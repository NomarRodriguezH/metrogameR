--!strict
-- Esquema de guardado del jugador (Fase 07 §3.8). Versión actual: Guardado.v1.
-- v1 = { version = 1, pesos, misionesRuta, misionesSecundarias, mejorCalificacionTurno,
--        estacionesVisitadas = { [id] = true }, ultimoRol,
--        capacitacion = { completados = { [escenario] = true }, mejor = { [escenario] = % } } }
-- (capacitacion llega en la Fase 09B; la reconciliación lo agrega a los guardados existentes.)
-- v0 (borrador de los requerimientos de Muse) = { Pesos, Estaciones = { id, … }, Rol }.
-- migrar() lleva cualquier versión conocida a la actual sin perder datos y completa los campos
-- que falten con la plantilla. Lo usa ServicioGuardado sobre ProfileStore.
-- Puro: sin servicios de Roblox.

export type V1 = {
    version: number,
    pesos: number,
    misionesRuta: number,
    misionesSecundarias: number,
    mejorCalificacionTurno: number,
    estacionesVisitadas: { [string]: boolean },
    ultimoRol: string,
    -- Fase 09B: solo agregados anónimos de capacitación (nunca el registro de conducción).
    capacitacion: { completados: { [string]: boolean }, mejor: { [string]: number } },
}

local Guardado = {}

Guardado.VERSION = 1

function Guardado.plantilla(): V1
    return {
        version = 1,
        pesos = 0,
        misionesRuta = 0,
        misionesSecundarias = 0,
        mejorCalificacionTurno = 0,
        estacionesVisitadas = {},
        ultimoRol = "",
        capacitacion = { completados = {}, mejor = {} },
    }
end

local function v0aV1(d: any): V1
    local r = Guardado.plantilla()
    r.pesos = tonumber(d.Pesos) or 0
    for _, id in d.Estaciones or {} do
        if type(id) == "string" then
            r.estacionesVisitadas[id] = true
        end
    end
    r.ultimoRol = if type(d.Rol) == "string" then string.lower(d.Rol) else ""
    return r
end

-- Lleva datos de cualquier versión conocida a la actual. Devuelve (datos, versión de origen).
function Guardado.migrar(datos: any): (V1, number)
    if type(datos) ~= "table" then
        return Guardado.plantilla(), -1
    end
    local version = datos.version
    local r: any
    local origen: number
    if version == nil then
        -- Sin versión: v0 si trae campos de v0; si no, datos vacíos de ProfileStore.
        if datos.Pesos ~= nil or datos.Estaciones ~= nil then
            r, origen = v0aV1(datos), 0
        else
            r, origen = Guardado.plantilla(), -1
        end
    elseif version == 1 then
        r, origen = datos, 1
    else
        error("Guardado: versión desconocida " .. tostring(version))
    end
    -- Campos faltantes desde la plantilla (reconciliación).
    for k, v in Guardado.plantilla() :: any do
        if r[k] == nil then
            r[k] = v
        end
    end
    r.version = Guardado.VERSION
    return r :: V1, origen
end

-- Aplica en el guardado una misión completada.
function Guardado.misionCompletada(d: V1, tipo: string, pago: number, estaciones: { string })
    d.pesos += math.max(0, math.floor(pago))
    if tipo == "ruta" then
        d.misionesRuta += 1
    else
        d.misionesSecundarias += 1
    end
    for _, id in estaciones do
        d.estacionesVisitadas[id] = true
    end
end

return Guardado
