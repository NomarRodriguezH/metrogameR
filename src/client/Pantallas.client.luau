--!strict
-- Pantallas de andén y de vestíbulo (Fase 05 §3.5). Cada parte «Pantalla» o «PantallaVestibulo»
-- del generador recibe una SurfaceGui. La cuenta del próximo tren se calcula aquí con el estado de
-- RenderTrenes (EstadoCliente), el perfil ideal y las salidas replicadas; se recalcula cada
-- segundo y entre medio baja en tiempo real.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local Horario = require(Compartido:WaitForChild("Horario"))
local Llegadas = require(Compartido:WaitForChild("Llegadas"))
local PaqueteTrenes = require(Compartido:WaitForChild("PaqueteTrenes"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local red = Red.obtener(ReplicatedStorage)
local estadoServicio = red:WaitForChild("EstadoServicio")

type Pantalla = { parte: BasePart, texto: TextLabel, eta: number?, calculado: number }

local pantallas: { Pantalla } = {}

-- Fase 10: texto del evento de servicio (alterna con el tiempo de llegada cada 4 s) y
-- «Servicio restablecido» durante 20 s al terminar.
local textoEvento: string? = nil
local restablecidoHasta = 0
local function leerEvento()
    local e = estadoServicio:GetAttribute("EventoActivo")
    local antes = textoEvento
    if type(e) == "string" and string.find(e, '"tipo":"lluvia"', 1, true) then
        textoEvento = Textos.anden.lluvia
    elseif type(e) == "string" and string.find(e, '"tipo":"objeto"', 1, true) then
        textoEvento = Textos.anden.objetoEnVias
    else
        textoEvento = nil
        if antes then
            restablecidoHasta = os.clock() + 20
        end
    end
end
estadoServicio:GetAttributeChangedSignal("EventoActivo"):Connect(leerEvento)
leerEvento()
local perfiles: { [string]: Horario.Perfil } = {}
local grafoPerfiles: any = nil

local function crear(parte: BasePart)
    local gui = Instance.new("SurfaceGui")
    gui.Name = "Pantalla"
    gui.Face = Enum.NormalId.Front
    gui.PixelsPerStud = 50
    gui.LightInfluence = 0
    local etiqueta = Instance.new("TextLabel")
    etiqueta.Size = UDim2.fromScale(1, 1)
    etiqueta.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
    etiqueta.TextColor3 = Color3.fromRGB(255, 190, 60)
    etiqueta.TextScaled = true
    etiqueta.Font = Enum.Font.Code
    etiqueta.Text = ""
    etiqueta.Parent = gui
    gui.Parent = parte
    table.insert(pantallas, { parte = parte, texto = etiqueta, eta = nil, calculado = 0 })
end

local function revisar(x: Instance)
    if (x.Name == "Pantalla" or x.Name == "PantallaVestibulo") and x:IsA("BasePart") then
        crear(x)
    end
end
for _, x in workspace:GetDescendants() do
    revisar(x)
end
workspace.DescendantAdded:Connect(revisar)
workspace.DescendantRemoving:Connect(function(x)
    for i, p in pantallas do
        if p.parte == x then
            table.remove(pantallas, i)
            break
        end
    end
end)

local function salidas(): { [number]: number }
    local r = {}
    local texto = estadoServicio:GetAttribute("Salidas")
    if type(texto) == "string" then
        for id, t in string.gmatch(texto, "(%d+):([%d%.]+)") do
            r[tonumber(id) :: number] = tonumber(t) :: number
        end
    end
    return r
end

-- Arista de destino de una pantalla: la de su línea y ruta (ida o vuelta) que para en su estación,
-- o, en una terminal (modo «salida»), las aristas de llegada a la terminal.
local function estimar(p: Pantalla, ahora: number): number?
    local grafo = EstadoCliente.grafo
    if not grafo then
        return nil
    end
    local estacion = p.parte:GetAttribute("Estacion")
    local ruta = p.parte:GetAttribute("Ruta")
    local modo = p.parte:GetAttribute("Modo")
    local listaSalidas = salidas()
    local mejor: number? = nil
    if modo == "salida" then
        for id, tren in EstadoCliente.trenes do
            local a = grafo.aristas[tren.arista]
            local ultima = a and a.paradas[#a.paradas]
            if
                ultima
                and ultima.terminal
                and ultima.estacion == estacion
                and PaqueteTrenes.bit(tren.estado, PaqueteTrenes.EN_PARADA)
                and listaSalidas[id]
            then
                local eta = listaSalidas[id] - ahora
                if not mejor or eta < mejor then
                    mejor = eta
                end
            end
        end
        return mejor
    end
    local destino = nil
    for _, a in grafo.aristas do
        if string.sub(a.nombre, -#ruta) == ruta then
            for _, pa in a.paradas do
                if pa.estacion == estacion then
                    destino = a
                end
            end
        end
    end
    if not destino then
        return nil
    end
    if grafoPerfiles ~= grafo then
        perfiles = {}
        grafoPerfiles = grafo
    end
    local perfil = perfiles[destino.linea]
    if not perfil then
        perfil = Horario.perfil(grafo, destino.linea)
        perfiles[destino.linea] = perfil
    end
    for id, tren in EstadoCliente.trenes do
        local a = grafo.aristas[tren.arista]
        if a and a.linea == destino.linea then
            local restante = listaSalidas[id]
            local eta = Llegadas.estimar(grafo, perfil, {
                arista = tren.arista,
                s = tren.s,
                oculto = PaqueteTrenes.bit(tren.estado, PaqueteTrenes.OCULTO),
                enParada = PaqueteTrenes.bit(tren.estado, PaqueteTrenes.EN_PARADA),
                restante = if restante then math.max(0, restante - ahora) else nil,
            }, estacion, destino.id)
            if eta and (not mejor or eta < mejor) then
                mejor = eta
            end
        end
    end
    return mejor
end

local espera = 0
RunService.Heartbeat:Connect(function(dt: number)
    local ahora = workspace:GetServerTimeNow()
    espera -= dt
    local recalcular = espera <= 0
    if recalcular then
        espera = 1
    end
    for _, p in pantallas do
        if recalcular then
            p.eta = estimar(p, ahora)
            p.calculado = ahora
        end
        local direccion = p.parte:GetAttribute("Direccion") or ""
        local eta = p.eta
        local turnoEvento = math.floor(os.clock() / 4) % 2 == 0
        if textoEvento and turnoEvento then
            p.texto.Text = textoEvento
        elseif os.clock() < restablecidoHasta and turnoEvento then
            p.texto.Text = Textos.anden.restablecimiento
        elseif eta then
            local quedan = eta - (ahora - p.calculado)
            if quedan <= Config.v.AvisoTrenLlegandoSegundos then
                p.texto.Text = Textos.anden.trenLlegando
            else
                p.texto.Text = Textos.f(
                    Textos.anden.proximoTren,
                    { terminal = direccion, tiempo = Llegadas.formato(quedan) }
                )
            end
        else
            p.texto.Text = Textos.f(Textos.senalizacion.direccion, { terminal = direccion })
        end
    end
end)
