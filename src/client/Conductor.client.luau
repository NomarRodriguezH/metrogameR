--!strict
-- Conductor en el cliente (Fase 09 §3.4–3.6; diseño provisional legible en celular, el final es de
-- la Fase 17).
-- - Menú de turno al elegir «Soy conductor»: ida o regreso, FM-86 o FE-07 (PROVISIONAL).
-- - Cabina del FM-86 (ModeloCabina) en el carro de cabeza, colocada tras el dibujo de los trenes
--   (EstadoCliente.posDibujo); cambio de cabina automático al invertir el sentido en la terminal.
-- - Vista del puesto del conductor (C: vista exterior). Mirar alrededor con el botón derecho.
-- - VISUCAB como SurfaceGui de 32 × 16 LED (SACEM.matriz) y cofre de fallas.
-- - HUD: velocidad, objetivo, modo, siguiente estación, guía de parada (asistencia), puertas,
--   radio del PCC, faltas, alarma de hombre muerto, FU y calificación del turno.
-- - Mandos por dispositivo (conduccion-y-capacitacion.md §4.3):
--   PC: W/S con topes en T1 y F6 que se empujan dos veces; mantener Espacio = arillo; Q/E lado;
--   R OA; F V; G FD; Enter secuencia asistida; V VG; H bocina; P pantógrafo; T radio; K llave C;
--   C cámara.
--   Celular: palanca vertical con muescas; el dedo sobre ella es el arillo.
--   Control: RT/LT pasos; RB mantener = arillo; cruceta izquierda/derecha lado, arriba OA, abajo
--   secuencia; A V y FD; Y VG; X radio; B bocina.
-- El cliente solo manda intenciones; el servidor (ServicioConductor) valida y simula.

local ContextActionService = game:GetService("ContextActionService")
local HapticService = game:GetService("HapticService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local DatosRed = require(Compartido:WaitForChild("DatosRed"))
local FichaTren = require(Compartido:WaitForChild("FichaTren"))
local ModeloCabina = require(Compartido:WaitForChild("ModeloCabina"))
local Red = require(Compartido:WaitForChild("Red"))
local SACEM = require(Compartido:WaitForChild("SACEM"))
local Textos = require(Compartido:WaitForChild("Textos"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local canalEstado = red:WaitForChild("EstadoConductor") :: UnreliableRemoteEvent

local FUENTE = Font.fromEnum(Enum.Font.BuilderSansBold)
local MORADO = Color3.fromRGB(152, 29, 151)
local FONDO = Color3.fromRGB(24, 24, 30)

local function mandar(d: { [string]: any })
    intencion:FireServer(d)
end

local function nombre(id: string?): string
    local e = id and DatosRed.Estaciones[id]
    return if e then e.nombre else (id or "")
end

-- ===== Interfaz =====
local gui = Instance.new("ScreenGui")
gui.Name = "Conductor"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = jugador:WaitForChild("PlayerGui")

local function etiqueta(padre: Instance, texto: string, tam: UDim2, pos: UDim2): TextLabel
    local t = Instance.new("TextLabel")
    t.Size = tam
    t.Position = pos
    t.BackgroundColor3 = FONDO
    t.BackgroundTransparency = 0.25
    t.TextColor3 = Color3.new(1, 1, 1)
    t.FontFace = FUENTE
    t.TextScaled = true
    t.Text = texto
    t.Parent = padre
    return t
end

local function boton(padre: Instance, texto: string, tam: UDim2, pos: UDim2, fn: () -> ()): TextButton
    local b = Instance.new("TextButton")
    b.Size = tam
    b.Position = pos
    b.BackgroundColor3 = MORADO
    b.TextColor3 = Color3.new(1, 1, 1)
    b.FontFace = FUENTE
    b.TextScaled = true
    b.Text = texto
    b.AutoButtonColor = true
    b.Parent = padre
    b.Activated:Connect(fn)
    return b
end

-- Dispositivo para la ayuda y los mandos en pantalla.
local function dispositivo(): string
    local ultimo = UserInputService:GetLastInputType()
    if string.find(ultimo.Name, "Gamepad") then
        return "mando"
    end
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "celular"
    end
    return "pc"
end
local function textoAyuda(): string
    local d = dispositivo()
    return if d == "mando"
        then Textos.cabina.ayudaMando
        elseif d == "celular" then Textos.cabina.ayudaCelular
        else Textos.cabina.ayudaPC
end

-- Menú de turno.
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(440, 360)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.BackgroundColor3 = FONDO
menu.Visible = false
menu.Parent = gui
etiqueta(menu, Textos.cabina.turnoMenu, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 10))
local pedido = { sentido = "ida", modelo = "fm-86" }
local bIda: TextButton, bVuelta: TextButton, bFM: TextButton, bFE: TextButton
local function pintarMenu()
    bIda.BackgroundColor3 = if pedido.sentido == "ida" then MORADO else FONDO
    bVuelta.BackgroundColor3 = if pedido.sentido == "vuelta" then MORADO else FONDO
    bFM.BackgroundColor3 = if pedido.modelo == "fm-86" then MORADO else FONDO
    bFE.BackgroundColor3 = if pedido.modelo == "fe-07" then MORADO else FONDO
end
bIda = boton(menu, Textos.cabina.turnoIda, UDim2.new(1, -20, 0, 36), UDim2.fromOffset(10, 60), function()
    pedido.sentido = "ida"
    pintarMenu()
end)
bVuelta = boton(
    menu,
    Textos.cabina.turnoVuelta,
    UDim2.new(1, -20, 0, 36),
    UDim2.fromOffset(10, 100),
    function()
        pedido.sentido = "vuelta"
        pintarMenu()
    end
)
bFM = boton(menu, Textos.cabina.flotaFM86, UDim2.new(0.5, -15, 0, 36), UDim2.fromOffset(10, 145), function()
    pedido.modelo = "fm-86"
    pintarMenu()
end)
bFE = boton(menu, Textos.cabina.flotaFE07, UDim2.new(0.5, -15, 0, 36), UDim2.new(0.5, 5, 0, 145), function()
    pedido.modelo = "fe-07"
    pintarMenu()
end)
pintarMenu()
local ayudaMenu = etiqueta(menu, "", UDim2.new(1, -20, 0, 80), UDim2.fromOffset(10, 190))
ayudaMenu.TextWrapped = true
local estadoMenu = etiqueta(menu, "", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 275))
boton(menu, Textos.cabina.tomarTurno, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 310), function()
    mandar({ tipo = "turno", accion = "pedir", sentido = pedido.sentido, modelo = pedido.modelo })
end)

