--!strict
-- Registro de conducción (Fase 09 §4; conduccion-y-capacitacion.md §7): cada acción y suceso del
-- turno con su marca de tiempo. Lo usará la Fase 09B para la evaluación por procedimiento, el
-- informe y la repetición; desde esta fase se graba.
-- Privacidad (conduccion-y-capacitacion.md §10.4): el registro es local a la sesión del servidor y
-- no se guarda con el nombre del jugador; al terminar el turno solo sale el resumen agregado.
-- Pura: sin servicios de Roblox.

export type Evento = { t: number, tipo: string, datos: { [string]: any }? }

local RegistroConduccion = {}
RegistroConduccion.__index = RegistroConduccion

local MAXIMO = 20000 -- eventos por turno (unas 3 h a 2 eventos/s); los más viejos se descartan

function RegistroConduccion.nuevo()
    return setmetatable({ eventos = {} :: { Evento }, descartados = 0 }, RegistroConduccion)
end

function RegistroConduccion.evento(self: any, t: number, tipo: string, datos: { [string]: any }?)
    if #self.eventos >= MAXIMO then
        table.remove(self.eventos, 1)
        self.descartados += 1
    end
    table.insert(self.eventos, { t = t, tipo = tipo, datos = datos })
end

-- Eventos de un tipo.
function RegistroConduccion.filtrar(self: any, tipo: string): { Evento }
    local lista = {}
    for _, e in self.eventos do
        if e.tipo == tipo then
            table.insert(lista, e)
        end
    end
    return lista
end

-- Resumen agregado y anónimo: cuántos eventos de cada tipo.
function RegistroConduccion.resumen(self: any): { [string]: number }
    local r = {}
    for _, e in self.eventos do
        r[e.tipo] = (r[e.tipo] or 0) + 1
    end
    return r
end

return RegistroConduccion
