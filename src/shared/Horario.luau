--!strict
-- Horario del servicio automático (Fase 05 §3.1; H-20). Los tiempos ideales salen de simular el
-- piloto automático de la Fase 04 sin tráfico: un solo tren recorre la línea con paradas
-- nominales. De ahí:
-- - perfil: ida (terminal → portal), vuelta (portal → terminal), tramos y desfases de cada
--   parada respecto a la salida de la terminal (ida) o del portal (vuelta), y una tabla de tiempo
--   de marcha por arista para estimar llegadas en las pantallas;
-- - salidas de la terminal cada IntervaloTrenes de la franja; los trenes necesarios.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local MotorTrenes = require(script.Parent.MotorTrenes)
local Reloj = require(script.Parent.Reloj)

export type Tramo = { desde: string, hasta: string, marcha: number }
export type Perfil = {
    linea: string,
    ida: number, -- salida de la terminal → entrada al portal (con paradas nominales)
    vuelta: number, -- salida del portal → llegada a la terminal
    fuera: number,
    maniobra: number,
    ciclo: number,
    tramos: { Tramo },
    desfaseIda: { [string]: number }, -- llegada a cada parada desde la salida de la terminal
    desfaseVuelta: { [string]: number }, -- llegada desde la salida del portal
    marcha: { [number]: { s: { number }, t: { number } } }, -- tiempo de marcha acumulado
    ajusteTramo: number, -- s: tramo medido menos diferencia de la tabla de marcha (calibración)
    ajustes: { [string]: number }, -- Fase 09: el mismo ajuste por «arista:estación de llegada»
    parada: number, -- s: de la llegada a la salida en una parada intermedia nominal
    tramosArista: { { arista: number, s0: number, s1: number, marcha: number, estacion: string? } },
}

local Horario = {}

local TERMINAL = { A = { "A-ida", 0 }, ["9"] = { "9-ida", 0 } }

-- Intervalo (s) de una franja; nil si no hay servicio.
function Horario.intervalo(franja: string): number?
    if franja == "pico_manana" or franja == "pico_tarde" then
        return Config.v.IntervaloTrenesPicoSegundos
    end
    if franja == "cierre" and Config.v.CierreNocturnoActivo then
        return nil
    end
    return Config.v.IntervaloTrenesValleSegundos
end

-- Perfil ideal de una línea simulando un tren solo durante tres ciclos (para pasar por las dos
-- llegadas alternadas de la terminal y por la salida del andén 2).
function Horario.perfil(grafo: any, linea: string): Perfil
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local motor = MotorTrenes.nuevo(grafo)
    local inicio = TERMINAL[linea]
    local id = motor:crear(linea, inicio[1], inicio[2])
    local tren = motor.trenes[id]
    local marcha: { [number]: { s: { number }, t: { number } } } = {}
    local acumulado = 0
    local tramos: { Tramo } = {}
    local desfaseIda, desfaseVuelta = {}, {}
    local tSalidaTerminal, tSalidaPortal, tSalidaParada = 0, nil :: number?, 0
    local ultimaParada = linea == "A" and "LA-01" or "L9-01"
    local ida, vuelta = nil :: number?, nil :: number?
    local tramosArista = {}
    local inicioTramo: { arista: number, s: number }? = nil
    local tLlegada, parada = 0, nil :: number?
    local enVuelta = false
    local ciclos = 0
    local pasos = 0
    while ciclos < 3 do
        local arista, sAntes = tren.est.arista, tren.est.s
        local eventos = motor:paso(dt)
        pasos += 1
        assert(pasos < 200000, "Horario.perfil: la simulación no terminó")
        if tren.fase == "marcha" and tren.est.arista == arista and tren.est.s > sAntes then
            acumulado += dt
            local m = marcha[arista]
            if not m then
                m = { s = {}, t = {} }
                marcha[arista] = m
            end
            if #m.s == 0 or tren.est.s > m.s[#m.s] then
                if not (m :: any).lleno then
                    table.insert(m.s, tren.est.s)
                    table.insert(m.t, acumulado)
                end
            end
        elseif tren.est.arista ~= arista and marcha[arista] then
            (marcha[arista] :: any).lleno = true
        end
        for _, e in eventos do
            if e.tipo == "salida" then
                if ciclos == 0 and not parada and e.estacion ~= (linea == "A" and "LA-01" or "L9-01") then
                    parada = motor.t - tLlegada
                end
                inicioTramo = { arista = tren.est.arista, s = tren.est.s }
                tSalidaParada = motor.t
                ultimaParada = e.estacion
                if e.estacion == (linea == "A" and "LA-01" or "L9-01") then
                    tSalidaTerminal = motor.t
                    enVuelta = false
                end
            elseif e.tipo == "llegada" then
                tLlegada = motor.t
                local ini = inicioTramo
                if ciclos == 0 and ini and ini.arista == tren.est.arista then
                    table.insert(tramosArista, {
                        arista = ini.arista,
                        s0 = ini.s,
                        s1 = tren.est.s,
                        marcha = motor.t - tSalidaParada,
                        estacion = e.estacion,
                    })
                end
                if ciclos == 0 then
                    table.insert(
                        tramos,
                        { desde = ultimaParada, hasta = e.estacion, marcha = motor.t - tSalidaParada }
                    )
                    if enVuelta then
                        desfaseVuelta[e.estacion] = motor.t - (tSalidaPortal :: number)
                    else
                        desfaseIda[e.estacion] = motor.t - tSalidaTerminal
                    end
                end
                if e.estacion == (linea == "A" and "LA-01" or "L9-01") then
                    if ciclos == 0 then
                        vuelta = motor.t - (tSalidaPortal :: number)
                    end
                    ciclos += 1
                end
            elseif e.tipo == "portal" and e.fase == "entra" then
                if ciclos == 0 then
                    ida = motor.t - tSalidaTerminal
                    table.insert(
                        tramos,
                        { desde = ultimaParada, hasta = "portal", marcha = motor.t - tSalidaParada }
                    )
                end
                -- El tiempo de marcha acumulado se reinicia en cada arista que empieza en el portal.
            elseif e.tipo == "portal" and e.fase == "sale" then
                inicioTramo = { arista = tren.est.arista, s = 0 }
                tSalidaPortal = motor.t
                tSalidaParada = motor.t
                ultimaParada = "portal"
                enVuelta = true
            end
        end
    end
    local fuera = Config.v.TiempoRecorridoFueraRebanadaSegundos
    local maniobra = Config.v.TiempoManiobraTerminalSegundos
    local perfil: any = { marcha = marcha }
    local suma, n = 0, 0
    local ajustes = {}
    for _, tr in tramosArista do
        local m0 = Horario.marchaEn(perfil, tr.arista, tr.s0)
        local m1 = Horario.marchaEn(perfil, tr.arista, tr.s1)
        if m0 and m1 then
            suma += tr.marcha - (m1 - m0)
            n += 1
            if tr.estacion then
                ajustes[tr.arista .. ":" .. tr.estacion] = tr.marcha - (m1 - m0)
            end
        end
    end
    return {
        ajusteTramo = if n > 0 then suma / n else 0,
        ajustes = ajustes,
        parada = parada
            or (
                Config.v.TiempoPuertasAbiertasSegundos
                + Config.v.TiempoAperturaPuertasSegundos
                + Config.v.TiempoAvisoCierreSegundos
                + Config.v.TiempoCierrePuertasSegundos
            ),
        tramosArista = tramosArista,
        linea = linea,
        ida = ida :: number,
        vuelta = vuelta :: number,
        fuera = fuera,
        maniobra = maniobra,
        ciclo = (ida :: number) + fuera + (vuelta :: number) + maniobra,
        tramos = tramos,
        desfaseIda = desfaseIda,
        desfaseVuelta = desfaseVuelta,
        marcha = marcha,
    }
