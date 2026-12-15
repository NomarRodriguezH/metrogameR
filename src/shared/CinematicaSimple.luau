--!strict
-- Tren simple de la Fase 03 (prototipo desechable: la Fase 04 lo reemplaza).
-- Cinemática 1D determinista (H-14): aceleración y frenado de servicio de Config, límites por
-- tipo de segmento y en el cruce de la terminal, paradas de TiempoPuertasAbiertasSegundos y
-- portal de retorno (H-16) con TiempoRecorridoFueraRebanadaSegundos fuera de escena.
--
-- d es el CENTRO del tren (studs sobre la traza). El carro 1 queda siempre en el extremo de d
-- menor, así que el tren no cambia de forma al invertir el sentido.
-- Ruta de la Línea A: Pantitlán (vía 1) → Agrícola Oriental → Canal de San Juan → portal →
-- (fuera) → vía 2 → Canal de San Juan → Agrícola Oriental → cruce delantero → Pantitlán (vía 1).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)

export type Parada = {
    id: string, -- estación o "portal"
    d: number,
    via: number,
    sentido: number,
    espera: number,
    tipo: string, -- "estacion" | "terminal" | "portal"
}

export type Ruta = {
    linea: string,
    traza: any,
    paradas: { Parada },
    largoTren: number, -- studs
    pasoCarro: number, -- studs entre centros de carros
    carros: number,
    sentidoLinea: number,
    cruce: { d0: number, d1: number },
    portal: number, -- d de la boca del portal
    limites: { number }, -- velocidad máxima (studs/s) por muestra
    limiteD0: number,
    limitePaso: number,
}

export type Estado = {
    id: string,
    d: number,
    v: number,
    t: number,
    via: number,
    sentido: number,
    fase: string, -- "parada" | "marcha" | "fuera"
    indice: number, -- parada actual (en "parada"/"fuera") o destino (en "marcha")
    espera: number,
    oculto: boolean,
    cruce: boolean,
    registro: { { desde: string, hasta: string, salida: number, llegada: number, via: number } },
    salida: number,
    desde: string,
}

local CinematicaSimple = {}

local function mps(): number
    return Config.v.MetrosPorStud
end

local function kmhAStuds(kmh: number): number
    return kmh / 3.6 / mps()
end

-- Metros de juego desde el centro de un andén para un elemento a x m reales del centro: el andén
-- va a escala de avatar y lo que sigue se comprime con F.
local function desdeAnden(x: number, F: number): number
    local medio = Config.v.LongitudAndenMetros / 2
    if x <= medio then
        return x
    end
    return medio + (x - medio) / F
end

