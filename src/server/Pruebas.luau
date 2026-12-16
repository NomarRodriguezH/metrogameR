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
    -- Con la escena en gris (Fase 03), al centro del andén; si no, sobre la traza.
    for _, bloque in workspace:GetDescendants() do
        if bloque.Name == "Estacion_" .. id and typeof(bloque:GetAttribute("Centro")) == "Vector3" then
            jugador.Character:PivotTo(CFrame.new(bloque:GetAttribute("Centro") + Vector3.new(0, 4, 0)))
            return
        end
    end
    local tr = Traza.nuevo(e.linea)
    local pos = tr:posicion(tr:estacion(id).d) + Vector3.new(0, 12, 0)
    jugador.Character:PivotTo(CFrame.new(pos))
end

local recorridoMedido: ((jugador: Player) -> ())? = nil
local posJamaica: (() -> any)? = nil
local posAuditorio: (() -> any)? = nil
local posCorredorB: (() -> any)? = nil

-- El arranque conecta aquí la aparición en el corredor B (Fase 15).
function Pruebas.alIrCorredorB(fn: () -> any)
    posCorredorB = fn
end

-- El arranque conecta aquí la aparición en Auditorio (Fase 14).
function Pruebas.alIrAuditorio(fn: () -> any)
    posAuditorio = fn
end

-- El arranque conecta aquí la aparición en Jamaica (Fase 13).
function Pruebas.alIrJamaica(fn: () -> any)
    posJamaica = fn
end

-- El arranque conecta aquí el tren simple (Fase 03).
function Pruebas.alIniciarRecorrido(fn: (jugador: Player) -> ())
    recorridoMedido = fn
end

local acelerar: ((factor: number) -> ())? = nil
local indiceAceleracion = 1

local forzarPico: (() -> ())? = nil
local alternarDBO: (() -> ())? = nil
local activarEvento: ((tipo: string) -> ())? = nil

-- El arranque conecta aquí los eventos de servicio (Fase 10).
function Pruebas.alActivarEvento(fn: (tipo: string) -> ())
    activarEvento = fn
end
local alternarMarcha: (() -> ())? = nil

-- El arranque conecta aquí el DBO y la marcha de seguridad del PCC (Fase 09).
function Pruebas.alAlternarDBO(fn: () -> ())
    alternarDBO = fn
end

function Pruebas.alAlternarMarchaSeguridad(fn: () -> ())
    alternarMarcha = fn
end

-- El arranque conecta aquí la hora pico forzada (Fase 08).
function Pruebas.alForzarPico(fn: () -> ())
    forzarPico = fn
end

-- El arranque conecta aquí el reloj del servicio (Fase 05).
function Pruebas.alAcelerarReloj(fn: (factor: number) -> ())
    acelerar = fn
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
        elseif datos.accion == "cambiarHipotesis" then
            local h = if Escala.hipotesis() == "A" then "B" else "A"
            Escala.fijarHipotesis(h)
            estado:SetAttribute("HipotesisActiva", h)
            eventoJuego:FireAllClients({
                tipo = "aviso",
                texto = Textos.f(Textos.pruebas.hipotesisActiva, { hipotesis = h }),
            })
        elseif datos.accion == "activarLluvia" or datos.accion == "activarObjeto" then
            if activarEvento then
                activarEvento(if datos.accion == "activarLluvia" then "lluvia" else "objeto")
            end
        elseif datos.accion == "alternarDBO" then
            if alternarDBO then
                alternarDBO()
            end
            eventoJuego:FireAllClients({ tipo = "aviso", texto = Textos.pruebas.alternarDBO })
        elseif datos.accion == "alternarMarchaSeguridad" then
            if alternarMarcha then
                alternarMarcha()
            end
            eventoJuego:FireAllClients({ tipo = "aviso", texto = Textos.pruebas.alternarMarchaSeguridad })
        elseif datos.accion == "forzarPico" then
            if forzarPico then
                forzarPico()
            end
            eventoJuego:FireAllClients({ tipo = "aviso", texto = Textos.pruebas.forzarPico })
        elseif datos.accion == "acelerarReloj" then
            local factores = Config.v.AceleracionesReloj
            indiceAceleracion = (indiceAceleracion % #factores) + 1
            local factor = factores[indiceAceleracion]
            if acelerar then
                acelerar(factor)
            end
            eventoJuego:FireAllClients({
                tipo = "aviso",
                texto = Textos.f(Textos.pruebas.acelerarReloj, { factor = factor }),
            })
        elseif datos.accion == "iniciarRecorrido" then
            if recorridoMedido then
                recorridoMedido(jugador)
            end
            irEstacion(jugador, "LA-01")
            eventoJuego:FireClient(jugador, { tipo = "aviso", texto = Textos.pruebas.recorridoIniciado })
        elseif datos.accion == "irEstacion" then
            irEstacion(jugador, datos.estacion)
        elseif datos.accion == "irJamaica" then
            local pos = posJamaica and posJamaica()
            if typeof(pos) == "Vector3" and jugador.Character then
                jugador.Character:PivotTo(CFrame.new(pos))
            end
        elseif datos.accion == "irAuditorio" then
            local pos = posAuditorio and posAuditorio()
            if typeof(pos) == "Vector3" and jugador.Character then
                jugador.Character:PivotTo(CFrame.new(pos))
            end
        elseif datos.accion == "irCorredorB" then
            local pos = posCorredorB and posCorredorB()
            if typeof(pos) == "Vector3" and jugador.Character then
                jugador.Character:PivotTo(CFrame.new(pos))
            end
        elseif datos.accion == "volverPantitlan" then
            irEstacion(jugador, "LA-01")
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
