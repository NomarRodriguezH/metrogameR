--!strict
-- Panel de instructor del modo capacitación (Fase 09B §3.7; diseño provisional).
-- Solo aparece si el servidor manda «instructorEstado» (Studio o servidor privado con el jugador en
-- InstructoresCapacitacion). El servidor valida cada acción otra vez.
-- - Aprendices en escenario con su tren, velocidad, modo, siguiente estación y estado.
-- - Mapa simple del tramo: Pantitlán – Agrícola Oriental – Canal de San Juan con el tren.
-- - Acciones: autorizar o negar modos, DBO, marcha de seguridad, pérdida de energía, falla de
--   pantógrafo, ocupación intempestiva, objeto en la vía, lluvia, pausa y mensaje de texto (el
--   servidor lo filtra con TextService y solo lo ve el aprendiz).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local DatosRed = require(Compartido:WaitForChild("DatosRed"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent

local FUENTE = Font.fromEnum(Enum.Font.BuilderSansBold)
local FONDO = Color3.fromRGB(24, 24, 30)
local MORADO = Color3.fromRGB(152, 29, 151)
local T = Textos.capacitacionUI

local gui = Instance.new("ScreenGui")
gui.Name = "Instructor"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(360, 520)
panel.Position = UDim2.new(0, 10, 0.5, -260)
panel.BackgroundColor3 = FONDO
panel.BackgroundTransparency = 0.1
panel.Parent = gui

local function etiqueta(padre: Instance, texto: string, alto: number): TextLabel
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -10, 0, alto)
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.new(1, 1, 1)
    t.FontFace = FUENTE
    t.TextScaled = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = texto
    t.Parent = padre
    return t
end
local lista = Instance.new("UIListLayout")
lista.Padding = UDim.new(0, 4)
lista.Parent = panel
etiqueta(panel, T.instructorPanel, 26)
local lAprendiz = etiqueta(panel, T.instructorSinAprendiz, 20)
local lEstado = etiqueta(panel, "", 18)

-- Mapa del tramo: barra con las tres estaciones y el tren del aprendiz.
local mapa = Instance.new("Frame")
mapa.Size = UDim2.new(1, -10, 0, 36)
mapa.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
mapa.Parent = panel
local ESTACIONES = { "LA-01", "LA-02", "LA-03" }
for i, id in ESTACIONES do
    local m = Instance.new("TextLabel")
    m.Size = UDim2.fromOffset(90, 14)
    m.Position = UDim2.new((i - 1) / 2, -45, 0, 20)
    m.BackgroundTransparency = 1
    m.TextColor3 = Color3.fromRGB(200, 200, 200)
    m.FontFace = FUENTE
    m.TextScaled = true
    m.Text = DatosRed.Estaciones[id] and DatosRed.Estaciones[id].nombre or id
    m.Parent = mapa
end
local marcaTren = Instance.new("Frame")
marcaTren.Size = UDim2.fromOffset(12, 12)
marcaTren.AnchorPoint = Vector2.new(0.5, 0)
marcaTren.BackgroundColor3 = Color3.fromRGB(255, 160, 30)
marcaTren.Position = UDim2.fromScale(0, 0.1)
marcaTren.Parent = mapa

local aprendiz: number? = nil
local function accion(nombre: string, datos: { [string]: any }?)
    intencion:FireServer({ tipo = "instructor", accion = nombre, aprendiz = aprendiz, datos = datos })
end
local grid = Instance.new("Frame")
grid.Size = UDim2.new(1, -10, 0, 300)
grid.BackgroundTransparency = 1
grid.Parent = panel
local capa = Instance.new("UIGridLayout")
capa.CellSize = UDim2.fromOffset(170, 32)
capa.CellPadding = UDim2.fromOffset(6, 4)
capa.Parent = grid
local function boton(texto: string, fn: () -> ())
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = MORADO
    b.TextColor3 = Color3.new(1, 1, 1)
    b.FontFace = FUENTE
    b.TextScaled = true
    b.Text = texto
    b.Parent = grid
    b.Activated:Connect(fn)
end
for _, m in { "CMC", "MAV", "PA" } do
    boton(Textos.f(T.instructorAutorizar, { modo = m }), function()
        accion("autorizar" .. m)
    end)
end
boton(Textos.radio.modoNegado:gsub("{tren}", "—"):gsub("{modo}", "MAV"), function()
    accion("negarMAV")
end)
for _, par in
    {
        { T.instructorDBO, "dbo" },
        { T.instructorMarcha, "marchaSeguridad" },
        { T.instructorEnergia, "energia" },
        { T.instructorPantografo, "pantografo" },
        { T.instructorOcupacion, "ocupacion" },
        { T.instructorObjeto, "objeto" },
        { T.instructorLluvia, "lluvia" },
        { T.instructorPausa, "pausa" },
    }
do
    boton(par[1], function()
        accion(par[2])
    end)
end
local caja = Instance.new("TextBox")
caja.Size = UDim2.new(1, -10, 0, 30)
caja.PlaceholderText = T.instructorMensaje
caja.Text = ""
caja.ClearTextOnFocus = false
caja.TextScaled = true
caja.FontFace = FUENTE
caja.Parent = panel
local enviar = Instance.new("TextButton")
enviar.Size = UDim2.new(1, -10, 0, 30)
enviar.BackgroundColor3 = MORADO
enviar.TextColor3 = Color3.new(1, 1, 1)
enviar.FontFace = FUENTE
enviar.TextScaled = true
enviar.Text = T.instructorEnviar
enviar.Parent = panel
enviar.Activated:Connect(function()
    local t = string.sub(caja.Text, 1, 200)
    if t ~= "" then
        accion("mensaje", { texto = t })
        caja.Text = ""
    end
end)

local trenAprendiz: number? = nil
eventoJuego.OnClientEvent:Connect(function(d: any)
    if type(d) ~= "table" or d.tipo ~= "instructorEstado" then
        return
    end
    gui.Enabled = true
    local a = d.aprendices and d.aprendices[1]
    if not a then
        aprendiz, trenAprendiz = nil, nil
        lAprendiz.Text = T.instructorSinAprendiz
        lEstado.Text = ""
        return
    end
    aprendiz, trenAprendiz = a.userId, a.tren
    lAprendiz.Text = Textos.f(T.instructorAprendiz, { nombre = a.nombre })
        .. " · "
        .. (Textos.escenarios[a.escenario] or a.escenario)
    lEstado.Text = string.format(
        "%.0f km/h · %s · %s%s%s%s",
        a.v or 0,
        tostring(a.modo),
        a.siguiente and DatosRed.Estaciones[a.siguiente] and DatosRed.Estaciones[a.siguiente].nombre or "",
        if a.dbo then " · DBO" else "",
        if a.sinTension then " · 0 V" else "",
        if a.pausado then " · ⏸" else ""
    )
end)

-- Posición del tren del aprendiz en el mapa (con el estado replicado de los trenes).
task.spawn(function()
    while true do
        task.wait(0.5)
        local g = EstadoCliente.grafo
        local t = trenAprendiz and EstadoCliente.trenes[trenAprendiz]
        if g and t and DatosRed.Estaciones["LA-01"] then
            local a = g.aristas[t.arista]
            if a then
                local d = a.d0 + a.sentido * t.s
                local traza = g.geo and g.geo.trazas and g.geo.trazas.A
                local d1 = traza and traza:estacion("LA-01").d
                local d3 = traza and traza:estacion("LA-03").d
                if d1 and d3 then
                    marcaTren.Position = UDim2.fromScale(math.clamp((d - d1) / (d3 - d1), 0, 1), 0.1)
                end
            end
        end
    end
end)
