--!strict
-- HUD del conductor (§11.3, Fase 17): menú de turno, selector de escenarios de capacitación,
-- cabina (tarjeta de marcha, botonera, palanca táctil, alarmas, radio, avisos), panel por sistema
-- de control (SACEM, PA 135 o CBTC) y resultado del turno. Solo construye y pinta; Conductor.client
-- conecta los mandos y lee el estado del servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local FichaTren = require(Compartido.FichaTren)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local HUDConductor = {}

-- ===== Sistema de control de la línea (DatosRed.Segmentos) =====

export type Sistema = "SACEM" | "PA135" | "CBTC"

function HUDConductor.sistema(linea: string): Sistema
    local segs = (DatosRed.Segmentos :: any)[linea]
    local s = segs and segs[1] and segs[1].sistema_control
    if s == "PA135" then
        return "PA135"
    elseif type(s) == "string" and string.sub(s, 1, 4) == "CBTC" then
        return "CBTC"
    end
    return "SACEM"
end

local function nombre(id: string?): string
    local e = id and (DatosRed.Estaciones :: any)[id]
    return if e then e.nombre else (id or "")
end

-- ===== Menú de turno =====

export type MenuTurno = {
    raiz: Frame,
    ida: TextButton,
    vuelta: TextButton,
    fm86: TextButton,
    fe07: TextButton,
    ayuda: TextLabel,
    estado: TextLabel,
    tomar: TextButton,
}

function HUDConductor.menuTurno(padre: Instance): MenuTurno
    local acento = Tema.acento("A")
    local raiz = Componentes.tarjeta(padre, "MenuTurno", { ancho = Tema.ancho.dialogo, acento = acento })
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.cabina.turnoMenu, "titulo")
    local f1 = Componentes.fila(raiz)
    local ida = Componentes.boton(
        f1,
        Textos.cabina.turnoIda,
        { ancho = Componentes.enFila(2), tamanoTexto = Tema.texto.pequeno }
    )
    local vuelta = Componentes.boton(
        f1,
        Textos.cabina.turnoVuelta,
        { ancho = Componentes.enFila(2), tamanoTexto = Tema.texto.pequeno }
    )
    local f2 = Componentes.fila(raiz)
    local fm86 = Componentes.boton(f2, Textos.cabina.flotaFM86, { ancho = Componentes.enFila(2) })
    local fe07 = Componentes.boton(f2, Textos.cabina.flotaFE07, { ancho = Componentes.enFila(2) })
    local ayuda = Componentes.etiqueta(raiz, "", "pequeno")
    local estado = Componentes.etiqueta(raiz, "", "secundario")
    local tomar = Componentes.boton(raiz, Textos.cabina.tomarTurno, { acento = acento })
    return {
        raiz = raiz,
        ida = ida,
        vuelta = vuelta,
        fm86 = fm86,
        fe07 = fe07,
        ayuda = ayuda,
        estado = estado,
        tomar = tomar,
    }
end

function HUDConductor.pintarMenu(m: MenuTurno, sentido: string, modelo: string)
    Componentes.elegir(m.ida, sentido == "ida")
    Componentes.elegir(m.vuelta, sentido == "vuelta")
    Componentes.elegir(m.fm86, modelo == "fm-86")
    Componentes.elegir(m.fe07, modelo == "fe-07")
end

-- ===== Selector de escenarios (Fase 09B) =====

export type Selector = {
    raiz: Frame,
    botones: { [string]: TextButton },
    descripcion: TextLabel,
    estado: TextLabel,
    empezar: TextButton,
}

