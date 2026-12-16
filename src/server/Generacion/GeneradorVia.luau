--!strict
-- Vía en gris de la rebanada (Fase 03 §3.1). Contrato de generador de la Fase 00:
-- GeneradorVia.generar(padre, { linea, escala, geometria? }) -> Model.
--
-- Por bloques `Via_<idTramo>`: losa y rieles por vía, durmientes en barras en los andenes,
-- túnel en caja (muros y techo), trinchera (muros), superficie con malla perimetral, viaducto
-- (tablero, pretiles y columnas), catenaria simplificada en la Línea A, portal de túnel y portal
-- de retorno al final de la rebanada (H-16). La terminal de tres vías de Pantitlán L9 lleva la
-- vía central (H-17).
-- Devuelve también las aberturas del suelo (trinchera y rampas) como atributo «Aberturas» del
-- modelo para el generador del suelo. No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)

local Cajas = require(script.Parent.Cajas)
local G = Cajas.GRIS

local GeneradorVia = {}

export type Opciones = { linea: string, escala: number?, geometria: any? }
export type Abertura = { a: Vector3, b: Vector3, medio: number }

local function tipoSegmento(linea: string, sBase: number): string
    local segmentos = DatosRed.Segmentos[linea]
    for _, g in segmentos do
        if sBase >= g.desde_m and sBase < g.hasta_m then
            return g.tipo
        end
    end
    -- Fuera de la traza (cola tras la terminal): el tipo del extremo más cercano.
    if sBase < segmentos[1].desde_m then
        return segmentos[1].tipo
    end
    return segmentos[#segmentos].tipo
end

-- Clase de sección en una muestra: "tunel" (cubierto), "trinchera" (bajo el suelo, abierto),
-- "viaducto" o "superficie".
local function seccion(tipo: string, rielM: number): string
    local alto = Config.v.AlturaTunelSobreRielMetros
    if tipo == "tunel" and rielM + alto + 0.5 <= 0.01 then
        return "tunel"
    end
    if rielM < -0.3 then
        return "trinchera"
    end
    if tipo == "elevado" or rielM > 2 then
        return "viaducto"
    end
    return "superficie"
end

function GeneradorVia.generar(padre: Instance, opciones: Opciones): Model
    local linea = opciones.linea
    local F = opciones.escala or Escala.factor()
    local geo = opciones.geometria or GeometriaRebanada.nuevo(F)
    local tr = geo.trazas[linea]
    local rango = geo.rangos[linea]
    local mps = Config.v.MetrosPorStud
    local function m(x: number): number
        return x / mps
    end

    local modelo = Instance.new("Model")
    modelo.Name = "Via_" .. linea
    local aberturas: { Abertura } = {}

    -- Cola de una terminal de tres vías: sin tablero, para que bajen las escaleras de las islas.
    local medioAnden = m(Config.v.LongitudAndenMetros / 2)
    local function colaTresVias(dd: number): boolean
        for _, est in rango.estaciones do
            local info = tr:estacion(est)
            if info.tipoAnden == "tres_vias" and (dd - info.d) * -rango.sentido > medioAnden then
                return true
            end
        end
        return false
    end

    -- Muestras cada 5 m de juego.
    local paso = m(5)
    local d0, d1 = math.min(rango.d0, rango.d1), math.max(rango.d0, rango.d1)
    local muestras = {}
    local d = d0
    while d < d1 + paso * 0.5 do
        local dd = math.min(d, d1)
        local eje = tr:posicion(dd, 0)
        local tipo = tipoSegmento(linea, tr:sBase(tr:sReal(dd)))
        table.insert(muestras, {
            d = dd,
            eje = eje,
            rielM = eje.Y * mps,
            sec = seccion(tipo, eje.Y * mps),
            tramo = geo:tramo(linea, dd),
            anden = geo:enAnden(linea, dd),
            andenAmplio = geo:enAnden(linea, dd, m(Config.v.LongitudTransicionEntreejeMetros)),
            entreeje = tr:entreeje(dd),
            portal = (dd - rango.portal) * rango.sentido >= 0
                or (rango.portal0 ~= nil and (rango.portal0 - dd) * rango.sentido >= 0),
            colaTresVias = colaTresVias(dd),
        })
        d += paso
    end

    -- Ancho medio de la estructura (m desde el eje) en una muestra.
    local libre = Config.v.AnchoCarroMetros / 2 + Config.v.HolguraAndenMetros + Config.v.AnchoAndenMetros
    local function anchoMedio(mu: any): number
        local base = mu.entreeje / 2 + 2.4
        if mu.anden then
            local info = tr:estacion(mu.anden)
            if info.tipoAnden == "laterales" then
                base = mu.entreeje / 2 + libre + 0.6
            end
        end
        return base
    end

    -- Recorre la línea por grupos contiguos de una propiedad (tramo y clase) y llama a fn.
    local function grupos(clave: (any) -> string, fn: (string, { any }) -> ())
        local actual, lista = nil, {}
        for _, mu in muestras do
            local k = clave(mu)
            if k ~= actual and #lista > 0 then
                table.insert(lista, mu) -- solapa una muestra para no dejar huecos
                fn(actual :: string, lista)
                lista = {}
            end
            actual = k
            table.insert(lista, mu)
        end
        if #lista > 1 then
            fn(actual :: string, lista)
        end
    end

    local function lateral(mu: any, lat: number, dy: number): Vector3
        return tr:posicionLateral(mu.d, lat) + Vector3.new(0, m(dy), 0)
    end

    local vias = { 1, 2 }
    local estiloLosa: Cajas.Estilo = { color = G.balasto, material = Enum.Material.Slate }
    local estiloRiel: Cajas.Estilo = { color = G.riel, material = Enum.Material.Metal, colision = false }
    local estiloMuro: Cajas.Estilo = { color = G.concreto, material = Enum.Material.Concrete }
    local estiloMalla: Cajas.Estilo =
        { color = G.malla, transparencia = 0.55, material = Enum.Material.Metal }

    -- 1. Losa, rieles y (en andenes) durmientes, por tramo.
    grupos(function(mu)
        return mu.tramo
    end, function(tramo, lista)
        local bloque = Cajas.bloque(modelo, "Via_" .. tramo)
        for _, via in vias do
            local losa, rielI, rielD = {}, {}, {}
            for i, mu in lista do
                local lat = tr:lateralVia(mu.d, via)
                losa[i] = lateral(mu, lat, -0.5)
                rielI[i] = lateral(mu, lat - 0.7175, 0.08)
                rielD[i] = lateral(mu, lat + 0.7175, 0.08)
            end
            Cajas.cinta(bloque, "Losa", losa, m(3.2), m(0.6), estiloLosa)
            Cajas.cinta(bloque, "Riel", rielI, m(0.08), m(0.16), estiloRiel, 0.05)
            Cajas.cinta(bloque, "Riel", rielD, m(0.08), m(0.16), estiloRiel, 0.05)
        end
        -- Vía central de la terminal de tres vías (H-17), dentro de la zona del andén.
        local centralLosa, cI, cD = {}, {}, {}
        for _, mu in lista do
            if mu.andenAmplio and tr:estacion(mu.andenAmplio).tipoAnden == "tres_vias" then
                table.insert(centralLosa, lateral(mu, 0, -0.5))
                table.insert(cI, lateral(mu, -0.7175, 0.08))
                table.insert(cD, lateral(mu, 0.7175, 0.08))
            end
        end
        if #centralLosa > 1 then
            Cajas.cinta(bloque, "LosaCentral", centralLosa, m(3.2), m(0.6), estiloLosa)
            Cajas.cinta(bloque, "Riel", cI, m(0.08), m(0.16), estiloRiel, 0.05)
            Cajas.cinta(bloque, "Riel", cD, m(0.08), m(0.16), estiloRiel, 0.05)
        end
    end)

    -- Durmientes en barras solo en los andenes (vista cercana).
    for _, est in rango.estaciones do
        local info = tr:estacion(est)
        local bloque = Cajas.bloque(modelo, "Via_" .. geo:tramo(linea, info.d))
        local medio = m(Config.v.LongitudAndenMetros / 2 + 10)
        local sep = m(Config.v.SeparacionDurmientesMetros)
        local listaVias = { 1, 2 }
        if info.tipoAnden == "tres_vias" then
            listaVias = { 1, 2, 0 }
        end
        local x = info.d - medio
        while x <= info.d + medio do
            for _, via in listaVias do
                local centro = tr:posicionLateral(x, tr:lateralVia(x, via)) + Vector3.new(0, m(-0.12), 0)
                local cf = CFrame.lookAt(centro, centro + tr:tangente(x))
                Cajas.caja(bloque, "Durmiente", cf, Vector3.new(m(2.4), m(0.16), m(0.25)), {
                    color = G.durmiente,
                    colision = false,
                })
            end
            x += sep
        end
    end

    -- 2. Estructura por tramo y clase de sección.
    local alturaTunel = Config.v.AlturaTunelSobreRielMetros
    grupos(function(mu)
        return mu.tramo .. "|" .. mu.sec .. "|" .. tostring(mu.portal)
    end, function(clave, lista)
        local tramo, sec = string.match(clave, "^([^|]+)|([^|]+)")
        local enPortal = string.find(clave, "true", 1, true) ~= nil
        local bloque = Cajas.bloque(modelo, "Via_" .. (tramo :: string))
        local izq, der, techo = {}, {}, {}
        for i, mu in lista do
            local w = anchoMedio(mu)
            izq[i] = lateral(mu, -w, 0)
            der[i] = lateral(mu, w, 0)
            techo[i] = lateral(mu, 0, 0)
        end
        if sec == "tunel" or enPortal then
            -- Túnel en caja; también el tubo corto del portal de retorno.
            local function desplazar(lista2: { Vector3 }, dy: number): { Vector3 }
                local r = {}
                for i, p in lista2 do
                    r[i] = p + Vector3.new(0, m(dy), 0)
                end
                return r
            end
            local subterraneo = sec == "tunel"
            local sinTecho = {}
            for i, mu in lista do
                -- Sobre los andenes subterráneos va el lucernario del generador de andenes.
                sinTecho[i] = subterraneo and mu.anden ~= nil
            end
            Cajas.cinta(
                bloque,
                "MuroTunel",
                desplazar(izq, alturaTunel / 2 - 0.6),
                m(0.6),
                m(alturaTunel + 1.2),
                estiloMuro
            )
            Cajas.cinta(
                bloque,
                "MuroTunel",
                desplazar(der, alturaTunel / 2 - 0.6),
                m(0.6),
                m(alturaTunel + 1.2),
                estiloMuro
            )
            local tramoTecho = {}
            for i, p in desplazar(techo, alturaTunel + 0.25) do
                if sinTecho[i] then
                    if #tramoTecho > 1 then
                        Cajas.cinta(
                            bloque,
                            "TechoTunel",
                            tramoTecho,
                            m(2 * anchoMedio(lista[1]) + 0.6),
                            m(0.5),
                            estiloMuro
                        )
                    end
                    tramoTecho = {}
                else
                    table.insert(tramoTecho, p)
                end
            end
            if #tramoTecho > 1 then
                Cajas.cinta(
                    bloque,
                    "TechoTunel",
                    tramoTecho,
                    m(2 * anchoMedio(lista[#lista]) + 0.6),
                    m(0.5),
                    estiloMuro
                )
            end
        elseif sec == "trinchera" then
            -- Muros desde el riel hasta 1 m sobre el suelo; abertura en el suelo.
            -- Muros por pieza: la profundidad cambia a lo largo de la rampa.
            for _, lado in { izq, der } do
                for i = 1, #lado - 1 do
                    local fondo = (lista[i].rielM + lista[i + 1].rielM) / 2 - 0.6
                    local alto = 1.0 - fondo
                    local a = Vector3.new(lado[i].X, m(fondo + alto / 2), lado[i].Z)
                    local b = Vector3.new(lado[i + 1].X, m(fondo + alto / 2), lado[i + 1].Z)
                    Cajas.barra(bloque, "MuroTrinchera", a, b, m(0.5), m(alto), estiloMuro)
                end
            end
            -- Piso de la trinchera (cierra el hueco del suelo bajo la vía).
            local fondo = {}
            for i, mu in lista do
                fondo[i] = lateral(mu, 0, -0.9)
            end
            Cajas.cinta(
                bloque,
                "PisoTrinchera",
                fondo,
                m(2 * anchoMedio(lista[1]) + 0.4),
                m(0.6),
                estiloMuro,
                0.4
            )
            for i = 1, #lista - 1 do
                table.insert(aberturas, {
                    a = lista[i].eje,
                    b = lista[i + 1].eje,
                    medio = m(anchoMedio(lista[i]) + 0.4),
                })
            end
        elseif sec == "viaducto" then
            local tablero = {}
            for _, mu in lista do
                if not mu.colaTresVias then
                    table.insert(tablero, lateral(mu, 0, -1.4))
                end
            end
            local ancho = 2 * anchoMedio(lista[1])
            Cajas.cinta(bloque, "Tablero", tablero, m(ancho), m(1.4), estiloMuro)
            for _, lado in { izq, der } do
                local pts = {}
                for i, p in lado do
                    pts[i] = p + Vector3.new(0, m(0.4), 0)
                end
                Cajas.cinta(bloque, "Pretil", pts, m(0.25), m(1.2), estiloMuro)
            end
            -- Columnas cada SeparacionColumnasViaductoMetros.
            local sep = m(Config.v.SeparacionColumnasViaductoMetros)
            local primero = lista[1].d
            local ultimo = lista[#lista].d
            local x = math.ceil(primero / sep) * sep
            while x <= ultimo do
                local arriba = tr:posicion(x, 0) + Vector3.new(0, m(-2.1), 0)
                local base = Vector3.new(arriba.X, 0, arriba.Z)
                if arriba.Y > 0.5 then
                    Cajas.caja(
                        bloque,
                        "Columna",
                        CFrame.new((arriba + base) / 2),
                        Vector3.new(m(1.6), arriba.Y, m(1.6)),
                        estiloMuro
                    )
                end
                x += sep
            end
        else
            -- Superficie: malla perimetral (no en los andenes).
            for _, lado in { izq, der } do
                local tramoMalla = {}
                for i, p in lado do
                    if lista[i].anden then
                        if #tramoMalla > 1 then
                            Cajas.cinta(bloque, "Malla", tramoMalla, m(0.08), m(2.2), estiloMalla, 0.3)
                        end
                        tramoMalla = {}
                    else
                        table.insert(tramoMalla, p + Vector3.new(0, m(1.1), 0))
                    end
                end
                if #tramoMalla > 1 then
                    Cajas.cinta(bloque, "Malla", tramoMalla, m(0.08), m(2.2), estiloMalla, 0.3)
                end
            end
        end
    end)

    -- 3. Portales de túnel: dintel donde el túnel cubierto se abre a trinchera.
    for i = 2, #muestras do
        local a, b = muestras[i - 1], muestras[i]
        if (a.sec == "tunel") ~= (b.sec == "tunel") and (a.sec == "trinchera" or b.sec == "trinchera") then
            local mu = if a.sec == "tunel" then a else b
            local bloque = Cajas.bloque(modelo, "Via_" .. mu.tramo)
            local w = anchoMedio(mu)
            local techoM = mu.rielM + alturaTunel
            local alto = 1.5 - techoM
            local centro = tr:posicionLateral(mu.d, 0)
            centro = Vector3.new(centro.X, m(techoM + alto / 2), centro.Z)
            local cf = CFrame.lookAt(centro, centro + tr:tangente(mu.d))
            local portal = Cajas.caja(bloque, "PortalTunel", cf, Vector3.new(m(2 * w + 3), m(alto), m(1)), {
                color = G.concretoOscuro,
                material = Enum.Material.Concrete,
            })
            portal:SetAttribute("DistanciaStuds", mu.d)
        end
    end

    -- 4. Portal de retorno (H-16): fondo negro y marca. En un tramo de paso (Fase 13) hay
    -- también uno en el otro extremo.
    local portales = { { rango.portal, rango.d1, rango.sentido } }
    if rango.portal0 then
        table.insert(portales, { rango.portal0, rango.d0, -rango.sentido })
    end
    for _, def in portales do
        local dP, dFondo, haciaFuera = def[1], def[2], def[3]
        local bloque = Cajas.bloque(modelo, "Via_" .. geo:tramo(linea, dP))
        local mu = if haciaFuera == rango.sentido then muestras[#muestras] else muestras[1]
        local w = anchoMedio(mu) + 0.6
        local fondo = tr:posicion(dFondo, 0)
        local cfFondo = CFrame.lookAt(
            fondo + Vector3.new(0, m(alturaTunel / 2), 0),
            fondo + tr:tangente(dFondo) * haciaFuera + Vector3.new(0, m(alturaTunel / 2), 0)
        )
        Cajas.caja(
            bloque,
            "FondoPortal",
            cfFondo,
            Vector3.new(m(2 * w), m(alturaTunel + 1), m(0.5)),
            { color = G.negro }
        )
        local boca = tr:posicion(dP, 0)
        local cfBoca = CFrame.lookAt(
            boca + Vector3.new(0, m(alturaTunel + 1.5), 0),
            boca + tr:tangente(dP) + Vector3.new(0, m(alturaTunel + 1.5), 0)
        )
        local marca =
            Cajas.caja(bloque, "Portal_" .. linea, cfBoca, Vector3.new(m(2 * w + 4), m(2.2), m(1.2)), {
                color = Color3.fromRGB(255, 150, 0),
            })
        marca:SetAttribute("DistanciaStuds", dP)
        marca:SetAttribute("PortalRetorno", true)
    end

    -- 5. Catenaria simplificada en la Línea A (rodadura férrea con pantógrafo).
    if linea == "A" then
        local alturaHilo = 5.2
        for _, via in vias do
            grupos(function(mu)
                return mu.tramo
            end, function(tramo, lista)
                local bloque = Cajas.bloque(modelo, "Via_" .. tramo)
                local hilo = {}
                for i, mu in lista do
                    local h = if mu.sec == "tunel" then alturaTunel - 0.5 else alturaHilo
                    hilo[i] = lateral(mu, tr:lateralVia(mu.d, via), h)
                end
                Cajas.cinta(bloque, "HiloContacto", hilo, m(0.06), m(0.06), {
                    color = G.riel,
                    colision = false,
                }, 0.05)
            end)
        end
        local sep = m(Config.v.SeparacionPostesCatenariaMetros)
        local x = math.ceil(d0 / sep) * sep
        while x <= d1 do
            local tipo = tipoSegmento(linea, tr:sBase(tr:sReal(x)))
            local riel = tr:posicion(x, 0).Y * mps
            if seccion(tipo, riel) ~= "tunel" and not geo:enAnden(linea, x) then
                local bloque = Cajas.bloque(modelo, "Via_" .. geo:tramo(linea, x))
                local e = tr:entreeje(x)
                for _, lado in { -1, 1 } do
                    local base = tr:posicionLateral(x, lado * (e / 2 + 2.2))
                    local cima = base + Vector3.new(0, m(alturaHilo + 1.2), 0)
                    Cajas.barra(bloque, "PosteCatenaria", base, cima, m(0.3), m(0.3), estiloMuro)
                    local brazo = tr:posicionLateral(x, lado * (e / 2 - 0.8))
                        + Vector3.new(0, m(alturaHilo + 1.0), 0)
                    Cajas.barra(
                        bloque,
                        "BrazoCatenaria",
                        cima - Vector3.new(0, m(0.2), 0),
                        brazo,
                        m(0.12),
                        m(0.12),
                        {
                            color = G.riel,
                            colision = false,
                        }
                    )
                end
            end
            x += sep
        end
    end

    -- Aberturas del suelo para el generador de suelo (serializadas como atributo).
    local plano = {}
    for _, a in aberturas do
        table.insert(plano, string.format("%.2f,%.2f,%.2f,%.2f,%.2f", a.a.X, a.a.Z, a.b.X, a.b.Z, a.medio))
    end
    modelo:SetAttribute("Aberturas", table.concat(plano, ";"))
    modelo:SetAttribute("Escala", F)
    modelo:SetAttribute("Linea", linea)
    modelo.Parent = padre
    return modelo
end

-- Lee el atributo Aberturas de un modelo de vía.
function GeneradorVia.aberturas(modelo: Instance): { Abertura }
    local lista = {}
    local texto = modelo:GetAttribute("Aberturas")
    if type(texto) ~= "string" or texto == "" then
        return lista
    end
    for item in string.gmatch(texto, "[^;]+") do
        local v = {}
        for x in string.gmatch(item, "[^,]+") do
            table.insert(v, tonumber(x) :: number)
        end
        table.insert(lista, { a = Vector3.new(v[1], 0, v[2]), b = Vector3.new(v[3], 0, v[4]), medio = v[5] })
    end
    return lista
end

return GeneradorVia
