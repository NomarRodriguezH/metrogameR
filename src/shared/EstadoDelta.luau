--!strict
-- Estado de cabina en diferencias (Fase 18 §3.6): el servidor manda un estado completo cada
-- `Config.PeriodoEstadoCompletoSegundos` y, entre medio, solo los campos que cambiaron desde ese
-- último completo (diferencia acumulada). Si se pierde un paquete (canal no fiable), el siguiente
-- lo corrige. Los números se redondean para no mandar ruido. Pura: lo prueban las pruebas N1.

local EstadoDelta = {}

export type Estado = { [string]: any }

-- Decimales por campo (los demás números van como vienen).
EstadoDelta.DECIMALES = {
    v = 1,
    objetivo = 1,
    sinArillo = 1,
    mf = 2,
    me = 2,
    distancia = 1,
    objeto = 0,
} :: { [string]: number }

local QUITADOS = "_q" -- lista de campos que pasaron a nil
local DELTA = "_d" -- marca de diferencia

local function redondear(x: number, d: number): number
    local f = 10 ^ d
    return math.floor(x * f + 0.5) / f
end

function EstadoDelta.normalizar(e: Estado): Estado
    local n = {}
    for k, v in e do
        local d = EstadoDelta.DECIMALES[k]
        n[k] = if d and type(v) == "number" then redondear(v, d) else v
    end
    return n
end

local function igual(a: any, b: any): boolean
    if type(a) ~= "table" or type(b) ~= "table" then
        return a == b
    end
    for k, v in a do
        if not igual(v, b[k]) then
            return false
        end
    end
    for k in b do
        if a[k] == nil then
            return false
        end
    end
    return true
end

-- Diferencia de `ahora` contra `base` (ambos normalizados). Siempre es una tabla con la marca.
function EstadoDelta.diferencia(base: Estado, ahora: Estado): Estado
    local d: Estado = { [DELTA] = true }
    for k, v in ahora do
        if not igual(base[k], v) then
            d[k] = v
        end
    end
    local quitados = {}
    for k in base do
        if ahora[k] == nil then
            table.insert(quitados, k)
        end
    end
    if #quitados > 0 then
        d[QUITADOS] = quitados
    end
    return d
end

function EstadoDelta.esDiferencia(m: Estado): boolean
    return m[DELTA] == true
end

-- Reconstruye el estado: el último completo más la diferencia.
function EstadoDelta.aplicar(base: Estado, d: Estado): Estado
    local e = table.clone(base)
    for k, v in d do
        if k ~= DELTA and k ~= QUITADOS then
            e[k] = v
        end
    end
    for _, k in d[QUITADOS] or {} do
        e[k] = nil
    end
    return e
end

-- Emisor por jugador: decide si va completo o diferencia.
export type Emisor = { base: Estado?, desde: number }

function EstadoDelta.emisor(): Emisor
    return { base = nil, desde = -math.huge }
end

function EstadoDelta.mensaje(em: Emisor, estado: Estado, t: number, periodoCompleto: number): Estado
    local n = EstadoDelta.normalizar(estado)
    if em.base == nil or t - em.desde >= periodoCompleto then
        em.base, em.desde = n, t
        return n
    end
    return EstadoDelta.diferencia(em.base :: Estado, n)
end

-- Receptor (cliente): devuelve el estado reconstruido o nil si aún no llega un completo.
export type Receptor = { base: Estado? }

function EstadoDelta.receptor(): Receptor
    return { base = nil }
end

function EstadoDelta.recibir(r: Receptor, m: Estado): Estado?
    if EstadoDelta.esDiferencia(m) then
        return if r.base then EstadoDelta.aplicar(r.base :: Estado, m) else nil
    end
    r.base = m
    return m
end

return EstadoDelta