function HUDConductor.selector(padre: Instance): Selector
    local raiz = Componentes.tarjeta(padre, "Selector", {
        ancho = 540,
        alto = UDim.new(0.94, 0),
        altoMax = 560,
        acento = Tema.acento("A"),
    })
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.capacitacionUI.elige, "subtitulo")
    Componentes.aviso(raiz, Textos.capacitacion.aviso, "alerta").TextSize = Tema.texto.pequeno
    -- Título 26, aviso ~60, descripción ~40, estado 20, botón 44 y separaciones.
    local lista = Componentes.desplazable(raiz, "Escenarios", UDim.new(1, -240))
    local botones: { [string]: TextButton } = {}
    for i = 1, 10 do
        local id = string.format("c%02d", i)
        botones[id] = Componentes.boton(
            lista,
            (Textos.escenarios :: any)[id],
            { variante = "secundario", tamanoTexto = Tema.texto.pequeno }
        )
    end
    local descripcion = Componentes.etiqueta(raiz, "", "pequeno")
    local estado = Componentes.etiqueta(raiz, "", "secundario")
    local empezar = Componentes.boton(raiz, Textos.capacitacionUI.empezar)
    return { raiz = raiz, botones = botones, descripcion = descripcion, estado = estado, empezar = empezar }
end

function HUDConductor.elegirEscenario(s: Selector, id: string)
    for otro, b in s.botones do
        Componentes.elegir(b, otro == id)
    end
    s.descripcion.Text = (Textos.escenarios :: any)[id .. "d"] or ""
end

-- ===== Cabina =====

-- Botones de la botonera, en el orden en que se ven (los de puertas primero: en el teléfono chico
-- la botonera se desplaza y estos quedan siempre a la vista).
HUDConductor.BOTONES = {
    { clave = "ladoIzquierdo", texto = Textos.cabina.ladoIzquierdo },
    { clave = "ladoDerecho", texto = Textos.cabina.ladoDerecho },
    { clave = "preparar", texto = Textos.cabina.preparar },
    { clave = "anuncio", texto = Textos.cabina.anuncio },
    { clave = "cierre", texto = Textos.cabina.cierre },
    { clave = "secuencia", texto = Textos.cabina.secuencia },
    { clave = "llaveC", texto = Textos.cabina.llaveC },
    { clave = "vg", texto = Textos.cabina.vg },
    { clave = "bocina", texto = Textos.cabina.bocina },
    { clave = "pantografo", texto = Textos.cabina.pantografo },
    { clave = "radio", texto = Textos.cabina.radio },
    { clave = "asistencias", texto = Textos.cabina.asistencias },
    { clave = "estacionamiento", texto = Textos.capacitacionUI.estacionamiento },
    { clave = "vista", texto = Textos.capacitacionUI.vistaExterior },
}

HUDConductor.RADIO = {
    "enterado",
    "solicitarSalida",
    "solicitarCMC",
    "solicitarPA",
    "solicitarMAV",
    "informe",
    "rechazarOrden",
}

HUDConductor.ASISTENCIAS = {
    { clave = "puertas", texto = Textos.cabina.asistPuertas },
    { clave = "arillo", texto = Textos.cabina.asistArillo },
    { clave = "guiaParada", texto = Textos.cabina.asistGuia },
}

export type Panel = {
    sistema: Sistema,
    raiz: Frame,
    velocidad: TextLabel,
    objetivo: TextLabel,
    senal: Frame?,
    senalTexto: TextLabel?,
    barra: Frame?,
    distancia: TextLabel?,
}

export type Cabina = {
    raiz: Frame,
    marcha: Frame,
    velocidad: TextLabel,
    objetivo: TextLabel,
    filaObjetivo: Frame,
    modo: TextLabel,
    posicion: TextLabel,
    siguiente: TextLabel,
    destino: TextLabel,
    guia: TextLabel,
    puertas: TextLabel,
    lop: TextLabel,
    lado: TextLabel,
    filaEstado: Frame,
    provisional: TextLabel,
    alarma: Frame,
    alarmaTexto: TextLabel,
    alarmaDetalle: TextLabel,
    destello: Frame,
    radioLog: Frame,
    abajo: Frame,
    avisos: Frame,
    ayuda: TextLabel,
    botonera: ScrollingFrame,
    botones: { [string]: TextButton },
    menuRadio: Frame,
    botonesRadio: { [string]: TextButton },
    menuAsist: Frame,
    botonesAsist: { [string]: TextButton },
    palanca: Frame,
    muescas: { [number]: TextLabel },
    panel: Panel?,
}

local ANCHO_PALANCA = 84
local ANCHO_BOTON = 140 -- «Freno de estacionamiento» en dos líneas de 15 pt

