--!strict
-- Personas de la calle (fase-12 §3.4; vista-ciudad §4.2). Solo en el cliente, sin red: las
-- posiciones salen de PersonasCalle como función de la hora del servidor, así que todos los
-- clientes ven lo mismo sin mandar nada.
-- Reserva de CantidadPersonasVisibles: cerca, el modelo de persona (importado o una caja con
-- sus medidas); más allá de DistanciaImpostorPersonasStuds, una silueta de una sola pieza. Con
-- lluvia caminan más rápido y llevan paraguas. Solo con F = 2 e hipótesis A (las mallas de la
-- Fase 11); con otra escala no hay rutas peatonales y la reserva queda guardada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local CiudadMallas = require(Compartido:WaitForChild("CiudadMallas"))
local Config = require(Compartido:WaitForChild("Config"))
local DatosCarriles = require(Compartido:WaitForChild("DatosCarriles"))
local PersonasCalle = require(Compartido:WaitForChild("PersonasCalle"))
local Red = require(Compartido:WaitForChild("Red"))
local TraficoCalle = require(Compartido:WaitForChild("TraficoCalle"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local estado = Red.obtener(ReplicatedStorage):WaitForChild("EstadoServicio")
local mps = Config.v.MetrosPorStud
local LEJOS = CFrame.new(0, -5000, 0)
local medidas = DatosCarriles.Vehiculos.persona
local ROPA = {
    Color3.fromRGB(40, 55, 90),
    Color3.fromRGB(120, 30, 40),
    Color3.fromRGB(60, 60, 64),
    Color3.fromRGB(200, 190, 170),
    Color3.fromRGB(70, 110, 70),
    Color3.fromRGB(230, 120, 40),
}

local carpeta = Instance.new("Folder")
carpeta.Name = "PersonasCliente"
carpeta.Parent = workspace

local function decorado(p: BasePart, nombre: string)
    p.Name = nombre
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.CFrame = LEJOS
    p.Parent = carpeta
end

local fuente = ReplicatedStorage:FindFirstChild("VehiculosImportados")
local importada = fuente and fuente:FindFirstChild("vehiculo__persona", true)
local cuerpos: { BasePart } = {}
local siluetas: { BasePart } = {}
local paraguas: { BasePart } = {}
for i = 1, Config.v.CantidadPersonasVisibles do
    local c: BasePart
    if importada and importada:IsA("BasePart") then
        c = importada:Clone()
        c.Size = Vector3.new(medidas.largo, medidas.alto, medidas.ancho)
    else
        local caja = Instance.new("Part")
        caja.Material = Enum.Material.SmoothPlastic
        caja.Size = Vector3.new(medidas.largo, medidas.alto, medidas.ancho)
        c = caja
    end
    c.Color = ROPA[(i % #ROPA) + 1]
    decorado(c, "Persona")
    cuerpos[i] = c
    local s = Instance.new("Part")
    s.Material = Enum.Material.SmoothPlastic
    s.Size = Vector3.new(0.5 / mps, 1.7 / mps, 0.5 / mps)
    s.Color = c.Color:Lerp(Color3.new(0.2, 0.2, 0.22), 0.4)
    decorado(s, "Silueta")
    siluetas[i] = s
    local u = Instance.new("Part")
    u.Shape = Enum.PartType.Cylinder
    u.Material = Enum.Material.SmoothPlastic
    u.Size = Vector3.new(0.05 / mps, 1.0 / mps, 1.0 / mps)
    u.Color = if i % 3 == 0 then Color3.fromRGB(150, 30, 40) else Color3.fromRGB(25, 25, 30)
    decorado(u, "Paraguas")
    paraguas[i] = u
end

local activo = false
local rutas, filas, cruces = {}, {}, {}
local asignadas: { PersonasCalle.Persona } = {}

local function reconstruir()
    local F = estado:GetAttribute("EscalaActiva")
    local hip = estado:GetAttribute("HipotesisActiva") or Config.v.HipotesisCiudad
    activo = type(F) == "number" and type(hip) == "string" and CiudadMallas.aplica(F, hip)
    asignadas = {}
    if activo then
        local carriles, c =
            TraficoCalle.preparar({ DatosCarriles.LA, DatosCarriles.L9, DatosCarriles.JAM, DatosCarriles.LB })
        cruces = c
        rutas, filas = PersonasCalle.preparar(
            { DatosCarriles.LA, DatosCarriles.L9, DatosCarriles.JAM, DatosCarriles.LB },
            cruces,
            carriles
        )
    end
end
reconstruir()
estado:GetAttributeChangedSignal("EscalaActiva"):Connect(reconstruir)
estado:GetAttributeChangedSignal("HipotesisActiva"):Connect(reconstruir)

local function centroVista(): Vector3
    local camara = workspace.CurrentCamera
    if camara then
        return camara.CFrame.Position
    end
    local personaje = jugador.Character
    return if personaje then personaje:GetPivot().Position else Vector3.zero
end

local espera, cuadro = 0, 0
RunService.Heartbeat:Connect(function(dt: number)
    if not activo then
        return
    end
    cuadro += 1
    espera -= dt
    local centro = centroVista()
    if espera <= 0 then
        espera = Config.v.RefrescoTraficoSegundos
        local franja = estado:GetAttribute("Franja")
        local nombre = if type(franja) == "string" then franja else nil
        local densidad = Config.v.DensidadPersonasPorFranja[nombre or ""] or 0.5
        local cupo = PersonasCalle.cupo(#cuerpos, nombre)
        asignadas = PersonasCalle.asignar(rutas, filas, centro, Config.v.RadioPersonasStuds, cupo, densidad)
    end
    local t = workspace:GetServerTimeNow()
    local lluvia = EstadoCliente.lluvia
    local factor = 1 + (PersonasCalle.FACTOR_LLUVIA - 1) * math.clamp(lluvia * 2, 0, 1)
    local impostor = Config.v.DistanciaImpostorPersonasStuds
    local lejano = Config.v.DistanciaTraficoLejanoStuds
    local partes, marcos = {}, {}
    for i = 1, #cuerpos do
        local p = asignadas[i]
        if not p then
            if cuerpos[i].CFrame ~= LEJOS or siluetas[i].CFrame ~= LEJOS then
                for _, x in { cuerpos[i], siluetas[i], paraguas[i] } do
                    table.insert(partes, x)
                    table.insert(marcos, LEJOS)
                end
            end
            continue
        end
        local pos, dir = PersonasCalle.pose(p, rutas, filas, cruces, t, factor)
        local d = (pos - centro).Magnitude
        if d > lejano and cuadro % 3 ~= 0 then
            continue
        end
        local mira = CFrame.lookAt(pos, pos + Vector3.new(dir.X, 0, dir.Z))
        if d <= impostor then
            table.insert(partes, cuerpos[i])
            table.insert(marcos, mira * CFrame.new(0, medidas.alto / 2, 0) * CFrame.Angles(0, math.pi / 2, 0))
            table.insert(partes, siluetas[i])
            table.insert(marcos, LEJOS)
            table.insert(partes, paraguas[i])
            if lluvia > 0.2 then
                table.insert(
                    marcos,
                    mira * CFrame.new(0, medidas.alto + 0.3 / mps, 0) * CFrame.Angles(0, 0, math.pi / 2)
                )
            else
                table.insert(marcos, LEJOS)
            end
        else
            table.insert(partes, siluetas[i])
            table.insert(marcos, mira * CFrame.new(0, siluetas[i].Size.Y / 2, 0))
            table.insert(partes, cuerpos[i])
            table.insert(marcos, LEJOS)
            table.insert(partes, paraguas[i])
            table.insert(marcos, LEJOS)
        end
    end
    if #partes > 0 then
        workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
    end
end)
