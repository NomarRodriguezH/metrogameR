--!strict
-- Interfaz del pasajero (Fase 07; diseño final de la Fase 17 con los componentes de Cliente/HUD).
-- - Pantalla inicial (§11.1): título, subtítulo, estado del servicio, rol, «Cómo jugar» y créditos.
-- - HUD (§11.2): tarjeta de misión, botonera (Menú, Mapa, Vista) y avisos. Solo lee atributos.
-- - Modo vista (§3.7): con V, el botón Vista o a bordo en superficie, queda solo lo esencial.
-- - Menú (M): ofertas, abandonar, reaparecer y cambiar de rol con confirmación.
-- - Mapa (Tab), correr (Shift), «Sentarse» en el tren y marcador suave del objeto perdido.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local DibujoMapa = require(Compartido:WaitForChild("DibujoMapa"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))

local EstadoCliente = require(script.Parent.EstadoCliente)
local HUD = script.Parent:WaitForChild("HUD")
local ComoJugar = require(HUD:WaitForChild("ComoJugar"))
local Componentes = require(HUD:WaitForChild("Componentes"))
local Creditos = require(HUD:WaitForChild("Creditos"))
local HUDPasajero = require(HUD:WaitForChild("HUDPasajero"))
local Inicio = require(HUD:WaitForChild("Inicio"))
local Tema = require(HUD:WaitForChild("Tema"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estadoServicio = red:WaitForChild("EstadoServicio")
local playerGui = jugador:WaitForChild("PlayerGui")

local function intento(datos: { [string]: any })
    intencion:FireServer(datos)
end

local function dispositivo(): ComoJugar.Dispositivo
    if string.find(UserInputService:GetLastInputType().Name, "Gamepad") then
        return "mando"
    end
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "celular"
    end
    return "pc"
end

-- ===== Pantalla inicial (§11.1), «Cómo jugar» y créditos =====
local guiInicio = Componentes.pantalla("Inicio", Tema.orden.inicio)
local inicio = Inicio.construir(guiInicio)
local creditos = Creditos.construir(guiInicio)
local ayuda: ComoJugar.Refs? = nil
guiInicio.Parent = playerGui
Componentes.escalaAutomatica(guiInicio)

local function actualizarEstado()
    Inicio.mostrarEstado(inicio, estadoServicio:GetAttribute("EventoActivo"))
end
estadoServicio:GetAttributeChangedSignal("EventoActivo"):Connect(actualizarEstado)
actualizarEstado()

local function mostrarInicio(visible: boolean)
    inicio.raiz.Visible = visible
    creditos.raiz.Visible = false
    if ayuda then
        ayuda.raiz.Visible = false
    end
end

inicio.pasajero.Activated:Connect(function()
    intento({ tipo = "cambiarRol", rol = "pasajero" })
    mostrarInicio(false)
end)
inicio.conductor.Activated:Connect(function()
    intento({ tipo = "cambiarRol", rol = "conductor" })
    mostrarInicio(false) -- Fase 09: Conductor.client muestra el menú de turno
end)
inicio.capacitacion.Activated:Connect(function()
    -- Fase 09B: atributo local (no se replica) para que Conductor.client muestre los escenarios.
    jugador:SetAttribute("MenuCapacitacion", true)
    intento({ tipo = "cambiarRol", rol = "conductor" })
    mostrarInicio(false)
end)
inicio.comoJugar.Activated:Connect(function()
    -- Se construye al abrir, con los controles del dispositivo que se está usando.
    if ayuda then
        ayuda.raiz:Destroy()
    end
    local a = ComoJugar.construir(guiInicio, dispositivo())
    a.volver.Activated:Connect(function()
        a.raiz.Visible = false
        inicio.raiz.Visible = true
    end)
    ayuda = a
    inicio.raiz.Visible = false
    a.raiz.Visible = true
end)
inicio.creditos.Activated:Connect(function()
    inicio.raiz.Visible = false
    creditos.raiz.Visible = true
end)
creditos.volver.Activated:Connect(function()
    creditos.raiz.Visible = false
    inicio.raiz.Visible = true
end)

-- ===== HUD (§11.2) =====
local guiHUD = Componentes.pantalla("Pasajero", Tema.orden.hud)
local hud = HUDPasajero.construir(guiHUD)
local guiDialogo = Componentes.pantalla("PasajeroDialogos", Tema.orden.dialogo)
local menu = HUDPasajero.menu(guiDialogo)
local resumen = HUDPasajero.resumen(guiDialogo)
local confirmar = HUDPasajero.confirmar(guiDialogo)
guiHUD.Parent = playerGui
guiDialogo.Parent = playerGui
Componentes.escalaAutomatica(guiHUD, function(w, h)
    HUDPasajero.ajustar(hud, w, h)
end)
Componentes.escalaAutomatica(guiDialogo)

local function avisar(texto: string)
    local a = HUDPasajero.avisar(hud, texto, "info", Config.v.MaxAvisosVisibles)
    task.delay(Config.v.DuracionAvisoSegundos, function()
        if a.Parent then
            a:Destroy()
        end
    end)
end

local function enRolPasajero(): boolean
    return jugador:GetAttribute("Rol") ~= "conductor"
end

RunService.Heartbeat:Connect(function()
    local a = jugador:GetAttributes()
    local quedan: number? = nil
    local hora = ""
    if type(a.MisionLimite) == "number" then
        quedan = a.MisionLimite - workspace:GetServerTimeNow()
        local reloj = estadoServicio:GetAttribute("Reloj")
        local ritmo = estadoServicio:GetAttribute("RelojRitmo")
        if type(reloj) == "number" and type(ritmo) == "number" then
            local m = (reloj + (quedan :: number) * ritmo) % 1440
            hora = string.format("%02d:%02d", m // 60, math.floor(m) % 60)
        end
    end
    -- Modo vista: pedido por el jugador o automático a bordo con cielo abierto (§1.1).
    local vista = EstadoCliente.modoVista or (EstadoCliente.aBordo ~= nil and EstadoCliente.cieloAbierto)
    HUDPasajero.aplicar(hud, HUDPasajero.lineas(a, quedan, hora), vista)
    guiHUD.Enabled = enRolPasajero() and not inicio.raiz.Visible
end)

-- ===== Menú de misiones (M) =====
local ofertas: { HUDPasajero.Oferta } = {}

local function construirOfertas()
    for _, x in HUDPasajero.ofertas(menu, ofertas) do
        local o = x.oferta
        x.boton.Activated:Connect(function()
            intento({ tipo = "aceptarMision", id = o.id })
            menu.raiz.Visible = false
        end)
    end
end
construirOfertas()

menu.abandonar.Activated:Connect(function()
    intento({ tipo = "abandonarMision", cual = "ruta" })
end)
menu.reaparecer.Activated:Connect(function()
    intento({ tipo = "reaparecer" })
    menu.raiz.Visible = false
end)
menu.cambiarRol.Activated:Connect(function()
    local estado = jugador:GetAttribute("MisionEstado")
    if estado == "aceptada" or estado == "enCurso" or jugador:GetAttribute("ObjetoEstado") then
        confirmar.raiz.Visible = true
    else
        menu.raiz.Visible = false
        mostrarInicio(true)
    end
end)
menu.cerrar.Activated:Connect(function()
    menu.raiz.Visible = false
end)
confirmar.si.Activated:Connect(function()
    confirmar.raiz.Visible = false
    menu.raiz.Visible = false
    mostrarInicio(true)
end)
confirmar.no.Activated:Connect(function()
    confirmar.raiz.Visible = false
end)
resumen.cerrar.Activated:Connect(function()
    resumen.raiz.Visible = false
end)

eventoJuego.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" then
        return
    end
    if datos.tipo == "aviso" and type(datos.texto) == "string" then
        if enRolPasajero() then
            avisar(datos.texto)
        end
    elseif datos.tipo == "mision" then
        if datos.estado == "ofertas" then
            ofertas = datos.datos or {}
            construirOfertas()
            menu.raiz.Visible = true
        elseif datos.estado == "completada" then
            HUDPasajero.mostrarResumen(resumen, datos.datos)
        end
    end
end)

-- ===== Mapa (Tab) =====
local mapa = Instance.new("Frame")
mapa.Name = "Mapa"
mapa.Size = UDim2.fromScale(0.9, 0.85)
mapa.Position = UDim2.fromScale(0.5, 0.5)
mapa.AnchorPoint = Vector2.new(0.5, 0.5)
mapa.BackgroundColor3 = Color3.fromRGB(245, 245, 240)
mapa.Visible = false
mapa.Parent = guiDialogo
local proporcion = Instance.new("UIAspectRatioConstraint")
proporcion.AspectRatio = 1.4
proporcion.Parent = mapa
local esquina = Instance.new("UICorner")
esquina.CornerRadius = UDim.new(0, Tema.radio)
esquina.Parent = mapa
DibujoMapa.dibujar(mapa, 1.4, Tema.fuenteNegrita)

local function alternar(f: GuiObject)
    f.Visible = not f.Visible
end
local function alternarVista()
    EstadoCliente.modoVista = not EstadoCliente.modoVista
end
hud.menu.Activated:Connect(function()
    alternar(menu.raiz)
end)
hud.mapa.Activated:Connect(function()
    alternar(mapa)
end)
hud.vista.Activated:Connect(alternarVista)

-- Teclas y mando (en pantalla táctil se usan los botones de la botonera).
ContextActionService:BindAction("MenuPasajero", function(_, estado)
    if estado == Enum.UserInputState.Begin and enRolPasajero() then
        alternar(menu.raiz)
    end
    return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.M, Enum.KeyCode.ButtonY)
ContextActionService:BindAction("MapaRebanada", function(_, estado)
    if estado == Enum.UserInputState.Begin and enRolPasajero() then
        alternar(mapa)
    end
    return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.Tab, Enum.KeyCode.ButtonSelect)
ContextActionService:BindAction("ModoVista", function(_, estado)
    -- En la cabina, V es el VG: el conductor tiene su propia vista exterior.
    if estado == Enum.UserInputState.Begin and enRolPasajero() then
        alternarVista()
    end
    return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.V, Enum.KeyCode.DPadDown)

-- ===== Correr (Shift o botón) =====
local corriendo = false
local function aplicarCarrera()
    local h = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
    if h then
        -- Fase 08: en el pasillo saturado, el factor de NPCCliente reduce la velocidad.
        local factor = jugador:GetAttribute("FactorVelocidad") or 1
        h.WalkSpeed = (if corriendo then Config.v.VelocidadCorrerAvatar else Config.v.VelocidadCaminataAvatar)
            * factor
    end
end
jugador:GetAttributeChangedSignal("FactorVelocidad"):Connect(aplicarCarrera)
ContextActionService:BindAction("Correr", function(_, estado, entrada)
    if entrada.UserInputType == Enum.UserInputType.Touch then
        if estado == Enum.UserInputState.Begin then
            corriendo = not corriendo
        end
    else
        corriendo = estado == Enum.UserInputState.Begin
    end
    aplicarCarrera()
    return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("Correr", Textos.pasajeroUI.correr)
jugador.CharacterAdded:Connect(aplicarCarrera)

-- ===== Sentarse (E frente a una banca del tren local) =====
local function preparar(banca: Instance)
    if banca.Name ~= "Asiento" or not banca:IsA("BasePart") or banca:FindFirstChild("Sentarse") then
        return
    end
    local p = Instance.new("ProximityPrompt")
    p.Name = "Sentarse"
    p.ActionText = Textos.pasajero.sentarse
    p.KeyboardKeyCode = Enum.KeyCode.E
    p.MaxActivationDistance = 6
    p.RequiresLineOfSight = false
    p.Parent = banca
    p.Triggered:Connect(function()
        local h = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
        local carro = banca.Parent
        if not (h and carro) then
            return
        end
        local mejor, dist = nil, math.huge
        for _, lugar in carro:GetChildren() do
            if lugar:IsA("Seat") and lugar.Occupant == nil then
                local dd = (lugar.Position - banca.Position).Magnitude
                if dd < dist then
                    mejor, dist = lugar, dd
                end
            end
        end
        if mejor then
            mejor.Disabled = false
            mejor:Sit(h)
            mejor:GetPropertyChangedSignal("Occupant"):Once(function()
                mejor.Disabled = true
            end)
        end
    end)
end
local trenes = workspace:WaitForChild("TrenesLocales")
for _, x in trenes:GetDescendants() do
    preparar(x)
end
trenes.DescendantAdded:Connect(preparar)

-- ===== Marcador suave del objeto perdido =====
RunService.Heartbeat:Connect(function()
    local personaje = jugador.Character
    if not personaje then
        return
    end
    local p = personaje:GetPivot().Position
    local obj = workspace:FindFirstChild("ObjetoPerdido_" .. jugador.UserId)
    if obj and obj:IsA("BasePart") then
        local brillo = obj:FindFirstChildOfClass("Highlight")
        if not brillo then
            brillo = Instance.new("Highlight")
            brillo.FillTransparency = 0.6
            brillo.OutlineTransparency = 0.3
            brillo.Parent = obj
        end
        local radio = obj:GetAttribute("RadioMarcador") or Config.v.RadioMarcadorObjetoStuds
        local cerca = (obj.Position - p).Magnitude <= radio
        brillo.Enabled = cerca
    end
end)