local function tipoSegmento(linea: string, sBase: number): string
    local segmentos = DatosRed.Segmentos[linea]
    for _, g in segmentos do
        if sBase >= g.desde_m and sBase < g.hasta_m then
            return g.tipo
        end
    end
    -- Fuera de la traza (cola tras la terminal): el tipo del extremo más cercano.
    if sBase < segmentos[1].desde_m then
        return segmentos[1].tipo
    end
    return segmentos[#segmentos].tipo
end

function CinematicaSimple.ruta(traza: any): Ruta
    local F = traza.F
    local m = mps()
    local carros = Config.v.CantidadCochesTren
    local paso = (Config.v.LongitudCarroMetros + Config.v.SeparacionCarrosMetros) / m
    local largo = carros * Config.v.LongitudCarroMetros / m
        + (carros - 1) * Config.v.SeparacionCarrosMetros / m
    local d1 = traza:estacion("LA-01").d
    local d2 = traza:estacion("LA-02").d
    local d3 = traza:estacion("LA-03").d
    local sl = if d3 >= d1 then 1 else -1
    local portal = d3 + sl * Config.v.DistanciaPortalLimiteMetros / F / m
    local oculto = portal + sl * (largo / 2 + 10 / m)
    local puertas = Config.v.TiempoPuertasAbiertasSegundos
    local paradas: { Parada } = {
        {
            id = "LA-01",
            d = d1,
            via = 1,
            sentido = sl,
            espera = Config.v.TiempoManiobraTerminalSegundos,
            tipo = "terminal",
        },
        { id = "LA-02", d = d2, via = 1, sentido = sl, espera = puertas, tipo = "estacion" },
        { id = "LA-03", d = d3, via = 1, sentido = sl, espera = puertas, tipo = "estacion" },
        {
            id = "portal",
            d = oculto,
            via = 1,
            sentido = sl,
            espera = Config.v.TiempoRecorridoFueraRebanadaSegundos,
            tipo = "portal",
        },
        { id = "LA-03", d = d3, via = 2, sentido = -sl, espera = puertas, tipo = "estacion" },
        { id = "LA-02", d = d2, via = 2, sentido = -sl, espera = puertas, tipo = "estacion" },
    }
    -- Cruce delantero de Pantitlán (Terminales.LA-01): posición desde el centro del andén.
    local cruceDatos = DatosRed.Terminales["LA-01"].cruces[1]
    local c0 = d1 + sl * desdeAnden(cruceDatos.desde_m, F) / m
    local c1 = c0 + sl * (cruceDatos.hasta_m - cruceDatos.desde_m) / m

    -- Límites de velocidad muestreados cada 10 studs entre la cola y el portal oculto.
    local vmaxTipo = Config.v.VelocidadMaximaPorTipoKmh
    local vCruce = kmhAStuds(Config.v.VelocidadMaximaCruceKmh)
    local inicio = math.min(d1, oculto) - largo
    local fin = math.max(d1, oculto) + largo
    local limitePaso = 10
    local limites = {}
    local zonaCruce0 = math.min(d1, c1 + sl * 20 / m)
    local zonaCruce1 = math.max(d1, c1 + sl * 20 / m)
    local k = 0
    local d = inicio
    while d <= fin do
        k += 1
        local tipo = tipoSegmento(traza.linea, traza:sBase(traza:sReal(d)))
        local v = kmhAStuds(vmaxTipo[tipo] or 70)
        if d >= zonaCruce0 and d <= zonaCruce1 then
            v = math.min(v, vCruce)
        end
        limites[k] = v
        d += limitePaso
    end

    local ruta: Ruta = {
        linea = traza.linea,
        traza = traza,
        paradas = paradas,
        largoTren = largo,
        pasoCarro = paso,
        carros = carros,
        sentidoLinea = sl,
        cruce = { d0 = math.min(c0, c1), d1 = math.max(c0, c1) },
        portal = portal,
        limites = limites,
        limiteD0 = inicio,
        limitePaso = limitePaso,
    }
    return ruta
end

-- Límite en d (studs/s), interpolado al escalón inferior.
local function limiteEn(ruta: Ruta, d: number): number
    local k = math.clamp(math.floor((d - ruta.limiteD0) / ruta.limitePaso) + 1, 1, #ruta.limites)
    return ruta.limites[k]
end

-- Límite efectivo para el tren completo (el mínimo bajo todo el tren y lo que viene, con la
-- curva de frenado hacia cada límite menor por delante).
local function limiteTren(ruta: Ruta, d: number, v: number, sentido: number): number
    local b = Config.v.FrenadoServicio / mps()
    local medio = ruta.largoTren / 2
    local minimo = math.huge
    local x = d - medio
    while x <= d + medio do
        minimo = math.min(minimo, limiteEn(ruta, x))
        x += ruta.limitePaso
    end
    -- Por delante de la cabeza, hasta la distancia de frenado.
    local cabeza = d + sentido * medio
    local alcance = v * v / (2 * b) + ruta.limitePaso
    local paso = ruta.limitePaso
    local s = paso
    while s <= alcance do
        local vl = limiteEn(ruta, cabeza + sentido * s)
        minimo = math.min(minimo, math.sqrt(vl * vl + 2 * b * s))
        s += paso
    end
    return minimo
end

function CinematicaSimple.nuevoEstado(id: string, ruta: Ruta): Estado
    local p = ruta.paradas[1]
    return {
        id = id,
        d = p.d,
        v = 0,
        t = 0,
        via = p.via,
        sentido = p.sentido,
        fase = "parada",
        indice = 1,
        espera = p.espera,
        oculto = false,
        cruce = false,
        registro = {},
        salida = 0,
        desde = p.id,
    }
end

local function llegar(e: Estado, p: Parada)
    e.d, e.v = p.d, 0
    table.insert(e.registro, { desde = e.desde, hasta = p.id, salida = e.salida, llegada = e.t, via = e.via })
    if p.tipo == "portal" then
        e.fase = "fuera"
        e.oculto = true
    else
        e.fase = "parada"
    end
    if p.id == "LA-01" then
        -- Llegó por el cruce delantero: queda en la vía 1, lista para salir.
        e.via, e.cruce = 1, false
    end
    e.espera = p.espera
end

local function salir(e: Estado, ruta: Ruta)
    local actual = ruta.paradas[e.indice]
    e.desde = actual.id
    e.salida = e.t
    e.indice = (e.indice % #ruta.paradas) + 1
    local siguiente = ruta.paradas[e.indice]
    if actual.tipo == "portal" then
        e.oculto = false -- reaparece por la vía contraria rumbo a Pantitlán
    end
    e.sentido = if siguiente.d >= e.d then 1 else -1
    if siguiente.tipo == "terminal" then
        -- Regreso a Pantitlán por la vía 2 y el cruce delantero hacia la vía 1.
        e.via, e.cruce = 2, true
    else
        e.via, e.cruce = siguiente.via, false
    end
    e.fase = "marcha"
end

-- Avanza el estado dt segundos (paso fijo). Devuelve true si hubo llegada en este paso.
function CinematicaSimple.paso(e: Estado, ruta: Ruta, dt: number): boolean
    e.t += dt
    if e.fase == "parada" or e.fase == "fuera" then
        e.espera -= dt
        if e.espera <= 0 then
            salir(e, ruta)
        end
        return false
    end
    local p = ruta.paradas[e.indice]
    local a = Config.v.AceleracionTren / mps()
    local b = Config.v.FrenadoServicio / mps()
    local falta = (p.d - e.d) * e.sentido
    if falta <= 0.05 then
        llegar(e, p)
        return true
    end
    local vParada = math.sqrt(2 * b * falta)
    local objetivo = math.min(limiteTren(ruta, e.d, e.v, e.sentido), vParada)
    local v0 = e.v
    local v1 = math.clamp(objetivo, v0 - Config.v.FrenadoEmergencia / mps() * dt, v0 + a * dt)
    if v1 < 0.5 then
        -- Avance mínimo para no quedarse a centímetros, sin pasar de la aceleración.
        v1 = math.max(v1, math.min(0.5, v0 + a * dt))
    end
    local avance = (v0 + v1) / 2 * dt
    if avance >= falta then
        llegar(e, p)
        return true
    end
    e.d += e.sentido * avance
    e.v = v1
    return false
end

-- Desplazamiento lateral (m) de un punto del tren en d según el estado (vía o cruce).
function CinematicaSimple.lateral(ruta: Ruta, e: { via: number, cruce: boolean }, d: number): number
    local tr = ruta.traza
    if not e.cruce then
        return tr:lateralVia(d, e.via)
    end
    local c = ruta.cruce
    -- Antes del cruce (lado del andén): vía 1; después: vía 2.
    local u
    if ruta.sentidoLinea > 0 then
        u = math.clamp((d - c.d0) / (c.d1 - c.d0), 0, 1)
    else
        u = math.clamp((c.d1 - d) / (c.d1 - c.d0), 0, 1)
    end
    u = u * u * (3 - 2 * u)
    local l1, l2 = tr:lateralVia(d, 1), tr:lateralVia(d, 2)
    return l1 + (l2 - l1) * u
end

-- Marcos de los carros (centro a nivel del riel, mirando al sentido creciente).
function CinematicaSimple.marcos(ruta: Ruta, e: { d: number, via: number, cruce: boolean }): { CFrame }
    local tr = ruta.traza
    local n = ruta.carros
    local medioBogies = 0.35 * Config.v.LongitudCarroMetros / mps()
    local marcos = table.create(n)
    for k = 1, n do
        local dc = e.d + (k - (n + 1) / 2) * ruta.pasoCarro
        local da, db = dc - medioBogies, dc + medioBogies
        local pa = tr:posicionLateral(da, CinematicaSimple.lateral(ruta, e, da))
        local pb = tr:posicionLateral(db, CinematicaSimple.lateral(ruta, e, db))
        marcos[k] = CFrame.lookAt((pa + pb) / 2, pb)
    end
    return marcos
end

-- Simula n ciclos completos con paso fijo y devuelve el registro de tramos.
function CinematicaSimple.simular(ruta: Ruta, ciclos: number, dt: number?): Estado
    local paso = dt or 1 / Config.v.TasaSimulacionServidorHz
    local e = CinematicaSimple.nuevoEstado("sim", ruta)
    local objetivo = ciclos * #ruta.paradas
    local limite = 0
    while #e.registro < objetivo do
        CinematicaSimple.paso(e, ruta, paso)
        limite += 1
        assert(limite < 2e6, "CinematicaSimple.simular: no terminó")
    end
    return e
end

return CinematicaSimple
