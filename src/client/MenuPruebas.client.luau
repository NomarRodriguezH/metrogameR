--!strict
-- Menú de pruebas mínimo del cliente (Fase 02 §3.13). Aparece solo si el servidor marca al
-- jugador con el atributo PuedeProbar (Studio o administradores).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local DatosRed = require(Compartido:WaitForChild("DatosRed"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local intencion = red:WaitForChild("Intencion") :: RemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estado = red:WaitForChild("EstadoServicio")

local function construir()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MenuPruebas"
    gui.ResetOnSpawn = false
    local marco = Instance.new("Frame")
    marco.Size = UDim2.fromOffset(280, 546)
    marco.Position = UDim2.new(0, 12, 0.5, -273)
    marco.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    marco.BackgroundTransparency = 0.15
    marco.Parent = gui
    local lista = Instance.new("UIListLayout")
    lista.Padding = UDim.new(0, 6)
    lista.Parent = marco
    local function etiqueta(texto: string): TextLabel
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 0, 28)
        t.BackgroundTransparency = 1
        t.TextColor3 = Color3.new(1, 1, 1)
        t.TextScaled = true
        t.Text = texto
        t.Parent = marco
        return t
    end
    local function boton(texto: string, accion: () -> ()): TextButton
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -12, 0, 40)
        b.BackgroundColor3 = Color3.fromRGB(152, 29, 151)
        b.TextColor3 = Color3.new(1, 1, 1)
        b.TextScaled = true
        b.Text = texto
        b.Activated:Connect(accion)
        b.Parent = marco
        return b
    end
    etiqueta(Textos.pruebas.titulo)
    local escala =
        etiqueta(Textos.f(Textos.pruebas.escalaActiva, { factor = estado:GetAttribute("EscalaActiva") }))
    estado:GetAttributeChangedSignal("EscalaActiva"):Connect(function()
        escala.Text = Textos.f(Textos.pruebas.escalaActiva, { factor = estado:GetAttribute("EscalaActiva") })
    end)
    boton(Textos.pruebas.cambiarEscala, function()
        intencion:FireServer({ tipo = "pruebas", accion = "cambiarEscala" })
    end)
    local hipotesis = etiqueta(
        Textos.f(Textos.pruebas.hipotesisActiva, { hipotesis = estado:GetAttribute("HipotesisActiva") })
    )
    estado:GetAttributeChangedSignal("HipotesisActiva"):Connect(function()
        hipotesis.Text =
            Textos.f(Textos.pruebas.hipotesisActiva, { hipotesis = estado:GetAttribute("HipotesisActiva") })
    end)
    boton(Textos.pruebas.cambiarHipotesis, function()
        intencion:FireServer({ tipo = "pruebas", accion = "cambiarHipotesis" })
    end)
    local reloj = etiqueta("")
    local function actualizarReloj()
        local m = estado:GetAttribute("Reloj")
        if type(m) == "number" then
            reloj.Text = Textos.f(Textos.pruebas.relojActual, {
                hora = string.format("%02d:%02d", (m // 60) % 24, math.floor(m) % 60),
                franja = tostring(estado:GetAttribute("Franja") or ""),
            })
        end
    end
    estado:GetAttributeChangedSignal("Reloj"):Connect(actualizarReloj)
    actualizarReloj()
    local factores = Config.v.AceleracionesReloj
    local indice = 1
    local acelerar: TextButton
    acelerar = boton(Textos.f(Textos.pruebas.acelerarReloj, { factor = factores[2] }), function()
        intencion:FireServer({ tipo = "pruebas", accion = "acelerarReloj" })
        indice = (indice % #factores) + 1
        acelerar.Text =
            Textos.f(Textos.pruebas.acelerarReloj, { factor = factores[(indice % #factores) + 1] })
    end)
    boton(Textos.pruebas.forzarPico, function()
        intencion:FireServer({ tipo = "pruebas", accion = "forzarPico" })
    end)
    boton(Textos.pruebas.activarLluvia, function()
        intencion:FireServer({ tipo = "pruebas", accion = "activarLluvia" })
    end)
    boton(Textos.pruebas.activarObjeto, function()
        intencion:FireServer({ tipo = "pruebas", accion = "activarObjeto" })
    end)
    boton(Textos.pruebas.alternarDBO, function()
        intencion:FireServer({ tipo = "pruebas", accion = "alternarDBO" })
    end)
    boton(Textos.pruebas.alternarMarchaSeguridad, function()
        intencion:FireServer({ tipo = "pruebas", accion = "alternarMarchaSeguridad" })
    end)
    -- Capa de depuración (Fase 06, H-03): muestra los rótulos «PROVISIONAL» de la escena.
    local depuracion = false
    boton(Textos.pruebas.capaDepuracion, function()
        depuracion = not depuracion
        for _, x in workspace:GetDescendants() do
            if x.Name == "RotuloProvisional" and x:IsA("BillboardGui") then
                x.Enabled = depuracion
            end
        end
    end)
    boton(Textos.pruebas.iniciarRecorrido, function()
        intencion:FireServer({ tipo = "pruebas", accion = "iniciarRecorrido" })
    end)
    local i = 1
    local destinos = DatosRed.Rebanada
    local ir: TextButton
    ir = boton(Textos.pruebas.irEstacion .. " " .. DatosRed.Estaciones[destinos[i]].nombre, function()
        intencion:FireServer({ tipo = "pruebas", accion = "irEstacion", estacion = destinos[i] })
        i = (i % #destinos) + 1
        ir.Text = Textos.pruebas.irEstacion .. " " .. DatosRed.Estaciones[destinos[i]].nombre
    end)
    boton(Textos.pruebas.irAuditorio, function()
        intencion:FireServer({ tipo = "pruebas", accion = "irAuditorio" })
    end)
    boton(Textos.pruebas.irCorredorB, function()
        intencion:FireServer({ tipo = "pruebas", accion = "irCorredorB" })
    end)
    boton(Textos.pruebas.irJamaica, function()
        intencion:FireServer({ tipo = "pruebas", accion = "irJamaica" })
    end)
    boton(Textos.pruebas.volverPantitlan, function()
        intencion:FireServer({ tipo = "pruebas", accion = "volverPantitlan" })
    end)
    boton(Textos.pruebas.registrarMedicion, function()
        intencion:FireServer({ tipo = "pruebas", accion = "registrarMedicion", descripcion = "posición" })
    end)
    eventoJuego.OnClientEvent:Connect(function(datos)
        if type(datos) == "table" and datos.tipo == "aviso" then
            print("[aviso] " .. tostring(datos.texto))
        end
    end)
    gui.Parent = jugador:WaitForChild("PlayerGui")
end

if jugador:GetAttribute("PuedeProbar") then
    construir()
else
    jugador:GetAttributeChangedSignal("PuedeProbar"):Once(construir)
end