-- Selector de escenarios de capacitación (Fase 09B): aviso obligatorio y lista C1–C10.
local selector = Instance.new("Frame")
selector.Size = UDim2.fromOffset(520, 470)
selector.Position = UDim2.fromScale(0.5, 0.5)
selector.AnchorPoint = Vector2.new(0.5, 0.5)
selector.BackgroundColor3 = FONDO
selector.Visible = false
selector.Parent = gui
etiqueta(selector, Textos.capacitacionUI.elige, UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 8))
local avisoSel =
    etiqueta(selector, Textos.capacitacion.aviso, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 46))
avisoSel.BackgroundColor3 = Color3.fromRGB(120, 70, 10)
avisoSel.TextWrapped = true
local listaEsc = Instance.new("ScrollingFrame")
listaEsc.Size = UDim2.new(1, -20, 0, 250)
listaEsc.Position = UDim2.fromOffset(10, 94)
listaEsc.BackgroundTransparency = 1
listaEsc.AutomaticCanvasSize = Enum.AutomaticSize.Y
listaEsc.CanvasSize = UDim2.new()
listaEsc.Parent = selector
local capaLista = Instance.new("UIListLayout")
capaLista.Padding = UDim.new(0, 4)
capaLista.Parent = listaEsc
local descEsc = etiqueta(selector, "", UDim2.new(1, -20, 0, 48), UDim2.fromOffset(10, 350))
descEsc.TextWrapped = true
local estadoSel = etiqueta(selector, "", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 400))
local escenarioElegido = "c01"
local botonesEsc: { [string]: TextButton } = {}
for i = 1, 10 do
    local id = string.format("c%02d", i)
    botonesEsc[id] = boton(listaEsc, Textos.escenarios[id], UDim2.new(1, -8, 0, 30), UDim2.new(), function()
        escenarioElegido = id
        descEsc.Text = Textos.escenarios[id .. "d"]
        for otro, b in botonesEsc do
            b.BackgroundColor3 = if otro == id then MORADO else FONDO
        end
    end)
    botonesEsc[id].BackgroundColor3 = if id == "c01" then MORADO else FONDO
end
descEsc.Text = Textos.escenarios.c01d
boton(selector, Textos.capacitacionUI.empezar, UDim2.new(1, -20, 0, 36), UDim2.fromOffset(10, 426), function()
    mandar({ tipo = "turno", accion = "pedir", escenario = escenarioElegido })
end)

-- HUD de cabina.
local hud = Instance.new("Frame")
hud.Size = UDim2.fromScale(1, 1)
hud.BackgroundTransparency = 1
hud.Visible = false
hud.Parent = gui
local lVel = etiqueta(hud, "", UDim2.fromOffset(220, 44), UDim2.fromOffset(12, 12))
local lObj = etiqueta(hud, "", UDim2.fromOffset(220, 28), UDim2.fromOffset(12, 58))
local lModo = etiqueta(hud, "", UDim2.fromOffset(220, 28), UDim2.fromOffset(12, 88))
local lSig = etiqueta(hud, "", UDim2.fromOffset(320, 28), UDim2.fromOffset(12, 118))
local lGuia = etiqueta(hud, "", UDim2.fromOffset(320, 28), UDim2.fromOffset(12, 148))
local lPuertas = etiqueta(hud, "", UDim2.fromOffset(320, 28), UDim2.fromOffset(12, 178))
local lPos = etiqueta(hud, "", UDim2.fromOffset(90, 44), UDim2.fromOffset(236, 12))
local lProvisional =
    etiqueta(hud, Textos.cabina.provisional, UDim2.new(0.5, 0, 0, 26), UDim2.new(0.25, 0, 0, 8))
