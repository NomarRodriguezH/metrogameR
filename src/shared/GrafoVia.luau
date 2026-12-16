--!strict
-- Grafo de vías de la rebanada (Fase 04 §3.1; H-16, H-17, H-19).
-- Una arista es un recorrido con sentido sobre la Traza de su línea: d = d0 + sentido · s.
-- Cada arista sabe su desplazamiento lateral (vía 1, vía 2, cruce o vía central), sus paradas
-- (con el lado de puertas sacado de la geometría del andén, H-18), su velocidad máxima por tipo
-- de segmento, su pendiente y los carriles de cantón que ocupa.
--
-- Línea A (Pantitlán, plantilla «cruce_delantero» de Terminales):
--   A-ida (vía 1) → portal → A-vuelta (vía 2) → rama:
--     A-llega1 (cruce de vía 2 a vía 1, andén 1) → terminal → A-ida
--     A-llega2 (vía 2, andén 2) → terminal → A-sale2 (cruce de vía 2 a vía 1) → A-ida
-- Línea 9 (Pantitlán, «terminal_tres_vias_dos_islas», vía de servicio central, H-17):
--   9-ida (central → vía 1) → portal → 9-vuelta (vía 2 → central) → terminal → 9-ida
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)
local GeometriaRebanada = require(script.Parent.GeometriaRebanada)

export type Parada = {
    s: number,
    estacion: string,
    terminal: boolean,
    izquierda: boolean, -- puertas del lado izquierdo del carro (mirando a d creciente)
    derecha: boolean,
}

export type Arista = {
    id: number,
    nombre: string,
    linea: string,
    d0: number,
    sentido: number,
    largo: number,
    lateral: (d: number) -> number,
    fin: string, -- "portal" | "terminal" | "rama" | nombre de la arista siguiente
    paradas: { Parada },
    limites: { number }, -- studs/s cada PASO_LIMITE studs de s
    carriles: (d: number) -> { string },
}

export type Canton = { id: number, carril: string, d0: number, d1: number }

local GrafoVia = {}
GrafoVia.__index = GrafoVia

local PASO_LIMITE = 10
local PASO_TABLA = 4

local function suave(u: number): number
    u = math.clamp(u, 0, 1)
    return u * u * (3 - 2 * u)
end

