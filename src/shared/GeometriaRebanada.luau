--!strict
-- Geometría común de la escena en gris de la rebanada (Fase 03): trazas de A y 9 con un F,
-- rango generado de cada vía (cola de terminal → portal de retorno), bloques por tramo y la
-- ruta del tren simple. La usan los generadores, el tren, las cámaras y las mediciones.
-- Pura: sin servicios de Roblox.

local CinematicaSimple = require(script.Parent.CinematicaSimple)
local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)
local Traza = require(script.Parent.Traza)

export type Rango = {
    linea: string,
    d0: number, -- inicio (extremo de la cola de la terminal, o fondo del portal de entrada)
    d1: number, -- fin (fondo del portal de retorno)
    sentido: number, -- +1 si la rebanada avanza con d creciente
    terminal: string?, -- nil en un tramo de paso (Fase 13)
    portal: number, -- boca del portal de retorno
    portal0: number?, -- boca del portal del otro extremo en un tramo de paso
    estaciones: { string },
}

local GeometriaRebanada = {}
GeometriaRebanada.__index = GeometriaRebanada

type DefLinea = { terminal: string, ultima: string, siguiente: string, estaciones: { string } }

local LINEAS: { [string]: DefLinea } = {
    A = {
        terminal = "LA-01",
        ultima = "LA-03",
        siguiente = "LA-02",
        estaciones = { "LA-01", "LA-02", "LA-03" },
    },
    ["9"] = { terminal = "L9-01", ultima = "L9-01", siguiente = "L9-02", estaciones = { "L9-01" } },
}

function GeometriaRebanada.nuevo(F: number)
    local mps = Config.v.MetrosPorStud
    local trazas = { A = Traza.nuevo("A", F), ["9"] = Traza.nuevo("9", F) }
    local largoTren = (
        Config.v.CantidadCochesTren * Config.v.LongitudCarroMetros
        + (Config.v.CantidadCochesTren - 1) * Config.v.SeparacionCarrosMetros
    ) / mps
    local rangos: { [string]: Rango } = {}
    for linea, def in LINEAS do
        local tr = trazas[linea]
        local dT = tr:estacion(def.terminal).d
        local dS = tr:estacion(def.siguiente).d
        local sentido = if dS >= dT then 1 else -1
        local dU = tr:estacion(def.ultima).d
        local portal = dU + sentido * Config.v.DistanciaPortalLimiteMetros / F / mps
        local medio = Config.v.LongitudAndenMetros / 2 / mps
        rangos[linea] = {
            linea = linea,
            d0 = dT - sentido * (medio + 40 / mps),
            d1 = portal + sentido * (largoTren + 30 / mps),
            sentido = sentido,
            terminal = def.terminal,
            portal = portal,
            estaciones = def.estaciones,
        }
    end
    return setmetatable({
        F = F,
        trazas = trazas,
        rangos = rangos,
        largoTren = largoTren,
        ruta = CinematicaSimple.ruta(trazas.A),
    }, GeometriaRebanada)
end

-- Tramo corto de paso (Fase 13): una estación intermedia con un portal en cada sentido, a
-- `mitadMetros` reales del centro del andén (comprimidos con F). Mismo contrato que nuevo(),
-- así que GeneradorVia y GeneradorAndenes lo usan sin cambios de interfaz.
-- `estacion` puede ser una lista (Fase 15: corredor B de LB-17 a LB-19); los portales quedan a
-- `mitadMetros` más allá de la primera y de la última.
function GeometriaRebanada.tramoCorto(
    F: number,
    linea: string,
    estacion: string | { string },
    mitadMetros: number,
    carros: number?
)
    local mps = Config.v.MetrosPorStud
    local tr = Traza.nuevo(linea, F)
    local n = carros or Config.v.CantidadCochesTren
    local largoTren = (n * Config.v.LongitudCarroMetros + (n - 1) * Config.v.SeparacionCarrosMetros) / mps
    local lista: { string } = if type(estacion) == "table" then estacion else { estacion :: string }
    local dMin, dMax = math.huge, -math.huge
    for _, id in lista do
        local d = tr:estacion(id).d
        dMin, dMax = math.min(dMin, d), math.max(dMax, d)
    end
    local mitad = Config.v.LongitudAndenMetros / 2 / mps + mitadMetros / F / mps
    local cola = largoTren + 30 / mps
    local rangos: { [string]: Rango } = {
        [linea] = {
            linea = linea,
            d0 = dMin - mitad - cola,
            d1 = dMax + mitad + cola,
            sentido = 1,
            terminal = nil,
            portal = dMax + mitad,
            portal0 = dMin - mitad,
            estaciones = lista,
        },
    }
    return setmetatable({
        F = F,
        trazas = { [linea] = tr },
        rangos = rangos,
        largoTren = largoTren,
        lineas = { linea },
    }, GeometriaRebanada)
end

-- Identificador del tramo que contiene d (para nombrar bloques): «LA-01-02», «L9-01-02», etc.
function GeometriaRebanada.tramo(self: any, linea: string, d: number): string
    local tr = self.trazas[linea]
    local ids = DatosRed.Lineas[linea].estaciones
    local prefijo = if linea == "A" then "LA" elseif linea == "B" then "LB" else "L" .. linea
    local mejor, mejorDist = nil, math.huge
    for i = 1, #ids - 1 do
        local a, b = tr:estacion(ids[i]).d, tr:estacion(ids[i + 1]).d
        local lo, hi = math.min(a, b), math.max(a, b)
        local dist = if d < lo then lo - d elseif d > hi then d - hi else 0
        if dist < mejorDist then
            mejor, mejorDist = i, dist
        end
    end
    local i = mejor or 1
    return string.format("%s-%02d-%02d", prefijo, i, i + 1)
end

-- Información de las estaciones de la rebanada generadas en gris.
function GeometriaRebanada.estaciones(self: any): { { id: string, linea: string, info: any } }
    local lista = {}
    for _, linea in self.lineas or { "A", "9" } do
        for _, id in self.rangos[linea].estaciones do
            table.insert(lista, { id = id, linea = linea, info = self.trazas[linea]:estacion(id) })
        end
    end
    return lista
end

-- ¿d dentro de la zona de un andén (± media longitud) de la línea? Devuelve la estación.
function GeometriaRebanada.enAnden(self: any, linea: string, d: number, margen: number?): string?
    local medio = Config.v.LongitudAndenMetros / 2 / Config.v.MetrosPorStud + (margen or 0)
    for _, id in self.rangos[linea].estaciones do
        if math.abs(d - self.trazas[linea]:estacion(id).d) <= medio then
            return id
        end
    end
    return nil
end

return GeometriaRebanada
