--!strict
-- Tiempo estimado de llegada para las pantallas de andén (Fase 05 §3.5). Se calcula en el cliente
-- con el estado replicado, sin tráfico extra, usando el perfil ideal de Horario (tiempo de marcha
-- por arista simulado con el piloto de la Fase 04) y paradas nominales. Para un tren detenido o
-- en el portal usa su hora de salida replicada (EstadoServicio.Salidas).
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local Horario = require(script.Parent.Horario)

export type Tren = {
    arista: number,
    s: number,
    oculto: boolean,
    enParada: boolean,
    restante: number?, -- segundos hasta que sale de su parada o reaparece del portal
}

local Llegadas = {}

local function parada(): number
    return Config.v.TiempoPuertasAbiertasSegundos
        + Config.v.TiempoAperturaPuertasSegundos
        + Config.v.TiempoAvisoCierreSegundos
        + Config.v.TiempoCierrePuertasSegundos
end

local function marcha(perfil: Horario.Perfil, arista: number, s: number): number
    return Horario.marchaEn(perfil, arista, s) or 0
end

-- Segundos hasta que el tren llega a `estacion` en la arista `destino`, o nil si su ruta no pasa
-- por ahí antes de terminar.
function Llegadas.estimar(
    grafo: any,
    perfil: Horario.Perfil,
    tren: Tren,
    estacion: string,
    destino: number
): number?
    local a = grafo.aristas[tren.arista]
    if not a then
        return nil
    end
    local s = tren.s
    local t = 0
    if tren.oculto then
        t = tren.restante or Config.v.TiempoRecorridoFueraRebanadaSegundos
        a = grafo:arista(grafo.portales[a.nombre])
        s = 0
    elseif tren.enParada then
        t = tren.restante or parada()
        s += 1 -- la parada actual ya no cuenta
        if a.id == destino then
            for _, p in a.paradas do
                if p.estacion == estacion and math.abs(p.s - tren.s) < 2 then
                    return 0 -- está en el andén
                end
            end
        end
    end
    for _ = 1, 6 do
        for _, p in a.paradas do
            if p.s >= s - 0.5 then
                local tramo = math.max(0, marcha(perfil, a.id, p.s) - marcha(perfil, a.id, s))
                    + (perfil.ajustes[a.id .. ":" .. p.estacion] or perfil.ajusteTramo)
                if a.id == destino and p.estacion == estacion then
                    return t + tramo
                end
                if p.terminal then
                    return nil
                end
                t += tramo + perfil.parada
                s = p.s + 0.5
            end
        end
        t += math.max(0, marcha(perfil, a.id, a.largo) - marcha(perfil, a.id, s))
        if a.fin == "portal" then
            t += Config.v.TiempoRecorridoFueraRebanadaSegundos
            a = grafo:arista(grafo.portales[a.nombre])
            s = 0
        elseif a.fin == "terminal" then
            return nil
        else
            local nombre = if a.fin == "rama" then grafo.rama[a.nombre][1] else a.fin
            local sig = grafo:arista(nombre)
            s = grafo:entrada(a, sig)
            a = sig
        end
    end
    return nil
end

-- Texto de tiempo para la pantalla: «1 min 20 s» o «40 s».
function Llegadas.formato(segundos: number): string
    local s = math.max(0, math.floor(segundos + 0.5))
    if s >= 60 then
        return string.format("%d min %d s", s // 60, s % 60)
    end
    return string.format("%d s", s)
end

return Llegadas
