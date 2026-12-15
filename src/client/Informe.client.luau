--!strict
-- Informe y repetición del modo capacitación (Fase 09B §3.4–3.5; diseño provisional, el final es
-- de la Fase 17).
-- - Informe: aviso del INCADE, aprobado o no con la puntuación, criterios del §7, pasos del
--   procedimiento (✓/✗), faltas con su momento y su código, recomendación, gráfica de velocidad
--   real contra objetivo y límite, y línea de tiempo.
-- - Repetición: la pista del escenario (cuadros determinista del servidor) con un tren y la cabina
--   locales, vista de cabina o exterior, reproducir/pausa y ×1, ×2, ×4.
-- Nada de esto se guarda: el informe vive en la memoria del cliente hasta cerrarlo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local ModeloCabina = require(Compartido:WaitForChild("ModeloCabina"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent

local FUENTE = Font.fromEnum(Enum.Font.BuilderSans)
local FUENTE_B = Font.fromEnum(Enum.Font.BuilderSansBold)
local FONDO = Color3.fromRGB(24, 24, 30)
local MORADO = Color3.fromRGB(152, 29, 151)
-- Serie de la gráfica: real (azul), objetivo (naranja), límite (gris).
local AZUL, NARANJA, GRIS =
    Color3.fromRGB(51, 140, 237), Color3.fromRGB(231, 102, 36), Color3.fromRGB(156, 156, 156)
local MARCOS = { "verde", "amarillo", "naranja", "cero", "triangulo", "fu" }

local gui = Instance.new("ScreenGui")
gui.Name = "InformeCapacitacion"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5
gui.Parent = jugador:WaitForChild("PlayerGui")

local function texto(padre: Instance, t: string, tam: UDim2, pos: UDim2, negrita: boolean?): TextLabel
    local l = Instance.new("TextLabel")
    l.Size = tam
    l.Position = pos
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.new(1, 1, 1)
    l.FontFace = if negrita then FUENTE_B else FUENTE
    l.TextScaled = true
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.Text = t
    l.Parent = padre
    return l
end
local function boton(padre: Instance, t: string, tam: UDim2, pos: UDim2, fn: () -> ()): TextButton
    local b = Instance.new("TextButton")
    b.Size = tam
    b.Position = pos
    b.BackgroundColor3 = MORADO
    b.TextColor3 = Color3.new(1, 1, 1)
    b.FontFace = FUENTE_B
    b.TextScaled = true
    b.Text = t
    b.Parent = padre
    b.Activated:Connect(fn)
    return b
end

local panel = Instance.new("Frame")
panel.Size = UDim2.fromScale(0.9, 0.9)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = FONDO
panel.Visible = false
panel.Parent = gui

local informe: { [string]: any }? = nil

-- Segmento de recta con un Frame rotado.
local function segmento(padre: Instance, x1: number, y1: number, x2: number, y2: number, color: Color3)
    local dx, dy = x2 - x1, y2 - y1
    local largo = math.sqrt(dx * dx + dy * dy)
    if largo < 0.5 then
        return
    end
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = color
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.fromOffset(largo + 1, 2)
    f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    f.Rotation = math.deg(math.atan2(dy, dx))
    f.Parent = padre
end

local function grafica(padre: Instance, muestras: { { number } }, ancho: number, alto: number)
    local caja = Instance.new("Frame")
    caja.Size = UDim2.fromOffset(ancho, alto)
    caja.Position = UDim2.new(0, 10, 0, 0)
    caja.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    caja.ClipsDescendants = true
    caja.Parent = padre
    if #muestras < 2 then
        return caja
    end
    local tmax = muestras[#muestras][1]
    local vmax = 10
    for _, m in muestras do
        vmax = math.max(vmax, m[2], m[3], m[4])
    end
    vmax = math.ceil(vmax / 10) * 10
    local function X(t: number): number
        return t / math.max(tmax, 1) * ancho
    end
    local function Y(v: number): number
        return alto - v / vmax * (alto - 6)
    end
    for v = 0, vmax, 20 do
        local r = Instance.new("Frame")
        r.BorderSizePixel = 0
        r.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
        r.Size = UDim2.fromOffset(ancho, 1)
        r.Position = UDim2.fromOffset(0, Y(v))
        r.Parent = caja
    end
    local paso = math.max(1, math.floor(#muestras / 240))
    for serie, color in { [4] = GRIS, [3] = NARANJA, [2] = AZUL } do
        local prev = muestras[1]
        for i = 1 + paso, #muestras, paso do
            local m = muestras[i]
            segmento(caja, X(prev[1]), Y(prev[serie]), X(m[1]), Y(m[serie]), color)
            prev = m
        end
    end
    return caja
end

-- ===== Repetición =====
local rep = {
    activa = false,
    t = 0,
    factor = 1,
    corriendo = true,
    cabina = true,
    tren = nil :: any,
    cab = nil :: ModeloCabina.Cabina?,
}
local barra = Instance.new("Frame")
barra.Size = UDim2.new(1, 0, 0, 54)
barra.Position = UDim2.new(0, 0, 1, -54)
barra.BackgroundColor3 = FONDO
barra.Visible = false
barra.Parent = gui
local lTiempo = texto(barra, "", UDim2.fromOffset(120, 40), UDim2.fromOffset(10, 7), true)
local progreso = Instance.new("Frame")
progreso.Size = UDim2.new(0, 0, 0, 6)
progreso.Position = UDim2.fromOffset(0, 0)
progreso.BackgroundColor3 = MORADO
progreso.BorderSizePixel = 0
progreso.Parent = barra

local function cerrarRepeticion()
    rep.activa = false
    barra.Visible = false
    if rep.tren then
        rep.tren.modelo:Destroy()
        rep.tren = nil
    end
    if rep.cab then
        rep.cab.modelo:Destroy()
        rep.cab = nil
    end
    workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    panel.Visible = informe ~= nil
end

boton(barra, Textos.capacitacionUI.pausa, UDim2.fromOffset(110, 40), UDim2.fromOffset(140, 7), function()
    rep.corriendo = not rep.corriendo
end)
for i, f in { 1, 2, 4 } do
    boton(
        barra,
        Textos.f(Textos.capacitacionUI.velocidad, { factor = f }),
        UDim2.fromOffset(60, 40),
        UDim2.fromOffset(190 + i * 66, 7),
        function()
            rep.factor = f
        end
    )
end
boton(
    barra,
    Textos.capacitacionUI.vistaCabina,
    UDim2.fromOffset(100, 40),
    UDim2.fromOffset(470, 7),
    function()
        rep.cabina = true
    end
)
boton(
    barra,
    Textos.capacitacionUI.vistaExterior,
    UDim2.fromOffset(100, 40),
    UDim2.fromOffset(576, 7),
    function()
        rep.cabina = false
    end
)
boton(
    barra,
    Textos.capacitacionUI.cerrar,
    UDim2.fromOffset(100, 40),
    UDim2.fromOffset(682, 7),
    cerrarRepeticion
)

local function abrirRepeticion()
    local inf = informe
    if not inf or not inf.pista or #inf.pista < 2 or not EstadoCliente.grafo then
        return
    end
    panel.Visible = false
    barra.Visible = true
    rep.activa, rep.t, rep.factor, rep.corriendo = true, inf.pista[1][1], 1, true
    rep.tren = ModeloTren.nuevo("Repeticion")
    rep.tren.modelo.Parent = workspace
    local cab = ModeloCabina.nuevo()
    cab.modelo.Parent = workspace
    rep.cab = cab
end

-- Cuadro interpolado de la pista en el tiempo t.
local function cuadro(pista: { { number } }, t: number): ({ number }, { number }, number)
    local i = 1
    while i < #pista and pista[i + 1][1] <= t do
        i += 1
    end
    local a, b = pista[i], pista[math.min(i + 1, #pista)]
    local f = if b[1] > a[1] then math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) else 0
    return a, b, f
end

RunService.PreRender:Connect(function(dt: number)
    if not rep.activa or not informe then
        return
    end
    local pista = informe.pista
    local grafo = EstadoCliente.grafo
    if rep.corriendo then
        rep.t = math.min(rep.t + dt * rep.factor, pista[#pista][1])
    end
    local a, b, f = cuadro(pista, rep.t)
    local s = if a[2] == b[2] then a[3] + (b[3] - a[3]) * f else a[3]
    local marcos = grafo:marcos(a[2], s)
    local apertura = a[7]
    ModeloTren.colocar(rep.tren, marcos, apertura, apertura)
    local cab = rep.cab :: ModeloCabina.Cabina
    local origen = ModeloCabina.origen(marcos, grafo.aristas[a[2]].sentido)
    local mps = Config.v.MetrosPorStud
    ModeloCabina.actualizar(cab, {
        v = a[4] * mps * 3.6,
        pos = a[5],
        marco = MARCOS[a[6]] or "cero",
        objetivo = a[8],
        modo = "CMC",
        arillo = true,
        panto = true,
    })
    local partes, cfs = ModeloCabina.cframes(cab, origen)
    workspace:BulkMoveTo(partes, cfs, Enum.BulkMoveMode.FireCFrameChanged)
    local camara = workspace.CurrentCamera
    camara.CameraType = Enum.CameraType.Scriptable
    local ojo = origen * cab.ojo
    camara.CFrame = if rep.cabina
        then ojo
        else CFrame.lookAt((origen * CFrame.new(6 / mps, 4 / mps, -18 / mps)).Position, ojo.Position)
    local total = pista[#pista][1] - pista[1][1]
    progreso.Size = UDim2.new((rep.t - pista[1][1]) / math.max(total, 1e-3), 0, 0, 6)
    lTiempo.Text = string.format("%.0f s · %.0f km/h", rep.t - pista[1][1], a[4] * mps * 3.6)
end)

-- ===== Informe =====
local function mostrar(inf: { [string]: any })
    informe = inf
    for _, x in panel:GetChildren() do
        x:Destroy()
    end
    local motivo = Textos.capacitacionUI["motivo" .. string.upper(string.sub(inf.motivo, 1, 1)) .. string.sub(
        inf.motivo,
        2
    )] or inf.motivo
    local puntos = math.floor(inf.puntuacion * 100 + 0.5)
    texto(
        panel,
        Textos.capacitacionUI.informe .. " · " .. (Textos.escenarios[inf.escenario] or inf.escenario),
        UDim2.new(1, -20, 0, 30),
        UDim2.fromOffset(10, 8),
        true
    )
    local aviso = texto(panel, Textos.capacitacion.aviso, UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 40))
    aviso.TextColor3 = Color3.fromRGB(255, 200, 120)
    local veredicto = texto(
        panel,
        Textos.f(
            if inf.aprobado then Textos.capacitacionUI.aprobado else Textos.capacitacionUI.noAprobado,
            { puntos = puntos }
        )
            .. " · "
            .. Textos.f(Textos.capacitacionUI.terminado, { motivo = motivo }),
        UDim2.new(1, -20, 0, 30),
        UDim2.fromOffset(10, 66),
        true
    )
    veredicto.TextColor3 = if inf.aprobado
        then Color3.fromRGB(90, 220, 120)
        else Color3.fromRGB(255, 110, 110)
    local recomendacion = if inf.aprobado
        then Textos.capacitacionUI.recomendacionAprobado
        elseif inf.grave then Textos.capacitacionUI.recomendacionGrave
        else Textos.capacitacionUI.recomendacionPasos
    texto(panel, recomendacion, UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 98))

    -- Columna izquierda: gráfica y línea de tiempo.
    local izq = Instance.new("Frame")
    izq.Size = UDim2.new(0.58, -10, 1, -180)
    izq.Position = UDim2.fromOffset(0, 126)
    izq.BackgroundTransparency = 1
    izq.Parent = panel
    texto(izq, Textos.capacitacionUI.graficaLeyenda, UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 0))
    local g = grafica(izq, inf.muestras or {}, math.max(panel.AbsoluteSize.X * 0.55, 300), 160)
    g.Position = UDim2.fromOffset(10, 22)
    local linea = Instance.new("ScrollingFrame")
    linea.Size = UDim2.new(1, -20, 1, -196)
    linea.Position = UDim2.fromOffset(10, 190)
    linea.BackgroundTransparency = 1
    linea.AutomaticCanvasSize = Enum.AutomaticSize.Y
    linea.CanvasSize = UDim2.new()
    linea.Parent = izq
    Instance.new("UIListLayout").Parent = linea
    for _, e in inf.linea or {} do
        local detalle = if e.tipo == "falta"
            then (Textos.faltas[e.detalle] or tostring(e.detalle))
            else tostring(e.detalle or "")
        local l = texto(
            linea,
            string.format("%6.1f s · %s %s", e.t, e.tipo, detalle),
            UDim2.new(1, 0, 0, 18),
            UDim2.new()
        )
        if e.tipo == "falta" then
            l.TextColor3 = Color3.fromRGB(255, 120, 120)
        end
    end

    -- Columna derecha: criterios, pasos y faltas con código.
    local der = Instance.new("ScrollingFrame")
    der.Size = UDim2.new(0.42, -10, 1, -180)
    der.Position = UDim2.new(0.58, 0, 0, 126)
    der.BackgroundTransparency = 1
    der.AutomaticCanvasSize = Enum.AutomaticSize.Y
    der.CanvasSize = UDim2.new()
    der.Parent = panel
    Instance.new("UIListLayout").Parent = der
    for _, c in
        { "parada", "puertas", "velocidad", "modos", "senales", "incidentes", "comunicacion", "suavidad" }
    do
        local v = inf.criterios and inf.criterios[c]
        if v then
            texto(
                der,
                Textos.f(Textos.capacitacionUI.criterio, { criterio = c, puntos = math.floor(v * 100 + 0.5) }),
                UDim2.new(1, 0, 0, 18),
                UDim2.new()
            )
        end
    end
    for _, p in inf.pasos or {} do
        local nombrePaso = Textos.procedimiento[p.id] or p.id
        local l = texto(
            der,
            Textos.f(
                if p.cumplido then Textos.capacitacionUI.pasoCumplido else Textos.capacitacionUI.pasoFaltante,
                { paso = nombrePaso }
            ),
            UDim2.new(1, 0, 0, 20),
            UDim2.new()
        )
        l.TextColor3 = if p.cumplido then Color3.fromRGB(120, 230, 140) else Color3.fromRGB(255, 120, 120)
    end
    for _, f in inf.faltas or {} do
        local l = texto(
            der,
            Textos.f(
                Textos.capacitacionUI.faltaEn,
                { tiempo = string.format("%.1f", f.t), falta = Textos.faltas[f.codigo] or f.codigo }
            ) .. (if f.dam then " (DAM)" else ""),
            UDim2.new(1, 0, 0, 20),
            UDim2.new()
        )
        l.TextColor3 = Color3.fromRGB(255, 160, 120)
    end
    texto(der, Textos.capacitacionUI.procedimientoJuego, UDim2.new(1, 0, 0, 16), UDim2.new()).TextColor3 =
        GRIS

    boton(
        panel,
        Textos.capacitacionUI.repeticion,
        UDim2.fromOffset(180, 40),
        UDim2.new(0, 10, 1, -50),
        abrirRepeticion
    )
    boton(
        panel,
        Textos.capacitacionUI.cerrar,
        UDim2.fromOffset(140, 40),
        UDim2.new(0, 200, 1, -50),
        function()
            panel.Visible = false
            informe = nil
        end
    )
    panel.Visible = true
end

eventoJuego.OnClientEvent:Connect(function(d: any)
    if type(d) == "table" and d.tipo == "conductor" and type(d.m) == "table" and d.m.tipo == "informe" then
        mostrar(d.m.informe)
    end
end)
