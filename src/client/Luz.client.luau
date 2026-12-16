--!strict
-- Luz del día (Fase 05 §3.4): Lighting.ClockTime desde el reloj replicado (interpolado con su
-- ritmo), atmósfera por franja (PreajustesAtmosfera) con transición suave, y luminarias de las
-- estaciones encendidas de noche.
-- Fase 12: aire limpio tras la lluvia, cielo de respaldo por zona y hora (Sky con las imágenes
-- subidas en Studio, si están en Config.CielosRespaldo) y ventanas de la ciudad encendidas de
-- noche (SurfaceAppearance «Ventanas» con máscara emisiva, agregada en Studio).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local CiudadLuz = require(Compartido:WaitForChild("CiudadLuz"))
local Config = require(Compartido:WaitForChild("Config"))
local Red = require(Compartido:WaitForChild("Red"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local red = Red.obtener(ReplicatedStorage)
local estado = red:WaitForChild("EstadoServicio")

local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosfera.Parent = Lighting
-- Fase 10: nubes de tormenta (en Terrain), sin cobertura fuera de la lluvia.
local nubes = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
nubes.Cover = 0
nubes.Parent = workspace.Terrain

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

-- Fase 12: ventanas (SurfaceAppearance «Ventanas») registradas al aparecer.
local ventanas: { Instance } = {}
local function registrar(x: Instance)
    if x:IsA("SurfaceAppearance") and x.Name == "Ventanas" then
        table.insert(ventanas, x)
    end
end
for _, x in workspace:GetDescendants() do
    registrar(x)
end
workspace.DescendantAdded:Connect(registrar)

local cielo: Sky? = nil
local cieloActual = ""
local intensidadVentanas = -1
local llovio, finLluvia = false, nil :: number?
local espera = 0

local function actualizarCiudad(hora: number)
    -- Cielo de respaldo de la zona (vista-ciudad §6.3): solo si sus imágenes ya se subieron.
    local camara = workspace.CurrentCamera
    local p = if camara then camara.CFrame.Position else Vector3.zero
    local familia = CiudadLuz.familia(hora)
    local base = CiudadLuz.variante(familia, p.X, p.Z)
    local clave = familia .. ":" .. tostring(base)
    if clave ~= cieloActual then
        cieloActual = clave
        local caras = CiudadLuz.caras(familia, base)
        if caras then
            local sky = cielo or Instance.new("Sky")
            sky.Name = "CieloCiudad"
            sky.SkyboxFt, sky.SkyboxBk = caras.Ft, caras.Bk
            sky.SkyboxLf, sky.SkyboxRt = caras.Lf, caras.Rt
            sky.SkyboxUp, sky.SkyboxDn = caras.Up, caras.Dn
            sky.SkyboxOrientation = Vector3.new(0, Config.v.OrientacionCieloGrados, 0)
            sky.Parent = Lighting
            cielo = sky
        end
    end
    -- Ventanas encendidas de noche.
    local intensidad = CiudadLuz.ventanas(hora)
    if math.abs(intensidad - intensidadVentanas) > 0.02 then
        intensidadVentanas = intensidad
        for i = #ventanas, 1, -1 do
            local sa = ventanas[i]
            if sa.Parent then
                pcall(function()
                    (sa :: any).EmissiveStrength = intensidad
                end)
            else
                table.remove(ventanas, i)
            end
        end
    end
end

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
    -- Fase 10: con lluvia se mezcla la atmósfera de tormenta (EstadoCliente.lluvia, 0–1).
    local l = EstadoCliente.lluvia
    local tormenta = Config.v.PreajusteTormenta
    -- Fase 12: tras la lluvia, aire limpio (menos densidad y bruma) que vuelve poco a poco.
    if l > 0.05 then
        llovio, finLluvia = true, nil
    elseif llovio and not finLluvia then
        finLluvia = os.clock()
    end
    local limpio = CiudadLuz.aireLimpio(if finLluvia then os.clock() - finLluvia else nil)
    local densidad = (preajuste.densidad + (tormenta.densidad - preajuste.densidad) * l) * limpio
    local bruma = (preajuste.bruma + (tormenta.bruma - preajuste.bruma) * l) * limpio
    local brillo = preajuste.brillo + (tormenta.brillo - preajuste.brillo) * l
    local color = mezclar(Color3.fromHex(preajuste.color), Color3.fromHex(tormenta.color), l)
    local ambiente = mezclar(Color3.fromHex(preajuste.ambiente), Color3.fromHex(tormenta.ambiente), l)
    atmosfera.Density += (densidad - atmosfera.Density) * k
    atmosfera.Haze += (bruma - atmosfera.Haze) * k
    atmosfera.Color = mezclar(atmosfera.Color, color, k)
    Lighting.Brightness += (brillo - Lighting.Brightness) * k
    Lighting.OutdoorAmbient = mezclar(Lighting.OutdoorAmbient, ambiente, k)
    nubes.Cover = tormenta.nubes * l
    nubes.Density = 0.3 + 0.5 * l

    espera -= dt
    if espera <= 0 then
        espera = 2
        actualizarCiudad(hora)
    end

    local esNoche = hora < 6.4 or hora >= 19.2
    if esNoche ~= noche then
        noche = esNoche
        luminarias(noche)
    end
end)
