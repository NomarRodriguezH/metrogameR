--!strict
-- Módulo único de configuración (requerimientos §6, resolucion-huecos H-29).
-- Cada variable declara nombre, grupo, valor, unidad, rango, propósito, nota y estado.
-- Acceso de solo lectura: Config.v.Nombre. Un nombre desconocido lanza error.
-- La Fase 02 completa todas las variables; la Fase 00 deja la estructura y las mínimas.

local Tabla = require(script.Parent.Util.Tabla)

export type Estado = "propuesto" | "candidato" | "fijo"

export type Definicion = {
	nombre: string,
	grupo: string,
	valor: any,
	unidad: string,
	rango: { min: number, max: number }?,
	proposito: string,
	nota: string,
	estado: Estado,
}

local definiciones: { Definicion } = {
	{
		nombre = "MetrosPorStud",
		grupo = "Escala",
		valor = 0.28,
		unidad = "m/stud",
		rango = { min = 0.2, max = 0.4 },
		proposito = "Escala de avatar para todo objeto jugable",
		nota = "Convención de Roblox; resolucion-huecos H-06",
		estado = "fijo",
	},
	{
		nombre = "GenerarEscenaPrueba",
		grupo = "Pruebas",
		valor = true,
		unidad = "bool",
		rango = nil,
		proposito = "Genera la escena de prueba de la Fase 00 al arrancar el servidor en Studio",
		nota = "Se desactiva cuando exista la escena real (Fase 03)",
		estado = "propuesto",
	},
	{
		nombre = "LongitudAndenMetros",
		grupo = "Escala",
		valor = 150,
		unidad = "m",
		rango = { min = 100, max = 160 },
		proposito = "Largo real del andén, a escala de avatar",
		nota = "datos/README (150 m por estación); H-11",
		estado = "propuesto",
	},
	{
		nombre = "LongitudCarroMetros",
		grupo = "Escala",
		valor = 16.6,
		unidad = "m",
		rango = { min = 14, max = 20 },
		proposito = "Largo de cada carro del tren",
		nota = "Provisional por línea; H-11",
		estado = "propuesto",
	},
}

local Config = {}

local porNombre: { [string]: Definicion } = {}
local valores: { [string]: any } = {}
for _, d in definiciones do
	assert(porNombre[d.nombre] == nil, "Config: variable duplicada " .. d.nombre)
	porNombre[d.nombre] = d
	valores[d.nombre] = d.valor
end

Config.definiciones = Tabla.congelarProfundo(definiciones)

-- Acceso de solo lectura con error para nombres desconocidos.
Config.v = setmetatable({}, {
	__index = function(_, nombre: string)
		local valor = valores[nombre]
		if valor == nil then
			error("Config: variable desconocida '" .. tostring(nombre) .. "'", 2)
		end
		return valor
	end,
	__newindex = function(_, nombre: string)
		error("Config: solo lectura ('" .. tostring(nombre) .. "')", 2)
	end,
}) :: any

-- Revisa tipos y rangos. Devuelve la lista de problemas (vacía si todo está bien).
function Config.validar(): { string }
	local problemas = {}
	for _, d in definiciones do
		if d.rango then
			if type(d.valor) ~= "number" then
				table.insert(problemas, d.nombre .. ": tiene rango pero no es número")
			elseif d.valor < d.rango.min or d.valor > d.rango.max then
				table.insert(problemas, string.format("%s: %s fuera de [%s, %s]", d.nombre, tostring(d.valor), tostring(d.rango.min), tostring(d.rango.max)))
			end
		end
		if d.proposito == "" or d.nota == "" then
			table.insert(problemas, d.nombre .. ": falta propósito o nota")
		end
	end
	return problemas
end

return Config
