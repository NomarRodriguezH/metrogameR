--!strict
-- Tráfico en gris del lado del cliente (Fase 03 §3.6; vista-ciudad §4.1, versión mínima).
-- Reserva fija de CantidadTraficoVisible cajas; cada RefrescoTraficoSegundos se asignan a los
-- vehículos más cercanos (radio RadioTraficoStuds) y cada cuadro se mueven en lote.
-- Las vialidades salen de MapeoCiudad con la escala y la hipótesis activas (EstadoServicio).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local MapeoCiudad = require(Compartido:WaitForChild("MapeoCiudad"))
local Red = require(Compartido:WaitForChild("Red"))
local Trafico = require(Compartido:WaitForChild("Trafico"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local estado = red:WaitForChild("EstadoServicio")

local mps = Config.v.MetrosPorStud
local tam = Trafico.TAMANO_METROS / mps
local COLORES = {
    Color3.fromRGB(200, 60, 60),
    Color3.fromRGB(60, 90, 190),
    Color3.fromRGB(230, 230, 230),
    Color3.fromRGB(40, 40, 40),
    Color3.fromRGB(235, 120, 170),
    Color3.fromRGB(70, 140, 90),
}

local carpeta = Instance.new("Folder")
carpeta.Name = "TraficoCliente"
carpeta.Parent = workspace

local reserva: { BasePart } = {}
for i = 1, Config.v.CantidadTraficoVisible do
    local p = Instance.new("Part")
    p.Name = "Vehiculo"
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Size = Vector3.new(tam.X, tam.Y, tam.Z)
    p.CFrame = CFrame.new(0, -5000, 0)
    p.Color = COLORES[(i % #COLORES) + 1]
    p.Parent = carpeta
    reserva[i] = p
end

local carriles: { Trafico.Carril } = {}
local asignados: { { carril: number, k: number } } = {}

local function reconstruir()
    local F = estado:GetAttribute("EscalaActiva")
    local hip = estado:GetAttribute("HipotesisActiva") or Config.v.HipotesisCiudad
    if type(F) ~= "number" then
        return
    end
    local mapeo = MapeoCiudad.nuevo(F, hip)
    carriles = Trafico.carriles(mapeo:vialidades())
    asignados = {}
end

reconstruir()
estado:GetAttributeChangedSignal("EscalaActiva"):Connect(reconstruir)
estado:GetAttributeChangedSignal("HipotesisActiva"):Connect(reconstruir)

local espera = 0
RunService.Heartbeat:Connect(function(dt: number)
    -- Fase 10: con lluvia el tráfico va más lento (EstadoCliente.tiempoTrafico avanza con el
    -- factor); sin EventosCliente, la hora del servidor.
    local t = if EstadoCliente.tiempoTrafico > 0
        then EstadoCliente.tiempoTrafico
        else workspace:GetServerTimeNow()
    espera -= dt
    if espera <= 0 then
        espera = Config.v.RefrescoTraficoSegundos
        local camara = workspace.CurrentCamera
        local centro = if camara then camara.CFrame.Position else Vector3.zero
        local personaje = jugador.Character
        if personaje then
            centro = personaje:GetPivot().Position
        end
        asignados = {}
        for i, v in Trafico.cercanos(carriles, centro, Config.v.RadioTraficoStuds, #reserva, t) do
            asignados[i] = { carril = v.carril, k = v.k }
        end
    end
    local partes, cframes = {}, {}
    for i, p in reserva do
        local a = asignados[i]
        table.insert(partes, p)
        if a and carriles[a.carril] then
            table.insert(cframes, Trafico.vehiculo(carriles[a.carril], a.k, t))
        else
            table.insert(cframes, CFrame.new(0, -5000, 0))
        end
    end
    workspace:BulkMoveTo(partes, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end)