end

-- Tiempo de marcha acumulado en (arista, s) según el perfil (interpolado).
function Horario.marchaEn(perfil: Perfil, arista: number, s: number): number?
    local m = perfil.marcha[arista]
    if not m or #m.s == 0 then
        return nil
    end
    if s <= m.s[1] then
        return m.t[1]
    end
    if s >= m.s[#m.s] then
        return m.t[#m.t]
    end
    local lo, hi = 1, #m.s
    while hi - lo > 1 do
        local mid = (lo + hi) // 2
        if m.s[mid] <= s then
            lo = mid
        else
            hi = mid
        end
    end
    local u = (s - m.s[lo]) / (m.s[hi] - m.s[lo])
    return m.t[lo] + (m.t[hi] - m.t[lo]) * u
end

-- Trenes necesarios para cumplir el intervalo más corto del día, sin pasar del tope.
function Horario.trenesNecesarios(perfil: Perfil): number
    local minimo = math.huge
    for _, f in Config.v.FranjasHorarias do
        local i = Horario.intervalo(f.nombre)
        if i then
            minimo = math.min(minimo, i)
        end
    end
    return math.clamp(math.ceil(perfil.ciclo / minimo), 1, Config.v.TrenesMaximosPorLinea)
end

-- Siguiente salida de la terminal después de una en tAnterior (s), con horaEn(t) → hora 0–24.
-- Si la franja no tiene servicio, salta al primer momento con servicio.
function Horario.siguiente(tAnterior: number, horaEn: (number) -> number): (number, string)
    local t = tAnterior
    for _ = 1, 10000 do
        local franja = Reloj.franjaDeHora(horaEn(t))
        local i = Horario.intervalo(franja)
        if i then
            return t + i, franja
        end
        t += 60
    end
    error("Horario.siguiente: no hay servicio en ninguna franja")
end

-- Tabla de salidas de la terminal entre t0 y t1 con sus llegadas ideales.
function Horario.generar(
    _linea: string,
    perfil: Perfil,
    t0: number,
    t1: number,
    horaEn: (number) -> number
): { { t: number, franja: string, llegadas: { [string]: number } } }
    local salidas = {}
    local t = t0
    while t < t1 do
        local llegadas = {}
        for est, d in perfil.desfaseIda do
            llegadas[est .. ":ida"] = t + d
        end
        local tPortal = t + perfil.ida + perfil.fuera
        for est, d in perfil.desfaseVuelta do
            llegadas[est .. ":vuelta"] = tPortal + d
        end
        local siguiente, franja = Horario.siguiente(t, horaEn)
        table.insert(salidas, { t = t, franja = franja, llegadas = llegadas })
        t = siguiente
    end
    return salidas
end

return Horario
