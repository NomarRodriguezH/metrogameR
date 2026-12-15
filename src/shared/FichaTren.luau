--!strict
-- Ficha de tren para la dinámica (conduccion-y-capacitacion.md §2; Fase 09 §3.1): límites por
-- modelo leídos de DatosTrenes, con Config como respaldo cuando un dato falta. Manipulador de 13
-- posiciones (T5..T1, N, F1..F6, FU) → señal P (mA) → mando continuo en [−1, 1].
-- Unidades de salida: m/s, m/s², m/s³, kg (la dinámica convierte a studs).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosTrenes = require(script.Parent.DatosTrenes)

export type Ficha = {
    modelo: string,
    rodadura: string,
    aceleracion: number, -- nominal a la carga de referencia
    frenoServicio: number,
    frenoEmergencia: number,
    jerk: number,
    vmax: number,
    adherencia: number, -- coeficiente en seco
    adherenciaMojada: number,
    senalP: { [string]: number },
    -- Fase 09: curva de esfuerzo, frenado por grado, conjugación y masa.
    vBase: number, -- m/s: esfuerzo constante por debajo, potencia constante por encima
    aceleracionLimitador: number, -- m/s²: tope del limitador de corriente
    cargaReferencia: number, -- fracción de la capacidad a la que se da la aceleración nominal
    traccionGrado: { [string]: number }, -- T1..T5 → fracción del esfuerzo máximo
    frenoGrado: { [string]: number }, -- F1..F6 → m/s²
    vConjugacion: number, -- m/s
    masaVacio: number, -- kg
    capacidad: number, -- pasajeros
    hombreMuerto: number, -- s
    puertasPreparacionKmh: number,
    puertasAperturaKmh: number,
    provisional: boolean,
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

local function tabla(campo: any): any
    if type(campo) == "table" and type(campo.valor) == "table" then
        return campo.valor
    end
    return nil
end

-- Masa en vacío (kg) desde la composición y las masas por carro (promedio de cada intervalo).
local function masaVacio(formacion: any): number
    local comp = tabla(formacion.composicion)
    local masas = tabla(formacion.masas_por_carro)
    if not comp or not masas then
        return 235000
    end
    local total = 0
    for tipo, n in comp do
        local m = masas[tipo]
        if m then
            total += n * (m[1] + m[2]) / 2
        end
    end
    return total * 1000
end

local function capacidad(formacion: any): number
    local carros = valor(formacion.carros, 9)
    if formacion.capacidad_por_carro then
        return valor(formacion.capacidad_por_carro, 170) * carros
    end
    return valor(formacion.capacidad, 170 * carros)
end

function FichaTren.desde(modelo: string): Ficha
    local t = DatosTrenes.Trenes[modelo]
    assert(t, "FichaTren: no hay ficha de " .. modelo)
    local din = t.dinamica or {}
    local man = t.manipulador or {}
    local pu = t.puertas or {}
    local formacion = t.formacion or {}
    local senal = tabla(man.senal_p_mA) or SENAL_P_DEFECTO
    local ferrea = t.rodadura == "ferrea"
    local frenoServicio = valor(din.frenado_servicio, Config.v.FrenadoServicio)
    local curva: any = tabla(din.curva_traccion) or {}
    local adherencia: any = tabla(din.adherencia) or {}
    local seca = adherencia.seca
        or (if ferrea then Config.v.CoeficienteAdherenciaFerrea else Config.v.CoeficienteAdherenciaNeumatica)
    -- Frenado por grado: de la ficha o proporcional a la señal P.
    local frenoGrado: { [string]: number } = tabla(din.frenado_por_grado) or {}
    if next(frenoGrado) == nil then
        for i = 1, 6 do
            local p = senal["F" .. i]
            frenoGrado["F" .. i] = frenoServicio * (senal.N - p) / (senal.N - senal.F6)
        end
    end
    local traccionGrado: { [string]: number } = tabla(din.traccion_por_grado) or {}
    if next(traccionGrado) == nil then
        for i = 1, 5 do
            traccionGrado["T" .. i] = (senal["T" .. i] - senal.N) / (senal.T5 - senal.N)
        end
    end
    return {
        modelo = t.modelo or modelo,
        rodadura = t.rodadura or "ferrea",
        aceleracion = valor(din.aceleracion, Config.v.AceleracionTren),
        frenoServicio = frenoServicio,
        frenoEmergencia = valor(din.frenado_emergencia, Config.v.FrenadoEmergencia),
        jerk = valor(din.jerk_max, 1.0),
        vmax = valor(din.vmax_operativa, valor(din.vmax_diseno, 80)) / 3.6,
        adherencia = seca,
        adherenciaMojada = adherencia.mojada or seca * Config.v.FactorAdherenciaLluvia,
        senalP = senal,
        vBase = (curva.velocidad_base_kmh or 40) / 3.6,
        aceleracionLimitador = curva.aceleracion_limitador or math.huge,
        cargaReferencia = curva.carga_referencia or 0.75,
        traccionGrado = traccionGrado,
        frenoGrado = frenoGrado,
        vConjugacion = valor(din.conjugacion_kmh, Config.v.VelocidadNeutralizacionFrenoElectricoKmh) / 3.6,
        masaVacio = masaVacio(formacion),
        capacidad = capacidad(formacion),
        hombreMuerto = valor(man.hombre_muerto_s, Config.v.TiempoHombreMuertoSegundos),
        puertasPreparacionKmh = valor(pu.preparacion_max_kmh, 24),
        puertasAperturaKmh = valor(pu.apertura_auto_kmh, 6),
        provisional = t.provisional == true,
    }
end

-- Posición del manipulador (−7..+5) → nombre (FU, F6..F1, N, T1..T5).
function FichaTren.nombrePosicion(posicion: number): string
    local i = math.clamp(math.floor(posicion + 0.5), -7, 5) + 8
    return FichaTren.POSICIONES[i]
end

-- Posición del manipulador → (mando continuo en [−1, 1], emergencia).
-- Tracción: fracción del esfuerzo máximo del grado. Freno: deceleración del grado sobre la de
-- servicio. FU: emergencia. Con la ficha del FM-86 es la señal P lineal:
-- (P − N) / (T5 − N) y (N − P) / (N − F6).
function FichaTren.mandoDesdePosicion(ficha: Ficha, posicion: number): (number, boolean)
    local nombre = FichaTren.nombrePosicion(posicion)
    if nombre == "FU" then
        return -1, true
    elseif nombre == "N" then
        return 0, false
    end
    local t = ficha.traccionGrado[nombre]
    if t then
        return t, false
    end
    return -ficha.frenoGrado[nombre] / ficha.frenoServicio, false
end

return FichaTren
