-- Script de pruebas N5 (Luau Execution): corre en un servidor real sin clientes ni física.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local problemas = Config.validar()
assert(#problemas == 0, table.concat(problemas, "; "))
return "N5 OK: Config válida en el motor real"
