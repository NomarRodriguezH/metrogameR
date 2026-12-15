--!strict
-- Ficha de tren para la cinemática (conduccion-y-capacitacion.md §2): límites por modelo leídos
-- de DatosTrenes, con Config como respaldo cuando un dato falta. Manipulador de 13 posiciones
-- (T5..T1, N, F1..F6, FU) → señal P (mA) → mando continuo en [−1, 1].
-- Unidades de salida: m/s, m/s², m/s³ (la cinemática convierte a studs).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosTrenes = require(script.Parent.DatosTrenes)

export type Ficha = {
    modelo: string,
    rodadura: string,
    aceleracion: number,
    frenoServicio: number,
    frenoEmergencia: number,
    jerk: number,
    vmax: number,
    adherencia: number, -- coeficiente en seco
    senalP: { [string]: number },
}

local FichaTren = {}

-- Posiciones del manipulador de −7 (FU) a +5 (T5).
FichaTren.POSICIONES = { "FU", "F6", "F5", "F4", "F3", "F2", "F1", "N", "T1", "T2", "T3", "T4", "T5" }

local SENAL_P_DEFECTO = {
    T5 = 100,
    T4 = 94,
    T3 = 88,
    T2 = 82,
    T1 = 76,
    N = 70,
    F1 = 62.5,
    F2 = 55,
    F3 = 47.5,
    F4 = 40,
    F5 = 32.5,
    F6 = 25,
    FU = 0,
}

local function valor(campo: any, respaldo: number): number
    if type(campo) == "table" and type(campo.valor) == "number" then
        return campo.valor
    end
    return respaldo
end

function FichaTren.desde(modelo: string): Ficha
    local t = DatosTrenes.Trenes[modelo]
    assert(t, "FichaTren: no hay ficha de " .. modelo)
    local din = t.dinamica or {}
    local man = t.manipulador or {}
    local senal = SENAL_P_DEFECTO
    if type(man.senal_p_mA) == "table" and type(man.senal_p_mA.valor) == "table" then
        senal = man.senal_p_mA.valor
    end
    local ferrea = t.rodadura == "ferrea"
    return {
        modelo = t.modelo or modelo,
        rodadura = t.rodadura or "ferrea",
        aceleracion = valor(din.aceleracion, Config.v.AceleracionTren),
        frenoServicio = valor(din.frenado_servicio, Config.v.FrenadoServicio),
        frenoEmergencia = valor(din.frenado_emergencia, Config.v.FrenadoEmergencia),
        jerk = valor(din.jerk_max, 1.0),
        vmax = valor(din.vmax_operativa, valor(din.vmax_diseno, 80)) / 3.6,
        adherencia = if ferrea
            then Config.v.CoeficienteAdherenciaFerrea
            else Config.v.CoeficienteAdherenciaNeumatica,
        senalP = senal,
    }
end

-- Posición del manipulador (−7..+5) → nombre (FU, F6..F1, N, T1..T5).
function FichaTren.nombrePosicion(posicion: number): string
    local i = math.clamp(math.floor(posicion + 0.5), -7, 5) + 8
    return FichaTren.POSICIONES[i]
end

-- Posición del manipulador → (mando continuo en [−1, 1], emergencia).
-- Tracción: (P − N) / (T5 − N). Freno: (N − P) / (N − F6). FU: emergencia.
function FichaTren.mandoDesdePosicion(ficha: Ficha, posicion: number): (number, boolean)
    local nombre = FichaTren.nombrePosicion(posicion)
    if nombre == "FU" then
        return -1, true
    end
    local p = ficha.senalP[nombre]
    local n, t5, f6 = ficha.senalP.N, ficha.senalP.T5, ficha.senalP.F6
    if p >= n then
        return (p - n) / (t5 - n), false
    end
    return -(n - p) / (n - f6), false
end

return FichaTren
