--!strict
-- Tráfico de fondo del cliente (decorado: no usa red ni servidor; fase-12 §3.3 y §4).
--
-- Con F = 2 e hipótesis A (las de las mallas de la Fase 11): TraficoCalle sobre los carriles de
-- LA y L9 (DatosCarriles), con semáforos, seguimiento, densidad por franja, lluvia (Fase 10) y
-- faros de noche. Los vehículos son los modelos importados (ReplicatedStorage.
-- VehiculosImportados, `vehiculo__<tipo>`) o, si no están, cajas con sus medidas.
-- Con otra escala o hipótesis: el tráfico en gris de la Fase 03 (Trafico sobre MapeoCiudad).
-- Reserva fija de CantidadTraficoVisible; BulkMoveTo cada cuadro para los cercanos y cada 3 para
-- los que están más allá de DistanciaTraficoLejanoStuds.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local CiudadMallas = require(Compartido:WaitForChild("CiudadMallas"))
local Config = require(Compartido:WaitForChild("Config"))
local DatosCarriles = require(Compartido:WaitForChild("DatosCarriles"))
local MapeoCiudad = require(Compartido:WaitForChild("MapeoCiudad"))
local Red = require(Compartido:WaitForChild("Red"))
local Trafico = require(Compartido:WaitForChild("Trafico"))
local TraficoCalle = require(Compartido:WaitForChild("TraficoCalle"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local estado = red:WaitForChild("EstadoServicio")

local mps = Config.v.MetrosPorStud
local LEJOS = CFrame.new(0, -5000, 0)
local COLORES_GRIS = {
    Color3.fromRGB(200, 60, 60),
    Color3.fromRGB(60, 90, 190),
    Color3.fromRGB(230, 230, 230),
    Color3.fromRGB(40, 40, 40),
    Color3.fromRGB(235, 120, 170),
    Color3.fromRGB(70, 140, 90),
}
-- Colores de caja por tipo cuando no hay modelo importado (taxis rosa y blanco, microbuses
-- verdes; vista-ciudad §4.1).
local COLOR_TIPO: { [string]: { Color3 } } = {
    compacto = { Color3.fromRGB(196, 40, 40), Color3.fromRGB(220, 220, 220), Color3.fromRGB(40, 60, 120) },
    sedan = { Color3.fromRGB(150, 150, 155), Color3.fromRGB(30, 30, 32), Color3.fromRGB(235, 235, 235) },
    taxi = { Color3.fromRGB(235, 130, 170) },
    microbus = { Color3.fromRGB(80, 150, 90) },
    autobus = { Color3.fromRGB(210, 210, 210) },
    carga = { Color3.fromRGB(225, 225, 215), Color3.fromRGB(200, 80, 50) },
    moto = { Color3.fromRGB(40, 40, 40) },
}

local carpeta = Instance.new("Folder")
carpeta.Name = "TraficoCliente"
carpeta.Parent = workspace

local function decorado(p: BasePart)
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.CFrame = LEJOS
    p.Parent = carpeta
end

-- Modo: "calle" (Fase 12) o "gris" (Fase 03).
local modo = ""
local reserva: { BasePart } = {}
local faros: { BasePart } = {}
local altos: { number } = {}
local sim: TraficoCalle.Sim? = nil
local carrilesGris: { Trafico.Carril } = {}
local asignados: { { carril: number, k: number } } = {}

local function limpiar()
    carpeta:ClearAllChildren()
    reserva, faros, altos, asignados = {}, {}, {}, {}
    sim = nil
end

local function modeloImportado(tipo: string): BasePart?
    local fuente = ReplicatedStorage:FindFirstChild("VehiculosImportados")
    local x = fuente and fuente:FindFirstChild("vehiculo__" .. tipo, true)
    return if x and x:IsA("BasePart") then x else nil
end

local function iniciarCalle()
    local carriles, cruces =
        TraficoCalle.preparar({ DatosCarriles.LA, DatosCarriles.L9, DatosCarriles.JAM, DatosCarriles.LB })
    local nuevo =
        TraficoCalle.nuevo(carriles, cruces, Config.v.CantidadTraficoVisible, DatosCarriles.Vehiculos, 1)
    for i, veh in nuevo.vehiculos do
        local m = DatosCarriles.Vehiculos[veh.tipo]
        local base = modeloImportado(veh.tipo)
        local p: BasePart
        if base then
            p = base:Clone()
            p.Size = Vector3.new(m.largo, m.alto, m.ancho)
        else
            local caja = Instance.new("Part")
            caja.Material = Enum.Material.SmoothPlastic
            caja.Size = Vector3.new(m.largo, m.alto * 0.85, m.ancho)
            local colores = COLOR_TIPO[veh.tipo] or COLORES_GRIS
            caja.Color = colores[(i % #colores) + 1]
            p = caja
        end
        p.Name = "Vehiculo_" .. veh.tipo
        decorado(p)
        reserva[i] = p
        altos[i] = p.Size.Y
        -- Faros: una tira emisiva al frente, visible solo de noche.
        local f = Instance.new("Part")
        f.Name = "Faros"
        f.Material = Enum.Material.Neon
        f.Color = Color3.fromRGB(255, 244, 214)
        f.Size = Vector3.new(0.2, 0.25 / mps, m.ancho * 0.8)
        f.Transparency = 1
        decorado(f)
        faros[i] = f
    end
    sim = nuevo
end

local function iniciarGris(F: number, hip: string)
    local tam = Trafico.TAMANO_METROS / mps
    for i = 1, Config.v.CantidadTraficoVisible do
        local p = Instance.new("Part")
        p.Name = "Vehiculo"
        p.Material = Enum.Material.SmoothPlastic
        p.Size = Vector3.new(tam.X, tam.Y, tam.Z)
        p.Color = COLORES_GRIS[(i % #COLORES_GRIS) + 1]
        decorado(p)
        reserva[i] = p
    end
    carrilesGris = Trafico.carriles(MapeoCiudad.nuevo(F, hip):vialidades())
end

local function reconstruir()
    local F = estado:GetAttribute("EscalaActiva")
    local hip = estado:GetAttribute("HipotesisActiva") or Config.v.HipotesisCiudad
    if type(F) ~= "number" or type(hip) ~= "string" then
        return
    end
    limpiar()
    if CiudadMallas.aplica(F, hip) then
        modo = "calle"
        iniciarCalle()
    else
        modo = "gris"
        iniciarGris(F, hip)
    end
end

reconstruir()
estado:GetAttributeChangedSignal("EscalaActiva"):Connect(reconstruir)
estado:GetAttributeChangedSignal("HipotesisActiva"):Connect(reconstruir)

local function centroVista(): Vector3
    local personaje = jugador.Character
    if personaje then
        return personaje:GetPivot().Position
    end
    local camara = workspace.CurrentCamera
    return if camara then camara.CFrame.Position else Vector3.zero
end

local function esNoche(): boolean
    local f = estado:GetAttribute("Franja")
    return f == "noche" or f == "cierre" or f == "apertura"
end

local espera = 0
local cuadro = 0
local nocheActual = false

RunService.Heartbeat:Connect(function(dt: number)
    cuadro += 1
    espera -= dt
    if modo == "calle" and sim then
        local s = sim :: TraficoCalle.Sim
        local ahora = workspace:GetServerTimeNow() -- semáforos iguales para todos los clientes
        local centro = centroVista()
        if espera <= 0 then
            espera = Config.v.RefrescoTraficoSegundos
            local franja = estado:GetAttribute("Franja")
            local cupo = TraficoCalle.cupo(#s.vehiculos, if type(franja) == "string" then franja else nil)
            TraficoCalle.poblar(s, centro, Config.v.RadioTraficoStuds, cupo)
            local n = esNoche()
            if n ~= nocheActual then
                nocheActual = n
                for _, f in faros do
                    f.Transparency = if n then 0 else 1
                end
            end
        end
        TraficoCalle.paso(s, math.min(dt, 0.1), ahora, EstadoCliente.factorTrafico)
        local lejano = Config.v.DistanciaTraficoLejanoStuds
        local partes, marcos = {}, {}
        for i, veh in s.vehiculos do
            local p = reserva[i]
            if veh.carril == 0 then
                if p.CFrame ~= LEJOS then
                    table.insert(partes, p)
                    table.insert(marcos, LEJOS)
                    table.insert(partes, faros[i])
                    table.insert(marcos, LEJOS)
                end
            else
                local cf = TraficoCalle.cframe(s, veh, altos[i])
                local cerca = (cf.Position - centro).Magnitude <= lejano
                if cerca or cuadro % 3 == 0 then
                    table.insert(partes, p)
                    table.insert(marcos, cf)
                    if nocheActual then
                        -- +X es el frente del vehículo (modelos de la Fase 11).
                        table.insert(partes, faros[i])
                        table.insert(marcos, cf * CFrame.new(p.Size.X / 2 + 0.1, -altos[i] * 0.15, 0))
                    end
                end
            end
        end
        if #partes > 0 then
            workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
        end
        return
    end

    if modo ~= "gris" then
        return
    end
    -- Fase 10: con lluvia el tráfico va más lento (EstadoCliente.tiempoTrafico avanza con el
    -- factor); sin EventosCliente, la hora del servidor.
    local t = if EstadoCliente.tiempoTrafico > 0
        then EstadoCliente.tiempoTrafico
        else workspace:GetServerTimeNow()
    if espera <= 0 then
        espera = Config.v.RefrescoTraficoSegundos
        asignados = {}
        for i, v in Trafico.cercanos(carrilesGris, centroVista(), Config.v.RadioTraficoStuds, #reserva, t) do
            asignados[i] = { carril = v.carril, k = v.k }
        end
    end
    local partes, cframes = {}, {}
    for i, p in reserva do
        local a = asignados[i]
        table.insert(partes, p)
        if a and carrilesGris[a.carril] then
            table.insert(cframes, Trafico.vehiculo(carrilesGris[a.carril], a.k, t))
        else
            table.insert(cframes, LEJOS)
        end
    end
    workspace:BulkMoveTo(partes, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end)
