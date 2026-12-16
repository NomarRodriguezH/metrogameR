--!strict
-- Conductor en el cliente (Fase 09 §3.4–3.6; interfaz final de la Fase 17 en Cliente/HUD/HUDConductor).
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
local EstadoDelta = require(Compartido:WaitForChild("EstadoDelta"))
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

local HUD = script.Parent:WaitForChild("HUD")
local Componentes = require(HUD:WaitForChild("Componentes"))
local HUDConductor = require(HUD:WaitForChild("HUDConductor"))
local Tema = require(HUD:WaitForChild("Tema"))

local function mandar(d: { [string]: any })
    intencion:FireServer(d)
end

local function nombre(id: string?): string
    local e = id and DatosRed.Estaciones[id]
    return if e then e.nombre else (id or "")
end

-- ===== Interfaz (Cliente/HUD/HUDConductor) =====
local guiDialogo = Componentes.pantalla("ConductorDialogos", Tema.orden.dialogo)
local guiCabina = Componentes.pantalla("Conductor", Tema.orden.cabina)
local menuT = HUDConductor.menuTurno(guiDialogo)
local sel = HUDConductor.selector(guiDialogo)
local resultado = HUDConductor.resultado(guiDialogo)
local ui = HUDConductor.cabina(guiCabina, HUDConductor.sistema("A"))
guiDialogo.Parent = jugador:WaitForChild("PlayerGui")
guiCabina.Parent = jugador:WaitForChild("PlayerGui")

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
-- Acomoda la cabina al área segura de la pantalla y al dispositivo (Fase 17).
local function ajustarCabina()
    local t = guiCabina.AbsoluteSize
    local w, h = Componentes.escalar(guiCabina, t.X, t.Y)
    HUDConductor.ajustar(ui, w, h, dispositivo() == "celular")
end
guiCabina:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustarCabina)
ajustarCabina()
Componentes.escalaAutomatica(guiDialogo)

local function textoAyuda(): string
    local d = dispositivo()
    return if d == "mando"
        then Textos.cabina.ayudaMando
        elseif d == "celular" then Textos.cabina.ayudaCelular
        else Textos.cabina.ayudaPC
end

-- Menú de turno.
local pedido = { sentido = "ida", modelo = "fm-86" }
local function pintarMenu()
    HUDConductor.pintarMenu(menuT, pedido.sentido, pedido.modelo)
end
menuT.ida.Activated:Connect(function()
    pedido.sentido = "ida"
    pintarMenu()
end)
menuT.vuelta.Activated:Connect(function()
    pedido.sentido = "vuelta"
    pintarMenu()
end)
menuT.fm86.Activated:Connect(function()
    pedido.modelo = "fm-86"
    pintarMenu()
end)
menuT.fe07.Activated:Connect(function()
    pedido.modelo = "fe-07"
    pintarMenu()
end)
pintarMenu()
menuT.tomar.Activated:Connect(function()
    mandar({ tipo = "turno", accion = "pedir", sentido = pedido.sentido, modelo = pedido.modelo })
end)

-- Selector de escenarios de capacitación (Fase 09B): aviso obligatorio y lista C1–C10.
local escenarioElegido = "c01"
for id, b in sel.botones do
    b.Activated:Connect(function()
        escenarioElegido = id
        HUDConductor.elegirEscenario(sel, id)
    end)
end
HUDConductor.elegirEscenario(sel, escenarioElegido)
sel.empezar.Activated:Connect(function()
    mandar({ tipo = "turno", accion = "pedir", escenario = escenarioElegido })
end)

-- Radio, avisos y resultado.
local function radio(texto: string)
    local t = HUDConductor.linea(ui.radioLog, texto, "radio", 4)
    task.delay(20, function()
        if t.Parent then
            t:Destroy()
        end
    end)
end
local function toast(texto: string, grave: boolean?)
    local t =
        HUDConductor.linea(ui.avisos, texto, if grave then "grave" else "info", Config.v.MaxAvisosVisibles)
    task.delay(Config.v.DuracionAvisoSegundos, function()
        if t.Parent then
            t:Destroy()
        end
    end)
end
resultado.cerrar.Activated:Connect(function()
    resultado.raiz.Visible = false
end)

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

-- Botonera (celular y ratón): puertas, modo, radio, asistencias, estacionamiento y vista.
local function alternarVista()
    -- Capacitación: vista de cabina obligatoria.
    vistaExterior = not vistaExterior and not (st and st.escenario)
    HUDConductor.vista(ui, vistaExterior, dispositivo() == "celular")
end
local ACCION_BOTON: { [string]: () -> () } = {
    ladoIzquierdo = function()
        puertas("lado", "izquierda")
    end,
    ladoDerecho = function()
        puertas("lado", "derecha")
    end,
    preparar = function()
        puertas("preparar")
    end,
    anuncio = function()
        puertas("anuncio")
    end,
    cierre = function()
        puertas("cerrar")
    end,
    secuencia = function()
        puertas("secuencia")
    end,
    llaveC = cicloModo,
    vg = function()
        mandar({ tipo = "vg" })
    end,
    bocina = function()
        mandar({ tipo = "bocina" })
    end,
    pantografo = function()
        mandar({ tipo = "pantografo", arriba = not (st and st.panto) })
    end,
    radio = function()
        ui.menuRadio.Visible = not ui.menuRadio.Visible
    end,
    asistencias = function()
        -- Capacitación: sin asistencias.
        ui.menuAsist.Visible = not ui.menuAsist.Visible and not (st and st.escenario)
    end,
    estacionamiento = function()
        mandar({ tipo = "estacionamiento", activo = not (st and st.estacionamiento) })
    end,
    vista = alternarVista,
}
for clave, b in ui.botones do
    b.Activated:Connect(ACCION_BOTON[clave])
