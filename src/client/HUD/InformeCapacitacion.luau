--!strict
-- Informe de capacitación y barra de repetición (Fase 09B; diseño de la Fase 17). Una sola
-- columna desplazable (cabe en el teléfono chico): veredicto, recomendación, gráfica de velocidad,
-- línea de tiempo, criterios, pasos y faltas. Solo construye; Informe.client conecta.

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

local InformeCapacitacion = {}

-- Serie de la gráfica: real (azul), objetivo (naranja), límite (gris).
local AZUL, NARANJA, GRIS =
    Color3.fromRGB(51, 140, 237), Color3.fromRGB(231, 102, 36), Color3.fromRGB(156, 156, 156)
local ROJO_TEXTO, VERDE_TEXTO = Color3.fromRGB(255, 120, 120), Color3.fromRGB(120, 230, 140)

InformeCapacitacion.CRITERIOS =
    { "parada", "puertas", "velocidad", "modos", "senales", "incidentes", "comunicacion", "suavidad" }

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

function InformeCapacitacion.grafica(
    padre: Instance,
    muestras: { { number } },
    ancho: number,
    alto: number
): Frame
    local caja = Instance.new("Frame")
    caja.Name = "Grafica"
    caja.Size = UDim2.fromOffset(ancho, alto)
    caja.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    caja.BorderSizePixel = 0
    caja.ClipsDescendants = true
    caja.LayoutOrder = (padre:GetAttribute("SiguienteOrden") or 1) :: number
    padre:SetAttribute("SiguienteOrden", caja.LayoutOrder + 1)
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
    for _, par in { { serie = 4, color = GRIS }, { serie = 3, color = NARANJA }, { serie = 2, color = AZUL } } do
        local serie, color = par.serie, par.color
        local prev = muestras[1]
        for i = 1 + paso, #muestras, paso do
            local m = muestras[i]
            segmento(caja, X(prev[1]), Y(prev[serie]), X(m[1]), Y(m[serie]), color)
            prev = m
        end
    end
    return caja
end

-- Detalle legible de un evento de la línea de tiempo (nunca el identificador interno si hay
-- un nombre en Textos o en DatosRed).
function InformeCapacitacion.detalle(tipo: string, detalle: any): string
    if detalle == nil then
        return ""
    end
    local d = tostring(detalle)
    if tipo == "falta" then
        return (Textos.faltas :: any)[d] or d
    end
    local e = (DatosRed.Estaciones :: any)[d]
    if e then
        return e.nombre
    end
    local radio = (Textos.radio :: any)["menu" .. string.upper(string.sub(d, 1, 1)) .. string.sub(d, 2)]
    if radio then
        return radio
    end
    return (Textos.procedimiento :: any)[d] or d
end

export type Refs = { raiz: Frame, repeticion: TextButton, cerrar: TextButton }

function InformeCapacitacion.construir(padre: Instance, inf: { [string]: any }): Refs
    local raiz = Componentes.tarjeta(padre, "Informe", {
        ancho = 760,
        alto = UDim.new(0.94, 0),
        altoMax = 640,
        acento = if inf.aprobado then Tema.color.exito else Tema.color.grave,
    })
    local escenario = (Textos.escenarios :: any)[inf.escenario] or inf.escenario
    Componentes.etiqueta(
        raiz,
        Textos.f(Textos.capacitacionUI.informeDe, { escenario = escenario }),
        "subtitulo"
    )
    local puntos = math.floor((inf.puntuacion or 0) * 100 + 0.5)
    local veredicto = Componentes.etiqueta(
        raiz,
        Textos.f(
            if inf.aprobado then Textos.capacitacionUI.aprobado else Textos.capacitacionUI.noAprobado,
            { puntos = puntos }
        ),
        "cuerpo"
    )
    veredicto.FontFace = Tema.fuenteNegrita
    veredicto.TextColor3 = if inf.aprobado then VERDE_TEXTO else ROJO_TEXTO

    -- Título, veredicto, fila de botones y separaciones (~130 pt).
    local cuerpo = Componentes.desplazable(raiz, "Cuerpo", UDim.new(1, -130))
    local motivo = tostring(inf.motivo or "")
    local textoMotivo = (Textos.capacitacionUI :: any)["motivo" .. string.upper(string.sub(motivo, 1, 1)) .. string.sub(
        motivo,
        2
    )] or motivo
    Componentes.etiqueta(
        cuerpo,
        Textos.f(Textos.capacitacionUI.terminado, { motivo = textoMotivo }),
        "secundario"
    )
    Componentes.aviso(cuerpo, Textos.capacitacion.aviso, "alerta").TextSize = Tema.texto.pequeno
    Componentes.etiqueta(
        cuerpo,
        if inf.aprobado
            then Textos.capacitacionUI.recomendacionAprobado
            elseif inf.grave then Textos.capacitacionUI.recomendacionGrave
            else Textos.capacitacionUI.recomendacionPasos,
        "pequeno"
    )
    Componentes.etiqueta(cuerpo, Textos.capacitacionUI.graficaLeyenda, "secundario")
    InformeCapacitacion.grafica(cuerpo, inf.muestras or {}, 520, 150)
    for _, e in inf.linea or {} do
        local evento = (Textos.eventosLinea :: any)[e.tipo] or e.tipo
        local l = Componentes.etiqueta(
            cuerpo,
            Textos.f(Textos.capacitacionUI.lineaEvento, {
                tiempo = string.format("%.1f", e.t),
                evento = evento,
                detalle = InformeCapacitacion.detalle(e.tipo, e.detalle),
            }),
            "pequeno"
        )
        if e.tipo == "falta" then
            l.TextColor3 = ROJO_TEXTO
        end
    end
    for _, c in InformeCapacitacion.CRITERIOS do
        local v = inf.criterios and inf.criterios[c]
        if v then
            Componentes.etiqueta(
                cuerpo,
                Textos.f(
                    Textos.capacitacionUI.criterio,
                    { criterio = (Textos.criterios :: any)[c], puntos = math.floor(v * 100 + 0.5) }
                ),
                "pequeno"
            )
        end
    end
    for _, p in inf.pasos or {} do
        local l = Componentes.etiqueta(
            cuerpo,
            Textos.f(
                if p.cumplido then Textos.capacitacionUI.pasoCumplido else Textos.capacitacionUI.pasoFaltante,
                { paso = (Textos.procedimiento :: any)[p.id] or p.id }
            ),
            "pequeno"
        )
        l.TextColor3 = if p.cumplido then VERDE_TEXTO else ROJO_TEXTO
    end
    for _, f in inf.faltas or {} do
        local falta = (Textos.faltas :: any)[f.codigo] or f.codigo
        if f.dam then
            falta = Textos.f(Textos.capacitacionUI.faltaDAM, { falta = falta })
        end
        local l = Componentes.etiqueta(
            cuerpo,
            Textos.f(Textos.capacitacionUI.faltaEn, { tiempo = string.format("%.1f", f.t), falta = falta }),
            "pequeno"
        )
        l.TextColor3 = Color3.fromRGB(255, 160, 120)
    end
    Componentes.etiqueta(cuerpo, Textos.capacitacionUI.procedimientoJuego, "secundario")

    local fila = Componentes.fila(raiz)
    local repeticion =
        Componentes.boton(fila, Textos.capacitacionUI.repeticion, { ancho = Componentes.enFila(2) })
    local cerrar = Componentes.boton(
        fila,
        Textos.capacitacionUI.cerrar,
        { variante = "secundario", ancho = Componentes.enFila(2) }
    )
    return { raiz = raiz, repeticion = repeticion, cerrar = cerrar }
