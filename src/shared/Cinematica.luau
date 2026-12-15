--!strict
-- Cinemática longitudinal del tren (Fase 04 §3.2; conduccion-y-capacitacion.md §2).
-- Determinista con paso fijo: la misma secuencia de mandos da el mismo estado bit a bit, y cada
-- paso puede grabarse para reproducirlo (base de la repetición de la Fase 09B).
--
-- Mando continuo en [−1, 1] (tracción positiva, freno negativo) o freno de emergencia. El modelo
-- físico (curva de esfuerzo, masa, jerk, conjugación, adherencia, resistencias) vive en
-- DinamicaTren desde la Fase 09; aquí quedan el estado inicial, la distancia de frenado y el
-- registro reproducible.
-- Unidades del estado: studs y segundos (como pide la especificación).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DinamicaTren = require(script.Parent.DinamicaTren)

export type Estado = DinamicaTren.Estado
export type Limites = DinamicaTren.Limites

local Cinematica = {}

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
        patina = false,
        desliza = false,
    }
end

-- Avanza dt segundos con el mando dado (Fase 09: la dinámica por tren de DinamicaTren).
Cinematica.paso = DinamicaTren.paso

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
