--!strict
-- Panel de instructor del modo capacitación (Fase 09B §3.7; diseño de la Fase 17 en HUD/PanelInstructor).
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
local Red = require(Compartido:WaitForChild("Red"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent

local HUD = script.Parent:WaitForChild("HUD")
local Componentes = require(HUD:WaitForChild("Componentes"))
local PanelInstructor = require(HUD:WaitForChild("PanelInstructor"))
local Tema = require(HUD:WaitForChild("Tema"))

local gui = Componentes.pantalla("Instructor", Tema.orden.dialogo)
gui.Enabled = false
local panel = PanelInstructor.construir(gui)
gui.Parent = jugador:WaitForChild("PlayerGui")
Componentes.escalaAutomatica(gui)
local ESTACIONES = PanelInstructor.estaciones()

local aprendiz: number? = nil
local function accion(nombre: string, datos: { [string]: any }?)
    intencion:FireServer({ tipo = "instructor", accion = nombre, aprendiz = aprendiz, datos = datos })
end
for nombre, b in panel.botones do
    b.Activated:Connect(function()
        accion(nombre)
    end)
end
panel.enviar.Activated:Connect(function()
    local t = string.sub(panel.caja.Text, 1, 200)
    if t ~= "" then
        accion("mensaje", { texto = t })
        panel.caja.Text = ""
    end
end)

local trenAprendiz: number? = nil
eventoJuego.OnClientEvent:Connect(function(d: any)
    if type(d) ~= "table" or d.tipo ~= "instructorEstado" then
        return
    end
    gui.Enabled = true
    local a = d.aprendices and d.aprendices[1]
    aprendiz, trenAprendiz = if a then a.userId else nil, if a then a.tren else nil
    PanelInstructor.pintar(panel, a)
end)

-- Posición del tren del aprendiz en el mapa (con el estado replicado de los trenes).
task.spawn(function()
    while true do
        task.wait(0.5)
        local g = EstadoCliente.grafo
        local t = trenAprendiz and EstadoCliente.trenes[trenAprendiz]
        local primera, ultima = ESTACIONES[1], ESTACIONES[#ESTACIONES]
        if g and t and primera and ultima then
            local a = g.aristas[t.arista]
            if a then
                local d = a.d0 + a.sentido * t.s
                local traza = g.geo and g.geo.trazas and g.geo.trazas.A
                local d1 = traza and traza:estacion(primera).d
                local d3 = traza and traza:estacion(ultima).d
                if d1 and d3 then
                    panel.marca.Position = UDim2.new(math.clamp((d - d1) / (d3 - d1), 0, 1), 0, 0, 4)
                end
            end
        end
    end
end)
