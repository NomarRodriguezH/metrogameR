--!strict
-- Menú de pruebas del cliente (Fase 02 §3.13; diseño de la Fase 17 en HUD/MenuPruebas). Aparece
-- solo si el servidor marca al jugador con el atributo PuedeProbar (Studio o
-- Config.AdministradoresPrueba); el servidor vuelve a revisar cada acción.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local DatosRed = require(Compartido:WaitForChild("DatosRed"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))

local HUD = script.Parent:WaitForChild("HUD")
local Componentes = require(HUD:WaitForChild("Componentes"))
local MenuPruebas = require(HUD:WaitForChild("MenuPruebas"))
local Tema = require(HUD:WaitForChild("Tema"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estado = red:WaitForChild("EstadoServicio")

local function pedir(accion: string, extra: { [string]: any }?)
    local d: { [string]: any } = { tipo = "pruebas", accion = accion }
    if extra then
        for k, v in extra do
            d[k] = v
        end
    end
    intencion:FireServer(d)
end

local function construir()
    local gui = Componentes.pantalla("MenuPruebas", Tema.orden.pruebas)
    local m = MenuPruebas.construir(gui)
    m.abrir.Activated:Connect(function()
        m.raiz.Visible = true
        m.abrir.Visible = false
    end)
    m.cerrar.Activated:Connect(function()
        m.raiz.Visible = false
        m.abrir.Visible = true
    end)

    local function pintar()
        m.escala.Text =
            Textos.f(Textos.pruebas.escalaActiva, { factor = estado:GetAttribute("EscalaActiva") })
        m.hipotesis.Text =
            Textos.f(Textos.pruebas.hipotesisActiva, { hipotesis = estado:GetAttribute("HipotesisActiva") })
        local reloj = estado:GetAttribute("Reloj")
        m.reloj.Text = if type(reloj) == "number"
            then Textos.f(Textos.pruebas.relojActual, {
                hora = string.format("%02d:%02d", (reloj // 60) % 24, math.floor(reloj) % 60),
                franja = tostring(estado:GetAttribute("Franja") or ""),
            })
            else ""
    end
    for _, atributo in { "EscalaActiva", "HipotesisActiva", "Reloj" } do
        estado:GetAttributeChangedSignal(atributo):Connect(pintar)
    end
    pintar()

    -- Acciones que solo piden al servidor.
    for _, a in MenuPruebas.ACCIONES do
        local b = m.botones[a.accion]
        if a.accion == "registrarMedicion" then
            b.Activated:Connect(function()
                pedir("registrarMedicion", { descripcion = "posición" })
            end)
        elseif a.accion ~= "irEstacion" and a.accion ~= "acelerarReloj" and a.accion ~= "capaDepuracion" then
            b.Activated:Connect(function()
                pedir(a.accion)
            end)
        end
    end

    -- Acelerar reloj: el botón dice el siguiente factor.
    local factores = Config.v.AceleracionesReloj
    local indice = 1
    local acelerar = m.botones.acelerarReloj
    acelerar.Text = Textos.f(Textos.pruebas.acelerarReloj, { factor = factores[2] })
    acelerar.Activated:Connect(function()
        pedir("acelerarReloj")
        indice = (indice % #factores) + 1
        acelerar.Text =
            Textos.f(Textos.pruebas.acelerarReloj, { factor = factores[(indice % #factores) + 1] })
    end)

    -- Ir a estación: recorre las de la rebanada.
    local i = 1
    local destinos = DatosRed.Rebanada
    local ir = m.botones.irEstacion
    local function rotular()
        ir.Text =
            Textos.f(Textos.pruebas.irEstacionNombre, { estacion = DatosRed.Estaciones[destinos[i]].nombre })
    end
    rotular()
    ir.Activated:Connect(function()
        pedir("irEstacion", { estacion = destinos[i] })
        i = (i % #destinos) + 1
        rotular()
    end)

    -- Capa de depuración (Fase 06, H-03): muestra los rótulos «PROVISIONAL» de la escena.
    local depuracion = false
    m.botones.capaDepuracion.Activated:Connect(function()
        depuracion = not depuracion
        for _, x in workspace:GetDescendants() do
            if x.Name == "RotuloProvisional" and x:IsA("BillboardGui") then
                x.Enabled = depuracion
            end
        end
    end)

    eventoJuego.OnClientEvent:Connect(function(datos)
        if type(datos) == "table" and datos.tipo == "aviso" then
            print("[aviso] " .. tostring(datos.texto))
        end
    end)
    gui.Parent = jugador:WaitForChild("PlayerGui")
    Componentes.escalaAutomatica(gui)
end

if jugador:GetAttribute("PuedeProbar") then
    construir()
else
    jugador:GetAttributeChangedSignal("PuedeProbar"):Once(construir)
end