-- Ancho de la botonera con 1 o 2 columnas (más la barra de desplazamiento).
function HUDConductor.anchoBotonera(columnas: number): number
    return columnas * ANCHO_BOTON + (columnas - 1) * Tema.espacio + 10
end

function HUDConductor.cabina(padre: Instance, sistema: Sistema?): Cabina
    local raiz = Instance.new("Frame")
    raiz.Name = "Cabina"
    raiz.Size = UDim2.fromScale(1, 1)
    raiz.BackgroundTransparency = 1
    raiz.Visible = false
    raiz.Parent = padre

    -- Destello del pitido de SACEM: detrás de todo.
    local destello = Instance.new("Frame")
    destello.Name = "Destello"
    destello.Size = UDim2.fromScale(1, 1)
    destello.BackgroundColor3 = Color3.fromRGB(255, 130, 20)
    destello.BackgroundTransparency = 1
    destello.BorderSizePixel = 0
    destello.ZIndex = 0
    destello.Parent = raiz

    -- Palanca táctil con muescas (solo celular): a la izquierda, de alto completo.
    local palanca = Instance.new("Frame")
    palanca.Name = "Palanca"
    palanca.Size = UDim2.new(0, ANCHO_PALANCA, 1, -2 * Tema.margen)
    palanca.Position = UDim2.fromOffset(Tema.margen, Tema.margen)
    palanca.BackgroundColor3 = Tema.color.superficie
    palanca.BackgroundTransparency = 0.15
    palanca.BorderSizePixel = 0
    palanca.Visible = false
    palanca.Parent = raiz
    local limitePalanca = Instance.new("UISizeConstraint")
    limitePalanca.MaxSize = Vector2.new(ANCHO_PALANCA, 360)
    limitePalanca.Parent = palanca
    local ep = Instance.new("UICorner")
    ep.CornerRadius = UDim.new(0, Tema.radio)
    ep.Parent = palanca
    local muescas: { [number]: TextLabel } = {}
    for i = 5, -7, -1 do
        local k = 5 - i
        local t = Instance.new("TextLabel")
        t.Name = "Muesca"
        t.Size = UDim2.new(1, -8, 1 / 13, -2)
        t.Position = UDim2.new(0, 4, k / 13, 1)
        t.BackgroundColor3 = Tema.color.fondo
        t.BackgroundTransparency = 0.6
        t.BorderSizePixel = 0
        t.TextColor3 = Tema.color.texto
        t.FontFace = Tema.fuenteNegrita
        t.TextSize = Tema.texto.pequeno
        t.Text = FichaTren.nombrePosicion(i)
        t.Parent = palanca
        muescas[i] = t
    end

    -- Tarjeta de marcha: arriba a la izquierda (se corre a la derecha de la palanca en celular).
    local marcha = Componentes.tarjeta(raiz, "Marcha", {
        ancho = 260,
        fraccion = 0.34,
        posicion = UDim2.fromOffset(Tema.margen, Tema.margen),
        ancla = Vector2.zero,
        acento = Tema.acento("A"),
    })
    local filaVel = Componentes.fila(marcha, 40, true)
    local velocidad = Componentes.etiqueta(filaVel, "", "titulo")
    velocidad.Size = UDim2.new(0.64, 0, 1, 0)
    velocidad.AutomaticSize = Enum.AutomaticSize.None
    velocidad.TextSize = 26
    local posicion = Componentes.aviso(filaVel, "", "info")
    posicion.Size = UDim2.new(0.36, -Tema.espacio, 1, 0)
    posicion.AutomaticSize = Enum.AutomaticSize.None
    posicion.TextXAlignment = Enum.TextXAlignment.Center
    local filaObj = Componentes.fila(marcha, 20, true)
    local objetivo = Componentes.etiqueta(filaObj, "", "pequeno")
    objetivo.Size = UDim2.new(0.6, 0, 1, 0)
    objetivo.AutomaticSize = Enum.AutomaticSize.None
    local modo = Componentes.etiqueta(filaObj, "", "pequeno")
    modo.Size = UDim2.new(0.4, -Tema.espacio, 1, 0)
    modo.AutomaticSize = Enum.AutomaticSize.None
    local siguiente = Componentes.etiqueta(marcha, "", "cuerpo")
    siguiente.FontFace = Tema.fuenteNegrita
    local destino = Componentes.etiqueta(marcha, "", "secundario")
    local guia = Componentes.aviso(marcha, "", "info")
    guia.TextSize = Tema.texto.pequeno
    local puertas = Componentes.etiqueta(marcha, "", "pequeno")
    local filaEstado = Componentes.fila(marcha, 28, true)
    local lop = Componentes.aviso(filaEstado, Textos.cabina.lop, "alerta")
    lop.Size = UDim2.new(0.5, -4, 1, 0)
    lop.AutomaticSize = Enum.AutomaticSize.None
    lop.TextSize = Tema.texto.pequeno
    local lado = Componentes.aviso(filaEstado, "", "info")
    lado.Size = UDim2.new(0.5, -4, 1, 0)
    lado.AutomaticSize = Enum.AutomaticSize.None
    lado.TextSize = Tema.texto.pequeno
    for _, chip in { posicion, lop, lado } do
        local r = chip:FindFirstChildOfClass("UIPadding")
        if r then
            r.PaddingTop = UDim.new(0, 0)
            r.PaddingBottom = UDim.new(0, 0)
        end
    end

    -- Botonera: a la derecha; se desplaza si no cabe (teléfono chico).
    local botonera = Instance.new("ScrollingFrame")
    botonera.Name = "Botonera"
    botonera.Size = UDim2.new(0, HUDConductor.anchoBotonera(2), 1, -2 * Tema.margen)
    botonera.Position = UDim2.new(1, -Tema.margen, 0, Tema.margen)
    botonera.AnchorPoint = Vector2.new(1, 0)
    botonera.BackgroundTransparency = 1
    botonera.BorderSizePixel = 0
    botonera.ScrollBarThickness = 6
    botonera.ScrollBarImageColor3 = Tema.color.borde
    botonera.CanvasSize = UDim2.new()
    botonera.AutomaticCanvasSize = Enum.AutomaticSize.Y
    botonera.ScrollingDirection = Enum.ScrollingDirection.Y
    botonera.Parent = raiz
    local limiteBotonera = Instance.new("UISizeConstraint")
    limiteBotonera.MaxSize = Vector2.new(math.huge, 7 * (Tema.toque + Tema.espacio))
    limiteBotonera.Parent = botonera
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(ANCHO_BOTON, Tema.toque)
    grid.CellPadding = UDim2.fromOffset(Tema.espacio, Tema.espacio)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = botonera
    local botones: { [string]: TextButton } = {}
    for _, b in HUDConductor.BOTONES do
        botones[b.clave] = Componentes.boton(
            botonera,
            b.texto,
            { variante = "secundario", tamanoTexto = Tema.texto.pequeno }
        )
    end

    -- Alarma grande: arriba al centro, sobre la vía (FU, hombre muerto, DBO, objeto, agua).
    local alarma = Componentes.tarjeta(raiz, "Alarma", {
        ancho = 420,
        fraccion = 0.4,
        posicion = UDim2.new(0.5, 0, 0, Tema.margen),
        ancla = Vector2.new(0.5, 0),
        acento = Tema.color.grave,
        centrada = true,
    })
    alarma.BackgroundColor3 = Tema.color.grave
    alarma.Visible = false
    alarma.ZIndex = 3 -- encima de los avisos y del panel del sistema
    local alarmaTexto = Componentes.etiqueta(alarma, "", "subtitulo", true)
    local alarmaDetalle = Componentes.etiqueta(alarma, "", "pequeno", true)

    -- Avisos (faltas, rechazos, llegadas) al centro; radio y ayuda abajo al centro.
    local avisos = Componentes.tarjeta(raiz, "Avisos", {
        ancho = 420,
        fraccion = 0.4,
        posicion = UDim2.new(0.5, 0, 0.42, 0),
        ancla = Vector2.new(0.5, 0),
        transparente = true,
    })
    local abajo = Componentes.tarjeta(raiz, "Abajo", {
        ancho = 460,
        fraccion = 0.42,
        posicion = UDim2.new(0.5, 0, 1, -Tema.margen),
        ancla = Vector2.new(0.5, 1),
        transparente = true,
    })
    local provisional = Componentes.aviso(abajo, Textos.cabina.provisional, "alerta")
    provisional.TextSize = Tema.texto.pequeno
    provisional.Visible = false
    local radioLog = Componentes.tarjeta(abajo, "Radio", { fraccion = 1, transparente = true })
    local ayuda = Componentes.etiqueta(abajo, "", "pequeno", true)
    ayuda.BackgroundColor3 = Tema.color.fondo
    ayuda.BackgroundTransparency = 0.4

    -- Menús de radio y de asistencias: al centro.
    local menuRadio =
        Componentes.tarjeta(raiz, "MenuRadio", { ancho = 320, fraccion = 0.5, acento = Tema.color.radio })
    menuRadio.Visible = false
    Componentes.etiqueta(menuRadio, Textos.radio.rotulo, "pequeno")
    local botonesRadio: { [string]: TextButton } = {}
    for _, m in HUDConductor.RADIO do
        local clave = "menu" .. string.upper(string.sub(m, 1, 1)) .. string.sub(m, 2)
        botonesRadio[m] = Componentes.boton(
            menuRadio,
            (Textos.radio :: any)[clave] or m,
            { variante = "secundario", tamanoTexto = Tema.texto.pequeno }
        )
    end
    local menuAsist = Componentes.tarjeta(raiz, "MenuAsistencias", { ancho = 340, fraccion = 0.5 })
    menuAsist.Visible = false
    Componentes.etiqueta(menuAsist, Textos.cabina.asistencias, "subtitulo")
    local botonesAsist: { [string]: TextButton } = {}
    for _, a in HUDConductor.ASISTENCIAS do
        botonesAsist[a.clave] = Componentes.boton(
            menuAsist,
            Textos.f(Textos.cabina.asistActiva, { asistencia = a.texto }),
            { variante = "secundario" }
        )
    end

    local c: Cabina = {
        raiz = raiz,
        marcha = marcha,
        velocidad = velocidad,
        objetivo = objetivo,
        filaObjetivo = filaObj,
        modo = modo,
        posicion = posicion,
        siguiente = siguiente,
        destino = destino,
        guia = guia,
        puertas = puertas,
        lop = lop,
        lado = lado,
        filaEstado = filaEstado,
        provisional = provisional,
        alarma = alarma,
        alarmaTexto = alarmaTexto,
        alarmaDetalle = alarmaDetalle,
        destello = destello,
        radioLog = radioLog,
        abajo = abajo,
        avisos = avisos,
        ayuda = ayuda,
        botonera = botonera,
        botones = botones,
        menuRadio = menuRadio,
        botonesRadio = botonesRadio,
        menuAsist = menuAsist,
        botonesAsist = botonesAsist,
        palanca = palanca,
        muescas = muescas,
        panel = nil,
    }
    HUDConductor.ponerSistema(c, sistema or "SACEM")
    return c
