--!strict
-- Andenes en caja de la rebanada (Fase 03 §3.2). Contrato: generar(padre, { escala, geometria? }).
--
-- - LA-01 Pantitlán A: dos andenes laterales subterráneos, lucernario a nivel de calle y
--   escaleras al vestíbulo (punto de aparición).
-- - LA-02 y LA-03: andén isla en superficie, cubierta, y escaleras a una pasarela sobre la vía
--   y la Calz. Zaragoza.
-- - L9-01 Pantitlán 9: terminal elevada con tres vías y dos islas (H-17), cubierta y escaleras
--   al vestíbulo bajo el viaducto.
-- Bloques `Estacion_<id>`. Atributo «Aberturas» con los huecos del suelo (como GeneradorVia) y
-- atributos de puntos de interés (vestíbulos, extremos de andén) para el pasillo y las cámaras.
-- No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)

local Cajas = require(script.Parent.Cajas)
local Familias = {
    A_superficie = require(script.Parent.Familias.ASuperficie),
    A_subterranea_terminal = require(script.Parent.Familias.ASubterraneaTerminal),
    nueve_elevada_terminal = require(script.Parent.Familias.NueveElevadaTerminal),
    cuatro_elevada = require(script.Parent.Familias.CuatroElevada),
    siete_profunda = require(script.Parent.Familias.SieteProfunda),
    b_simple = require(script.Parent.Familias.BSimple),
}
local G = Cajas.GRIS

local GeneradorAndenes = {}

-- Resultado por estación de la última generación ({ modelo, conosVista, puntosInteres }).
GeneradorAndenes.resultados = {} :: { [string]: any }

export type Opciones = { escala: number?, geometria: any? }

