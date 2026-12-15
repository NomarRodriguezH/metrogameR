--!strict
-- Misiones de pasajero (Fase 07 §3.1–3.2; requerimientos §6.3 y §10.2–10.3; H-30).
-- Máquina de estados: ofrecida → aceptada → enCurso → completada | vencida | abandonada.
-- Hora límite: TiempoLimiteMisionBaseSegundos + n · TiempoLimitePorEstacionSegundos + intervalo
-- de la franja (espera del tren), por el multiplicador de la franja. Recompensa: base + n · por estación + transbordo (H-30: completo si
-- aborda el tren de la otra línea, la mitad si solo llega al andén), por los multiplicadores de
-- hora pico y de evento; bono por llegar antes de la mitad del tiempo.
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)
local Horario = require(script.Parent.Horario)
local Rutas = require(script.Parent.Rutas)

export type Estado = "ofrecida" | "aceptada" | "enCurso" | "completada" | "vencida" | "abandonada"

export type Mision = {
    id: string,
    tipo: string, -- "ruta" | "objeto"
    origen: string,
    destino: string,
    ruta: Rutas.Ruta?,
    estado: Estado,
    limiteSegundos: number,
    recompensa: number,
    franja: string,
    evento: boolean,
    inicio: number?,
    fin: number?,
    abordoOtraLinea: boolean,
    pago: number?,
    bono: number?,
    objetoEn: string?, -- misión de objeto: estación del objeto
    recogido: boolean,
}

local Mision = {}

-- Estaciones construidas de la rebanada (Fase 06).
Mision.CONSTRUIDAS = { "LA-01", "LA-02", "LA-03", "L9-01" }

-- Misiones fijas de la sección 10.2.1.
Mision.FIJAS = {
    { "LA-01", "LA-03" },
    { "LA-03", "LA-01" },
    { "LA-02", "L9-01" },
    { "LA-03", "L9-01" },
}

local TRANSICIONES: { [string]: { [string]: boolean } } = {
    ofrecida = { aceptada = true },
    aceptada = { enCurso = true, abandonada = true, vencida = true },
    enCurso = { completada = true, vencida = true, abandonada = true },
}

function Mision.esPico(franja: string): boolean
    return franja == "pico_manana" or franja == "pico_tarde"
end

-- Hora límite: base + n · por estación + la espera máxima del tren (intervalo de la franja), por el
-- multiplicador de la franja. La espera se suma porque con la fórmula de §6.3 sola solo cabían
-- 71–88 % de los viajes en valle (medición de la Fase 07, ver decisiones).
function Mision.limite(n: number, franja: string): number
    local espera = Horario.intervalo(franja) or 0
    local base = Config.v.TiempoLimiteMisionBaseSegundos
        + n * Config.v.TiempoLimitePorEstacionSegundos
        + espera
    local mult = Config.v.MultiplicadorTiempoLimiteFranja[franja] or 1
    return base * mult
end

-- Recompensa sin bonos de llegada (los de transbordo y llegada temprana se suman al completar).
function Mision.recompensa(n: number, franja: string, evento: boolean): number
    local r = Config.v.RecompensaBasePesos + n * Config.v.RecompensaPorEstacionPesos
    if Mision.esPico(franja) then
        r *= Config.v.MultiplicadorRecompensaHoraPico
    end
    if evento then
        r *= Config.v.MultiplicadorRecompensaEvento
    end
    return math.floor(r + 0.5)
end

local contador = 0
local function nuevoId(): string
    contador += 1
    return "m" .. contador
end

function Mision.ruta(origen: string, destino: string, franja: string, evento: boolean): Mision?
    local permitidas = {}
    for _, id in Mision.CONSTRUIDAS do
        permitidas[id] = true
    end
    local r = Rutas.buscar(origen, destino, permitidas)
    if not r then
        return nil
    end
    local n = Rutas.estacionesRecorridas(r)
    return {
        id = nuevoId(),
        tipo = "ruta",
        origen = origen,
        destino = destino,
        ruta = r,
        estado = "ofrecida",
        limiteSegundos = Mision.limite(n, franja),
        recompensa = Mision.recompensa(n, franja, evento),
        franja = franja,
        evento = evento,
        inicio = nil,
        fin = nil,
        abordoOtraLinea = false,
        pago = nil,
        bono = nil,
        objetoEn = nil,
        recogido = false,
    }
end

-- Misión secundaria de objeto perdido: recoger en `en` y entregar en `destino`.
function Mision.objeto(en: string, destino: string, franja: string): Mision
    return {
        id = nuevoId(),
        tipo = "objeto",
        origen = en,
        destino = destino,
        ruta = nil,
        estado = "ofrecida",
        limiteSegundos = math.huge,
        recompensa = Config.v.RecompensaMisionSecundariaPesos,
        franja = franja,
        evento = false,
        inicio = nil,
        fin = nil,
        abordoOtraLinea = false,
        pago = nil,
        bono = nil,
        objetoEn = en,
        recogido = false,
    }