end

-- Panel del sistema de control. SACEM: el VISUCAB está en el pupitre 3D (Conductor.client); aquí
-- solo el rótulo. PA 135: velocímetro con límite y señal lateral. CBTC: pantalla de conducción
-- genérica con barra de velocidad objetivo y distancia.
function HUDConductor.ponerSistema(c: Cabina, sistema: Sistema)
    if c.panel then
        c.panel.raiz:Destroy()
        c.panel = nil
    end
    if sistema == "SACEM" then
        return
    end
    local raiz = Componentes.tarjeta(c.raiz, "Panel" .. sistema, {
        ancho = 220,
        fraccion = 0.3,
        posicion = UDim2.new(
            1,
            -(Tema.margen + 2 * ANCHO_BOTON + Tema.espacio + 10 + Tema.espacio),
            0,
            Tema.margen
        ),
        ancla = Vector2.new(1, 0),
        acento = if sistema == "CBTC" then Tema.color.radio else Tema.color.borde,
    })
    Componentes.etiqueta(
        raiz,
        if sistema == "PA135" then Textos.cabina.rotuloPA135 else Textos.cabina.rotuloCBTC,
        "secundario"
    )
    local _, velocidad = Componentes.contador(raiz, "", "")
    local objetivo = Componentes.etiqueta(raiz, "", "pequeno")
    local p: Panel = { sistema = sistema, raiz = raiz, velocidad = velocidad, objetivo = objetivo }
    if sistema == "PA135" then
        local fila = Componentes.fila(raiz, 44)
        local senal = Instance.new("Frame")
        senal.Name = "SenalLateral"
        senal.Size = UDim2.fromOffset(44, 44)
        senal.BackgroundColor3 = Tema.color.exito
        senal.BorderSizePixel = 0
        senal.LayoutOrder = 1
        senal.Parent = fila
        local r = Instance.new("UICorner")
        r.CornerRadius = UDim.new(0.5, 0)
        r.Parent = senal
        local t = Componentes.etiqueta(fila, "", "pequeno")
        t.Size = UDim2.new(1, -52, 1, 0)
        t.AutomaticSize = Enum.AutomaticSize.None
        p.senal = senal
        p.senalTexto = t
    else
        local fondo = Instance.new("Frame")
        fondo.Name = "Barra"
        fondo.Size = UDim2.new(1, 0, 0, 14)
        fondo.BackgroundColor3 = Tema.color.superficie
        fondo.BorderSizePixel = 0
        fondo.LayoutOrder = 99
        fondo.Parent = raiz
        local barra = Instance.new("Frame")
        barra.Name = "Objetivo"
        barra.Size = UDim2.fromScale(0, 1)
        barra.BackgroundColor3 = Tema.color.exito
        barra.BorderSizePixel = 0
        barra.Parent = fondo
        p.barra = barra
        p.distancia = Componentes.etiqueta(raiz, "", "pequeno")
    end
    c.panel = p