lProvisional.BackgroundColor3 = Color3.fromRGB(150, 90, 10)
local alarma = etiqueta(hud, "", UDim2.new(0.5, 0, 0, 54), UDim2.new(0.25, 0, 0.2, 0))
alarma.BackgroundColor3 = Color3.fromRGB(180, 20, 20)
alarma.Visible = false
local destello = Instance.new("Frame")
destello.Size = UDim2.fromScale(1, 1)
destello.BackgroundColor3 = Color3.fromRGB(255, 130, 20)
destello.BackgroundTransparency = 1
destello.Parent = hud
local radioLog = Instance.new("Frame")
radioLog.Size = UDim2.fromOffset(420, 150)
radioLog.Position = UDim2.new(0, 12, 1, -162)
radioLog.BackgroundTransparency = 1
radioLog.Parent = hud
local lista = Instance.new("UIListLayout")
lista.VerticalAlignment = Enum.VerticalAlignment.Bottom
lista.Parent = radioLog
local toasts = Instance.new("Frame")
toasts.Size = UDim2.new(0.4, 0, 0, 160)
toasts.Position = UDim2.new(0.3, 0, 0.3, 0)
toasts.BackgroundTransparency = 1
toasts.Parent = hud
Instance.new("UIListLayout").Parent = toasts
local ayudaHud = etiqueta(hud, "", UDim2.new(0.6, 0, 0, 22), UDim2.new(0.2, 0, 1, -26))
ayudaHud.BackgroundTransparency = 0.6

local function linea(padre: Instance, texto: string, color: Color3?, segundos: number)
    local t = etiqueta(padre, texto, UDim2.new(1, 0, 0, 26), UDim2.new())
    t.TextXAlignment = Enum.TextXAlignment.Left
    if color then
        t.BackgroundColor3 = color
    end
    if #padre:GetChildren() > 7 then
        for _, x in padre:GetChildren() do
            if x:IsA("TextLabel") then
                x:Destroy()
                break
            end
        end
    end
    task.delay(segundos, function()
        t:Destroy()
    end)
end
local function radio(texto: string)
    linea(radioLog, texto, Color3.fromRGB(20, 60, 90), 20)
end
local function toast(texto: string, grave: boolean?)
    linea(toasts, texto, if grave then Color3.fromRGB(150, 20, 20) else FONDO, 5)
end

-- Panel de resultado del turno.
local resultado = Instance.new("Frame")
resultado.Size = UDim2.fromOffset(480, 230)
resultado.Position = UDim2.fromScale(0.5, 0.45)
resultado.AnchorPoint = Vector2.new(0.5, 0.5)
resultado.BackgroundColor3 = FONDO
resultado.Visible = false
resultado.Parent = gui
local lResultado = etiqueta(resultado, "", UDim2.new(1, -20, 0, 60), UDim2.fromOffset(10, 10))
local lComponentes = etiqueta(resultado, "", UDim2.new(1, -20, 0, 90), UDim2.fromOffset(10, 76))
lComponentes.TextWrapped = true
boton(resultado, Textos.pasajeroUI.cerrar, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 180), function()
    resultado.Visible = false
end)

-- Botonera de cabina (celular y ratón): puertas, modo, radio, asistencias.
local botonera = Instance.new("Frame")
botonera.Size = UDim2.fromOffset(220, 400)
botonera.Position = UDim2.new(1, -232, 0.5, -200)
botonera.BackgroundTransparency = 1
botonera.Parent = hud
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(104, 44)
grid.CellPadding = UDim2.fromOffset(6, 6)
grid.Parent = botonera
local menuRadio = Instance.new("Frame")
menuRadio.Size = UDim2.fromOffset(240, 240)
menuRadio.Position = UDim2.new(1, -480, 0.5, -120)
menuRadio.BackgroundColor3 = FONDO
menuRadio.Visible = false
menuRadio.Parent = hud
Instance.new("UIListLayout").Parent = menuRadio
local menuAsist = Instance.new("Frame")
menuAsist.Size = UDim2.fromOffset(300, 170)
menuAsist.Position = UDim2.new(1, -540, 0.5, -85)
menuAsist.BackgroundColor3 = FONDO
menuAsist.Visible = false
menuAsist.Parent = hud
Instance.new("UIListLayout").Parent = menuAsist

-- ===== Estado =====
local st: { [string]: any }? = nil
local enCabina = false
local cab: ModeloCabina.Cabina? = nil
local leds: { Frame } = {}
local ultimaMatriz = ""
local origenCab: CFrame? = nil
local vistaExterior = false
local yaw, pitch = 0, 0
local posLocal = -6 -- posición que el jugador ve en el manipulador (se confirma con el estado)
local ultimoEmpuje = 0
local arilloActivo = false
local asist = { arillo = true, puertas = true, guiaParada = true }

local function manipulador(pos: number)
    pos = math.clamp(pos, -7, 5)
    if pos == posLocal then
        return
    end
    posLocal = pos
    mandar({ tipo = "manipulador", posicion = pos })
    -- Háptica por muesca: celular si lo admite; control en Gamepad1.
    pcall(function()
        local tipo = if UserInputService:GetLastInputType() == Enum.UserInputType.Touch
            then Enum.UserInputType.Touch
            else Enum.UserInputType.Gamepad1
        if HapticService:IsVibrationSupported(tipo) then
            HapticService:SetMotor(tipo, Enum.VibrationMotor.Small, 0.6)
            task.delay(0.06, function()
                HapticService:SetMotor(tipo, Enum.VibrationMotor.Small, 0)
            end)
        end
    end)
