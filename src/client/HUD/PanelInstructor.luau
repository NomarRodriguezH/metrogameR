--!strict
-- Panel del instructor (Fase 09B; diseño de la Fase 17): aprendiz, estado, mapa del tramo con su
-- tren, órdenes y mensaje. Solo construye; Instructor.client conecta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local DatosRed = require(Compartido.DatosRed)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local PanelInstructor = {}

local T = Textos.capacitacionUI

-- Estaciones de la Línea A dentro de la rebanada, en orden (DatosRed, nunca a mano).
function PanelInstructor.estaciones(): { string }
    local lista = {}
    for _, id in DatosRed.Rebanada do
        local e = (DatosRed.Estaciones :: any)[id]
        if e and tostring(e.linea) == "A" then
            table.insert(lista, id)
        end
    end
    return lista
end

-- Órdenes: { accion, texto }.
function PanelInstructor.ordenes(): { { accion: string, texto: string } }
    local o = {}
    for _, m in { "CMC", "MAV", "PA" } do
        table.insert(o, { accion = "autorizar" .. m, texto = Textos.f(T.instructorAutorizar, { modo = m }) })
    end
    table.insert(
        o,
        { accion = "negarMAV", texto = Textos.f(Textos.radio.modoNegado, { tren = "—", modo = "MAV" }) }
    )
    for _, par in
        {
            { "dbo", T.instructorDBO },
            { "marchaSeguridad", T.instructorMarcha },
            { "energia", T.instructorEnergia },
            { "pantografo", T.instructorPantografo },
            { "ocupacion", T.instructorOcupacion },
            { "objeto", T.instructorObjeto },
            { "lluvia", T.instructorLluvia },
            { "pausa", T.instructorPausa },
        }
    do
        table.insert(o, { accion = par[1], texto = par[2] })
    end
    return o
end

export type Refs = {
    raiz: Frame,
    aprendiz: TextLabel,
    escenario: TextLabel,
    estado: TextLabel,
    dbo: TextLabel,
    sinTension: TextLabel,
    pausado: TextLabel,
    marca: Frame,
    botones: { [string]: TextButton },
    caja: TextBox,
    enviar: TextButton,
}