end

-- ===== Pintar el estado del servidor =====

-- Texto y gravedad de la alarma grande, o nil si no hay.
function HUDConductor.alarma(e: { [string]: any }): (string?, string?)
    if e.fu then
        local t = if e.fuCausa == "sobrevelocidad"
            then Textos.cabina.fuSobrevelocidad
            elseif e.fuCausa == "hombreMuerto" then Textos.cabina.fuHombreMuerto
            elseif e.fuCausa == "modo" then Textos.cabina.fuModo
            else Textos.cabina.fu
        return t, if (e.v or 0) < 0.5 then Textos.cabina.rearme else nil
    elseif e.alarmaHM then
        local seg = math.max(0, Config.v.TiempoHombreMuertoSegundos - (e.sinArillo or 0))
        return Textos.capacitacion.hombreMuerto,
            Textos.f(Textos.cabina.cuentaHombreMuerto, { segundos = string.format("%.1f", seg) })
    elseif e.dbo then
        return Textos.capacitacion.noSalida, nil
    elseif e.objeto then
        return if e.escenario
            then Textos.f(Textos.capacitacionUI.objetoAdelante, { metros = math.floor(e.objeto) })
            else Textos.conductor.objetoEnVias,
            nil
    elseif e.zonaAgua then
        return Textos.conductor.restriccionInundacion, nil
    elseif e.sinTension then
        return Textos.capacitacionUI.sinTension, nil
    elseif e.patina then
        return Textos.cabina.patinaje, nil
    end
    return nil, nil
