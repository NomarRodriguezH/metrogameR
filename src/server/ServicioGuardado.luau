--!strict
-- Guardado del jugador con ProfileStore (Paquetes/ProfileStore, Apache 2.0) y el esquema
-- Guardado.v1 (Fase 07 §3.8). En Studio sin acceso a la API de DataStore, ProfileStore usa su
-- almacén simulado. La lógica de sesión vive en SesionGuardado (probada en N1).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Guardado = require(Compartido.Guardado)
local SesionGuardado = require(Compartido.SesionGuardado)
local Textos = require(Compartido.Textos)

local ProfileStore = require(ServerScriptService.Paquetes.ProfileStore) :: any

local ServicioGuardado = {}

function ServicioGuardado.nuevo(): any
    local almacen = ProfileStore.New("MetroCDMX_Guardado_v1", Guardado.plantilla())
    local sesion = SesionGuardado.nuevo(
        almacen,
        function(jugador)
            return jugador.Parent == Players
        end,
        Textos.pasajeroUI.sesionDuplicada,
        {
            textoNoDisponible = Textos.pasajeroUI.guardadoNoDisponible,
            reintentos = Config.v.ReintentosGuardado,
            esperar = function(segundos)
                task.wait(segundos)
            end,
        }
    )
    -- Fase 18: al cerrar el servidor, todas las sesiones guardan y liberan su candado.
    -- (ProfileStore también espera a sus sesiones al cerrar; esto lo hace explícito.)
    game:BindToClose(function()
        sesion:liberarTodos()
    end)
    return sesion
end

return ServicioGuardado
