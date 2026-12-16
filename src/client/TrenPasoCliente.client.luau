--!strict
-- Dibujo de los trenes de paso de las escenas de arquetipo (Fase 13: Jamaica L4; Fase 14:
-- Auditorio L7). El estado sale de TrenPaso con la hora del servidor y el origen que fija
-- ServicioTrenPaso; cada tren se dibuja solo con el jugador cerca. Librea provisional (H-03).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local GeometriaRebanada = require(Compartido:WaitForChild("GeometriaRebanada"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local Red = require(Compartido:WaitForChild("Red"))
local TrenPaso = require(Compartido:WaitForChild("TrenPaso"))

local estado = Red.obtener(ReplicatedStorage):WaitForChild("EstadoServicio")
local jugador = Players.LocalPlayer
local DISTANCIA_DIBUJO = 2500 -- studs
local LEJOS = CFrame.new(0, -5000, 0)
local FRENTE_BASE = Color3.fromRGB(120, 60, 120)
local CAJA_BASE = Color3.fromRGB(165, 168, 172)

type Activo = { plan: TrenPaso.Plan, tren: ModeloTren.Tren, oculto: boolean }
local activos: { [string]: Activo } = {}

local function reconstruir()
    local F = estado:GetAttribute("EscalaActiva")
    if type(F) ~= "number" then
        return
    end
    for _, a in activos do
        a.tren.modelo:Destroy()
    end
    activos = {}
    for clave, e in TrenPaso.ESCENAS do
        local geo = GeometriaRebanada.tramoCorto(F, e.linea, e.estacion, e.mitadMetros, e.carros)
        local tren = ModeloTren.nuevo("TrenPaso" .. clave, e.carros)
        for _, p in tren.partes do
            if p.Color == FRENTE_BASE then
                p.Color = Color3.fromHex(e.frente)
            elseif e.carroceria and p.Color == CAJA_BASE then
                p.Color = Color3.fromHex(e.carroceria)
            end
            p.CFrame = LEJOS
        end
        tren.modelo.Parent = workspace
        activos[clave] =
            { plan = TrenPaso.plan(geo, e.linea, e.estacion, e.carros), tren = tren, oculto = true }
    end
end
reconstruir()
estado:GetAttributeChangedSignal("EscalaActiva"):Connect(reconstruir)

RunService.Heartbeat:Connect(function()
    local personaje = jugador.Character
    local camara = workspace.CurrentCamera
    local centro = if personaje
        then personaje:GetPivot().Position
        elseif camara then camara.CFrame.Position
        else Vector3.zero
    for clave, a in activos do
        local origen = estado:GetAttribute("TrenPasoOrigen_" .. clave)
        if type(origen) ~= "number" then
            continue
        end
        local p, t = a.plan, a.tren
        local e = TrenPaso.estado(p, workspace:GetServerTimeNow() - origen)
        local cerca = (p.traza:posicion(p.dE, 0) - centro).Magnitude < DISTANCIA_DIBUJO
        if not e.visible or not cerca then
            if not a.oculto then
                a.oculto = true
                local partes, marcos = {}, {}
                for _, x in t.partes do
                    table.insert(partes, x)
                    table.insert(marcos, LEJOS)
                end
                workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
            end
            continue
        end
        a.oculto = false
        -- Andenes laterales: las puertas abren a la derecha del sentido de marcha.
        local izq = if e.lado == "izquierda" then e.apertura else 0
        local der = if e.lado == "derecha" then e.apertura else 0
        local partes, marcos = ModeloTren.cframes(t, TrenPaso.marcos(p, e), izq, der)
        workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
    end
end)
