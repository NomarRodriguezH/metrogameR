--!strict
-- Dinámica longitudinal por tren (Fase 09 §3.3; conduccion-y-capacitacion.md §2). Amplía la
-- cinemática de la Fase 04 con los datos de la ficha; el piloto automático y el conductor usan el
-- mismo modelo (Cinematica.paso delega aquí).
--
-- - Manipulador → señal P → mando continuo (FichaTren) → esfuerzo por la curva del tren:
--   esfuerzo constante hasta vBase y potencia constante por encima; la aceleración nominal se da
--   a la carga de referencia, así que un tren vacío acelera más (hasta el limitador de corriente)
--   y uno lleno, menos. El freno se compensa con la carga (válvula de carga).
-- - Jerk limitado (FichaTren.jerk; la emergencia, al triple).
-- - Conjugación: bajo vConjugacion el freno eléctrico se desvanece y entra el neumático con su
--   retardo. La emergencia es solo neumática.
-- - Adherencia seca o mojada (lluvia en tramo descubierto). Si el esfuerzo pedido rebasa el umbral
--   la rueda patina (tracción) o desliza (freno): el esfuerzo útil cae a FactorAdherenciaDeslizando
--   del umbral hasta que el pedido baja de ese nivel.
-- - Resistencia al avance, pendiente y curva (fórmula de Röckl, ‰).
-- Determinista con paso fijo. Unidades del estado: studs y segundos. Pura: sin servicios de Roblox.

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
    patina: boolean?, -- la rueda patina en tracción
    desliza: boolean?, -- la rueda desliza en frenado
}

export type Limites = {
    ficha: FichaTren.Ficha,
    vmaxArista: number, -- studs/s
    pendiente: number?, -- fracción, positiva cuesta arriba en el sentido de marcha
    lluvia: boolean?,
    descubierto: boolean?,
    pasajeros: number?, -- a bordo; nil = carga de referencia
    radio: number?, -- m reales de la curva; nil = recta
    sinTraccion: boolean?, -- pantógrafo abajo o puertas abiertas: solo freno
    sinTension: boolean?, -- catenaria sin tensión: tampoco hay freno eléctrico (Fase 09B)
}

local DinamicaTren = {}

local G = 9.81

-- Masa del tren (kg) con `pasajeros` a bordo (nil = carga de referencia).
function DinamicaTren.masa(ficha: FichaTren.Ficha, pasajeros: number?): number
    local n = pasajeros or ficha.capacidad * ficha.cargaReferencia
    return ficha.masaVacio + n * Config.v.MasaPasajeroKg
end

-- Aceleración de tracción (m/s²) con mando m ∈ [0, 1] a velocidad v (m/s) y la masa dada, sin
-- límite de adherencia ni regulador.
function DinamicaTren.traccion(ficha: FichaTren.Ficha, m: number, v: number, masa: number): number
    local referencia = DinamicaTren.masa(ficha, nil)
    local maxima = math.min(ficha.aceleracion * referencia / masa, ficha.aceleracionLimitador)
    return m * maxima * math.min(1, ficha.vBase / math.max(v, 0.01))
end

-- Resistencia de curva (m/s²) por la fórmula de Röckl para radio R (m).
function DinamicaTren.resistenciaCurva(radio: number?): number
    if not radio or radio >= 5000 then
        return 0
    end
    local r = if radio >= 300 then 650 / math.max(radio - 55, 1) else 500 / math.max(radio - 30, 1)
    return G * math.min(r, 20) / 1000
end

-- Umbral de adherencia (m/s²) y si está mojada.
function DinamicaTren.adherencia(ficha: FichaTren.Ficha, lluvia: boolean?, descubierto: boolean?): number
    local mojada = lluvia == true and descubierto == true
    local mu = if mojada then ficha.adherenciaMojada else ficha.adherencia
    local factor = Config.v.UmbralPatinajeFactor
    return mu * G * (if mojada then factor.mojado else factor.seco)
end

-- Avanza dt segundos con el mando dado. Devuelve un estado nuevo (no modifica el anterior).
function DinamicaTren.paso(e: Estado, mando: number, dt: number, lim: Limites, emergencia: boolean?): Estado
    local mps = Config.v.MetrosPorStud
    local ficha = lim.ficha
    local fu = emergencia == true
    local m = math.clamp(mando, -1, 1)
    if lim.sinTraccion and m > 0 then
        m = 0
    end
    local v = e.v * mps -- m/s
    local masa = DinamicaTren.masa(ficha, lim.pasajeros)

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
            local a0 = DinamicaTren.traccion(ficha, 1, 0, masa)
            local banda = a0 * a0 / (2 * ficha.jerk) + 0.3
            objetivo = DinamicaTren.traccion(ficha, m, v, masa) * math.clamp((vmax - v) / banda, 0, 1)
        end
    else
        objetivo = m * ficha.frenoServicio
    end
    local jerk = ficha.jerk * (if fu then 3 else 1) * dt
    local aMando = e.aMando + math.clamp(objetivo - e.aMando, -jerk, jerk)
    if lim.sinTraccion and aMando > 0 then
        aMando = 0
    end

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
        if not fu and not lim.sinTension then
            local vn = ficha.vConjugacion
            electrico = demanda * math.clamp((v - 0.5 * vn) / (0.5 * vn), 0, 1)
        end
        neumatico += ((demanda - electrico) - neumatico) * k
        freno = electrico + neumatico
    end

    -- Adherencia: patinaje en tracción, deslizamiento en frenado (con histéresis).
    local umbral = DinamicaTren.adherencia(ficha, lim.lluvia, lim.descubierto)
    local util = umbral * Config.v.FactorAdherenciaDeslizando
    local patina, desliza = e.patina == true, e.desliza == true
    if traccion > 0 then
        if patina then
            patina = traccion > util
        else
            patina = traccion > umbral
        end
        if patina then
            traccion = util
        end
    else
        patina = false
    end
    if freno > 0 and v > 0.05 then
        if desliza then
            desliza = freno > util
        else
            desliza = freno > umbral
        end
        if desliza then
            freno = util
        end
    else
        desliza = false
    end

    -- Resistencias, pendiente y curva.
    local resistencia = 0
    if v > 0 then
        resistencia = Config.v.ResistenciaAvanceBase
            + Config.v.ResistenciaAvanceCuadratica * v * v
            + DinamicaTren.resistenciaCurva(lim.radio)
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
        patina = patina,
        desliza = desliza,
    }
end

-- Presiones de los manómetros (bar) a partir del freno neumático aplicado: MF (cilindros de
-- freno) proporcional al neumático, ME (depósito principal) casi constante. Solo para la cabina.
function DinamicaTren.manometros(e: Estado, ficha: FichaTren.Ficha): (number, number)
    local mf = 3.8 * math.clamp(e.aNeumatico / ficha.frenoEmergencia, 0, 1)
    return mf, 9 - 0.3 * mf / 3.8
end

return DinamicaTren
