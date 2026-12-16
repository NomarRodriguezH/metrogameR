--!strict
-- Componentes reutilizables del HUD (Fase 17 §3.1): pantalla, tarjeta, etiqueta, botón, fila,
-- aviso, contador y lista desplazable. Solo crean instancias con el estilo de Tema; no conectan
-- eventos (eso lo hace cada script), así se pueden construir y revisar en las pruebas con Lune.
-- Todo texto que reciben ya sale de Textos.

local Tema = require(script.Parent.Tema)

local Componentes = {}

export type Estilo = "titulo" | "subtitulo" | "cuerpo" | "pequeno" | "secundario"
export type Variante = "primario" | "secundario" | "peligro" | "exito"
export type TipoAviso = "info" | "alerta" | "grave" | "exito" | "radio"

-- Siguiente LayoutOrder dentro de un padre: el orden de creación es el orden en pantalla.
local function orden(padre: Instance): number
    local n = (padre:GetAttribute("SiguienteOrden") or 1) :: number
    padre:SetAttribute("SiguienteOrden", n + 1)
    return n
end

local function esquinas(g: GuiObject, radio: number?)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radio or Tema.radio)
    c.Parent = g
end

local function relleno(g: GuiObject, px: number)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, px)
    p.PaddingBottom = UDim.new(0, px)
    p.PaddingLeft = UDim.new(0, px)
    p.PaddingRight = UDim.new(0, px)
    p.Parent = g
end

local function listaVertical(g: GuiObject, espacio: number?, centrada: boolean?)
    local l = Instance.new("UIListLayout")
    l.FillDirection = Enum.FillDirection.Vertical
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding = UDim.new(0, espacio or Tema.espacio)
    l.HorizontalAlignment = if centrada
        then Enum.HorizontalAlignment.Center
        else Enum.HorizontalAlignment.Left
    l.Parent = g
end

-- ScreenGui con el área segura de Roblox: sin tapar la barra superior ni la muesca.
function Componentes.pantalla(nombre: string, ordenDibujo: number): ScreenGui
    local g = Instance.new("ScreenGui")
    g.Name = nombre
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = false
    g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    g.DisplayOrder = ordenDibujo
    local escala = Instance.new("UIScale")
    escala.Name = "Escala"
    escala.Parent = g
    return g
end

-- Aplica la escala de Tema según el tamaño de la pantalla y devuelve el área en unidades de la
-- interfaz (lo que ven las funciones `ajustar`).
function Componentes.escalar(g: ScreenGui, ancho: number, alto: number): (number, number)
    local s = Tema.escalaPantalla(ancho, alto)
    local u = g:FindFirstChild("Escala") :: UIScale?
    if u then
        u.Scale = s
    end
    return ancho / s, alto / s
end

-- En el juego: mantiene la escala al cambiar el tamaño de la ventana y llama `alCambiar` con el
-- área en unidades de la interfaz.
function Componentes.escalaAutomatica(g: ScreenGui, alCambiar: ((number, number) -> ())?)
    local function aplicar()
        local a = g.AbsoluteSize
        local w, h = Componentes.escalar(g, a.X, a.Y)
        if alCambiar then
            alCambiar(w, h)
        end
    end
    g:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicar)
    aplicar()
end

export type OpcionesTarjeta = {
    ancho: number?, -- máximo en pt; ocupa a lo más `fraccion` de la pantalla
    altoMax: number?, -- máximo en pt (con `alto` en escala)
    fraccion: number?, -- 0..1 del ancho de la pantalla (por omisión 0.92)
    alto: UDim?, -- sin alto: crece con su contenido
    posicion: UDim2?,
    ancla: Vector2?,
    acento: Color3?, -- franja superior del color de la línea
    centrada: boolean?,
    transparente: boolean?, -- solo acomoda (sin fondo ni borde)
}

