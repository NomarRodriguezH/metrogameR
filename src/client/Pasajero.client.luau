--!strict
-- Interfaz del pasajero (Fase 07; diseño provisional legible en celular, el final es de la Fase 17).
-- - Pantalla inicial (§11.1): título, subtítulo, estado del servicio y botones de rol.
-- - HUD (§11.2): misión, ruta, hora límite con cuenta, recompensa, siguiente estación, restantes,
--   objeto perdido y pesos. Solo lee atributos del jugador.
-- - Menú (M): ofertas, abandonar, reaparecer y cambiar de rol con confirmación.
-- - Mapa (Tab), correr (Shift), «Sentarse» en el tren y marcador suave del objeto perdido.
-- - Avisos y resumen desde EventoJuego.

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

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estadoServicio = red:WaitForChild("EstadoServicio")

local FUENTE = Font.fromEnum(Enum.Font.BuilderSansBold)
local MORADO = Color3.fromRGB(152, 29, 151)

local gui = Instance.new("ScreenGui")
gui.Name = "Pasajero"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local function etiqueta(padre: Instance, texto: string, alto: number?): TextLabel
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -12, 0, alto or 26)
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextScaled = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.FontFace = FUENTE
    t.Text = texto
    t.Parent = padre
    return t
end

local function boton(padre: Instance, texto: string, fn: () -> (), alto: number?): TextButton
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, alto or 40)
    b.BackgroundColor3 = MORADO
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextScaled = true
    b.FontFace = FUENTE
    b.Text = texto
    b.Activated:Connect(fn)
    b.Parent = padre
    return b
end

local function panel(nombre: string, tam: UDim2, pos: UDim2, ancla: Vector2?): Frame
    local f = Instance.new("Frame")
    f.Name = nombre
    f.Size = tam
    f.Position = pos
    f.AnchorPoint = ancla or Vector2.zero
    f.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    f.BackgroundTransparency = 0.15
    f.Parent = gui
    local lista = Instance.new("UIListLayout")
    lista.Padding = UDim.new(0, 6)
    lista.HorizontalAlignment = Enum.HorizontalAlignment.Center
    lista.Parent = f
    local relleno = Instance.new("UIPadding")
    relleno.PaddingTop = UDim.new(0, 8)
    relleno.PaddingLeft = UDim.new(0, 6)
    relleno.Parent = f
    return f
end

local function intento(datos: { [string]: any })
    intencion:FireServer(datos)
end

-- ===== Avisos y resumen =====
local avisos = panel("Avisos", UDim2.fromOffset(520, 0), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0))
avisos.AutomaticSize = Enum.AutomaticSize.Y
avisos.BackgroundTransparency = 1
local function avisar(texto: string)
    local t = etiqueta(avisos, texto, 30)
    t.BackgroundTransparency = 0.2
    t.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    t.TextXAlignment = Enum.TextXAlignment.Center
    task.delay(6, function()
        t:Destroy()
    end)
end

local resumen =
    panel("Resumen", UDim2.fromOffset(460, 240), UDim2.fromScale(0.5, 0.45), Vector2.new(0.5, 0.5))
resumen.Visible = false
local resumenTexto = etiqueta(resumen, "", 120)
resumenTexto.TextWrapped = true
boton(resumen, Textos.pasajeroUI.cerrar, function()
    resumen.Visible = false
end)

