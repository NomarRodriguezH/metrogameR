--!strict
-- Cinemática longitudinal del tren (Fase 04 §3.2; conduccion-y-capacitacion.md §2).
-- Determinista con paso fijo: la misma secuencia de mandos da el mismo estado bit a bit, y cada
-- paso puede grabarse para reproducirlo (base de la repetición de la Fase 09B).
--
-- Mando continuo en [−1, 1] (tracción positiva, freno negativo) o freno de emergencia.
-- - Jerk limitado (FichaTren.jerk; el freno de emergencia, al triple).
-- - Tracción con potencia constante por encima de la velocidad base y corte en la velocidad
--   máxima de la arista (regulador) y de la ficha.
-- - Conjugación de frenos: por debajo de VelocidadNeutralizacionFrenoElectricoKmh el eléctrico
--   se desvanece y lo sustituye el neumático, que llega con ConstanteTiempoFrenoNeumaticoSegundos
--   de retardo. La emergencia es solo neumática.
-- - Adherencia: tracción y freno limitados por μ·g (con lluvia en tramo descubierto, menos).
-- - Resistencia al avance y pendiente.
-- Unidades del estado: studs y segundos (como pide la especificación).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local FichaTren = require(script.Parent.FichaTren)

export type Estado = {
    arista: number,
    s: number, -- studs desde el inicio de la arista, en su sentido
    v: number, -- studs/s (≥ 0)
    a: number, -- studs/s², aceleración resultante del último paso
    mando: number,
    frenoEmergencia: boolean,
    objetivoParada: number?,
    aMando: number, -- m/s², esfuerzo pedido con jerk limitado (interno)
    aNeumatico: number, -- m/s², freno neumático aplicado (interno)
}

export type Limites = {
    ficha: FichaTren.Ficha,
    vmaxArista: number, -- studs/s
    pendiente: number?, -- fracción, positiva cuesta arriba en el sentido de marcha
    lluvia: boolean?,
    descubierto: boolean?,
}

local Cinematica = {}

local G = 9.81
local VELOCIDAD_BASE = 11 -- m/s: por encima, potencia constante (curva de esfuerzo genérica)

function Cinematica.nuevo(arista: number, s: number): Estado
    return {
        arista = arista,
        s = s,
        v = 0,
        a = 0,
        mando = 0,
        frenoEmergencia = false,
        objetivoParada = nil,
        aMando = 0,
        aNeumatico = 0,
    }
end

-- Avanza dt segundos con el mando dado. Devuelve un estado nuevo (no modifica el anterior).
function Cinematica.paso(e: Estado, mando: number, dt: number, lim: Limites, emergencia: boolean?): Estado
    local mps = Config.v.MetrosPorStud
    local ficha = lim.ficha
    local fu = emergencia == true
    local m = math.clamp(mando, -1, 1)
    local v = e.v * mps -- m/s

    -- Esfuerzo pedido.
    local objetivo
    if fu then
        objetivo = -ficha.frenoEmergencia
    elseif m > 0 then
        local vmax = math.min(lim.vmaxArista * mps, ficha.vmax)
        if v >= vmax then
            objetivo = 0 -- regulador: sin tracción en el límite
        else
            -- Banda de anticipación: con jerk limitado la tracción tarda en caer a cero.
            local banda = ficha.aceleracion * ficha.aceleracion / (2 * ficha.jerk) + 0.3
            objetivo = m
                * ficha.aceleracion
                * math.min(1, VELOCIDAD_BASE / math.max(v, 0.01))
                * math.clamp((vmax - v) / banda, 0, 1)
        end
    else
        objetivo = m * ficha.frenoServicio
    end
    local jerk = ficha.jerk * (if fu then 3 else 1) * dt
    local aMando = e.aMando + math.clamp(objetivo - e.aMando, -jerk, jerk)

    -- Conjugación de frenos.
    local traccion, freno, neumatico = 0, 0, e.aNeumatico
    local tau = Config.v.ConstanteTiempoFrenoNeumaticoSegundos
    local k = math.min(1, dt / tau)
    if aMando >= 0 then
        traccion = aMando
        neumatico += (0 - neumatico) * k
        freno = neumatico
    else
        local demanda = -aMando
        local electrico = 0
        if not fu then
            local vn = Config.v.VelocidadNeutralizacionFrenoElectricoKmh / 3.6
            electrico = demanda * math.clamp((v - 0.5 * vn) / (0.5 * vn), 0, 1)
        end
        neumatico += ((demanda - electrico) - neumatico) * k
        freno = electrico + neumatico
    end

    -- Adherencia.
    local mu = ficha.adherencia
    if lim.lluvia and lim.descubierto then
        mu *= Config.v.FactorAdherenciaLluvia
    end
    local maximo = mu * G
    traccion = math.min(traccion, maximo)
    freno = math.min(freno, maximo)

    -- Resistencias y pendiente.
    local resistencia = 0
    if v > 0 then
        resistencia = Config.v.ResistenciaAvanceBase + Config.v.ResistenciaAvanceCuadratica * v * v
    end
    local pendiente = G * (lim.pendiente or 0)

    local a = traccion - freno - resistencia - pendiente
    local v1 = v + a * dt
    if v1 < 0 then
        v1 = 0 -- sin retroceso (los frenos sostienen el tren detenido)
    end
    v1 = math.min(v1, ficha.vmax)
    local avance = (v + v1) / 2 * dt

    return {
        arista = e.arista,
        s = e.s + avance / mps,
        v = v1 / mps,
        a = (v1 - v) / dt / mps,
        mando = m,
        frenoEmergencia = fu,
        objetivoParada = e.objetivoParada,
        aMando = aMando,
        aNeumatico = neumatico,
    }
end

-- Distancia de frenado (studs) desde v (studs/s) con deceleración b (m/s²), contando el tiempo
-- de subida del freno con jerk limitado.
function Cinematica.distanciaFrenado(v: number, b: number, jerk: number): number
    local mps = Config.v.MetrosPorStud
    local vm = v * mps
    local tSubida = b / jerk
    return (vm * vm / (2 * b) + vm * tSubida / 2) / mps
end

-- Registro reproducible: { mando, emergencia } por paso.
export type Registro = { pasos: { { number | boolean } } }

function Cinematica.grabar(registro: Registro, mando: number, emergencia: boolean)
    table.insert(registro.pasos, { mando, emergencia })
end

-- Reproduce un registro desde un estado inicial con límites fijos.
function Cinematica.reproducir(inicial: Estado, registro: Registro, dt: number, lim: Limites): Estado
    local e = inicial
    for _, p in registro.pasos do
        e = Cinematica.paso(e, p[1] :: number, dt, lim, p[2] :: boolean)
    end
    return e
end

return Cinematica
