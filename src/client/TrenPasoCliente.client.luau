--!strict
-- Dibujo del tren de paso de la Línea 4 en Jamaica (Fase 13). El estado sale de TrenPaso con la
-- hora del servidor y el origen que fija ServicioTrenPaso; solo se dibuja con el jugador cerca.
-- Librea provisional (H-03): carrocería gris del modelo base con frentes cian de la Línea 4.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local DatosRed = require(Compartido:WaitForChild("DatosRed"))
local GeometriaRebanada = require(Compartido:WaitForChild("GeometriaRebanada"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local Red = require(Compartido:WaitForChild("Red"))
local TrenPaso = require(Compartido:WaitForChild("TrenPaso"))

local estado = Red.obtener(ReplicatedStorage):WaitForChild("EstadoServicio")
local jugador = Players.LocalPlayer
local DISTANCIA_DIBUJO = 2500 -- studs
local LEJOS = CFrame.new(0, -5000, 0)
local CIAN = Color3.fromHex(DatosRed.Lineas["4"].color_hex)
local FRENTE_BASE = Color3.fromRGB(120, 60, 120)

local plan: TrenPaso.Plan? = nil
local tren: ModeloTren.Tren? = nil

local function reconstruir()
    local F = estado:GetAttribute("EscalaActiva")
    if type(F) ~= "number" then
        return
    end
    local e = TrenPaso.ESCENA
    local geo = GeometriaRebanada.tramoCorto(F, e.linea, e.estacion, e.mitadMetros, e.carros)
    plan = TrenPaso.plan(geo, e.linea, e.estacion, e.carros)
    if tren then
        tren.modelo:Destroy()
    end
    local nuevo = ModeloTren.nuevo("TrenPasoL4", e.carros)
    for _, p in nuevo.partes do
        if p.Color == FRENTE_BASE then
            p.Color = CIAN
        end
        p.CFrame = LEJOS
    end
    nuevo.modelo.Parent = workspace
    tren = nuevo
end
reconstruir()
estado:GetAttributeChangedSignal("EscalaActiva"):Connect(reconstruir)

local oculto = true
RunService.Heartbeat:Connect(function()
    local p, t = plan, tren
    local origen = estado:GetAttribute("TrenPasoOrigen")
    if not p or not t or type(origen) ~= "number" then
        return
    end
    local personaje = jugador.Character
    local camara = workspace.CurrentCamera
    local centro = if personaje
        then personaje:GetPivot().Position
        elseif camara then camara.CFrame.Position
        else Vector3.zero
    local e = TrenPaso.estado(p, workspace:GetServerTimeNow() - origen)
    local cerca = (p.traza:posicion(p.dE, 0) - centro).Magnitude < DISTANCIA_DIBUJO
    if not e.visible or not cerca then
        if not oculto then
            oculto = true
            local partes, marcos = {}, {}
            for _, x in t.partes do
                table.insert(partes, x)
                table.insert(marcos, LEJOS)
            end
            workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
        end
        return
    end
    oculto = false
    -- Andenes laterales: las puertas abren a la derecha del sentido de marcha.
    local izq = if e.lado == "izquierda" then e.apertura else 0
    local der = if e.lado == "derecha" then e.apertura else 0
    local partes, marcos = ModeloTren.cframes(t, TrenPaso.marcos(p, e), izq, der)
    workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
end)
