--!strict
-- Informe y repetición del modo capacitación (Fase 09B §3.4–3.5; diseño final de la Fase 17 en
-- Cliente/HUD/InformeCapacitacion).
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

local HUD = script.Parent:WaitForChild("HUD")
local Componentes = require(HUD:WaitForChild("Componentes"))
local InformeCapacitacion = require(HUD:WaitForChild("InformeCapacitacion"))
local Tema = require(HUD:WaitForChild("Tema"))

local MARCOS = { "verde", "amarillo", "naranja", "cero", "triangulo", "fu" }

local gui = Componentes.pantalla("InformeCapacitacion", Tema.orden.dialogo)
gui.Parent = jugador:WaitForChild("PlayerGui")
Componentes.escalaAutomatica(gui)

local informe: { [string]: any }? = nil
local vista: InformeCapacitacion.Refs? = nil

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
local barra = InformeCapacitacion.barra(gui)

local function cerrarRepeticion()
    rep.activa = false
    barra.raiz.Visible = false
    if rep.tren then
        rep.tren.modelo:Destroy()
        rep.tren = nil
    end
    if rep.cab then
        rep.cab.modelo:Destroy()
        rep.cab = nil
    end
    workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    if vista then
        vista.raiz.Visible = informe ~= nil
    end
end

barra.pausa.Activated:Connect(function()
    rep.corriendo = not rep.corriendo
end)
for f, b in barra.factores do
    b.Activated:Connect(function()
        rep.factor = f
    end)
end
barra.cabina.Activated:Connect(function()
    rep.cabina = true
end)
barra.exterior.Activated:Connect(function()
    rep.cabina = false
end)
barra.cerrar.Activated:Connect(cerrarRepeticion)

local function abrirRepeticion()
    local inf = informe
    if not inf or not inf.pista or #inf.pista < 2 or not EstadoCliente.grafo then
        return
    end
    if vista then
        vista.raiz.Visible = false
    end
    barra.raiz.Visible = true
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
    barra.progreso.Size = UDim2.fromScale((rep.t - pista[1][1]) / math.max(total, 1e-3), 1)
    barra.tiempo.Text = Textos.f(Textos.capacitacionUI.tiempoRepeticion, {
        tiempo = string.format("%.0f", rep.t - pista[1][1]),
        velocidad = string.format("%.0f", a[4] * mps * 3.6),
    })
end)

-- ===== Informe =====
local function mostrar(inf: { [string]: any })
    informe = inf
    if vista then
        vista.raiz:Destroy()
    end
    local v = InformeCapacitacion.construir(gui, inf)
    v.repeticion.Activated:Connect(abrirRepeticion)
    v.cerrar.Activated:Connect(function()
        v.raiz.Visible = false
        informe = nil
    end)
    vista = v
end

eventoJuego.OnClientEvent:Connect(function(d: any)
    if type(d) == "table" and d.tipo == "conductor" and type(d.m) == "table" and d.m.tipo == "informe" then
        mostrar(d.m.informe)
    end
end)