local function tipoSegmento(linea: string, sBase: number): string
    local segmentos = DatosRed.Segmentos[linea]
    for _, g in segmentos do
        if sBase >= g.desde_m and sBase < g.hasta_m then
            return g.tipo
        end
    end
    if sBase < segmentos[1].desde_m then
        return segmentos[1].tipo
    end
    return segmentos[#segmentos].tipo
end

-- Metros de juego desde el centro de un andén para algo a x m reales del centro.
local function desdeAnden(x: number, F: number): number
    local medio = Config.v.LongitudAndenMetros / 2
    if x <= medio then
        return x
    end
    return medio + (x - medio) / F
end

function GrafoVia.nuevo(F: number, geo: any?)
    local g = geo or GeometriaRebanada.nuevo(F)
    local mps = Config.v.MetrosPorStud
    local Lh = g.largoTren / 2
    local medioAnden = Config.v.LongitudAndenMetros / 2 / mps
    local transicion = Config.v.LongitudTransicionEntreejeMetros / mps
    local libre = Config.v.AnchoCarroMetros / 2 + Config.v.HolguraAndenMetros + Config.v.AnchoAndenMetros / 2

    local self = setmetatable({
        F = F,
        geo = g,
        aristas = {} :: { Arista },
        porNombre = {} :: { [string]: Arista },
        cantones = {} :: { Canton },
        portales = {} :: { [string]: string },
        terminales = {} :: { [string]: string },
        rama = {} :: { [string]: { string } },
        largoTren = g.largoTren,
        carriles = {} :: { [string]: { linea: string, sentido: number, via: number } },
    }, GrafoVia)

    local function agregar(a: any)
        a.id = #self.aristas + 1
        -- Límites de velocidad por tipo de segmento, con el cruce y la llegada a terminal a
        -- VelocidadMaximaCruceKmh.
        local tr = g.trazas[a.linea]
        local vmaxTipo = Config.v.VelocidadMaximaPorTipoKmh
        local limites = {}
        local k = 0
        local s = 0
        while s <= a.largo + PASO_LIMITE do
            k += 1
            local d = a.d0 + a.sentido * s
            local tipo = tipoSegmento(a.linea, tr:sBase(tr:sReal(d)))
            local v = (vmaxTipo[tipo] or 70) / 3.6 / mps
            if a.lento and a.lento(d) then
                v = math.min(v, Config.v.VelocidadMaximaCruceKmh / 3.6 / mps)
            end
            limites[k] = v
            s += PASO_LIMITE
        end
        a.limites = limites
        a.paradas = a.paradas or {}
        table.insert(self.aristas, a)
        self.porNombre[a.nombre] = a
    end

    -- Lado de puertas de una parada según los andenes de la estación y la vía del tren.
    local function parada(a: any, estacion: string, terminal: boolean): Parada
        local tr = g.trazas[a.linea]
        local info = tr:estacion(estacion)
        local E = tr:entreeje(info.d)
        local andenes
        if info.tipoAnden == "laterales" then
            andenes = { -(E / 2 + libre), E / 2 + libre }
        elseif info.tipoAnden == "tres_vias" then
            andenes = { -libre, libre }
        else
            andenes = { 0 }
        end
        local lat = a.lateral(info.d)
        local izq, der = false, false
        for _, p in andenes do
            if math.abs(math.abs(p - lat) - libre) < 0.6 then
                if p < lat then
                    izq = true
                else
                    der = true
                end
            end
        end
        return {
            s = math.abs(info.d - a.d0),
            estacion = estacion,
            terminal = terminal,
            izquierda = izq,
            derecha = der,
        }
    end

    -- ===== Línea A =====
    do
        local tr = g.trazas.A
        local r = g.rangos.A
        local sl = r.sentido
        local dT = tr:estacion("LA-01").d
        local oculto = r.portal + sl * (Lh + 10 / mps)
        local cruce = DatosRed.Terminales["LA-01"].cruces[1]
        local c0 = dT + sl * desdeAnden(cruce.desde_m, F) / mps
        local c1 = c0 + sl * (cruce.hasta_m - cruce.desde_m) / mps
        local dB = c1 + sl * (Lh + 5 / mps)
        local zona0, zona1 = math.min(c0, c1), math.max(c0, c1)
        -- u: 0 del lado del andén (antes del cruce), 1 del lado de la línea.
        local function u(d: number): number
            return suave(((d - c0) * sl) / math.abs(c1 - c0))
        end
        local function via1(d: number): number
            return tr:lateralVia(d, 1)
        end
        local function via2(d: number): number
            return tr:lateralVia(d, 2)
        end
        local function cruce21(d: number): number -- andén: vía 1; línea: vía 2
            local k = u(d)
            return via1(d) + (via2(d) - via1(d)) * k
        end
        local function cruce12(d: number): number -- andén: vía 2; línea: vía 1
            local k = u(d)
            return via2(d) + (via1(d) - via2(d)) * k
        end
        local function enZona(d: number): boolean
            return d >= zona0 and d <= zona1
        end
        local function lento(d: number): boolean
            -- Cruce y aproximación a la terminal.
            return (d - dT) * sl <= (c1 - dT) * sl + 20 / mps
        end
        local function carriles(base: string, cruzando: boolean?): (number) -> { string }
            return function(d: number): { string }
                if enZona(d) then
                    return { "Acruce" }
                end
                if cruzando then
                    local delAnden = (d - c0) * sl < 0
                    if base == "21" then
                        return { if delAnden then "A1" else "A2" }
                    else
                        return { if delAnden then "A2" else "A1" }
                    end
                end
                return { base }
            end
        end

        local ida = {
            nombre = "A-ida",
            linea = "A",
            d0 = dT,
            sentido = sl,
            largo = math.abs(oculto - dT),
            lateral = via1,
            fin = "portal",
            carriles = carriles("A1"),
            lento = lento,
        }
        agregar(ida)
        ida.paradas = { parada(ida, "LA-02", false), parada(ida, "LA-03", false) }
        local vuelta = {
            nombre = "A-vuelta",
            linea = "A",
            d0 = oculto,
            sentido = -sl,
            largo = math.abs(oculto - dB),
            lateral = via2,
            fin = "rama",
            carriles = carriles("A2"),
            lento = lento,
        }
        agregar(vuelta)
        vuelta.paradas = { parada(vuelta, "LA-03", false), parada(vuelta, "LA-02", false) }
        local llega1 = {
            nombre = "A-llega1",
            linea = "A",
            d0 = dB,
            sentido = -sl,
            largo = math.abs(dB - dT),
            lateral = cruce21,
            fin = "terminal",
            carriles = carriles("21", true),
            lento = lento,
        }
        agregar(llega1)
        llega1.paradas = { parada(llega1, "LA-01", true) }
        local llega2 = {
            nombre = "A-llega2",
            linea = "A",
            d0 = dB,
            sentido = -sl,
            largo = math.abs(dB - dT),
            lateral = via2,
            fin = "terminal",
            carriles = carriles("A2"),
            lento = lento,
        }
        agregar(llega2)
        llega2.paradas = { parada(llega2, "LA-01", true) }
        local sale2 = {
            nombre = "A-sale2",
            linea = "A",
            d0 = dT,
            sentido = sl,
            largo = math.abs(dB - dT),
            lateral = cruce12,
            fin = "A-ida",
            carriles = carriles("12", true),
            lento = lento,
        }
        agregar(sale2)
        self.portales["A-ida"] = "A-vuelta"
        self.rama["A-vuelta"] = { "A-llega1", "A-llega2" }
        self.terminales["A-llega1"] = "A-ida"
        self.terminales["A-llega2"] = "A-sale2"

        -- Cantones (H-15): andén de cada vía en la terminal, zona del cruce y bloques de
        -- LongitudCantonMetros comprimidos hasta el portal.
        local largoCanton = Config.v.LongitudCantonMetros / F / mps
        local finVia = oculto + sl * 10 / mps
        for _, carril in { "A1", "A2" } do
            local a, b = dT - sl * (medioAnden + 40 / mps), c0
            table.insert(self.cantones, { id = 0, carril = carril, d0 = math.min(a, b), d1 = math.max(a, b) })
            local x = c1
            while (x - finVia) * sl < 0 do
                local y = x + sl * largoCanton
                if (y - finVia) * sl > 0 then
                    y = finVia
                end
                table.insert(
                    self.cantones,
                    { id = 0, carril = carril, d0 = math.min(x, y), d1 = math.max(x, y) }
                )
                x = y
            end
        end
        table.insert(self.cantones, { id = 0, carril = "Acruce", d0 = zona0, d1 = zona1 })
        self.carriles.A1 = { linea = "A", sentido = sl, via = 1 }
        self.carriles.A2 = { linea = "A", sentido = -sl, via = 2 }
        self.carriles.Acruce = { linea = "A", sentido = -sl, via = 2 }
    end

    -- ===== Línea 9 =====
    do
        local tr = g.trazas["9"]
        local r = g.rangos["9"]
        local s9 = r.sentido
        local dT = tr:estacion("L9-01").d
        local oculto = r.portal + s9 * (Lh + 10 / mps)
        -- w: 0 en la vía central (andén y cola), 1 ya en la vía 1 o 2.
        local function w(d: number): number
            return suave(((d - dT) * s9 - medioAnden) / transicion)
        end
        local zonaFin = dT + s9 * (medioAnden + transicion)
        local function carriles(via: string): (number) -> { string }
            return function(d: number): { string }
                if (d - zonaFin) * s9 <= 0 then
                    return { "9T" }
                end
                return { via }
            end
        end
        local ida = {
            nombre = "9-ida",
            linea = "9",
            d0 = dT,
            sentido = s9,
            largo = math.abs(oculto - dT),
            lateral = function(d: number): number
                return tr:lateralVia(d, 1) * w(d)
            end,
            fin = "portal",
            carriles = carriles("91"),
            lento = function(d: number): boolean
                return (d - zonaFin) * s9 <= 0
            end,
        }
        agregar(ida)
        local vuelta = {
            nombre = "9-vuelta",
            linea = "9",
            d0 = oculto,
            sentido = -s9,
            largo = math.abs(oculto - dT),
            lateral = function(d: number): number
                return tr:lateralVia(d, 2) * w(d)
            end,
            fin = "terminal",
            carriles = carriles("92"),
            lento = ida.lento,
        }
        agregar(vuelta)
        vuelta.paradas = { parada(vuelta, "L9-01", true) }
        self.portales["9-ida"] = "9-vuelta"
        self.terminales["9-vuelta"] = "9-ida"
        local largoCanton = Config.v.LongitudCantonMetros / F / mps
        local finVia = oculto + s9 * 10 / mps
        table.insert(self.cantones, {
            id = 0,
            carril = "9T",
            d0 = math.min(dT - s9 * (medioAnden + 40 / mps), zonaFin),
            d1 = math.max(dT - s9 * (medioAnden + 40 / mps), zonaFin),
        })
        self.carriles["91"] = { linea = "9", sentido = s9, via = 1 }
        self.carriles["92"] = { linea = "9", sentido = -s9, via = 2 }
        self.carriles["9T"] = { linea = "9", sentido = -s9, via = 0 }
        for _, carril in { "91", "92" } do
            local x = zonaFin
            while (x - finVia) * s9 < 0 do
                local y = x + s9 * largoCanton
                if (y - finVia) * s9 > 0 then
                    y = finVia
                end
                table.insert(
                    self.cantones,
                    { id = 0, carril = carril, d0 = math.min(x, y), d1 = math.max(x, y) }
                )
                x = y
            end
        end
    end

    for i, c in self.cantones do
        c.id = i
    end

    -- Tablas por arista cada PASO_TABLA studs: cantones, pendiente, tramo descubierto y radio de
    -- curva en planta (m reales; Fase 09: resistencia de curva y límite de MAV).
    for _, a in self.aristas do
        local an = a :: any
        local tr = g.trazas[a.linea]
        an.tablaCantones, an.tablaPendiente, an.tablaDescubierto, an.tablaRadio = {}, {}, {}, {}
        local k = 0
        local s = -self.largoTren
        while s <= a.largo + self.largoTren do
            k += 1
            local d = a.d0 + a.sentido * s
            local ids = {}
            for _, carril in a.carriles(d) do
                for _, c in self.cantones do
                    if c.carril == carril and d >= c.d0 and d <= c.d1 then
                        table.insert(ids, c.id)
                    end
                end
            end
            an.tablaCantones[k] = ids
            local p0 = tr:posicion(d - 5, 0)
            local p1 = tr:posicion(d + 5, 0)
            local horizontal = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z).Magnitude
            an.tablaPendiente[k] = if horizontal > 1e-6 then (p1.Y - p0.Y) / horizontal * a.sentido else 0
            an.tablaDescubierto[k] = tipoSegmento(a.linea, tr:sBase(tr:sReal(d))) ~= "tunel"
            local q0, q1, q2 = tr:posicion(d - 20, 0), tr:posicion(d, 0), tr:posicion(d + 20, 0)
            local u, w = Vector3.new(q1.X - q0.X, 0, q1.Z - q0.Z), Vector3.new(q2.X - q0.X, 0, q2.Z - q0.Z)
            local area2 = u:Cross(w).Magnitude
            local radio = math.huge
            if area2 > 1e-6 then
                local lados = u.Magnitude * w.Magnitude * Vector3.new(q2.X - q1.X, 0, q2.Z - q1.Z).Magnitude
                radio = lados / (2 * area2) * mps * F
            end
            an.tablaRadio[k] = radio
            s += PASO_TABLA
        end
    end
    return self
