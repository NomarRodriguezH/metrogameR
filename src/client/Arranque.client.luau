--!strict
-- Arranque del cliente. En la Fase 00 solo confirma que el cliente carga los módulos compartidos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)

print(string.format("[metrogame] cliente OK · %.2f m/stud", Config.v.MetrosPorStud))