end

function HUDConductor.pintar(c: Cabina, e: { [string]: any })
    local v = math.floor((e.v or 0) + 0.5)
    local obj = math.floor((e.objetivo or 0) + 0.5)
    c.velocidad.Text = Textos.f(Textos.conductor.velocidad, { velocidad = v })
    c.objetivo.Text = Textos.f(Textos.cabina.objetivo, { velocidad = obj })
    c.modo.Text = Textos.f(Textos.cabina.modo, { modo = e.modo })
    local pos = e.pos or 0
    c.posicion.Text = FichaTren.nombrePosicion(pos)
    c.posicion.BackgroundColor3 = if pos == -7
        then Tema.color.grave
        elseif pos > 0 then Tema.color.exito
        elseif pos < 0 then Tema.color.alerta
        else Tema.color.superficie
    c.posicion.TextColor3 = Tema.textoSobre(c.posicion.BackgroundColor3)
    c.siguiente.Text = Textos.f(Textos.cabina.siguiente, { estacion = nombre(e.siguiente) })
    c.destino.Text = Textos.f(Textos.cabina.destino, { estacion = nombre(e.destino) })
    local guia = e.asistencias
        and e.asistencias.guiaParada
        and e.distancia ~= nil
        and math.abs(e.distancia) < 400
    c.guia.Visible = guia == true
    if e.distancia then
        c.guia.Text = Textos.f(Textos.cabina.guiaParada, { metros = string.format("%.1f", e.distancia) })
        c.guia.BackgroundColor3 = if math.abs(e.distancia) <= Config.v.ToleranciaParadaJuegoM
            then Tema.color.exito
            else Tema.color.superficie
    end
    c.puertas.Text = if e.puertas == "cerradas"
        then Textos.conductor.puertasCerradas
        elseif e.puertas == "cerrando" then Textos.conductor.cerrandoPuertas
        else Textos.conductor.puertasAbiertas
    c.lop.Visible = e.lop == true
    c.lado.Text = if e.lado == "izquierda"
        then Textos.cabina.ladoIzquierdo
        elseif e.lado == "derecha" then Textos.cabina.ladoDerecho
        else ""
    c.lado.Visible = c.lado.Text ~= ""
    c.filaEstado.Visible = c.lop.Visible or c.lado.Visible
    c.provisional.Visible = e.provisional == true
    for i, t in c.muescas do
        t.BackgroundTransparency = if i == pos then 0 else 0.6
        t.BackgroundColor3 = if i == pos then Tema.acento("A") else Tema.color.fondo
    end
    local texto, detalle = HUDConductor.alarma(e)
    c.alarma.Visible = texto ~= nil
    c.alarmaTexto.Text = texto or ""
    c.alarmaDetalle.Text = detalle or ""
    c.alarmaDetalle.Visible = detalle ~= nil
    local p = c.panel
    if p then
        p.velocidad.Text = Textos.f(Textos.conductor.velocidad, { velocidad = v })
        if p.sistema == "PA135" then
            p.objetivo.Text = Textos.f(Textos.cabina.limite, { velocidad = obj })
            local rojo = obj <= 0
            local amarillo = not rojo and v > obj
            if p.senal and p.senalTexto then
                p.senal.BackgroundColor3 = if rojo
                    then Tema.color.grave
                    elseif amarillo then Tema.color.alerta
                    else Tema.color.exito
                p.senalTexto.Text = if rojo
                    then Textos.conductor.senalRojo
                    elseif amarillo then Textos.cabina.senalAmarillo
                    else Textos.conductor.senalVerde
            end
        else
            p.objetivo.Text = Textos.f(Textos.cabina.objetivo, { velocidad = obj })
            if p.barra then
                p.barra.Size = UDim2.fromScale(math.clamp(obj / 80, 0, 1), 1)
            end
            if p.distancia then
                p.distancia.Text = if e.distancia
                    then Textos.f(
                        Textos.cabina.distanciaObjetivo,
                        { metros = math.floor(math.abs(e.distancia)) }
                    )
                    else ""
            end
        end
    end
