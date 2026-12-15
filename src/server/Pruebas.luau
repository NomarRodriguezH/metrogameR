--!strict
-- Menú de pruebas del lado del servidor (Fase 02 §3.13). Solo en Studio o para la lista de
-- Config.AdministradoresPrueba. Acciones: cambiar la escala candidata, ir a una estación y
-- registrar una medición (al Output y como atributo para la evidencia).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local Red = require(Compartido.Red)
local Textos = require(Compartido.Textos)
local Traza = require(Compartido.Traza)

local Pruebas = {}

local function autorizado(jugador: Player): boolean
    return RunService:IsStudio() or table.find(Config.v.AdministradoresPrueba, jugador.UserId) ~= nil
end

local function irEstacion(jugador: Player, id: string)
    local e = DatosRed.Estaciones[id]
    if not e or not jugador.Character then
        return
    end
    local tr = Traza.nuevo(e.linea)
    local pos = tr:posicion(tr:estacion(id).d) + Vector3.new(0, 12, 0)
    jugador.Character:PivotTo(CFrame.new(pos))
end

function Pruebas.iniciar(red: Instance, eventoJuego: RemoteEvent)
    local intencion = red:WaitForChild("Intencion") :: RemoteEvent
    local estado = red:WaitForChild("EstadoServicio")
    intencion.OnServerEvent:Connect(function(jugador: Player, datos: any)
        local ok, motivo = Red.validar(datos)
        if not ok or datos.tipo ~= "pruebas" then
            if not ok then
                warn("[Pruebas] intención rechazada de " .. jugador.Name .. ": " .. tostring(motivo))
            end
            return
        end
        if not autorizado(jugador) then
            warn("[Pruebas] " .. jugador.Name .. " no está autorizado")
            return
        end
        if datos.accion == "cambiarEscala" then
            local candidatas = Config.v.EscalasCandidatas
            local i = table.find(candidatas, Escala.factor()) or 1
            local f = candidatas[(i % #candidatas) + 1]
            Escala.fijarCandidata(f)
            estado:SetAttribute("EscalaActiva", f)
            eventoJuego:FireAllClients({
                tipo = "aviso",
                texto = Textos.f(Textos.pruebas.escalaActiva, { factor = f }),
            })
        elseif datos.accion == "irEstacion" then
            irEstacion(jugador, datos.estacion)
        elseif datos.accion == "registrarMedicion" then
            local medicion = {
                t = os.time(),
                jugador = jugador.UserId,
                escala = Escala.factor(),
                posicion = if jugador.Character then tostring(jugador.Character:GetPivot().Position) else nil,
                descripcion = datos.descripcion,
            }
            local texto = HttpService:JSONEncode(medicion)
            print("[MEDICION] " .. texto)
            eventoJuego:FireClient(jugador, {
                tipo = "aviso",
                texto = Textos.f(
                    Textos.pruebas.medicionRegistrada,
                    { descripcion = datos.descripcion or "posición" }
                ),
            })
        end
    end)
    Players.PlayerAdded:Connect(function(jugador)
        if autorizado(jugador) then
            jugador:SetAttribute("PuedeProbar", true)
        end
    end)
    for _, jugador in Players:GetPlayers() do
        if autorizado(jugador) then
            jugador:SetAttribute("PuedeProbar", true)
        end
    end
end

return Pruebas