-- ===== Pantalla inicial (§11.1) =====
local inicio = panel("Inicio", UDim2.fromOffset(460, 400), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
etiqueta(inicio, Textos.inicio.titulo, 50).TextXAlignment = Enum.TextXAlignment.Center
etiqueta(inicio, Textos.inicio.subtitulo, 28).TextXAlignment = Enum.TextXAlignment.Center
local estadoTexto = etiqueta(inicio, Textos.inicio.servicioOperacion, 24)
estadoTexto.TextXAlignment = Enum.TextXAlignment.Center
local function actualizarEstado()
    local e = estadoServicio:GetAttribute("EventoActivo")
    -- Fase 10: EventoActivo es un JSON { tipo, linea, fase, … }.
    estadoTexto.Text = if type(e) == "string" and string.find(e, '"tipo":"lluvia"', 1, true)
        then Textos.inicio.servicioLluvia
        elseif type(e) == "string" and e ~= "" then Textos.inicio.servicioEvento
        else Textos.inicio.servicioOperacion
end
estadoServicio:GetAttributeChangedSignal("EventoActivo"):Connect(actualizarEstado)
actualizarEstado()
local ayuda = etiqueta(inicio, "", 70)
ayuda.TextWrapped = true
boton(inicio, Textos.inicio.botonPasajero, function()
    intento({ tipo = "cambiarRol", rol = "pasajero" })
    inicio.Visible = false
end)
boton(inicio, Textos.inicio.botonConductor, function()
    intento({ tipo = "cambiarRol", rol = "conductor" })
    inicio.Visible = false -- Fase 09: Conductor.client muestra el menú de turno
end)
boton(inicio, Textos.capacitacionUI.boton, function()
    -- Fase 09B: atributo local (no se replica) para que Conductor.client muestre los escenarios.
    jugador:SetAttribute("MenuCapacitacion", true)
    intento({ tipo = "cambiarRol", rol = "conductor" })
    inicio.Visible = false
end)
boton(inicio, Textos.inicio.botonComoJugar, function()
    ayuda.Text = Textos.inicio.ayudaPasajero .. "\n" .. Textos.inicio.ayudaConductor
end)

-- ===== HUD (§11.2) =====
local hud = panel("HUD", UDim2.fromOffset(330, 0), UDim2.new(1, -12, 0, 60), Vector2.new(1, 0))
hud.AutomaticSize = Enum.AutomaticSize.Y
local lMision = etiqueta(hud, "")
local lRuta = etiqueta(hud, "")
local lLimite = etiqueta(hud, "")
local lRecompensa = etiqueta(hud, "")
local lSiguiente = etiqueta(hud, "")
local lRestantes = etiqueta(hud, "")
local lObjeto = etiqueta(hud, "")
local lPesos = etiqueta(hud, "")

local function formatoTiempo(s: number): string
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", s // 60, s % 60)
end

RunService.Heartbeat:Connect(function()
    local a = function(n: string): any
        return jugador:GetAttribute(n)
    end
    local estado = a("MisionEstado")
    local activa = estado == "aceptada" or estado == "enCurso"
    lMision.Text = if activa then Textos.f(Textos.pasajero.mision, { destino = a("MisionDestino") }) else ""
    lRuta.Text = if activa
        then Textos.f(Textos.pasajero.ruta, { origen = a("MisionOrigen"), destino = a("MisionDestino") })
        else ""
    local limite = a("MisionLimite")
    if activa and type(limite) == "number" then
        local quedan = limite - workspace:GetServerTimeNow()
        local reloj = estadoServicio:GetAttribute("Reloj")
        local ritmo = estadoServicio:GetAttribute("RelojRitmo")
        local hora = ""
        if type(reloj) == "number" and type(ritmo) == "number" then
            local m = (reloj + quedan * ritmo) % 1440
            hora = string.format("%02d:%02d", m // 60, math.floor(m) % 60)
        end
        lLimite.Text = Textos.f(Textos.pasajero.horaLimite, { hora = hora, tiempo = formatoTiempo(quedan) })
    else
        lLimite.Text = ""
    end
    lRecompensa.Text = if activa
        then Textos.f(Textos.pasajero.recompensa, { pesos = a("MisionRecompensa") })
        else ""
    local sig = a("MisionSiguiente")
    lSiguiente.Text = if activa and sig
        then Textos.f(Textos.pasajero.siguienteEstacion, { estacion = sig })
        else ""
    local rest = a("MisionRestantes")
    lRestantes.Text = if activa and rest then Textos.f(Textos.pasajeroUI.restantes, { n = rest }) else ""
    local obj = a("ObjetoEstado")
    if obj == "aceptada" or obj == "enCurso" then
        lObjeto.Text = if a("ObjetoRecogido")
            then Textos.f(Textos.pasajero.entrega, { estacion = a("ObjetoDestino") })
            else Textos.f(Textos.pasajero.misionSecundaria, { estacion = a("ObjetoEn") })
    else
        lObjeto.Text = ""
    end
    lPesos.Text = Textos.f(Textos.pasajeroUI.pesos, { pesos = a("Pesos") or 0 })
    for _, l in { lMision, lRuta, lLimite, lRecompensa, lSiguiente, lRestantes, lObjeto } do
        l.Visible = l.Text ~= ""
    end
end)

-- ===== Menú de misiones (M) =====
local menu = panel("Menu", UDim2.fromOffset(420, 0), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
menu.AutomaticSize = Enum.AutomaticSize.Y
menu.Visible = false
local ofertas: { any } = {}
local confirmar =
    panel("Confirmar", UDim2.fromOffset(380, 150), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
confirmar.Visible = false
etiqueta(confirmar, Textos.pasajeroUI.confirmarCambio, 50).TextWrapped = true
boton(confirmar, Textos.pasajeroUI.si, function()
    confirmar.Visible = false
    menu.Visible = false
    inicio.Visible = true
end)
boton(confirmar, Textos.pasajeroUI.no, function()
    confirmar.Visible = false
end)

local function construirMenu()
    for _, x in menu:GetChildren() do
        if x:IsA("GuiObject") then
            x:Destroy()
        end
    end
    etiqueta(menu, Textos.pasajeroUI.menuMisiones, 32).TextXAlignment = Enum.TextXAlignment.Center
    for _, o in ofertas do
        local texto = if o.tipo == "objeto"
            then Textos.f(Textos.pasajero.misionSecundaria, { estacion = o.origen })
            else Textos.f(Textos.pasajero.mision, { destino = o.destino }) .. " · " .. Textos.f(
                Textos.pasajero.recompensa,
                { pesos = o.recompensa }
            )
        etiqueta(menu, texto, 24).TextWrapped = true
        boton(menu, Textos.pasajeroUI.aceptar, function()
            intento({ tipo = "aceptarMision", id = o.id })
            menu.Visible = false
        end, 32)
    end
    boton(menu, Textos.pasajeroUI.abandonar, function()
        intento({ tipo = "abandonarMision", cual = "ruta" })
    end, 32)
    boton(menu, Textos.pasajeroUI.reaparecer, function()
        intento({ tipo = "reaparecer" })
        menu.Visible = false
    end, 32)
    boton(menu, Textos.pasajeroUI.cambiarRol, function()
        local estado = jugador:GetAttribute("MisionEstado")
        if estado == "aceptada" or estado == "enCurso" or jugador:GetAttribute("ObjetoEstado") then
            confirmar.Visible = true
        else
            menu.Visible = false
            inicio.Visible = true
        end
    end, 32)
    boton(menu, Textos.pasajeroUI.cerrar, function()
        menu.Visible = false
    end, 32)
end
construirMenu()

eventoJuego.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" then
        return
    end
    if datos.tipo == "aviso" and type(datos.texto) == "string" then
        avisar(datos.texto)
    elseif datos.tipo == "mision" then
        if datos.estado == "ofertas" then
            ofertas = datos.datos or {}
            construirMenu()
            menu.Visible = true
        elseif datos.estado == "completada" then
            local d = datos.datos
            local texto = Textos.f(Textos.pasajero.misionCompletada, { destino = d.destino, pesos = d.pago })
            if d.bono and d.bono > 0 then
                texto ..= "\n" .. Textos.f(Textos.pasajero.bono, { pesos = d.bono })
            end
            if d.estaciones then
                texto ..= "\n" .. Textos.f(
                    Textos.pasajeroUI.estacionesSelladas,
                    { estaciones = table.concat(d.estaciones, " · ") }
                )
            end
            resumenTexto.Text = texto
            resumen.Visible = true
        end
    end
end)

-- ===== Mapa (Tab) =====
local mapa = Instance.new("Frame")
mapa.Name = "Mapa"
mapa.Size = UDim2.fromScale(0.7, 0.7)
mapa.Position = UDim2.fromScale(0.5, 0.5)
mapa.AnchorPoint = Vector2.new(0.5, 0.5)
mapa.BackgroundColor3 = Color3.fromRGB(245, 245, 240)
mapa.Visible = false
mapa.Parent = gui
local proporcion = Instance.new("UIAspectRatioConstraint")
proporcion.AspectRatio = 1.4
proporcion.Parent = mapa
DibujoMapa.dibujar(mapa, 1.4, FUENTE)

local function alternar(f: GuiObject)
    f.Visible = not f.Visible
end
ContextActionService:BindAction("MenuPasajero", function(_, estado)
    if estado == Enum.UserInputState.Begin then
        alternar(menu)
    end
    return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.M)
ContextActionService:SetTitle("MenuPasajero", "M")
ContextActionService:BindAction("MapaRebanada", function(_, estado)
    if estado == Enum.UserInputState.Begin then
        alternar(mapa)
    end
    return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.Tab)
ContextActionService:SetTitle("MapaRebanada", Textos.pasajeroUI.mapa)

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
end, true, Enum.KeyCode.LeftShift)
ContextActionService:SetTitle("Correr", Textos.pasajeroUI.correr)
jugador.CharacterAdded:Connect(aplicarCarrera)
local _ = UserInputService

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