end

-- Paso del manipulador con topes: de T1 a N y de F6 a FU hay que empujar dos veces (0.5 s).
local function paso(dir: number)
    local destino = posLocal + dir
    local tope = (posLocal == 1 and dir < 0) or (posLocal == -6 and dir < 0) or (posLocal == 0 and dir > 0)
    if tope then
        local ahora = os.clock()
        if ahora - ultimoEmpuje > 0.5 then
            ultimoEmpuje = ahora
            return
        end
    end
    ultimoEmpuje = 0
    manipulador(destino)
end

local function arillo(activo: boolean)
    if activo == arilloActivo then
        return
    end
    arilloActivo = activo
    mandar({ tipo = "arillo", activo = activo })
    if not activo and posLocal > 0 then
        posLocal = -math.min(posLocal, 6) -- el servidor hace el mismo retorno
    end
end

local function puertas(accion: string, lado: string?)
    mandar({ tipo = "puertas", accion = accion, lado = lado })
end

local function cicloModo()
    local orden = { "PA", "CMC", "MAV" }
    local actual = st and st.modo or "PA"
    local i = table.find(orden, actual) or 1
    mandar({ tipo = "llaveC", modo = orden[(i % 3) + 1] })
end

-- Botonera.
local botones: { { any } } = {
    {
        Textos.cabina.ladoIzquierdo,
        function()
            puertas("lado", "izquierda")
        end,
    },
    {
        Textos.cabina.ladoDerecho,
        function()
            puertas("lado", "derecha")
        end,
    },
    {
        Textos.cabina.preparar,
        function()
            puertas("preparar")
        end,
    },
    {
        Textos.cabina.anuncio,
        function()
            puertas("anuncio")
        end,
    },
    {
        Textos.cabina.cierre,
        function()
            puertas("cerrar")
        end,
    },
    {
        Textos.cabina.secuencia,
        function()
            puertas("secuencia")
        end,
    },
    { Textos.cabina.llaveC, cicloModo },
    {
        Textos.cabina.vg,
        function()
            mandar({ tipo = "vg" })
        end,
    },
    {
        Textos.cabina.bocina,
        function()
            mandar({ tipo = "bocina" })
        end,
    },
    {
        Textos.cabina.pantografo,
        function()
            mandar({ tipo = "pantografo", arriba = not (st and st.panto) })
        end,
    },
    {
        Textos.cabina.radio,
        function()
            menuRadio.Visible = not menuRadio.Visible
        end,
    },
    {
        Textos.cabina.asistencias,
        function()
            -- Capacitación: sin asistencias.
            menuAsist.Visible = not menuAsist.Visible and not (st and st.escenario)
        end,
    },
    {
        Textos.capacitacionUI.estacionamiento,
        function()
            mandar({ tipo = "estacionamiento", activo = not (st and st.estacionamiento) })
        end,
    },
}
for _, b in botones do
    boton(botonera, b[1], UDim2.new(), UDim2.new(), b[2])
end
for _, m in
    {
        "enterado",
        "solicitarSalida",
        "solicitarCMC",
        "solicitarPA",
        "solicitarMAV",
        "informe",
        "rechazarOrden",
    }
do
    local clave = "menu" .. string.upper(string.sub(m, 1, 1)) .. string.sub(m, 2)
    boton(menuRadio, Textos.radio[clave] or m, UDim2.new(1, 0, 0, 36), UDim2.new(), function()
        mandar({ tipo = "radio", mensaje = m })
        menuRadio.Visible = false
    end)
end
local function botonAsist(texto: string, clave: string)
    local b: TextButton
    b = boton(menuAsist, "", UDim2.new(1, 0, 0, 40), UDim2.new(), function()
        asist[clave] = not asist[clave]
        mandar({ tipo = "asistencias", [clave] = asist[clave] })
        b.Text = texto .. ": " .. (if asist[clave] then "✓" else "✗")
        if clave == "arillo" and not asist.arillo then
            toast(
                Textos.f(
                    Textos.cabina.topeSinArillo,
                    { tope = math.floor(100 * Config.v.TopeCalificacionSinArillo) }
                )
            )
        end
    end)
    b.Text = texto .. ": ✓"
end
botonAsist(Textos.cabina.asistPuertas, "puertas")
botonAsist(Textos.cabina.asistArillo, "arillo")
botonAsist(Textos.cabina.asistGuia, "guiaParada")

-- Palanca táctil con muescas (celular): tocarla es empuñar el arillo.
local palanca = Instance.new("Frame")
palanca.Size = UDim2.fromOffset(90, 320)
palanca.Position = UDim2.new(0, 20, 0.5, -120)
palanca.BackgroundColor3 = Color3.fromRGB(40, 44, 48)
palanca.BackgroundTransparency = 0.2
palanca.Visible = false
palanca.Parent = hud
local muescas: { TextLabel } = {}
for i = 5, -7, -1 do
    local k = 5 - i
    local t = etiqueta(
        palanca,
        FichaTren.nombrePosicion(i),
        UDim2.new(1, -10, 0, 22),
        UDim2.fromOffset(5, 4 + k * 24)
    )
    t.BackgroundTransparency = 0.6
    muescas[i + 8] = t
