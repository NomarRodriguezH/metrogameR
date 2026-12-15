--!strict
-- Dibujo del tren simple en el cliente (Fase 03 §3.4; anticipo de H-14).
-- - Recibe el estado compacto por EstadoTrenes, extrapola d con v y corrige suavemente.
-- - Coloca los carros cada cuadro con BulkMoveTo (antes de la física: PreSimulation).
-- - Plataforma móvil: si el personaje está parado en un carro, se le aplica el movimiento del
--   carro (delta de CFrame) en el mismo cuadro, así no resbala al acelerar ni al frenar.
-- - Portal de retorno (H-16): si el jugador va a bordo cuando el tren se oculta, fundido a negro
--   con el texto de H-38; al reaparecer, el personaje vuelve en el mismo lugar del carro.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local CinematicaSimple = require(Compartido:WaitForChild("CinematicaSimple"))
local Config = require(Compartido:WaitForChild("Config"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))
local Traza = require(Compartido:WaitForChild("Traza"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local canal = red:WaitForChild("EstadoTrenes") :: UnreliableRemoteEvent

type Local = {
    tren: ModeloTren.Tren,
    d: number,
    v: number,
    s: number,
    via: number,
    cruce: boolean,
    oculto: boolean,
    marcha: boolean,
    servidor: { d: number, v: number, s: number, t: number }?,
    marcos: { CFrame }?,
}

local carpeta = Instance.new("Folder")
carpeta.Name = "TrenesCliente"
carpeta.Parent = workspace

local F: number? = nil
local ruta: CinematicaSimple.Ruta? = nil
local trenes: { [string]: Local } = {}

-- A bordo: carro y su último marco, para aplicar el delta.
local aBordo: { tren: string, carro: number }? = nil

-- Pantalla negra del portal.
local gui = Instance.new("ScreenGui")
gui.Name = "PortalRetorno"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
local negro = Instance.new("Frame")
negro.Size = UDim2.fromScale(1, 1)
negro.BackgroundColor3 = Color3.new(0, 0, 0)
negro.BackgroundTransparency = 1
negro.Parent = gui
local texto = Instance.new("TextLabel")
texto.Size = UDim2.new(1, 0, 0, 60)
texto.Position = UDim2.fromScale(0, 0.45)
texto.BackgroundTransparency = 1
texto.TextColor3 = Color3.new(1, 1, 1)
texto.TextScaled = true
texto.TextTransparency = 1
texto.Text = Textos.resoluciones.portalPasajero
texto.Parent = negro
gui.Parent = jugador:WaitForChild("PlayerGui")

local function limpiar()
    for _, t in trenes do
        t.tren.modelo:Destroy()
    end
    trenes = {}
    aBordo = nil
end

canal.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" or type(datos.trenes) ~= "table" then
        return
    end
    if datos.F ~= F then
        limpiar()
        F = datos.F
        ruta = CinematicaSimple.ruta(Traza.nuevo("A", datos.F))
    end
    for _, e in datos.trenes do
        local t = trenes[e.id]
        if not t then
            local tren = ModeloTren.nuevo("Tren_" .. e.id)
            tren.modelo.Parent = carpeta
            t = {
                tren = tren,
                d = e.d,
                v = e.v,
                s = e.s,
                via = e.via,
                cruce = e.cruce,
                oculto = e.oculto,
                marcha = e.marcha,
            }
            trenes[e.id] = t
        end
        local loc = t :: Local
        -- Al reaparecer o cambiar de vía se salta directo al estado del servidor.
        if loc.oculto ~= e.oculto or loc.via ~= e.via then
            loc.d = e.d
        end
        loc.v, loc.s, loc.via, loc.cruce, loc.oculto, loc.marcha =
            e.v, e.s, e.via, e.cruce, e.oculto, e.marcha
        loc.servidor = { d = e.d, v = e.v, s = e.s, t = datos.t }
    end
end)

local function carroBajo(raiz: BasePart): (string?, number?)
    local filtro = RaycastParams.new()
    filtro.FilterType = Enum.RaycastFilterType.Include
    filtro.FilterDescendantsInstances = { carpeta }
    local r = workspace:Raycast(raiz.Position, Vector3.new(0, -8, 0), filtro)
    if not r then
        return nil, nil
    end
    local carro = r.Instance.Parent
    local tren = carro and carro.Parent
    if not (carro and tren) then
        return nil, nil
    end
    local id = string.match(tren.Name, "^Tren_(.+)$")
    local k = tonumber(string.match(carro.Name, "^Carro_(%d+)$"))
    return id, k
end

local suavizado = Config.v.SuavizadoCorreccionSegundos
local fundido = 0

RunService.PreSimulation:Connect(function(dt: number)
    local r = ruta
    if not r then
        return
    end
    local personaje = jugador.Character
    local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
    local ahora = workspace:GetServerTimeNow()
    local ocultoABordo = false
    for id, t in trenes do
        -- Extrapolación con la cinemática y corrección suave hacia el servidor.
        if t.servidor and not t.oculto then
            local srv = t.servidor
            local objetivo = srv.d + srv.s * srv.v * math.max(0, ahora - srv.t)
            t.d += t.s * t.v * dt
            t.d += (objetivo - t.d) * math.min(1, dt / suavizado)
        end
        local anteriores = t.marcos
        local marcos = CinematicaSimple.marcos(r, { d = t.d, via = t.via, cruce = t.cruce })
        if t.oculto then
            -- El tren está fuera de la rebanada: se esconde bajo el suelo.
            for k, cf in marcos do
                marcos[k] = cf - Vector3.new(0, 2000, 0)
            end
        end
        local partes, cframes = ModeloTren.cframes(t.tren, marcos)
        workspace:BulkMoveTo(partes, cframes, Enum.BulkMoveMode.FireCFrameChanged)
        ModeloTren.puertas(t.tren, t.marcha)
        -- Plataforma móvil del personaje.
        if raiz and aBordo and aBordo.tren == id and anteriores then
            local k = aBordo.carro
            if t.oculto then
                ocultoABordo = true
                raiz.Anchored = true
            else
                local delta = marcos[k] * anteriores[k]:Inverse()
                raiz.CFrame = delta * raiz.CFrame
                raiz.Anchored = false
            end
        end
        if not t.oculto or not anteriores then
            t.marcos = marcos
        end
    end
    -- ¿En qué carro está parado ahora?
    if raiz and not ocultoABordo then
        local id, k = carroBajo(raiz)
        aBordo = if id and k then { tren = id, carro = k } else nil
    end
    -- Fundido del portal.
    local objetivoFundido = if ocultoABordo then 1 else 0
    fundido += (objetivoFundido - fundido) * math.min(1, dt * 3)
    negro.BackgroundTransparency = 1 - fundido
    texto.TextTransparency = 1 - fundido
end)

jugador.CharacterAdded:Connect(function()
    aBordo = nil
end)
