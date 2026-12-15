--!strict
-- Luz del día (Fase 05 §3.4): Lighting.ClockTime desde el reloj replicado (interpolado con su
-- ritmo), atmósfera por franja (PreajustesAtmosfera) con transición suave, y luminarias de las
-- estaciones encendidas de noche.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local Red = require(Compartido:WaitForChild("Red"))

local red = Red.obtener(ReplicatedStorage)
local estado = red:WaitForChild("EstadoServicio")

local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosfera.Parent = Lighting

local minutos = estado:GetAttribute("Reloj") or Config.v.HoraInicioServidor * 60
local ultimoServidor = minutos
estado:GetAttributeChangedSignal("Reloj"):Connect(function()
    local m = estado:GetAttribute("Reloj")
    if type(m) == "number" then
        ultimoServidor = m
    end
end)

local function mezclar(a: Color3, b: Color3, k: number): Color3
    return a:Lerp(b, k)
end

local noche = false
local function luminarias(encender: boolean)
    for _, x in workspace:GetDescendants() do
        if x.Name == "Luminaria" and x:IsA("BasePart") then
            x.Material = if encender then Enum.Material.Neon else Enum.Material.SmoothPlastic
            x.Color = if encender then Color3.fromRGB(255, 240, 215) else Color3.fromRGB(120, 120, 118)
            local foco = x:FindFirstChildOfClass("PointLight")
            if foco then
                foco.Enabled = encender
            end
        end
    end
end
workspace.DescendantAdded:Connect(function(x)
    if noche and x.Name == "PointLight" and x.Parent and x.Parent.Name == "Luminaria" then
        luminarias(true)
    end
end)

RunService.RenderStepped:Connect(function(dt: number)
    local ritmo = estado:GetAttribute("RelojRitmo")
    if type(ritmo) ~= "number" then
        ritmo = 0
    end
    minutos = (minutos + dt * ritmo) % (24 * 60)
    -- Corrección suave hacia el servidor (por la vuelta de medianoche se toma el camino corto).
    local diferencia = ((ultimoServidor - minutos + 720) % 1440) - 720
    minutos = (minutos + diferencia * math.min(1, dt)) % 1440
    local hora = minutos / 60
    Lighting.ClockTime = hora

    local franja = estado:GetAttribute("Franja")
    local preajuste = Config.v.PreajustesAtmosfera[franja] or Config.v.PreajustesAtmosfera.valle
    local k = math.min(1, dt / 5)
    atmosfera.Density += (preajuste.densidad - atmosfera.Density) * k
    atmosfera.Haze += (preajuste.bruma - atmosfera.Haze) * k
    atmosfera.Color = mezclar(atmosfera.Color, Color3.fromHex(preajuste.color), k)
    Lighting.Brightness += (preajuste.brillo - Lighting.Brightness) * k
    Lighting.OutdoorAmbient = mezclar(Lighting.OutdoorAmbient, Color3.fromHex(preajuste.ambiente), k)

    local esNoche = hora < 6.4 or hora >= 19.2
    if esNoche ~= noche then
        noche = esNoche
        luminarias(noche)
    end
end)
