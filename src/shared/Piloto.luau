--!strict
-- Piloto automático (Fase 04 §3.3): calcula el mando del manipulador para seguir los límites de
-- velocidad (anticipando cada baja con su curva de frenado), detenerse en la parada objetivo
-- dentro de ToleranciaParadaJuegoM / 2 y no rebasar el fin de su autoridad (señal en rojo).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local FichaTren = require(script.Parent.FichaTren)

export type Entrada = {
    v: number, -- studs/s
    aMando: number, -- m/s², esfuerzo actual (para anticipar el jerk)
    ficha: FichaTren.Ficha,
    limiteActual: number, -- studs/s
    limitesAdelante: { { number } }, -- { distancia desde la cabeza (studs), límite (studs/s) }
    distanciaParada: number?, -- studs del centro del tren a su punto de parada
    distanciaLibre: number?, -- studs de la cabeza al fin de la autoridad
}

local Piloto = {}

-- Velocidad admisible a `dist` studs de un punto donde se debe ir a `vFinal`, frenando con b
-- (m/s²) y descontando el tiempo de subida del freno por jerk.
local function curva(dist: number, vFinal: number, b: number, jerk: number, v: number): number
    local mps = Config.v.MetrosPorStud
    local vm = v * mps
    local efectiva = math.max(0, dist * mps - vm * (b / jerk) * 0.5)
    local vf = vFinal * mps
    return math.sqrt(vf * vf + 2 * b * efectiva) / mps
end

-- Velocidad objetivo (studs/s) frenando con b (m/s²): límites por delante, punto de parada y fin
-- de la autoridad. Con b = 0.8 × servicio es la curva que sigue el piloto (y muestra el VISUCAB);
-- con b = servicio, la de supervisión de SACEM (Fase 09).
function Piloto.objetivo(e: Entrada, b: number): number
    local mps = Config.v.MetrosPorStud
    local f = e.ficha
    local tol = Config.v.ToleranciaParadaJuegoM / mps / 2
    local objetivo = e.limiteActual
    for _, l in e.limitesAdelante do
        objetivo = math.min(objetivo, curva(l[1], l[2], b, f.jerk, e.v))
    end
    local parada = e.distanciaParada
    if parada then
        objetivo = math.min(objetivo, curva(math.max(parada - tol * 0.3, 0), 0, b, f.jerk, e.v))
    end
    local libre = e.distanciaLibre
    if libre then
        objetivo = math.min(objetivo, curva(math.max(libre, 0), 0, b, f.jerk, e.v))
    end
    return objetivo
end

-- Devuelve (mando en [−1, 1], velocidad objetivo).
function Piloto.mando(e: Entrada): (number, number)
    local mps = Config.v.MetrosPorStud
    local f = e.ficha
    local tol = Config.v.ToleranciaParadaJuegoM / mps / 2
    local objetivo = Piloto.objetivo(e, f.frenoServicio * 0.8) -- margen de servicio
    local parada = e.distanciaParada
    local libre = e.distanciaLibre

    -- Llegada: dentro de tolerancia, freno sostenido.
    if parada and parada <= tol * 0.6 and e.v < 1 then
        return -1, 0
    end
    if libre and libre <= 0.5 then
        return -1, 0
    end
    local err = (objetivo - e.v) * mps -- m/s
    local mando
    if err > 0 then
        mando = math.clamp(err * 0.6, 0, 1)
        -- Avance lento para completar la llegada (evita quedarse corto con freno sostenido).
        if objetivo * mps < 0.6 and e.v * mps < 0.3 then
            mando = 0.15
        end
    else
        -- Freno proporcional más anticipación: la deceleración que pide la curva.
        local necesaria = 0
        if parada and parada > 0 then
            local vm = e.v * mps
            necesaria = vm * vm / (2 * math.max(parada * mps, 0.05))
        end
        mando = -math.clamp(math.max(-err * 0.8, necesaria / f.frenoServicio), 0, 1)
    end
    return mando, objetivo
end

return Piloto