end

-- Modo vista (vista exterior o botón Vista): queda la marcha mínima, la palanca y las alarmas.
function HUDConductor.vista(c: Cabina, activa: boolean, celular: boolean)
    local compacta = c.marcha:GetAttribute("Compacta") == true
    c.filaObjetivo.Visible = not activa
    c.puertas.Visible = not activa
    c.destino.Visible = not activa and not compacta
    c.modo.Visible = not compacta
    c.botonera.Visible = not activa or celular
    c.abajo.Visible = not activa
    if c.panel then
        c.panel.raiz.Visible = not activa
    end
    c.botones.vista.Text = if activa
        then Textos.capacitacionUI.vistaCabina
        else Textos.capacitacionUI.vistaExterior
end

-- Ajuste al tamaño de la pantalla (pt): botonera de una columna en pantallas angostas y tarjeta de
-- marcha sin destino ni modo en pantallas bajas (el modo se ve en el VISUCAB).
function HUDConductor.ajustar(c: Cabina, ancho: number, alto: number, celular: boolean)
    local columnas = if ancho >= 1100 then 2 else 1
    local anchoBotonera = HUDConductor.anchoBotonera(columnas)
    c.botonera.Size = UDim2.new(0, anchoBotonera, 1, -2 * Tema.margen)
    -- Tarjeta de marcha (a la derecha de la palanca en pantalla táctil).
    c.palanca.Visible = celular
    c.ayuda.Visible = not celular
    local x0 = Tema.margen + (if celular then ANCHO_PALANCA + Tema.espacio else 0)
    c.marcha.Position = UDim2.fromOffset(x0, Tema.margen)
    local anchoMarcha = math.min(260, 0.34 * ancho)
    local compacta = alto < 520
    c.marcha:SetAttribute("Compacta", compacta)
    c.destino.Visible = not compacta
    c.modo.Visible = not compacta
    c.objetivo.Size = if compacta then UDim2.fromScale(1, 1) else UDim2.new(0.6, 0, 1, 0)
    -- Franja libre entre la tarjeta y la botonera: alarma arriba, avisos al centro, radio abajo.
    local izquierda = x0 + anchoMarcha + Tema.espacio
    local derecha = ancho - Tema.margen - anchoBotonera - Tema.espacio
    local banda = math.max(derecha - izquierda, 160)
    local centro = izquierda + banda / 2
    c.alarma.Position = UDim2.fromOffset(centro, Tema.margen)
    c.alarma.Size = UDim2.fromOffset(banda, 0)
    c.avisos.Position = UDim2.new(0, centro, 0.45, 0)
    c.avisos.Size = UDim2.fromOffset(banda, 0)
    c.abajo.Position = UDim2.new(0, centro, 1, -Tema.margen)
    c.abajo.Size = UDim2.fromOffset(banda, 0)
    if c.panel then
        -- El panel del sistema va arriba de la franja (la alarma, si la hay, queda encima).
        c.panel.raiz.AnchorPoint = Vector2.zero
        c.panel.raiz.Position = UDim2.fromOffset(izquierda, Tema.margen)
        c.panel.raiz.Size = UDim2.fromOffset(math.min(220, banda), 0)
    end