function PanelInstructor.construir(padre: Instance): Refs
    local raiz = Componentes.tarjeta(padre, "Instructor", {
        ancho = 380,
        fraccion = 0.55,
        alto = UDim.new(0.94, 0),
        altoMax = 640,
        posicion = UDim2.new(0, Tema.margen, 0.5, 0),
        ancla = Vector2.new(0, 0.5),
        acento = Tema.color.radio,
    })
    Componentes.etiqueta(raiz, T.instructorPanel, "subtitulo")
    local aprendiz = Componentes.etiqueta(raiz, T.instructorSinAprendiz, "pequeno")
    local escenario = Componentes.etiqueta(raiz, "", "secundario")
    local estado = Componentes.etiqueta(raiz, "", "pequeno")
    local f = Componentes.fila(raiz, 44)
    local function marcaEstado(texto: string): TextLabel
        local l = Componentes.aviso(f, texto, "alerta")
        l.Size = UDim2.new(Componentes.enFila(3), UDim.new(1, 0))
        l.AutomaticSize = Enum.AutomaticSize.None
        l.TextSize = Tema.texto.pequeno
        l.Visible = false
        return l
    end
    local dbo = marcaEstado(T.instructorDBO)
    local sinTension = marcaEstado(T.sinTension)
    local pausado = marcaEstado(T.instructorPausado)

    -- Mapa del tramo: barra con las estaciones y el tren del aprendiz.
    local mapa = Instance.new("Frame")
    mapa.Name = "Mapa"
    mapa.Size = UDim2.new(1, 0, 0, 58)
    mapa.BackgroundColor3 = Tema.color.superficie
    mapa.BorderSizePixel = 0
    mapa.LayoutOrder = (raiz:GetAttribute("SiguienteOrden") or 1) :: number
    raiz:SetAttribute("SiguienteOrden", mapa.LayoutOrder + 1)
    mapa.Parent = raiz
    local ids = PanelInstructor.estaciones()
    for i, id in ids do
        local m = Instance.new("TextLabel")
        m.Size = UDim2.new(1 / #ids, -4, 0, 36)
        m.AnchorPoint = Vector2.new(if i == 1 then 0 elseif i == #ids then 1 else 0.5, 0)
        m.Position = UDim2.new((i - 1) / math.max(#ids - 1, 1), 0, 0, 22)
        m.BackgroundTransparency = 1
        m.TextColor3 = Tema.color.textoSecundario
        m.FontFace = Tema.fuenteMedia
        m.TextSize = 14
        m.TextWrapped = true
        m.TextYAlignment = Enum.TextYAlignment.Top
        m.TextXAlignment = if i == 1
            then Enum.TextXAlignment.Left
            elseif i == #ids then Enum.TextXAlignment.Right
            else Enum.TextXAlignment.Center
        m.Text = (DatosRed.Estaciones :: any)[id].nombre
        m.Parent = mapa
    end
    local marca = Instance.new("Frame")
    marca.Name = "Tren"
    marca.Size = UDim2.fromOffset(14, 14)
    marca.AnchorPoint = Vector2.new(0.5, 0)
    marca.BackgroundColor3 = Color3.fromRGB(255, 160, 30)
    marca.BorderSizePixel = 0
    marca.Position = UDim2.new(0, 0, 0, 4)
    marca.Parent = mapa

    -- Título, aprendiz, escenario, estado, marcas y mapa (~230 pt); órdenes, mensaje y «Enviar» se
    -- desplazan (en el teléfono chico no cabe todo).
    local lista = Componentes.desplazable(raiz, "Ordenes", UDim.new(1, -232))
    local botones: { [string]: TextButton } = {}
    for _, o in PanelInstructor.ordenes() do
        botones[o.accion] =
            Componentes.boton(lista, o.texto, { variante = "secundario", tamanoTexto = Tema.texto.pequeno })
    end
    local caja = Instance.new("TextBox")
    caja.Name = "Mensaje"
    caja.Size = UDim2.new(1, 0, 0, Tema.toque)
    caja.BackgroundColor3 = Tema.color.superficie
    caja.BorderSizePixel = 0
    caja.TextColor3 = Tema.color.texto
    caja.PlaceholderColor3 = Tema.color.textoSecundario
    caja.PlaceholderText = T.instructorMensaje
    caja.Text = ""
    caja.ClearTextOnFocus = false
    caja.FontFace = Tema.fuenteMedia
    caja.TextSize = Tema.texto.cuerpo
    caja.TextXAlignment = Enum.TextXAlignment.Left
    caja.LayoutOrder = (lista:GetAttribute("SiguienteOrden") or 1) :: number
    lista:SetAttribute("SiguienteOrden", caja.LayoutOrder + 1)
    caja.Parent = lista
    local enviar = Componentes.boton(lista, T.instructorEnviar)
    return {
        raiz = raiz,
        aprendiz = aprendiz,
        escenario = escenario,
        estado = estado,
        dbo = dbo,
        sinTension = sinTension,
        pausado = pausado,
        marca = marca,
        botones = botones,
        caja = caja,
        enviar = enviar,
    }
end

function PanelInstructor.pintar(r: Refs, a: { [string]: any }?)
    if not a then
        r.aprendiz.Text = T.instructorSinAprendiz
        r.escenario.Text = ""
        r.estado.Text = ""
        r.dbo.Visible, r.sinTension.Visible, r.pausado.Visible = false, false, false
        return
    end
    r.aprendiz.Text = Textos.f(T.instructorAprendiz, { nombre = a.nombre })
    r.escenario.Text = Textos.f(
        T.instructorEscenario,
        { escenario = (Textos.escenarios :: any)[a.escenario] or a.escenario }
    )
    local sig = a.siguiente and (DatosRed.Estaciones :: any)[a.siguiente]
    r.estado.Text = Textos.f(T.instructorEstado, {
        velocidad = string.format("%.0f", a.v or 0),
        modo = tostring(a.modo),
        estacion = if sig then sig.nombre else "",
    })
    r.dbo.Visible = a.dbo == true
    r.sinTension.Visible = a.sinTension == true
    r.pausado.Visible = a.pausado == true
end

return PanelInstructor