end

-- Cambia de estado si la transición es válida. Devuelve true si cambió.
function Mision.pasar(m: Mision, estado: Estado, t: number): boolean
    local validas = TRANSICIONES[m.estado]
    if not validas or not validas[estado] then
        return false
    end
    m.estado = estado
    if estado == "aceptada" then
        m.inicio = t
    elseif estado == "completada" or estado == "vencida" or estado == "abandonada" then
        m.fin = t
    end
    return true
end

-- ¿Venció en t?
function Mision.vencida(m: Mision, t: number): boolean
    return m.inicio ~= nil and m.tipo == "ruta" and t - (m.inicio :: number) > m.limiteSegundos
end

-- Completa la misión en t: calcula el pago con los bonos. Devuelve el pago.
function Mision.completar(m: Mision, t: number): number
    if not Mision.pasar(m, "completada", t) then
        return 0
    end
    local pago = m.recompensa
    local bono = 0
    if m.tipo == "ruta" and m.ruta and m.ruta.transbordos > 0 then
        -- H-30: transbordo completo si abordó el tren de la otra línea; si no, la mitad.
        local transbordo = Config.v.RecompensaTransbordoPesos
        bono += if m.abordoOtraLinea then transbordo else math.floor(transbordo / 2)
    end
    if m.tipo == "ruta" and m.inicio and t - (m.inicio :: number) <= m.limiteSegundos / 2 then
        bono += Config.v.BonoLlegadaTempranaPesos
    end
    m.pago, m.bono = pago + bono, bono
    return pago + bono
end

-- Línea en la que debería viajar el pasajero estando en `estacion` (la del siguiente tramo).
function Mision.siguienteTramo(m: Mision, estacion: string): Rutas.Tramo?
    local r = m.ruta
    if not r then
        return nil
    end
    for _, tramo in r.tramos do
        local ids = DatosRed.Lineas[tramo.linea].estaciones
        local i0 = table.find(ids, tramo.desde) :: number
        local i1 = table.find(ids, tramo.hasta) :: number
        local i = table.find(ids, estacion)
        if
            i
            and (
                (i >= math.min(i0, i1) and i < math.max(i0, i1))
                or (i > math.min(i0, i1) and i <= math.max(i0, i1))
            )
        then
            if i ~= i1 then
                return tramo
            end
        end
    end
    return nil
end

-- ¿El tren va en la dirección correcta? siguiente: próxima estación del tren; estacion: donde
-- abordó; linea: la del tren. Devuelve (correcta, terminal hacia la que debe ir).
function Mision.direccion(m: Mision, estacion: string, linea: string, siguiente: string?): (boolean, string?)
    local tramo = Mision.siguienteTramo(m, estacion)
    if not tramo then
        return true, nil
    end
    local ids = DatosRed.Lineas[tramo.linea].estaciones
    local i = table.find(ids, estacion) :: number
    local destinoTramo = table.find(ids, tramo.hasta) :: number
    local avanza = if destinoTramo > i then 1 else -1
    local terminal = if avanza > 0
        then DatosRed.Lineas[tramo.linea].terminal_b
        else DatosRed.Lineas[tramo.linea].terminal_a
    if linea ~= tramo.linea then
        return false, terminal
    end
    if not siguiente then
        -- Sin siguiente parada en la rebanada (va al portal): solo es correcto si avanza hacia allá.
        local esPortal = avanza == 1
        return esPortal, terminal
    end
    local j = table.find(ids, siguiente)
    if not j then
        return true, terminal
    end
    return (j - i) * avanza > 0, terminal
end

-- Ofertas desde una estación: las fijas que salen de ahí y destinos construidos, sin repetir ni
-- misiones imposibles; hasta CantidadMisionesOfrecidas.
function Mision.ofertas(origen: string, franja: string, evento: boolean, semilla: number?): { Mision }
    local lista: { Mision } = {}
    local vistos = {}
    local function agregar(destino: string)
        if destino == origen or vistos[destino] then
            return
        end
        local m = Mision.ruta(origen, destino, franja, evento)
        if m then
            vistos[destino] = true
            table.insert(lista, m)
        end
    end
    for _, f in Mision.FIJAS do
        if f[1] == origen then
            agregar(f[2])
        end
    end
    local destinos = table.clone(Mision.CONSTRUIDAS)
    local s = semilla or 1
    for i = #destinos, 2, -1 do
        s = (s * 1103515245 + 12345) % 2147483648
        local j = (s % i) + 1
        destinos[i], destinos[j] = destinos[j], destinos[i]
    end
    for _, d in destinos do
        if #lista >= Config.v.CantidadMisionesOfrecidas then
            break
        end
        agregar(d)
    end
    while #lista > Config.v.CantidadMisionesOfrecidas do
        table.remove(lista)
    end
    return lista
end

return Mision
