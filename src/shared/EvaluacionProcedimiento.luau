--!strict
-- Evaluación por procedimiento (Fase 09B §3.3; conduccion-y-capacitacion.md §7): compara el
-- RegistroConduccion del aprendiz con el procedimiento esperado del escenario.
-- - Faltas: cada falta del registro se traduce a su código (plantilla del registrador DAM de
--   SACEM más los del juego, datos/faltas.json) con su peso, criterio y gravedad.
-- - Pasos: un paso se cumple si en el registro aparece su evento (tipo y campos) después de la
--   entrada del guion indicada en `tras` y, si tiene `plazo`, dentro de ese plazo.
-- - Puntuación = 1 − Σ pesos de las faltas − Σ pesos de los pasos que faltan (mínimo 0); por
--   criterio, lo mismo con lo suyo.
-- - Aprobado: puntuación ≥ PuntuacionMinimaAprobado, sin falta grave y con todos los pasos
--   obligatorios.
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosEscenarios = require(script.Parent.DatosEscenarios)

export type Resultado = {
    aprobado: boolean,
    puntuacion: number, -- 0–1
    criterios: { [string]: number }, -- 0–1
    pasos: { { id: string, cumplido: boolean, t: number?, criterio: string, obligatorio: boolean } },
    faltas: { { codigo: string, t: number, dam: boolean, grave: boolean, criterio: string } },
    grave: boolean,
}

local Evaluacion = {}

-- Criterios del §7 de conducción, en el orden del informe.
Evaluacion.CRITERIOS =
    { "parada", "puertas", "velocidad", "modos", "senales", "incidentes", "comunicacion", "suavidad" }

local codigos: { [string]: any } = {}
for _, c in DatosEscenarios.Faltas.codigos do
    for _, o in c.origen do
        codigos[o] = c
    end
end

local function coincide(e: any, patron: any): boolean
    if e.tipo ~= patron.tipo then
        return false
    end
    local d = e.datos or {}
    for k, v in patron do
        if k ~= "tipo" and d[k] ~= v then
            return false
        end
    end
    return true
end

-- Instante en que se disparó cada entrada del guion.
local function disparos(eventos: { any }): { [string]: number }
    local r = {}
    for _, e in eventos do
        if e.tipo == "guion" and e.datos and e.datos.id and not r[e.datos.id] then
            r[e.datos.id] = e.t
        end
    end
    return r
end

function Evaluacion.evaluar(registro: any, procedimiento: { any }): Resultado
    local eventos = registro.eventos
    local t0 = if #eventos > 0 then eventos[1].t else 0
    local guion = disparos(eventos)
    local criterios: { [string]: number } = {}
    for _, c in Evaluacion.CRITERIOS do
        criterios[c] = 1
    end
    local puntuacion = 1
    local grave = false
    local faltas = {}
    for _, e in eventos do
        if e.tipo == "falta" and e.datos then
            local c = codigos[e.datos.falta]
            if c then
                table.insert(faltas, {
                    codigo = c.codigo,
                    t = e.t - t0,
                    dam = c.dam,
                    grave = c.grave,
                    criterio = c.criterio,
                })
                puntuacion -= c.peso
                criterios[c.criterio] = (criterios[c.criterio] or 1) - c.peso
                grave = grave or c.grave
            end
        end
    end
    local pasos = {}
    local faltanObligatorios = false
    for _, p in procedimiento do
        local desde = if p.tras then guion[p.tras] else t0
        local hecho: number? = nil
        if desde then
            for _, e in eventos do
                if e.t >= desde and (not p.plazo or e.t <= desde + p.plazo) and coincide(e, p.evento) then
                    hecho = e.t
                    break
                end
            end
        end
        local obligatorio = p.obligatorio ~= false
        table.insert(pasos, {
            id = p.id,
            cumplido = hecho ~= nil,
            t = if hecho then hecho - t0 else nil,
            criterio = p.criterio,
            obligatorio = obligatorio,
        })
        if not hecho then
            puntuacion -= p.peso
            criterios[p.criterio] = (criterios[p.criterio] or 1) - p.peso
            faltanObligatorios = faltanObligatorios or obligatorio
        end
    end
    for k, v in criterios do
        criterios[k] = math.clamp(v, 0, 1)
    end
    puntuacion = math.clamp(puntuacion, 0, 1)
    return {
        aprobado = puntuacion >= Config.v.PuntuacionMinimaAprobado and not grave and not faltanObligatorios,
        puntuacion = puntuacion,
        criterios = criterios,
        pasos = pasos,
        faltas = faltas,
        grave = grave,
    }
end

-- Agregado anónimo para el guardado: solo escenario, aprobado y mejor puntuación (§3.8).
function Evaluacion.guardarAgregado(datos: any, escenario: string, r: Resultado)
    local cap = datos.capacitacion
    if type(cap) ~= "table" then
        cap = { completados = {}, mejor = {} }
        datos.capacitacion = cap
    end
    if r.aprobado then
        cap.completados[escenario] = true
    end
    local p = math.floor(r.puntuacion * 100 + 0.5)
    cap.mejor[escenario] = math.max(cap.mejor[escenario] or 0, p)
end

return Evaluacion