end

-- ===== Barra de repetición: dos filas abajo, caben en el teléfono chico =====

export type Barra = {
    raiz: Frame,
    progreso: Frame,
    tiempo: TextLabel,
    pausa: TextButton,
    factores: { [number]: TextButton },
    cabina: TextButton,
    exterior: TextButton,
    cerrar: TextButton,
}

function InformeCapacitacion.barra(padre: Instance): Barra
    local raiz = Componentes.tarjeta(padre, "Repeticion", {
        ancho = 760,
        fraccion = 0.96,
        posicion = UDim2.new(0.5, 0, 1, -Tema.margen),
        ancla = Vector2.new(0.5, 1),
    })
    raiz.Visible = false
    local fondo = Instance.new("Frame")
    fondo.Name = "Progreso"
    fondo.Size = UDim2.new(1, 0, 0, 6)
    fondo.BackgroundColor3 = Tema.color.superficie
    fondo.BorderSizePixel = 0
    fondo.LayoutOrder = 0
    fondo.Parent = raiz
    local progreso = Instance.new("Frame")
    progreso.Size = UDim2.fromScale(0, 1)
    progreso.BackgroundColor3 = Tema.acento("A")
    progreso.BorderSizePixel = 0
    progreso.Parent = fondo
    local f1 = Componentes.fila(raiz)
    local tiempo = Componentes.etiqueta(f1, "", "cuerpo")
    tiempo.Size = UDim2.new(Componentes.enFila(5), UDim.new(1, 0))
    tiempo.AutomaticSize = Enum.AutomaticSize.None
    local pausa = Componentes.boton(
        f1,
        Textos.capacitacionUI.pausa,
        { variante = "secundario", ancho = Componentes.enFila(5) }
    )
    local factores: { [number]: TextButton } = {}
    for _, x in { 1, 2, 4 } do
        factores[x] = Componentes.boton(
            f1,
            Textos.f(Textos.capacitacionUI.velocidad, { factor = x }),
            { variante = "secundario", ancho = Componentes.enFila(5) }
        )
    end
    local f2 = Componentes.fila(raiz)
    local cabina = Componentes.boton(
        f2,
        Textos.capacitacionUI.vistaCabina,
        { variante = "secundario", ancho = Componentes.enFila(3) }
    )
    local exterior = Componentes.boton(
        f2,
        Textos.capacitacionUI.vistaExterior,
        { variante = "secundario", ancho = Componentes.enFila(3) }
    )
    local cerrar = Componentes.boton(
        f2,
        Textos.capacitacionUI.cerrar,
        { variante = "secundario", ancho = Componentes.enFila(3) }
    )
    return {
        raiz = raiz,
        progreso = progreso,
        tiempo = tiempo,
        pausa = pausa,
        factores = factores,
        cabina = cabina,
        exterior = exterior,
        cerrar = cerrar,
    }
end

return InformeCapacitacion
