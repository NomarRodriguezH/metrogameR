--!strict
-- Trenes del lado del cliente (Fase 04 §3.6–3.8, §3.10–3.11; H-14, H-16).
-- - RenderTrenes: decodifica el paquete de EstadoTrenes, reconstruye cada tren (extrapolación y
--   corrección suave) y mueve sus partes con BulkMoveTo en Workspace.TrenesLocales, antes de la
--   física (PreSimulation). Puertas animadas desde los bits del servidor.
-- - ABordo: si el personaje está parado en un piso de carro, aplica el movimiento del carro
--   (plataforma móvil) y publica { tren, coche, offsetLocal } a 10 Hz.
-- - Otros pasajeros: se dibujan relativos a su carro local con el offset replicado.
-- - Portal: fundido a negro con el texto de H-38; al reaparecer, el personaje vuelve a su lugar.
-- - Señales en pantalla de pruebas: marcas de color en la entrada de cada cantón.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local GrafoVia = require(Compartido:WaitForChild("GrafoVia"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local PaqueteTrenes = require(Compartido:WaitForChild("PaqueteTrenes"))
local Reconstruccion = require(Compartido:WaitForChild("Reconstruccion"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))

local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local canalEstado = red:WaitForChild("EstadoTrenes") :: UnreliableRemoteEvent
local canalABordo = red:WaitForChild("ABordo") :: UnreliableRemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estadoServicio = red:WaitForChild("EstadoServicio")

type Local = {
    tren: ModeloTren.Tren,
    rec: Reconstruccion.Estado,
    arista: number,
    puertas: number,
    estado: number,
    ai: number,
    ad: number,
    marcos: { CFrame }?,
}

local carpeta = Instance.new("Folder")
carpeta.Name = "TrenesLocales"
carpeta.Parent = workspace

local F: number? = nil
local grafo: any = nil
local trenes: { [number]: Local } = {}
local aBordo: { tren: number, coche: number }? = nil
local enPortal = false
local offsetPortal: CFrame? = nil

-- ===== Pantalla negra del portal =====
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
    EstadoCliente.aBordo = nil
end

local function recibir(factor: any, paquete: any)
    if type(factor) ~= "number" or typeof(paquete) ~= "buffer" then
        return
    end
    if factor ~= F then
        limpiar()
        F = factor
        grafo = GrafoVia.nuevo(factor)
        EstadoCliente.grafo, EstadoCliente.F, EstadoCliente.trenes = grafo, factor, {}
    end
    local tServidor, lista = PaqueteTrenes.decodificar(paquete)
    for _, e in lista do
        local t = trenes[e.id]
        if not t then
            local tren = ModeloTren.nuevo("Tren_" .. e.id)
            tren.modelo.Parent = carpeta
            t = {
                tren = tren,
                rec = Reconstruccion.nuevo(),
                arista = e.arista,
                puertas = 0,
                estado = 0,
                ai = 0,
                ad = 0,
            }
            trenes[e.id] = t
        end
        local loc = t :: Local
        local a = grafo.aristas[e.arista]
        if not a then
            continue
        end
        loc.arista, loc.puertas, loc.estado = e.arista, e.puertas, e.estado
        Reconstruccion.recibir(loc.rec, a.d0 + a.sentido * e.s, e.v * a.sentido, e.a * a.sentido, tServidor)
        EstadoCliente.trenes[e.id] =
            { arista = e.arista, s = e.s, v = e.v, puertas = e.puertas, estado = e.estado }
    end
end
canalEstado.OnClientEvent:Connect(recibir)

-- Letrero interior: anuncio en texto en todos los carros del tren (Fase 05 §3.6).
local function letrero(idTren: number, anuncioTexto: string)
    local t = trenes[idTren]
    if not t then
        return
    end
    for _, p in t.tren.modelo:GetDescendants() do
        if p.Name == "Letrero" and p:IsA("BasePart") then
            local guiLetrero = p:FindFirstChild("Anuncio") :: SurfaceGui?
            if not guiLetrero then
                local g = Instance.new("SurfaceGui")
                g.Name = "Anuncio"
                g.Face = Enum.NormalId.Front
                g.PixelsPerStud = 40
                g.LightInfluence = 0
                local etiqueta = Instance.new("TextLabel")
                etiqueta.Name = "Texto"
                etiqueta.Size = UDim2.fromScale(1, 1)
                etiqueta.BackgroundTransparency = 1
                etiqueta.TextColor3 = Color3.fromRGB(255, 170, 40)
                etiqueta.TextScaled = true
                etiqueta.Font = Enum.Font.Code
                etiqueta.Parent = g
                g.Parent = p
                guiLetrero = g
            end
            ((guiLetrero :: SurfaceGui):FindFirstChild("Texto") :: TextLabel).Text = anuncioTexto
        end
    end
end

eventoJuego.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" then
        return
    end
    if datos.tipo == "estadoInicial" then
        -- Jugador que entra a mitad de servicio: trenes donde están (Fase 05 §3.7).
        recibir(datos.F, datos.paquete)
        return
    end
    if datos.tipo == "anuncio" and type(datos.tren) == "number" and type(datos.texto) == "string" then
        letrero(datos.tren, datos.texto)
        return
    end
    if datos.tipo ~= "portal" then
        return
    end
    if aBordo and datos.tren == aBordo.tren and datos.fase == "entra" then
        enPortal = true
    end
end)

local function carroBajo(raiz: BasePart): (number?, number?)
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
    return tonumber(string.match(tren.Name, "^Tren_(%d+)$")),
        tonumber(string.match(carro.Name, "^Carro_(%d+)$"))
end

local fundido = 0
local espera = 0
local PUBLICAR = 1 / Config.v.TasaSimulacionServidorHz

RunService.PreSimulation:Connect(function(dt: number)
    if not grafo then
        return
    end
    local personaje = jugador.Character
    local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
    local ahora = workspace:GetServerTimeNow()
    local partesTodas, cframesTodas = {}, {}
    for id, t in trenes do
        local a = grafo.aristas[t.arista]
        local d = Reconstruccion.avanzar(t.rec, ahora, dt)
        local oculto = PaqueteTrenes.bit(t.estado, PaqueteTrenes.OCULTO)
        local marcos = grafo:marcos(t.arista, (d - a.d0) * a.sentido)
        -- Puertas: animación local desde los bits del servidor.
        local function animar(actual: number, lado: number): number
            if not PaqueteTrenes.bit(t.puertas, lado) then
                return math.max(0, actual - dt / Config.v.TiempoCierrePuertasSegundos)
            end
            if PaqueteTrenes.bit(t.puertas, PaqueteTrenes.CERRANDO) then
                return math.max(0, actual - dt / Config.v.TiempoCierrePuertasSegundos)
            end
            if
                PaqueteTrenes.bit(t.puertas, PaqueteTrenes.ABRIENDO)
                or PaqueteTrenes.bit(t.puertas, PaqueteTrenes.ABIERTAS)
            then
                return math.min(1, actual + dt / Config.v.TiempoAperturaPuertasSegundos)
            end
            return actual
        end
        t.ai = animar(t.ai, PaqueteTrenes.IZQUIERDA)
        t.ad = animar(t.ad, PaqueteTrenes.DERECHA)
        local mostrar = marcos
        if oculto then
            mostrar = table.create(#marcos)
            for k, cf in marcos do
                mostrar[k] = cf - Vector3.new(0, 2000, 0)
            end
        end
        local partes, cframes = ModeloTren.cframes(t.tren, mostrar, t.ai, t.ad)
        table.move(partes, 1, #partes, #partesTodas + 1, partesTodas)
        table.move(cframes, 1, #cframes, #cframesTodas + 1, cframesTodas)

        -- Plataforma móvil del personaje propio.
        local anteriores = t.marcos
        -- El conductor (Fase 09) va en la cabina: la coloca Conductor.client tras el dibujo.
        if raiz and aBordo and aBordo.tren == id and jugador:GetAttribute("ConductorTren") == nil then
            local k = aBordo.coche
            if oculto then
                if not offsetPortal and anteriores then
                    offsetPortal = anteriores[k]:Inverse() * raiz.CFrame
                end
                raiz.Anchored = true
            elseif offsetPortal then
                raiz.CFrame = marcos[k] * offsetPortal
                raiz.Anchored = false
                offsetPortal = nil
                enPortal = false
            elseif anteriores then
                -- Sentado, el Seat ya lo lleva con su soldadura (Fase 07).
                local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
                if not (humanoide and humanoide.SeatPart) then
                    raiz.CFrame = marcos[k] * anteriores[k]:Inverse() * raiz.CFrame
                end
            end
        end
        if not oculto then
            t.marcos = marcos
        end
        EstadoCliente.marcos[id] = marcos
        EstadoCliente.ocultos[id] = oculto
    end
    workspace:BulkMoveTo(partesTodas, cframesTodas, Enum.BulkMoveMode.FireCFrameChanged)
    for _, fn in EstadoCliente.posDibujo do
        fn(dt)
    end

    -- ¿En qué carro está parado? (no durante el portal)
    if raiz and not offsetPortal then
        local id, k = carroBajo(raiz)
        aBordo = if id and k then { tren = id, coche = k } else nil
        EstadoCliente.aBordo = if aBordo then aBordo.tren else nil -- Fase 16: audio del interior
    end
    -- Publicación a 10 Hz.
    espera -= dt
    if espera <= 0 then
        espera = PUBLICAR
        local ab = aBordo
        if raiz and ab and trenes[ab.tren] and trenes[ab.tren].marcos then
            local m = (trenes[ab.tren].marcos :: { CFrame })[ab.coche]
            canalABordo:FireServer(ab.tren, ab.coche, m:Inverse() * raiz.CFrame)
        else
            canalABordo:FireServer(0)
        end
    end
    -- Fundido del portal.
    local objetivo = if enPortal or offsetPortal then 1 else 0
    fundido += (objetivo - fundido) * math.min(1, dt * 3)
    negro.BackgroundTransparency = 1 - fundido
    texto.TextTransparency = 1 - fundido
end)

-- Otros pasajeros: relativos a su carro local (se ignora su posición mundial replicada).
RunService.PreRender:Connect(function()
    for _, otro in Players:GetPlayers() do
        if otro ~= jugador and otro.Character then
            local c = otro.Character
            local id, k, off =
                c:GetAttribute("ABordoTren"), c:GetAttribute("ABordoCoche"), c:GetAttribute("ABordoOffset")
            local t = type(id) == "number" and trenes[id]
            local raiz = c:FindFirstChild("HumanoidRootPart") :: BasePart?
            if t and t.marcos and type(k) == "number" and typeof(off) == "CFrame" and raiz then
                raiz.CFrame = (t.marcos :: { CFrame })[k] * off
            end
        end
    end
end)

-- ===== Señales para quien prueba =====
local function senales()
    local carpetaSenales = Instance.new("Folder")
    carpetaSenales.Name = "SenalesPrueba"
    carpetaSenales.Parent = workspace
    local marcas: { [number]: BasePart } = {}
    local grafoMarcas: any = nil
    local COLORES =
        { V = Color3.fromRGB(40, 200, 60), A = Color3.fromRGB(240, 200, 30), R = Color3.fromRGB(220, 40, 40) }
    local function actualizar()
        local textoSenales = estadoServicio:GetAttribute("Senales")
        if not grafo or type(textoSenales) ~= "string" then
            return
        end
        if grafoMarcas ~= grafo then
            -- Cambió la escala: las marcas se recolocan.
            carpetaSenales:ClearAllChildren()
            marcas = {}
            grafoMarcas = grafo
        end
        for item in string.gmatch(textoSenales, "[^;]+") do
            local id, e = string.match(item, "^(%d+):(%a)$")
            local canton = id and grafo.cantones[tonumber(id) :: number]
            if canton and e then
                local marca = marcas[canton.id]
                if not marca then
                    local info = grafo.carriles[canton.carril]
                    local tr = grafo.geo.trazas[info.linea]
                    local d = if info.sentido > 0 then canton.d0 else canton.d1
                    local lat = if info.via == 2 then tr:lateralVia(d, 2) - 2.5 else tr:lateralVia(d, 1) + 2.5
                    local p = Instance.new("Part")
                    p.Name = "Senal_" .. canton.id
                    p.Shape = Enum.PartType.Ball
                    p.Anchored = true
                    p.CanCollide = false
                    p.CanQuery = false
                    p.Material = Enum.Material.Neon
                    p.Size = Vector3.new(3, 3, 3)
                    p.CFrame = CFrame.new(tr:posicionLateral(d, lat) + Vector3.new(0, 18, 0))
                    p.Parent = carpetaSenales
                    marcas[canton.id] = p
                    marca = p
                end
                (marca :: BasePart).Color = COLORES[e] or COLORES.V
            end
        end
    end
    estadoServicio:GetAttributeChangedSignal("Senales"):Connect(actualizar)
    actualizar()
end
if jugador:GetAttribute("PuedeProbar") then
    senales()
else
    jugador:GetAttributeChangedSignal("PuedeProbar"):Once(senales)
end