-- Tarjeta: fondo oscuro, borde fino, esquinas redondas y lista vertical.
function Componentes.tarjeta(padre: Instance, nombre: string, o: OpcionesTarjeta?): Frame
    local op: OpcionesTarjeta = o or {}
    local f = Instance.new("Frame")
    f.Name = nombre
    f.Size = UDim2.new(UDim.new(op.fraccion or 0.92, 0), op.alto or UDim.new(0, 0))
    if not op.alto then
        f.AutomaticSize = Enum.AutomaticSize.Y
    end
    f.Position = op.posicion or UDim2.fromScale(0.5, 0.5)
    f.AnchorPoint = op.ancla or Vector2.new(0.5, 0.5)
    f.BackgroundColor3 = Tema.color.fondo
    f.BackgroundTransparency = if op.transparente then 1 else Tema.transparencia.tarjeta
    f.BorderSizePixel = 0
    f.LayoutOrder = orden(padre)
    if op.ancho or op.altoMax then
        local limite = Instance.new("UISizeConstraint")
        limite.MaxSize = Vector2.new(op.ancho or math.huge, op.altoMax or math.huge)
        limite.Parent = f
    end
    if not op.transparente then
        esquinas(f)
        local borde = Instance.new("UIStroke")
        borde.Color = op.acento or Tema.color.borde
        borde.Thickness = if op.acento then 2 else 1
        borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        borde.Parent = f
        relleno(f, Tema.relleno)
    end
    listaVertical(f, nil, op.centrada)
    f.Parent = padre
    return f
end

-- Lista desplazable (para listas largas en el teléfono chico).
function Componentes.desplazable(padre: Instance, nombre: string, alto: UDim): ScrollingFrame
    local s = Instance.new("ScrollingFrame")
    s.Name = nombre
    s.Size = UDim2.new(UDim.new(1, 0), alto)
    s.BackgroundTransparency = 1
    s.BorderSizePixel = 0
    s.ScrollBarThickness = 6
    s.ScrollBarImageColor3 = Tema.color.borde
    s.CanvasSize = UDim2.new()
    s.AutomaticCanvasSize = Enum.AutomaticSize.Y
    s.ScrollingDirection = Enum.ScrollingDirection.Y
    s.LayoutOrder = orden(padre)
    listaVertical(s)
    local p = Instance.new("UIPadding")
    p.PaddingRight = UDim.new(0, 10) -- que la barra no tape los botones
    p.Parent = s
    s.Parent = padre
    return s
end

local TAMANOS: { [string]: number } = {
    titulo = Tema.texto.titulo,
    subtitulo = Tema.texto.subtitulo,
    cuerpo = Tema.texto.cuerpo,
    pequeno = Tema.texto.pequeno,
    secundario = Tema.texto.pequeno,
}

-- Etiqueta de texto que crece hacia abajo si no cabe en una línea.
function Componentes.etiqueta(padre: Instance, texto: string, estilo: Estilo?, centrada: boolean?): TextLabel
    local e: Estilo = estilo or "cuerpo"
    local t = Instance.new("TextLabel")
    t.Name = "Etiqueta"
    t.Size = UDim2.new(1, 0, 0, 0)
    t.AutomaticSize = Enum.AutomaticSize.Y
    t.BackgroundTransparency = 1
    t.TextColor3 = if e == "secundario" then Tema.color.textoSecundario else Tema.color.texto
    t.FontFace = if e == "titulo" or e == "subtitulo" then Tema.fuenteNegrita else Tema.fuenteMedia
    t.TextSize = TAMANOS[e]
    t.TextWrapped = true
    t.TextXAlignment = if centrada then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
    t.TextYAlignment = Enum.TextYAlignment.Center
    t.Text = texto
    t.LayoutOrder = orden(padre)
    t.Parent = padre
    return t
end

local FONDOS: { [string]: Color3 } = {
    secundario = Tema.color.superficie,
    peligro = Tema.color.grave,
    exito = Tema.color.exito,
}

export type OpcionesBoton = {
    variante: Variante?,
    acento: Color3?, -- color del botón primario (por omisión, el de la Línea A)
    alto: number?,
    ancho: UDim?,
    tamanoTexto: number?,
}

