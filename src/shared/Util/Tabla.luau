--!strict
-- Utilidades de tablas sin dependencias de Roblox: se prueban con Lune (N1).

local Tabla = {}

-- Congela una tabla y todas sus subtablas para que nadie la modifique en tiempo de ejecución.
function Tabla.congelarProfundo<T>(t: T): T
    local tt = t :: any
    if type(tt) ~= "table" or table.isfrozen(tt) then
        return t
    end
    for _, valor in tt do
        if type(valor) == "table" then
            Tabla.congelarProfundo(valor)
        end
    end
    table.freeze(tt)
    return t
end

-- Cuenta las entradas de un diccionario.
function Tabla.contar(t: { [any]: any }): number
    local n = 0
    for _ in t do
        n += 1
    end
    return n
end

return Tabla