end
local function posDesdeY(y: number): number
    local rel = (y - palanca.AbsolutePosition.Y - 4) / 24
    return 5 - math.clamp(math.floor(rel), 0, 12)
end
local toquePalanca: InputObject? = nil
palanca.InputBegan:Connect(function(input)
    if
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
    then
        toquePalanca = input
        arillo(true)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if
        toquePalanca
        and ((input :: any) == toquePalanca or input.UserInputType == Enum.UserInputType.MouseMovement)
    then
        manipulador(posDesdeY(input.Position.Y))
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if
        toquePalanca
        and ((input :: any) == toquePalanca or input.UserInputType == Enum.UserInputType.MouseButton1)
    then
        toquePalanca = nil
        arillo(false)
    end
end)

-- ===== Mandos de teclado y control =====
local ACCIONES = "CabinaConductor"
local function accion(_: string, estado: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
    local k = input.KeyCode
    local empieza = estado == Enum.UserInputState.Begin
    if k == Enum.KeyCode.Space or k == Enum.KeyCode.ButtonR1 then
        if empieza then
            arillo(true)
        elseif estado == Enum.UserInputState.End then
            arillo(false)
        end
        return Enum.ContextActionResult.Sink
    end
    if not empieza then
        return Enum.ContextActionResult.Sink
    end
    if k == Enum.KeyCode.W or k == Enum.KeyCode.ButtonR2 then
        paso(1)
    elseif k == Enum.KeyCode.S or k == Enum.KeyCode.ButtonL2 then
        paso(-1)
    elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.DPadLeft then
        puertas("lado", "izquierda")
    elseif k == Enum.KeyCode.E or k == Enum.KeyCode.DPadRight then
        puertas("lado", "derecha")
    elseif k == Enum.KeyCode.R or k == Enum.KeyCode.DPadUp then
        puertas("preparar")
    elseif k == Enum.KeyCode.F then
        puertas("anuncio")
    elseif k == Enum.KeyCode.G then
        puertas("cerrar")
    elseif k == Enum.KeyCode.ButtonA then
        puertas(if st and st.puertas == "aviso" then "cerrar" else "anuncio")
    elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.DPadDown then
        puertas("secuencia")
    elseif k == Enum.KeyCode.V or k == Enum.KeyCode.ButtonY then
        mandar({ tipo = "vg" })
    elseif k == Enum.KeyCode.H or k == Enum.KeyCode.ButtonB then
        mandar({ tipo = "bocina" })
    elseif k == Enum.KeyCode.P then
        mandar({ tipo = "pantografo", arriba = not (st and st.panto) })
    elseif k == Enum.KeyCode.T or k == Enum.KeyCode.ButtonX then
        menuRadio.Visible = not menuRadio.Visible
    elseif k == Enum.KeyCode.K then
        cicloModo()
    elseif k == Enum.KeyCode.C then
        -- Capacitación: vista de cabina obligatoria.
        vistaExterior = not vistaExterior and not (st and st.escenario)
    elseif k == Enum.KeyCode.N then
        mandar({ tipo = "estacionamiento", activo = not (st and st.estacionamiento) })
    end
    return Enum.ContextActionResult.Sink
end
local TECLAS = {
    Enum.KeyCode.W,
    Enum.KeyCode.S,
    Enum.KeyCode.Space,
    Enum.KeyCode.Q,
    Enum.KeyCode.E,
    Enum.KeyCode.R,
    Enum.KeyCode.F,
    Enum.KeyCode.G,
    Enum.KeyCode.Return,
    Enum.KeyCode.V,
    Enum.KeyCode.H,
    Enum.KeyCode.P,
    Enum.KeyCode.T,
    Enum.KeyCode.K,
    Enum.KeyCode.C,
    Enum.KeyCode.N,
    Enum.KeyCode.ButtonR1,
    Enum.KeyCode.ButtonR2,
    Enum.KeyCode.ButtonL2,
    Enum.KeyCode.DPadLeft,
    Enum.KeyCode.DPadRight,
    Enum.KeyCode.DPadUp,
    Enum.KeyCode.DPadDown,
    Enum.KeyCode.ButtonA,
    Enum.KeyCode.ButtonB,
    Enum.KeyCode.ButtonX,
    Enum.KeyCode.ButtonY,
}

-- ===== Cabina =====
local function controles(): any?
    local ok, modulo = pcall(function()
        return require(
                jugador:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule") :: ModuleScript
            ) :: any
    end)
    return if ok then modulo:GetControls() else nil
end

local function crearVisucab(c: ModeloCabina.Cabina)
    local sg = Instance.new("SurfaceGui")
    sg.Face = Enum.NormalId.Back
    sg.CanvasSize = Vector2.new(SACEM.ANCHO * 8, SACEM.ALTO * 8)
    sg.LightInfluence = 0
    sg.Adornee = c.visucab
    sg.Parent = c.visucab
    leds = {}
    for y = 1, SACEM.ALTO do
        for x = 1, SACEM.ANCHO do
            local f = Instance.new("Frame")
            f.BorderSizePixel = 0
            f.Size = UDim2.fromOffset(6, 6)
            f.Position = UDim2.fromOffset((x - 1) * 8 + 1, (y - 1) * 8 + 1)
            f.BackgroundColor3 = ModeloCabina.COLORES_LED[0]
            f.Parent = sg
            table.insert(leds, f)
        end
    end
end

local function pintarVisucab(e: { [string]: any })
    local clave =
        string.format("%s|%d|%s", tostring(e.marco), math.floor((e.objetivo or 0) + 0.5), tostring(e.fu))
    if clave == ultimaMatriz then
        return
    end
    ultimaMatriz = clave
    local matriz = SACEM.matriz({
        modo = e.modo,
        fu = e.fu == true,
        fuCausa = e.fuCausa,
        pitido = 0,
        enExceso = false,
        marco = e.marco,
        objetivo = e.objetivo or 0,
        supervision = 0,
    })
    local i = 0
    for y = 1, SACEM.ALTO do
        for x = 1, SACEM.ANCHO do
            i += 1
            leds[i].BackgroundColor3 = ModeloCabina.COLORES_LED[matriz[y][x]]
        end
    end
end

local function visibilidadPersonaje(visible: boolean)
    local personaje = jugador.Character
    if not personaje then
        return
    end
    for _, x in personaje:GetDescendants() do
        if x:IsA("BasePart") or x:IsA("Decal") then
            (x :: any).LocalTransparencyModifier = if visible then 0 else 1
        end
    end
    local h = personaje:FindFirstChildOfClass("Humanoid")
    if h then
        h.PlatformStand = not visible
    end
end

local function entrar()
    if enCabina then
        return
    end
    enCabina = true
    menu.Visible = false
    selector.Visible = false
    resultado.Visible = false
    local c = ModeloCabina.nuevo()
    c.modelo.Parent = workspace
    crearVisucab(c)
    cab = c
    ultimaMatriz = ""
    hud.Visible = true
    palanca.Visible = dispositivo() == "celular"
    ayudaHud.Text = textoAyuda()
    local ctl = controles()
    if ctl then
        ctl:Disable()
    end
    visibilidadPersonaje(false)
    ContextActionService:BindActionAtPriority(
        ACCIONES,
        accion,
        false,
        Enum.ContextActionPriority.High.Value,
        table.unpack(TECLAS)
    )
    yaw, pitch = 0, 0
    posLocal = -6
end

local function salir()
    if not enCabina then
        return
    end
    enCabina = false
    ContextActionService:UnbindAction(ACCIONES)
    if cab then
        cab.modelo:Destroy()
        cab = nil
    end
    hud.Visible = false
    st = nil
    origenCab = nil
    local ctl = controles()
    if ctl then
        ctl:Enable()
    end
    visibilidadPersonaje(true)
    local camara = workspace.CurrentCamera
    camara.CameraType = Enum.CameraType.Custom
    arilloActivo = false
end

-- Tras dibujar los trenes: cabina y personaje en el carro de cabeza.
table.insert(EstadoCliente.posDibujo, function()
    local e = st
    local c = cab
    if not enCabina or not e or not c then
        return
    end
    local marcos = EstadoCliente.marcos[e.tren]
    if not marcos or #marcos == 0 then
        return
    end
    local origen = ModeloCabina.origen(marcos, e.frente or 1)
    origenCab = origen
    local partes, cfs = ModeloCabina.cframes(c, origen)
    workspace:BulkMoveTo(partes, cfs, Enum.BulkMoveMode.FireCFrameChanged)
    local personaje = jugador.Character
    local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
    if raiz then
        raiz.CFrame = origen * CFrame.new(c.ojo.Position.X, 3, c.ojo.Position.Z + 1)
        raiz.AssemblyLinearVelocity = Vector3.zero
    end
end)

-- Cámara: puesto del conductor o vista exterior.
RunService.PreRender:Connect(function()
    if not enCabina or not origenCab or not cab then
        return
    end
    local camara = workspace.CurrentCamera
    camara.CameraType = Enum.CameraType.Scriptable
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local d = UserInputService:GetMouseDelta()
        yaw = math.clamp(yaw - d.X * 0.004, -1.1, 1.1)
        pitch = math.clamp(pitch - d.Y * 0.004, -0.5, 0.4)
    end
    local ojo = origenCab * cab.ojo
    if vistaExterior then
        local mps = Config.v.MetrosPorStud
        camara.CFrame =
            CFrame.lookAt((origenCab * CFrame.new(6 / mps, 4 / mps, -18 / mps)).Position, ojo.Position)
        camara.FieldOfView = 70
    else
        camara.CFrame = ojo * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
        camara.FieldOfView = 75
    end
end)
UserInputService.LastInputTypeChanged:Connect(function()
    if enCabina then
        palanca.Visible = dispositivo() == "celular"
        ayudaHud.Text = textoAyuda()
    end
    ayudaMenu.Text = textoAyuda()
end)

-- ===== Estado del servidor =====
local ultimoPitido = false
canalEstado.OnClientEvent:Connect(function(e: any)
    if type(e) ~= "table" then
        return
    end
    st = e
    if not enCabina then
        entrar()
    end
    local c = cab
    if c then
        ModeloCabina.actualizar(c, e)
        pintarVisucab(e)
    end
    if e.pos ~= posLocal and os.clock() - ultimoEmpuje > 0.3 then
        posLocal = e.pos
    end
    lVel.Text = Textos.f(Textos.conductor.velocidad, { velocidad = math.floor(e.v + 0.5) })
    lObj.Text = Textos.f(Textos.cabina.objetivo, { velocidad = math.floor((e.objetivo or 0) + 0.5) })
    lModo.Text = Textos.f(Textos.cabina.modo, { modo = e.modo })
    lPos.Text = FichaTren.nombrePosicion(e.pos)
    lPos.BackgroundColor3 = if e.pos > 0
        then Color3.fromRGB(30, 120, 50)
        elseif e.pos < 0 then Color3.fromRGB(150, 110, 20)
        else FONDO
    if e.pos == -7 then
        lPos.BackgroundColor3 = Color3.fromRGB(170, 20, 20)
    end
    lSig.Text = Textos.f(Textos.cabina.siguiente, { estacion = nombre(e.siguiente) })
        .. " · "
        .. Textos.f(Textos.cabina.destino, { estacion = nombre(e.destino) })
    lGuia.Visible = e.asistencias
        and e.asistencias.guiaParada
        and e.distancia ~= nil
        and math.abs(e.distancia) < 400
    if e.distancia then
        lGuia.Text = Textos.f(Textos.cabina.guiaParada, { metros = string.format("%.1f", e.distancia) })
        lGuia.BackgroundColor3 = if math.abs(e.distancia) <= Config.v.ToleranciaParadaJuegoM
            then Color3.fromRGB(30, 120, 50)
            else FONDO
    end
    lPuertas.Text = (
        if e.puertas == "cerradas"
            then Textos.conductor.puertasCerradas
            elseif e.puertas == "cerrando" then Textos.conductor.cerrandoPuertas
            else Textos.conductor.puertasAbiertas
    )
        .. (if e.lop then " · " .. Textos.cabina.lop else "")
        .. (if e.lado == "izquierda" then " · T1" elseif e.lado == "derecha" then " · T2" else "")
    lProvisional.Visible = e.provisional == true
    for i = -7, 5 do
        local t = muescas[i + 8]
        t.BackgroundTransparency = if i == e.pos then 0 else 0.6
    end
    EstadoCliente.cabina = e -- Fase 16: sonidos de cabina (FU, hombre muerto, pitido de SACEM)
    -- Alarmas grandes.
    if e.fu then
        alarma.Visible = true
        alarma.Text = if e.fuCausa == "sobrevelocidad"
            then Textos.cabina.fuSobrevelocidad
            elseif e.fuCausa == "hombreMuerto" then Textos.cabina.fuHombreMuerto
            elseif e.fuCausa == "modo" then Textos.cabina.fuModo
            else Textos.cabina.fu
        if e.v < 0.5 then
            alarma.Text ..= "\n" .. Textos.cabina.rearme
        end
    elseif e.alarmaHM then
        alarma.Visible = true
        alarma.Text = Textos.capacitacion.hombreMuerto
            .. string.format(
                " (%.1f s)",
                math.max(0, Config.v.TiempoHombreMuertoSegundos - (e.sinArillo or 0))
            )
    elseif e.dbo then
        alarma.Visible = true
        alarma.Text = Textos.capacitacion.noSalida
    elseif e.objeto then
        alarma.Visible = true
        alarma.Text = if e.escenario
            then Textos.f(Textos.capacitacionUI.objetoAdelante, { metros = math.floor(e.objeto) })
            else Textos.conductor.objetoEnVias
    elseif e.zonaAgua then
        alarma.Visible = true
        alarma.Text = Textos.conductor.restriccionInundacion
    elseif e.sinTension then
        alarma.Visible = true
        alarma.Text = Textos.capacitacionUI.sinTension
    elseif e.patina then
        alarma.Visible = true
        alarma.Text = Textos.cabina.patinaje
    else
        alarma.Visible = false
    end
    if e.pitido and not ultimoPitido then
        destello.BackgroundTransparency = 0.6
        task.delay(0.15, function()
            destello.BackgroundTransparency = 1
        end)
    end
    ultimoPitido = e.pitido == true
end)

-- ===== Mensajes fiables =====
local FALTAS = {
    ladoIncorrecto = Textos.conductor.ladoIncorrecto,
    oaVelocidad = Textos.cabina.oaVelocidad,
    cierreSinAnuncio = Textos.cabina.cierreSinAnuncio,
    traccionConPuertas = Textos.cabina.traccionConPuertas,
    modoSinAutorizacion = Textos.cabina.modoSinAutorizacion,
    pantografoEnMarcha = Textos.cabina.pantografoEnMarcha,
    frenazo = Textos.cabina.frenazo,
    pitido = Textos.cabina.sobrevelocidad,
    patinaje = Textos.cabina.patinaje,
    deslizamiento = Textos.cabina.patinaje,
}
local RECHAZOS = {
    modoEnMarcha = Textos.cabina.modoEnMarcha,
    noAlineado = Textos.cabina.noAlineado,
    sinLado = Textos.cabina.sinLado,
    puertasNoAbiertas = Textos.cabina.puertasNoAbiertas,
    puertasNoCerradas = Textos.cabina.puertasNoCerradas,
    vgFueraDeCMC = Textos.cabina.vgFueraDeCMC,
    sinAsistencia = Textos.cabina.sinAsistencia,
}
local INHIBICIONES = {
    puertas = Textos.cabina.inhPuertas,
    pantografo = Textos.cabina.inhPantografo,
    dbo = Textos.cabina.inhDBO,
}

eventoJuego.OnClientEvent:Connect(function(d: any)
    if type(d) ~= "table" or d.tipo ~= "conductor" or type(d.m) ~= "table" then
        return
    end
    local m = d.m
    if m.tipo == "espera" then
        estadoMenu.Text = Textos.f(Textos.cabina.esperandoTren, { estacion = nombre(m.estacion) })
        estadoSel.Text = estadoMenu.Text
    elseif m.tipo == "turno" and m.estado == "inicio" then
        estadoMenu.Text = ""
        estadoSel.Text = ""
        selector.Visible = false
        toast(Textos.f(Textos.conductor.turno, { terminal = nombre(m.destino) }))
    elseif m.tipo == "turno" and m.estado == "fin" then
        salir()
        local capacitacion = jugador:GetAttribute("MenuCapacitacion") == true
        if m.motivo ~= "destino" and not capacitacion then
            toast(Textos.cabina.finSinPago)
        end
        if capacitacion then
            selector.Visible = true -- el informe se abre encima (Informe.client)
        elseif m.motivo ~= "destino" then
            menu.Visible = jugador:GetAttribute("Rol") == "conductor"
        end
    elseif m.tipo == "resultado" then
        salir()
        local c = m.componentes or {}
        local function p(n: string): string
            local x = c[n]
            return if x then string.format("%d/%d", x.puntos, x.maximo) else "-"
        end
        lResultado.Text = Textos.f(Textos.conductor.finTurno, { calificacion = m.total, pesos = m.pesos })
        lComponentes.Text = Textos.f(Textos.cabina.componentesTurno, {
            p("paradas"),
            p("puertas"),
            p("puntualidad"),
            p("velocidad"),
            p("modos"),
            p("seguridad"),
            p("suavidad"),
            p("eventos"),
        })
        resultado.Visible = true
        menu.Visible = jugador:GetAttribute("Rol") == "conductor"
    elseif m.tipo == "radio" then
        local plantilla = Textos.radio[m.clave]
        if plantilla then
            local datos = table.clone(m.datos or {})
            if datos.estacion then
                datos.estacion = nombre(datos.estacion)
            end
            radio(Textos.f(plantilla, datos))
        end
    elseif m.tipo == "falta" then
        local texto = FALTAS[m.falta]
        if texto then
            toast(texto, true)
        end
    elseif m.tipo == "rechazo" then
        local texto = RECHAZOS[m.motivo]
        if texto then
            toast(texto)
        end
    elseif m.tipo == "inhibicion" then
        local texto = INHIBICIONES[m.motivo]
        if texto then
            toast(texto)
        end
    elseif m.tipo == "rearme" then
        toast(Textos.cabina.rearmado)
    elseif m.tipo == "llegada" then
        toast(
            if m.precisa
                then Textos.conductor.paradaCorrecta
                else Textos.f(
                    Textos.cabina.paradaError,
                    { metros = string.format("%.1f", math.abs(m.errorM)) }
                )
        )
    elseif m.tipo == "respuestaEvento" then
        toast(
            if m.correcta
                then Textos.f(Textos.cabina.respuestaCorrecta, { puntos = Config.v.PuntosRespuestaEvento })
                else Textos.cabina.respuestaIncorrecta,
            not m.correcta
        )
    elseif m.tipo == "rebasada" then
        toast(Textos.f(Textos.cabina.rebasada, { estacion = nombre(m.estacion) }), true)
    end
end)

-- Menú de turno según el rol.
local function revisarRol()
    local conductor = jugador:GetAttribute("Rol") == "conductor"
    if not conductor then
        menu.Visible = false
        selector.Visible = false
        jugador:SetAttribute("MenuCapacitacion", nil)
        if enCabina then
            mandar({ tipo = "turno", accion = "terminar" })
        end
    elseif not enCabina and jugador:GetAttribute("ConductorTren") == nil then
        ayudaMenu.Text = textoAyuda()
        local capacitacion = jugador:GetAttribute("MenuCapacitacion") == true
        menu.Visible = not capacitacion
        selector.Visible = capacitacion
    end
end
jugador:GetAttributeChangedSignal("Rol"):Connect(revisarRol)
jugador:GetAttributeChangedSignal("ConductorTren"):Connect(function()
    if jugador:GetAttribute("ConductorTren") == nil then
        salir()
    end
end)
revisarRol()