end
for m, b in ui.botonesRadio do
    b.Activated:Connect(function()
        mandar({ tipo = "radio", mensaje = m })
        ui.menuRadio.Visible = false
    end)
end
for _, a in HUDConductor.ASISTENCIAS do
    local b = ui.botonesAsist[a.clave]
    b.Activated:Connect(function()
        local clave = a.clave
        asist[clave] = not asist[clave]
        mandar({ tipo = "asistencias", [clave] = asist[clave] })
        b.Text = Textos.f(
            if asist[clave] then Textos.cabina.asistActiva else Textos.cabina.asistInactiva,
            { asistencia = a.texto }
        )
        if clave == "arillo" and not asist.arillo then
            toast(
                Textos.f(
                    Textos.cabina.topeSinArillo,
                    { tope = math.floor(100 * Config.v.TopeCalificacionSinArillo) }
                )
            )
        end
    end)
end

-- Palanca táctil con muescas (celular): tocarla es empuñar el arillo.
local palanca = ui.palanca
local function posDesdeY(y: number): number
    local rel = (y - palanca.AbsolutePosition.Y) / math.max(palanca.AbsoluteSize.Y / 13, 1)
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
        ui.menuRadio.Visible = not ui.menuRadio.Visible
    elseif k == Enum.KeyCode.K then
        cicloModo()
    elseif k == Enum.KeyCode.C then
        alternarVista()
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
    menuT.raiz.Visible = false
    sel.raiz.Visible = false
    resultado.raiz.Visible = false
    local c = ModeloCabina.nuevo()
    c.modelo.Parent = workspace
    crearVisucab(c)
    cab = c
    ultimaMatriz = ""
    ui.raiz.Visible = true
    vistaExterior = false
    ajustarCabina()
    HUDConductor.vista(ui, false, dispositivo() == "celular")
    ui.ayuda.Text = textoAyuda()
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
    ui.raiz.Visible = false
    ui.menuRadio.Visible = false
    ui.menuAsist.Visible = false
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
        ajustarCabina()
        ui.ayuda.Text = textoAyuda()
    end
    menuT.ayuda.Text = textoAyuda()
end)

-- ===== Estado del servidor =====
local ultimoPitido = false
local receptor = EstadoDelta.receptor()
canalEstado.OnClientEvent:Connect(function(m: any)
    if type(m) ~= "table" then
        return
    end
    -- Fase 18: completo o diferencia contra el último completo (EstadoDelta).
    local e = EstadoDelta.recibir(receptor, m)
    if not e then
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
    HUDConductor.pintar(ui, e)
    EstadoCliente.cabina = e -- Fase 16: sonidos de cabina (FU, hombre muerto, pitido de SACEM)
    if e.pitido and not ultimoPitido then
        ui.destello.BackgroundTransparency = 0.6
        task.delay(0.15, function()
            ui.destello.BackgroundTransparency = 1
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
        menuT.estado.Text = Textos.f(Textos.cabina.esperandoTren, { estacion = nombre(m.estacion) })
        sel.estado.Text = menuT.estado.Text
    elseif m.tipo == "turno" and m.estado == "inicio" then
        menuT.estado.Text = ""
        sel.estado.Text = ""
        sel.raiz.Visible = false
        toast(Textos.f(Textos.conductor.turno, { terminal = nombre(m.destino) }))
    elseif m.tipo == "turno" and m.estado == "fin" then
        salir()
        local capacitacion = jugador:GetAttribute("MenuCapacitacion") == true
        if m.motivo ~= "destino" and not capacitacion then
            toast(Textos.cabina.finSinPago)
        end
        if capacitacion then
            sel.raiz.Visible = true -- el informe se abre encima (Informe.client)
        elseif m.motivo ~= "destino" then
            menuT.raiz.Visible = jugador:GetAttribute("Rol") == "conductor"
        end
    elseif m.tipo == "resultado" then
        salir()
        HUDConductor.mostrarResultado(resultado, m)
        menuT.raiz.Visible = jugador:GetAttribute("Rol") == "conductor"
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
        menuT.raiz.Visible = false
        sel.raiz.Visible = false
        jugador:SetAttribute("MenuCapacitacion", nil)
        if enCabina then
            mandar({ tipo = "turno", accion = "terminar" })
        end
    elseif not enCabina and jugador:GetAttribute("ConductorTren") == nil then
        menuT.ayuda.Text = textoAyuda()
        local capacitacion = jugador:GetAttribute("MenuCapacitacion") == true
        menuT.raiz.Visible = not capacitacion
        sel.raiz.Visible = capacitacion
    end
end
jugador:GetAttributeChangedSignal("Rol"):Connect(revisarRol)
jugador:GetAttributeChangedSignal("ConductorTren"):Connect(function()
    if jugador:GetAttribute("ConductorTren") == nil then
        salir()
    end
end)
revisarRol()
