--!strict
-- Buscador de rutas sobre la red completa de DatosRed (Fase 07 §3.2): estaciones, tramos de cada
-- línea y correspondencias. Dijkstra con peso en segundos estimados (marcha a velocidad comercial
-- más parada, y caminata en transbordos). El mismo buscador sirve para la red completa; en la
-- rebanada se restringe a las estaciones construidas.
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)

export type Tramo = { linea: string, desde: string, hasta: string, estaciones: number }
export type Ruta = {
    estaciones: { string },
    tramos: { Tramo },
    transbordos: number,
    segundos: number,
}

local Rutas = {}

local VELOCIDAD_COMERCIAL = 36 / 3.6 -- m/s reales, con aceleración y frenado
local CAMINATA_DEFECTO = 240 -- s si el pasillo no tiene dato

type Arista = { hacia: string, segundos: number, linea: string? }
local grafo: { [string]: { Arista } }? = nil

local function construir(): { [string]: { Arista } }
    local g: { [string]: { Arista } } = {}
    local function agregar(a: string, b: string, s: number, linea: string?)
        g[a] = g[a] or {}
        table.insert(g[a], { hacia = b, segundos = s, linea = linea })
    end
    for linea, l in DatosRed.Lineas do
        local ids = l.estaciones
        for i = 1, #ids - 1 do
            local a, b = DatosRed.Estaciones[ids[i]], DatosRed.Estaciones[ids[i + 1]]
            local m = math.abs((b.distancia_acumulada_m or 0) - (a.distancia_acumulada_m or 0))
            if m <= 0 then
                m = math.sqrt((a.x_m - b.x_m) ^ 2 + (a.y_m - b.y_m) ^ 2)
            end
            local s = m / VELOCIDAD_COMERCIAL + Config.v.TiempoPuertasAbiertasSegundos
            agregar(ids[i], ids[i + 1], s, linea)
            agregar(ids[i + 1], ids[i], s, linea)
        end
    end
    for _, c in DatosRed.Correspondencias do
        local ids = c.ids_estacion_linea
        for i = 1, #ids do
            for j = 1, #ids do
                if i ~= j then
                    local s = CAMINATA_DEFECTO
                    for _, p in DatosRed.Pasillos do
                        if
                            (p.desde_id == ids[i] and p.hasta_id == ids[j])
                            or (p.desde_id == ids[j] and p.hasta_id == ids[i])
                        then
                            s = p.longitud_recorrido_m / 1.25
                        end
                    end
                    agregar(ids[i], ids[j], s, nil)
                end
            end
        end
    end
    return g
end

-- Ruta más rápida de origen a destino. permitidas: conjunto de ids por los que puede pasar (nil =
-- toda la red). Devuelve nil si no hay ruta.
function Rutas.buscar(origen: string, destino: string, permitidas: { [string]: boolean }?): Ruta?
    if not grafo then
        grafo = construir()
    end
    local g = grafo :: { [string]: { Arista } }
    local dist: { [string]: number } = { [origen] = 0 }
    local previo: { [string]: { de: string, linea: string? } } = {}
    local visitado: { [string]: boolean } = {}
    while true do
        local actual, mejor = nil, math.huge
        for id, d in dist do
            if not visitado[id] and d < mejor then
                actual, mejor = id, d
            end
        end
        if not actual then
            return nil
        end
        if actual == destino then
            break
        end
        visitado[actual] = true
        for _, a in g[actual] or {} do
            if (not permitidas or permitidas[a.hacia]) and not visitado[a.hacia] then
                local nd = mejor + a.segundos
                if nd < (dist[a.hacia] or math.huge) then
                    dist[a.hacia] = nd
                    previo[a.hacia] = { de = actual, linea = a.linea }
                end
            end
        end
    end
    -- Reconstrucción.
    local estaciones, lineas = { destino }, {}
    local x = destino
    while x ~= origen do
        local p = previo[x]
        table.insert(estaciones, 1, p.de)
        table.insert(lineas, 1, p.linea or "")
        x = p.de
    end
    local tramos: { Tramo } = {}
    local transbordos = 0
    for i, linea in lineas do
        if linea == "" then
            transbordos += 1
        else
            local t = tramos[#tramos]
            if t and t.linea == linea and t.hasta == estaciones[i] then
                t.hasta = estaciones[i + 1]
                t.estaciones += 1
            else
                table.insert(
                    tramos,
                    { linea = linea, desde = estaciones[i], hasta = estaciones[i + 1], estaciones = 1 }
                )
            end
        end
    end
    return { estaciones = estaciones, tramos = tramos, transbordos = transbordos, segundos = dist[destino] }
end

-- Estaciones que cuentan para la hora límite: las que se recorren (sin contar el origen).
function Rutas.estacionesRecorridas(r: Ruta): number
    return #r.estaciones - 1
end

return Rutas