end

local function indiceTabla(self: any, s: number, n: number): number
    return math.clamp(math.floor((s + self.largoTren) / PASO_TABLA + 0.5) + 1, 1, n)
end

-- Cantones en s de la arista (s puede salir de la arista por un largo de tren).
function GrafoVia.cantonesEn(self: any, arista: number, s: number): { number }
    local t = (self.aristas[arista] :: any).tablaCantones
    return t[indiceTabla(self, s, #t)]
end

-- s en la arista siguiente donde entra un tren que termina la arista actual (continuidad en d).
function GrafoVia.entrada(_self: any, actual: Arista, siguiente: Arista): number
    local dFin = actual.d0 + actual.sentido * actual.largo
    return (dFin - siguiente.d0) * siguiente.sentido
end

-- Primera parada de la arista en s o más adelante.
function GrafoVia.paradaDesde(_self: any, a: Arista, s: number): number
    for i, p in a.paradas do
        if p.s >= s - 1 then
            return i
        end
    end
    return #a.paradas + 1
end

-- d de una posición en una arista.
function GrafoVia.d(self: any, arista: number, s: number): number
    local a = self.aristas[arista]
    return a.d0 + a.sentido * s
end

function GrafoVia.arista(self: any, nombre: string): Arista
    local a = self.porNombre[nombre]
    assert(a, "GrafoVia: no hay arista " .. nombre)
    return a
end

-- Velocidad máxima (studs/s) en s de la arista, con las zonas de velocidad de los eventos.
function GrafoVia.limite(self: any, arista: number, s: number): number
    local a = self.aristas[arista]
    local k = math.clamp(math.floor(s / PASO_LIMITE) + 1, 1, #a.limites)
    local lim = a.limites[k]
    local zonas = self.zonas
    if zonas then
        local d = a.d0 + a.sentido * s
        for _, z in zonas do
            if z.linea == a.linea and d >= z.d0 and d <= z.d1 then
                lim *= z.factor
            end
        end
    end
    return lim
end

-- Zona de velocidad de un evento (Fase 10): entre d0 y d1 de la traza de la línea, el límite se
-- multiplica por `factor`.
function GrafoVia.fijarZona(self: any, id: string, linea: string, d0: number, d1: number, factor: number)
    self.zonas = self.zonas or {}
    self.zonas[id] = { linea = linea, d0 = math.min(d0, d1), d1 = math.max(d0, d1), factor = factor }
end

function GrafoVia.quitarZona(self: any, id: string)
    if self.zonas then
        self.zonas[id] = nil
        if next(self.zonas) == nil then
            self.zonas = nil
        end
    end
end

-- ¿Hay una zona de evento en s de la arista? Devuelve su id.
function GrafoVia.zonaEn(self: any, arista: number, s: number): string?
    local zonas = self.zonas
    if not zonas then
        return nil
    end
    local a = self.aristas[arista]
    local d = a.d0 + a.sentido * s
    for id, z in zonas do
        if z.linea == a.linea and d >= z.d0 and d <= z.d1 then
            return id
        end
    end
    return nil
end

-- Pendiente (fracción, + cuesta arriba en el sentido de la arista) en s.
function GrafoVia.pendiente(self: any, arista: number, s: number): number
    local t = (self.aristas[arista] :: any).tablaPendiente
    return t[indiceTabla(self, s, #t)]
end

-- Radio de curva en planta (m reales; math.huge en recta) en s.
function GrafoVia.radio(self: any, arista: number, s: number): number
    local t = (self.aristas[arista] :: any).tablaRadio
    return t[indiceTabla(self, s, #t)]
end

-- ¿Tramo descubierto (sin túnel) en s? Para la adherencia con lluvia.
function GrafoVia.descubierto(self: any, arista: number, s: number): boolean
    local t = (self.aristas[arista] :: any).tablaDescubierto
    return t[indiceTabla(self, s, #t)]
end

-- Marcos de los carros (centro a nivel del riel, mirando a d creciente) para un tren cuyo centro
-- está en s de la arista. El carro 1 queda siempre del lado de d menor.
function GrafoVia.marcos(self: any, arista: number, s: number): { CFrame }
    local a = self.aristas[arista]
    local tr = self.geo.trazas[a.linea]
    local mps = Config.v.MetrosPorStud
    local n = Config.v.CantidadCochesTren
    local paso = (Config.v.LongitudCarroMetros + Config.v.SeparacionCarrosMetros) / mps
    local medioBogies = 0.35 * Config.v.LongitudCarroMetros / mps
    local d = a.d0 + a.sentido * s
    local marcos = table.create(n)
    for k = 1, n do
        local dc = d + (k - (n + 1) / 2) * paso
        local da, db = dc - medioBogies, dc + medioBogies
        local pa = tr:posicionLateral(da, a.lateral(da))
        local pb = tr:posicionLateral(db, a.lateral(db))
        marcos[k] = CFrame.lookAt((pa + pb) / 2, pb)
    end
    return marcos
end

-- Cantones que ocupa un tren con centro en s de la arista (todo su largo).
function GrafoVia.ocupacion(self: any, arista: number, s: number): { [number]: boolean }
    local medio = self.largoTren / 2
    local r: { [number]: boolean } = {}
    local x = s - medio
    while true do
        for _, id in self:cantonesEn(arista, math.min(x, s + medio)) do
            r[id] = true
        end
        if x >= s + medio then
            break
        end
        x += PASO_TABLA * 2
    end
    return r
end

-- Cantón en (arista, s) para un punto (el primero que lo contiene).
function GrafoVia.cantonEn(self: any, arista: number, s: number): number?
    return self:cantonesEn(arista, s)[1]
end

return GrafoVia
