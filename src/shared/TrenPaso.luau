--!strict
-- Tren de paso de la Línea 4 en el tramo corto de Jamaica (Fase 13 §3.2). No es servicio jugable:
-- es un tren automático que sale de un portal, para en Jamaica, abre del lado del andén y sigue al
-- otro portal; fuera de escena da la vuelta y regresa por la otra vía.
--
-- No usa GrafoVia ni ServicioTrenes (contrato de la Fase 13: sin cambiarlos): el recorrido es una
-- función determinista del tiempo desde un origen que fija el servidor (H-14: una sola fuente de
-- verdad, la hora del servidor; el cliente solo dibuja).
--
-- Vía 1 (derecha del sentido creciente) para d creciente y vía 2 para d decreciente; con andenes
-- laterales el andén queda siempre a la derecha del sentido de marcha (Traza.estacion: H-18).
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Tramo =
    { distancia: number, duracion: number, aTiempo: number, vmax: number, a: number, b: number }

export type Plan = {
    traza: any,
    carros: number,
    paso: number, -- studs entre centros de carros
    dE: number, -- centro del andén
    dIni: number, -- centro del tren escondido en el portal del extremo d menor
    dFin: number, -- ídem, extremo d mayor
    tramos: { Tramo }, -- [1] portal0 → andén, [2] andén → portal1 (mismas para la vuelta)
    espera: number,
    fuera: number,
    periodo: number,
}

export type Estado = {
    visible: boolean,
    d: number, -- centro del tren
    via: number,
    sentido: number,
    v: number, -- studs/s
    apertura: number, -- 0 cerradas … 1 abiertas
    lado: string, -- "derecha" | "izquierda" (lado de puertas respecto al sentido de marcha)
    fase: string, -- "llega" | "parado" | "sale" | "fuera"
}

local TrenPaso = {}

TrenPaso.MOVER_PUERTAS = 2.5 -- s que tardan en abrir o cerrar
-- Escenas con tren de paso (las comparten las escenas del servidor y el dibujo del cliente).
-- carroceria: color de la caja del tren (librea provisional, H-03); nil = gris del modelo base.
export type Escena = {
    linea: string,
    estacion: string,
    mitadMetros: number,
    carros: number,
    frente: string,
    carroceria: string?,
}
TrenPaso.ESCENAS = {
    -- Fase 13: Jamaica, Línea 4 (NM-73, 6 carros), frentes cian.
    L4 = { linea = "4", estacion = "L4-02", mitadMetros = 450, carros = 6, frente = "#6BBBAE" },
    -- Fase 14: Auditorio, Línea 7 (9 carros), tren naranja.
    L7 = {
        linea = "7",
        estacion = "L7-08",
        mitadMetros = 450,
        carros = 9,
        frente = "#E87722",
        carroceria = "#E36A1E",
    },
} :: { [string]: Escena }
TrenPaso.ESCENA = TrenPaso.ESCENAS.L4

-- Perfil de reposo a reposo: acelera con a, crucero a vmax, frena con b.
local function tramo(distancia: number, vmax: number, a: number, b: number): Tramo
    local dAcel = vmax * vmax / (2 * a)
    local dFren = vmax * vmax / (2 * b)
    local v = vmax
    if dAcel + dFren > distancia then
        v = math.sqrt(2 * distancia * a * b / (a + b))
        dAcel, dFren = v * v / (2 * a), v * v / (2 * b)
    end
    local crucero = (distancia - dAcel - dFren) / v
    return {
        distancia = distancia,
        duracion = v / a + crucero + v / b,
        aTiempo = crucero,
        vmax = v,
        a = a,
        b = b,
    }
end

-- Posición y velocidad a t segundos del inicio del tramo.
local function enTramo(tr: Tramo, t: number): (number, number)
    local v, a, b = tr.vmax, tr.a, tr.b
    local t1 = v / a
    local t2 = t1 + tr.aTiempo
    if t <= 0 then
        return 0, 0
    elseif t < t1 then
        return 0.5 * a * t * t, a * t
    elseif t < t2 then
        return 0.5 * a * t1 * t1 + v * (t - t1), v
    elseif t < tr.duracion then
        local u = tr.duracion - t
        return tr.distancia - 0.5 * b * u * u, b * u
    end
    return tr.distancia, 0
end