function GeneradorAndenes.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local geo = (opciones and opciones.geometria) or GeometriaRebanada.nuevo(F)
    local mps = Config.v.MetrosPorStud
    local function m(x: number): number
        return x / mps
    end
    local L = Config.v.LongitudAndenMetros
    local Wa = Config.v.AnchoAndenMetros
    local piso = Config.v.AlturaPisoCarroMetros
    local libre = Config.v.AnchoCarroMetros / 2 + Config.v.HolguraAndenMetros
    local pend = Config.v.PendienteEscalera
    local estiloAnden: Cajas.Estilo = { color = G.anden, material = Enum.Material.Concrete }
    local estiloBorde: Cajas.Estilo = { color = G.borde }
    local estiloMuro: Cajas.Estilo = { color = G.concreto, material = Enum.Material.Concrete }
    local estiloEscalera: Cajas.Estilo = { color = G.concretoOscuro, material = Enum.Material.Concrete }

    local modelo = Instance.new("Model")
    modelo.Name = "Andenes"
    local aberturas = {}

    for _, est in geo:estaciones() do
        local id, linea, info = est.id, est.linea, est.info
        local tr = geo.trazas[linea]
        local rango = geo.rangos[linea]
        local bloque = Cajas.bloque(modelo, "Estacion_" .. id)
        bloque:SetAttribute("Estacion", id)
        bloque:SetAttribute("Nombre", DatosRed.Estaciones[id].nombre)
        bloque:SetAttribute("DistanciaStuds", info.d)
        local centro = tr:posicion(info.d, 0)
        local t = tr:tangente(info.d)
        local derecha = Vector3.new(-t.Z, 0, t.X)
        local riel = centro.Y
        local E = tr:entreeje(info.d)
        -- Extremo de la terminal (cola) y extremo hacia la línea.
        local haciaLinea = rango.sentido
        local function punto(a: number, lat: number, alto: number): Vector3
            -- a: m de juego a lo largo de la tangente; lat: m a la derecha; alto: m sobre el riel
            return Vector3.new(centro.X, riel, centro.Z)
                + t * m(a)
                + derecha * m(lat)
                + Vector3.new(0, m(alto), 0)
        end
        local orient = CFrame.lookAt(Vector3.zero, t)
        local function caja(
            nombre: string,
            a: number,
            lat: number,
            alto: number,
            tam: Vector3,
            estilo: Cajas.Estilo
        ): Part
            return Cajas.caja(bloque, nombre, CFrame.new(punto(a, lat, alto)) * orient, tam, estilo)
        end

        -- Andenes: losa de piso del carro hasta el fondo de la vía, con franja amarilla.
        local andenes: { number } = {}
        if info.tipoAnden == "laterales" then
            andenes = { -(E / 2 + libre + Wa / 2), E / 2 + libre + Wa / 2 }
        elseif info.tipoAnden == "tres_vias" then
            andenes = { -(libre + Wa / 2), libre + Wa / 2 }
        else
            andenes = { 0 }
        end
        for k, lat in andenes do
            local p =
                caja("Anden", 0, lat, (piso - 0.6) / 2, Vector3.new(m(Wa), m(piso + 0.6), m(L)), estiloAnden)
            p:SetAttribute("Anden", k)
            for _, borde in { -1, 1 } do
                caja(
                    "Borde",
                    0,
                    lat + borde * (Wa / 2 - 0.25),
                    piso + 0.01,
                    Vector3.new(m(0.5), m(0.04), m(L)),
                    estiloBorde
                )
            end
        end

        local subterranea = riel * mps < -1
        local elevada = riel * mps > 2
        local techoAnden = piso + Config.v.AlturaCubiertaMetros
        local anchoTotal = 0
        for _, lat in andenes do
            anchoTotal = math.max(anchoTotal, math.abs(lat) + Wa / 2)
        end
        anchoTotal = math.max(anchoTotal, E / 2 + libre) + 0.6

        -- Fase 14: la familia profunda (L7) arma sus propios accesos, vestíbulo y luminarias.
        local adnBase = DatosRed.Estaciones[id].adn
        local accesoPropio = adnBase ~= nil and adnBase.familia == "siete_profunda"
        if accesoPropio then
            bloque:SetAttribute("AccesoPropio", true)
        elseif subterranea then
            -- Lucernario a nivel de calle sobre la nave (deja libre el extremo de las escaleras).
            local largoEsc = (-(riel * mps) - piso) / pend
            local largoLuz = L - largoEsc - 6
            local aLuz = haciaLinea * (L - largoLuz) / 2
            local cfLuz = CFrame.new(Vector3.new(centro.X, m(0.3), centro.Z) + t * m(aLuz)) * orient
            Cajas.caja(bloque, "Lucernario", cfLuz, Vector3.new(m(2 * anchoTotal), m(0.4), m(largoLuz)), {
                color = Color3.fromRGB(190, 215, 225),
                transparencia = 0.55,
                material = Enum.Material.Glass,
            })
            table.insert(aberturas, {
                a = punto(-L / 2 - 2, 0, 0),
                b = punto(L / 2 + 2, 0, 0),
                medio = m(anchoTotal + 0.5),
            })
            -- Escaleras de cada andén lateral, subiendo hacia la cola, hasta el vestíbulo.
            local fin = -haciaLinea * L / 2
            for k, lat in andenes do
                local abajo = punto(fin + haciaLinea * (largoEsc + 4), lat, piso)
                local arriba = punto(fin + haciaLinea * 4, lat, piso)
                arriba = Vector3.new(arriba.X, m(0), arriba.Z)
                Cajas.escalera(bloque, "Escalera", abajo, arriba, m(2.6), estiloEscalera)
                if k == 1 then
                    bloque:SetAttribute("EscaleraAbajo", abajo)
                    bloque:SetAttribute("EscaleraArriba", arriba)
                end
            end
            -- Vestíbulo: losa a nivel de calle más allá del extremo de la terminal.
            local vest = Vector3.new(centro.X, 0, centro.Z) + t * m(fin - haciaLinea * 8)
            local cfVest = CFrame.new(vest - Vector3.new(0, m(0.25), 0)) * orient
            Cajas.caja(
                bloque,
                "Vestibulo",
                cfVest,
                Vector3.new(m(2 * anchoTotal + 6), m(0.5), m(24)),
                estiloAnden
            )
            for _, lado in { -1, 1 } do
                local cfMuro = CFrame.new(
                    vest + derecha * m(lado * (anchoTotal + 3)) + Vector3.new(0, m(1.5), 0)
                ) * orient
                Cajas.caja(bloque, "MuroVestibulo", cfMuro, Vector3.new(m(0.4), m(3), m(24)), estiloMuro)
            end
            bloque:SetAttribute("Vestibulo", vest + Vector3.new(0, m(0.1), 0))
        else
            -- Cubierta y columnas: las pone la familia según el ADN (Fase 06); sin ADN, caja simple.
            local adnEst = DatosRed.Estaciones[id].adn
            if not adnEst then
                local cfTecho = CFrame.new(punto(0, 0, techoAnden + 0.2)) * orient
                Cajas.caja(
                    bloque,
                    "Cubierta",
                    cfTecho,
                    Vector3.new(m(2 * anchoTotal), m(0.4), m(L + 6)),
                    estiloMuro
                )
                for _, lat in andenes do
                    local a = -L / 2 + 15
                    while a <= L / 2 - 15 do
                        caja(
                            "Columna",
                            a,
                            lat,
                            piso + Config.v.AlturaCubiertaMetros / 2,
                            Vector3.new(m(0.5), m(Config.v.AlturaCubiertaMetros), m(0.5)),
                            estiloMuro
                        )
                        a += 30
                    end
                end
            end
            if elevada then
                -- Escaleras desde cada isla hacia la cola, bajo el viaducto, al vestíbulo.
                local fin = -haciaLinea * L / 2
                local altoEsc = riel * mps + piso
                local largoEsc = altoEsc / pend
                for k, lat in andenes do
                    local arriba = punto(fin + haciaLinea * 1, lat, piso)
                    local abajo = punto(fin - haciaLinea * (largoEsc - 1), lat, piso)
                    abajo = Vector3.new(abajo.X, 0, abajo.Z)
                    Cajas.escalera(bloque, "Escalera", abajo, arriba, m(2.4), estiloEscalera)
                    if k == 1 then
                        bloque:SetAttribute("EscaleraAbajo", abajo)
                        bloque:SetAttribute("EscaleraArriba", arriba)
                    end
                end
                local vest = Vector3.new(centro.X, 0, centro.Z) + t * m(fin - haciaLinea * (largoEsc + 8))
                local cfVest = CFrame.new(vest - Vector3.new(0, m(0.25), 0)) * orient
                Cajas.caja(
                    bloque,
                    "Vestibulo",
                    cfVest,
                    Vector3.new(m(2 * anchoTotal + 6), m(0.5), m(16)),
                    estiloAnden
                )
                bloque:SetAttribute("Vestibulo", vest + Vector3.new(0, m(0.1), 0))
            else
                -- Superficie: escalera del andén a una pasarela sobre la vía y Zaragoza.
                local altoPasarela = 7.5
                local fin = haciaLinea * L / 2 -- extremo hacia la línea
                local largoEsc = (altoPasarela - piso) / pend
                local arriba = punto(fin - haciaLinea * 2, 0, altoPasarela)
                local abajo = punto(fin - haciaLinea * (largoEsc + 2), 0, piso)
                Cajas.escalera(bloque, "Escalera", abajo, arriba, m(2.4), estiloEscalera)
                local medioPasarela = 32
                local cfPas = CFrame.new(punto(fin, 0, altoPasarela - 0.25)) * orient
                Cajas.caja(
                    bloque,
                    "Pasarela",
                    cfPas,
                    Vector3.new(m(2 * medioPasarela), m(0.5), m(4)),
                    estiloAnden
                )
                for _, lado in { -1, 1 } do
                    local arribaLado = punto(fin, lado * (medioPasarela - 1), altoPasarela)
                    local abajoLado =
                        punto(fin - haciaLinea * (altoPasarela / pend), lado * (medioPasarela - 1), 0)
                    abajoLado = Vector3.new(abajoLado.X, 0, abajoLado.Z)
                    Cajas.escalera(bloque, "EscaleraCalle", abajoLado, arribaLado, m(2.4), estiloEscalera)
                    for _, pretil in { -1.9, 1.9 } do
                        local cfP = CFrame.new(punto(fin + pretil, 0, altoPasarela + 0.55)) * orient
                        Cajas.caja(
                            bloque,
                            "Pretil",
                            cfP,
                            Vector3.new(m(2 * medioPasarela), m(1.1), m(0.15)),
                            estiloMuro
                        )
                    end
                end
                bloque:SetAttribute("Vestibulo", punto(fin, 0, altoPasarela + 0.1))
            end
        end
        bloque:SetAttribute("AlturaAnden", riel + m(piso))
        bloque:SetAttribute("Centro", punto(0, andenes[1], piso + 0.05))

        -- Pantallas de andén (Fase 05 §3.5): una por andén y dirección, más la del vestíbulo.
        -- Modo «salida» en las terminales (próxima salida); «llegada» en las intermedias.
        local lineaDatos = DatosRed.Lineas[linea]
        local destinoIda = lineaDatos.terminal_b
        local esTerminal = id == rango.terminal
        local direcciones = {}
        if esTerminal then
            table.insert(direcciones, { direccion = destinoIda, ruta = "ida", modo = "salida" })
        else
            table.insert(direcciones, { direccion = destinoIda, ruta = "ida", modo = "llegada" })
            table.insert(
                direcciones,
                { direccion = lineaDatos.terminal_a, ruta = "vuelta", modo = "llegada" }
            )
        end
        local function pantalla(nombre: string, cf: CFrame, d: any)
            local pa = Cajas.caja(bloque, nombre, cf, Vector3.new(m(2.2), m(0.6), m(0.12)), {
                color = Color3.fromRGB(20, 20, 24),
                colision = false,
            })
            pa:SetAttribute("Estacion", id)
            pa:SetAttribute("Direccion", d.direccion)
            pa:SetAttribute("Ruta", d.ruta)
            pa:SetAttribute("Modo", d.modo)
        end
        for k, lat in andenes do
            -- En andenes isla con dos direcciones, una pantalla mirando a cada extremo.
            for j, d in direcciones do
                if #andenes == 1 or j == ((k - 1) % #direcciones) + 1 then
                    local a0 = (j - 1.5) * 20
                    local mira = if j == 1 then -1 else 1
                    local cf =
                        CFrame.lookAt(punto(a0, lat, piso + 3.1), punto(a0 + mira * 10, lat, piso + 3.1))
                    pantalla("Pantalla", cf, d)
                end
            end
        end
        local vest = bloque:GetAttribute("Vestibulo")
        if typeof(vest) == "Vector3" then
            local base = vest + Vector3.new(0, m(2.6), 0) + derecha * m(2)
            local cf = CFrame.lookAt(base, base - t * 10)
            for j, d in direcciones do
                pantalla("PantallaVestibulo", cf + Vector3.new(0, m(0.7) * (j - 1), 0), d)
            end
        end

        -- Luminarias (Fase 05 §3.4): bajo la cubierta o el lucernario; el cliente las enciende
        -- de noche.
        local alturaLuz = if subterranea
            then -(riel * mps) - 0.6
            else Config.v.AlturaCubiertaMetros + piso - 0.3
        local latsLuz: { number } = if accesoPropio then {} else andenes
        for _, lat in latsLuz do
            local a = -L / 2 + 10
            while a <= L / 2 - 10 do
                local luz = caja("Luminaria", a, lat, alturaLuz, Vector3.new(m(0.3), m(0.1), m(1.2)), {
                    color = Color3.fromRGB(120, 120, 118),
                    colision = false,
                })
                local foco = Instance.new("PointLight")
                foco.Range = 16
                foco.Brightness = 1.2
                foco.Color = Color3.fromRGB(255, 236, 205)
                foco.Enabled = false
                foco.Parent = luz
                a += 20
            end
        end

        -- Familia constructiva con el ADN (Fase 06): vestido, rasgos, conos de vista y puntos.
        local adn = DatosRed.Estaciones[id].adn
        local familia = adn and Familias[adn.familia]
        if familia then
            local provisionales = {}
            for _, prov in adn.provisionales or {} do
                if prov.tipo == "familia" then
                    provisionales[prov.campo] = true
                end
            end
            local ctx = {
                id = id,
                bloque = bloque,
                adn = adn,
                punto = punto,
                caja = caja,
                orient = orient,
                t = t,
                derecha = derecha,
                andenes = andenes,
                L = L,
                Wa = Wa,
                piso = piso,
                anchoTotal = anchoTotal,
                E = E,
                libre = libre,
                haciaLinea = haciaLinea,
                subterranea = subterranea,
                elevada = elevada,
                m = m,
                provisionales = provisionales,
                conos = {},
                puntos = {},
            }
            local r = familia.generar(ctx :: any)
            bloque:SetAttribute("Familia", adn.familia)
            local conos = {}
            for _, c in r.conosVista do
                table.insert(
                    conos,
                    string.format(
                        "%.1f,%.1f,%.1f,%.3f,%.3f,%d,%d",
                        c.origen[1],
                        c.origen[2],
                        c.origen[3],
                        c.direccion[1],
                        c.direccion[3],
                        c.angulo,
                        c.alcanceMetros
                    )
                )
            end
            bloque:SetAttribute("ConosVista", table.concat(conos, ";"))
            if typeof(r.puntosInteres.entrega) == "Vector3" then
                bloque:SetAttribute("PuntoEntrega", r.puntosInteres.entrega)
            end
            GeneradorAndenes.resultados[id] = r
        end
    end

    local plano = {}
    for _, a in aberturas do
        table.insert(plano, string.format("%.2f,%.2f,%.2f,%.2f,%.2f", a.a.X, a.a.Z, a.b.X, a.b.Z, a.medio))
    end
    modelo:SetAttribute("Aberturas", table.concat(plano, ";"))
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return GeneradorAndenes