end

-- Una línea de radio o un aviso con vida limitada; quita los más viejos.
function HUDConductor.linea(
    contenedor: Frame,
    texto: string,
    tipo: Componentes.TipoAviso,
    maximo: number
): TextLabel
    local t = Componentes.aviso(contenedor, texto, tipo)
    t.TextSize = Tema.texto.pequeno
    local lista = {}
    for _, x in contenedor:GetChildren() do
        if x:IsA("TextLabel") then
            table.insert(lista, x)
        end
    end
    table.sort(lista, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)
    for i = 1, #lista - maximo do
        lista[i]:Destroy()
    end
    return t
end

-- ===== Resultado del turno =====

export type Resultado = { raiz: Frame, total: TextLabel, componentes: TextLabel, cerrar: TextButton }

function HUDConductor.resultado(padre: Instance): Resultado
    local raiz = Componentes.tarjeta(
        padre,
        "Resultado",
        { ancho = Tema.ancho.dialogo, acento = Tema.color.exito, centrada = true }
    )
    raiz.Visible = false
    local total = Componentes.etiqueta(raiz, "", "subtitulo", true)
    local componentes = Componentes.etiqueta(raiz, "", "pequeno", true)
    local cerrar = Componentes.boton(raiz, Textos.pasajeroUI.cerrar, { variante = "secundario" })
    return { raiz = raiz, total = total, componentes = componentes, cerrar = cerrar }
end

function HUDConductor.mostrarResultado(r: Resultado, m: { [string]: any })
    local c = m.componentes or {}
    local function p(n: string): string
        local x = c[n]
        return if x then string.format("%d/%d", x.puntos, x.maximo) else "-"
    end
    r.total.Text = Textos.f(Textos.conductor.finTurno, { calificacion = m.total, pesos = m.pesos })
    r.componentes.Text = Textos.f(Textos.cabina.componentesTurno, {
        p("paradas"),
        p("puertas"),
        p("puntualidad"),
        p("velocidad"),
        p("modos"),
        p("seguridad"),
        p("suavidad"),
        p("eventos"),
    })
    r.raiz.Visible = true
end

return HUDConductor
