--!strict
-- Arranque del servidor. En la Fase 00 solo valida la configuración y genera la escena de prueba.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)

local problemas = Config.validar()
if #problemas > 0 then
	for _, p in problemas do
		warn("[Config] " .. p)
	end
	error("Config inválida; revisa los avisos")
end
print("[metrogame] Config.validar OK · arnés OK")

if Config.v.GenerarEscenaPrueba then
	local GeneradorPrueba = require(script.Parent.Generacion.GeneradorPrueba)
	GeneradorPrueba.generar(workspace)
	print("[metrogame] Escena de prueba de la Fase 00 generada")
end