function TrenPaso.plan(geo: any, linea: string, estacion: string, carros: number): Plan
    local mps = Config.v.MetrosPorStud
    local tr = geo.trazas[linea]
    local rango = geo.rangos[linea]
    local paso = (Config.v.LongitudCarroMetros + Config.v.SeparacionCarrosMetros) / mps
    local largo = carros * paso
    local dE = tr:estacion(estacion).d
    -- Escondido: todo el tren más allá de la boca del portal.
    local dIni = (rango.portal0 or rango.d0) - largo / 2 - 5
    local dFin = rango.portal + largo / 2 + 5
    local vmax = Config.v.VelocidadMaximaPorTipoKmh.elevado / 3.6 / mps
    local a = Config.v.AceleracionTren / mps
    local b = Config.v.FrenadoServicio / mps
    local t1 = tramo(dE - dIni, vmax, a, b)
    local t2 = tramo(dFin - dE, vmax, a, b)
    local espera = Config.v.TiempoPuertasAbiertasSegundos + 2 * TrenPaso.MOVER_PUERTAS + 2
    local fuera = Config.v.TiempoRecorridoFueraRebanadaSegundos
    return {
        traza = tr,
        carros = carros,
        paso = paso,
        dE = dE,
        dIni = dIni,
        dFin = dFin,
        tramos = { t1, t2 },
        espera = espera,
        fuera = fuera,
        periodo = 2 * (t1.duracion + espera + t2.duracion + fuera),
    }
end

local function apertura(u: number, espera: number): number
    -- u: segundos desde que se detuvo; abre tras 1 s y cierra para salir a los `espera` s.
    local m = TrenPaso.MOVER_PUERTAS
    if u < 1 then
        return 0
    elseif u < 1 + m then
        return (u - 1) / m
    elseif u < espera - 1 - m then
        return 1
    elseif u < espera - 1 then
        return (espera - 1 - u) / m
    end
    return 0
end

-- Estado del tren a `t` segundos del origen fijado por el servidor.
function TrenPaso.estado(p: Plan, t: number): Estado
    local u = t % p.periodo
    local mitad = p.periodo / 2
    local vuelta = u >= mitad
    local x = if vuelta then u - mitad else u
    local sentido = if vuelta then -1 else 1
    local via = if vuelta then 2 else 1
    local t1, t2 = p.tramos[1], p.tramos[2]
    -- En la vuelta, el primer tramo es portal1 → andén (largo t2) y el segundo andén → portal0.
    local llegada = if vuelta then t2 else t1
    local salida = if vuelta then t1 else t2
    local origen = if vuelta then p.dFin else p.dIni
    local e: Estado = {
        visible = true,
        d = origen,
        via = via,
        sentido = sentido,
        v = 0,
        apertura = 0,
        lado = "derecha",
        fase = "llega",
    }
    if x < llegada.duracion then
        local s, v = enTramo(llegada, x)
        e.d, e.v = origen + sentido * s, v
        return e
    end
    x -= llegada.duracion
    if x < p.espera then
        e.d, e.fase = p.dE, "parado"
        e.apertura = apertura(x, p.espera)
        return e
    end
    x -= p.espera
    if x < salida.duracion then
        local s, v = enTramo(salida, x)
        e.d, e.v, e.fase = p.dE + sentido * s, v, "sale"
        return e
    end
    e.visible, e.fase = false, "fuera"
    e.d = if vuelta then p.dIni else p.dFin
    return e
end

-- Marcos de los carros (como GrafoVia.marcos): mirando en el sentido de marcha.
function TrenPaso.marcos(p: Plan, e: Estado): { CFrame }
    local tr = p.traza
    local mps = Config.v.MetrosPorStud
    local medioBogies = 0.35 * Config.v.LongitudCarroMetros / mps
    local marcos = table.create(p.carros)
    for k = 1, p.carros do
        local dc = e.d + (k - (p.carros + 1) / 2) * p.paso * e.sentido
        local da, db = dc - medioBogies * e.sentido, dc + medioBogies * e.sentido
        local pa = tr:posicionLateral(da, tr:lateralVia(da, e.via))
        local pb = tr:posicionLateral(db, tr:lateralVia(db, e.via))
        marcos[k] = CFrame.lookAt((pa + pb) / 2, pb)
    end
    return marcos
end

return TrenPaso
