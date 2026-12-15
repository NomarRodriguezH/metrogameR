--!strict
-- Arranque del servidor (Fase 02): valida Config y datos, crea los canales de red, genera los
-- marcadores y activa el menú de pruebas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local Red = require(Compartido.Red)

local problemas = Config.validar()
if #problemas > 0 then
    for _, p in problemas do
        warn("[Config] " .. p)
    end
    error("Config inválida; revisa los avisos")
end
print("[metrogame] Config.validar OK · DatosRed " .. DatosRed.Meta.hashDatos)

local inviables = Escala.tramosInviables(DatosRed.Tramos)
if #inviables > 0 then
    warn(
        string.format(
            "[Escala] F = %s deja %d tramos inviables: %s",
            tostring(Escala.factor()),
            #inviables,
            table.concat(inviables, ", ")
        )
    )
end

local red = Red.crear(ReplicatedStorage)
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent

if Config.v.GenerarEscenaPrueba then
    require(script.Parent.Generacion.GeneradorPrueba).generar(workspace)
end

if Config.v.GenerarMarcadores then
    local Marcadores = require(script.Parent.Generacion.Marcadores)
    local actual = Marcadores.generar(workspace)
    print("[metrogame] Marcadores generados con F = " .. tostring(Escala.factor()))
    Escala.cambio(function(f)
        actual:Destroy()
        actual = Marcadores.generar(workspace)
        print("[metrogame] Marcadores regenerados con F = " .. tostring(f))
    end)
end

require(script.Parent.Pruebas).iniciar(red, eventoJuego)