-- Botón de al menos 44 × 44 pt.
function Componentes.boton(padre: Instance, texto: string, o: OpcionesBoton?): TextButton
    local op: OpcionesBoton = o or {}
    local v: Variante = op.variante or "primario"
    local b = Instance.new("TextButton")
    b.Name = "Boton"
    b.Size = UDim2.new(op.ancho or UDim.new(1, 0), UDim.new(0, math.max(op.alto or Tema.toque, Tema.toque)))
    local fondo = if v == "primario" then (op.acento or Tema.acento("A")) else FONDOS[v]
    b.BackgroundColor3 = fondo
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.TextColor3 = Tema.textoSobre(fondo)
    b.FontFace = Tema.fuenteNegrita
    b.TextSize = op.tamanoTexto or Tema.texto.cuerpo
    b.TextWrapped = true
    b.Text = texto
    b.LayoutOrder = orden(padre)
    esquinas(b, 8)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, 8)
    p.PaddingRight = UDim.new(0, 8)
    p.Parent = b
    b.Parent = padre
    return b
end

-- Marca un botón como elegido (o no) dentro de un grupo de opciones.
function Componentes.elegir(b: TextButton, elegido: boolean, acento: Color3?)
    local fondo = if elegido then (acento or Tema.acento("A")) else Tema.color.superficie
    b.BackgroundColor3 = fondo
    b.TextColor3 = Tema.textoSobre(fondo)
end

-- Fila horizontal del alto de un botón; sus hijos se reparten el ancho con `Componentes.enFila`.
-- `sinBotones`: fila de solo etiquetas, que puede ser más baja que 44 pt.
function Componentes.fila(padre: Instance, alto: number?, sinBotones: boolean?): Frame
    local f = Instance.new("Frame")
    f.Name = "Fila"
    local h = alto or Tema.toque
    f.Size = UDim2.new(1, 0, 0, if sinBotones then h else math.max(h, Tema.toque))
    f.BackgroundTransparency = 1
    f.LayoutOrder = orden(padre)
    local l = Instance.new("UIListLayout")
    l.FillDirection = Enum.FillDirection.Horizontal
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding = UDim.new(0, Tema.espacio)
    l.Parent = f
    f.Parent = padre
    return f
end

-- Ancho para `n` elementos iguales dentro de una fila.
function Componentes.enFila(n: number): UDim
    return UDim.new(1 / n, -math.ceil(Tema.espacio * (n - 1) / n))
end

local COLOR_AVISO: { [string]: Color3 } = {
    info = Tema.color.fondo,
    alerta = Tema.color.alerta,
    grave = Tema.color.grave,
    exito = Tema.color.exito,
    radio = Tema.color.radio,
}

-- Aviso: banda de texto con el color de su tipo.
function Componentes.aviso(padre: Instance, texto: string, tipo: TipoAviso?): TextLabel
    local fondo = COLOR_AVISO[tipo or "info"]
    local t = Instance.new("TextLabel")
    t.Name = "Aviso"
    t.Size = UDim2.new(1, 0, 0, 0)
    t.AutomaticSize = Enum.AutomaticSize.Y
    t.BackgroundColor3 = fondo
    t.BackgroundTransparency = Tema.transparencia.aviso
    t.BorderSizePixel = 0
    t.TextColor3 = Tema.textoSobre(fondo)
    t.FontFace = Tema.fuenteNegrita
    t.TextSize = Tema.texto.cuerpo
    t.TextWrapped = true
    t.Text = texto
    t.LayoutOrder = orden(padre)
    esquinas(t, 8)
    relleno(t, 10)
    t.Parent = padre
    return t
end

-- Contador: rótulo pequeño arriba y valor grande abajo (velocidad, tiempo, pesos).
function Componentes.contador(padre: Instance, rotulo: string, valor: string): (Frame, TextLabel)
    local f = Instance.new("Frame")
    f.Name = "Contador"
    f.Size = UDim2.new(1, 0, 0, 0)
    f.AutomaticSize = Enum.AutomaticSize.Y
    f.BackgroundTransparency = 1
    f.LayoutOrder = orden(padre)
    listaVertical(f, 0)
    f.Parent = padre
    if rotulo ~= "" then
        Componentes.etiqueta(f, rotulo, "secundario")
    end
    local v = Componentes.etiqueta(f, valor, "titulo")
    v.Name = "Valor"
    v.TextSize = Tema.texto.contador
    return f, v
end

return Componentes
