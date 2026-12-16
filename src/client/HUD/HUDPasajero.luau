--!strict
-- HUD del pasajero (§11.2, Fase 17): tarjeta de misión a la derecha, botonera arriba a la
-- izquierda (Menú, Mapa, Vista), banda compacta para el modo vista, avisos arriba al centro,
-- menú de misiones, resumen y confirmación. Construcción y textos sin servicios: Pasajero.client
-- lee los atributos y conecta los botones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Textos = require(Compartido:WaitForChild("Textos"))

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local HUDPasajero = {}

export type Lineas = {
    mision: string,
    ruta: string,
    limite: string,
    urgente: boolean, -- quedan menos de 60 s
    recompensa: string,
    siguiente: string,
    restantes: string,
    objeto: string,
    pesos: string,
}

export type Refs = {
    tarjeta: Frame,
    mision: TextLabel,
    ruta: TextLabel,
    limite: TextLabel,
    recompensa: TextLabel,
    siguiente: TextLabel,
    restantes: TextLabel,
    objeto: TextLabel,
    pesos: TextLabel,
    botonera: Frame,
    menu: TextButton,
    mapa: TextButton,
    vista: TextButton,
    compacto: Frame,
    compactoSiguiente: TextLabel,
    compactoLimite: TextLabel,
    avisos: Frame,
}

local function reloj(s: number): string
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", s // 60, s % 60)
end

-- Textos del HUD a partir de los atributos del jugador. `quedan` en segundos reales; `horaLimite`
-- ya formateada (HH:MM del reloj del juego) o "".
function HUDPasajero.lineas(a: { [string]: any }, quedan: number?, horaLimite: string): Lineas
    local estado = a.MisionEstado
    local activa = estado == "aceptada" or estado == "enCurso"
    local l: Lineas = {
        mision = "",
        ruta = "",
        limite = "",
        urgente = false,
        recompensa = "",
        siguiente = "",
        restantes = "",
        objeto = "",
        pesos = Textos.f(Textos.pasajeroUI.pesos, { pesos = a.Pesos or 0 }),
    }
    if activa then
        l.mision = Textos.f(Textos.pasajero.mision, { destino = a.MisionDestino })
        l.ruta = Textos.f(Textos.pasajero.ruta, { origen = a.MisionOrigen, destino = a.MisionDestino })
        if quedan then
            l.limite = Textos.f(Textos.pasajero.horaLimite, { hora = horaLimite, tiempo = reloj(quedan) })
            l.urgente = quedan < 60
        end
        if a.MisionRecompensa then
            l.recompensa = Textos.f(Textos.pasajero.recompensa, { pesos = a.MisionRecompensa })
        end
        if a.MisionSiguiente then
            l.siguiente = Textos.f(Textos.pasajero.siguienteEstacion, { estacion = a.MisionSiguiente })
        end
        if a.MisionRestantes then
            l.restantes = Textos.f(Textos.pasajeroUI.restantes, { n = a.MisionRestantes })
        end
    end
    local obj = a.ObjetoEstado
    if obj == "aceptada" or obj == "enCurso" then
        l.objeto = if a.ObjetoRecogido
            then Textos.f(Textos.pasajero.entrega, { estacion = a.ObjetoDestino })
            else Textos.f(Textos.pasajero.misionSecundaria, { estacion = a.ObjetoEn })
    end
    return l
end

function HUDPasajero.construir(padre: Instance): Refs
    local acento = Tema.acento("A")
    -- Tarjeta de misión: arriba a la derecha, angosta para no tapar el centro.
    local t = Componentes.tarjeta(padre, "HUDMision", {
        ancho = Tema.ancho.hud,
        fraccion = 0.4,
        posicion = UDim2.new(1, -Tema.margen, 0, Tema.margen),
        ancla = Vector2.new(1, 0),
        acento = acento,
    })
    local mision = Componentes.etiqueta(t, "", "subtitulo")
    local ruta = Componentes.etiqueta(t, "", "secundario")
    local limite = Componentes.etiqueta(t, "")
    local recompensa = Componentes.etiqueta(t, "", "pequeno")
    local siguiente = Componentes.etiqueta(t, "")
    siguiente.FontFace = Tema.fuenteNegrita
    local restantes = Componentes.etiqueta(t, "", "pequeno")
    local objeto = Componentes.etiqueta(t, "", "pequeno")
    local pesos = Componentes.etiqueta(t, "", "secundario")

    -- Botonera: arriba a la izquierda, debajo de los botones de Roblox.
    local botonera = Componentes.tarjeta(padre, "Botonera", {
        ancho = 3 * 96 + 2 * Tema.espacio,
        fraccion = 0.5,
        posicion = UDim2.fromOffset(Tema.margen, Tema.margen),
        ancla = Vector2.zero,
        transparente = true,
    })
    local f = Componentes.fila(botonera)
    local ancho = Componentes.enFila(3)
    local menu = Componentes.boton(f, Textos.hud.menu, { variante = "secundario", ancho = ancho })
    local mapa = Componentes.boton(f, Textos.pasajeroUI.mapa, { variante = "secundario", ancho = ancho })
    local vista = Componentes.boton(f, Textos.hud.vista, { variante = "secundario", ancho = ancho })

    -- Modo vista: una banda abajo al centro con lo esencial.
    local compacto = Componentes.tarjeta(padre, "HUDCompacto", {
        ancho = 520,
        fraccion = 0.6,
        posicion = UDim2.new(0.5, 0, 1, -Tema.margen),
        ancla = Vector2.new(0.5, 1),
        centrada = true,
    })
    compacto.Visible = false
    local compactoSiguiente = Componentes.etiqueta(compacto, "", "cuerpo", true)
    local compactoLimite = Componentes.etiqueta(compacto, "", "pequeno", true)

    -- Avisos: arriba al centro, entre la botonera y la tarjeta.
    local avisos = Componentes.tarjeta(padre, "Avisos", {
        ancho = 520,
        fraccion = 0.5,
        posicion = UDim2.new(0.5, 0, 0, Tema.margen),
        ancla = Vector2.new(0.5, 0),
        transparente = true,
    })

    return {
        tarjeta = t,
        mision = mision,
        ruta = ruta,
        limite = limite,
        recompensa = recompensa,
        siguiente = siguiente,
        restantes = restantes,
        objeto = objeto,
        pesos = pesos,
        botonera = botonera,
        menu = menu,
        mapa = mapa,
        vista = vista,
        compacto = compacto,
        compactoSiguiente = compactoSiguiente,
        compactoLimite = compactoLimite,
        avisos = avisos,
    }
end

local CAMPOS = { "mision", "ruta", "limite", "recompensa", "siguiente", "restantes", "objeto", "pesos" }

function HUDPasajero.aplicar(r: Refs, l: Lineas, modoVista: boolean)
    for _, c in CAMPOS do
        local etiqueta = (r :: any)[c] :: TextLabel
        etiqueta.Text = (l :: any)[c]
        etiqueta.Visible = etiqueta.Text ~= ""
    end
    r.limite.TextColor3 = if l.urgente then Tema.color.alerta else Tema.color.texto
    r.tarjeta.Visible = not modoVista
    r.menu.Visible = not modoVista
    r.mapa.Visible = not modoVista
    r.vista.Text = if modoVista then Textos.hud.salirVista else Textos.hud.vista
    r.compactoSiguiente.Text = l.siguiente
    r.compactoLimite.Text = l.limite
    r.compactoSiguiente.Visible = l.siguiente ~= ""
    r.compactoLimite.Visible = l.limite ~= ""
    r.compacto.Visible = modoVista and (l.siguiente ~= "" or l.limite ~= "")
end

-- Agrega un aviso; quita los más viejos por encima del máximo. Devuelve la etiqueta.
function HUDPasajero.avisar(r: Refs, texto: string, tipo: Componentes.TipoAviso?, maximo: number): TextLabel
    local a = Componentes.aviso(r.avisos, texto, tipo)
    local lista = {}
    for _, x in r.avisos:GetChildren() do
        if x:IsA("TextLabel") then
            table.insert(lista, x)
        end
    end
    table.sort(lista, function(x, y)
        return x.LayoutOrder < y.LayoutOrder
    end)
    for i = 1, #lista - maximo do
        lista[i]:Destroy()
    end
    return a
end

-- ===== Diálogos =====

export type Menu = {
    raiz: Frame,
    lista: ScrollingFrame,
    abandonar: TextButton,
    reaparecer: TextButton,
    cambiarRol: TextButton,
    cerrar: TextButton,
}

function HUDPasajero.menu(padre: Instance): Menu
    local raiz = Componentes.tarjeta(padre, "Menu", {
        ancho = Tema.ancho.dialogo,
        alto = UDim.new(0.92, 0),
        altoMax = 520,
        acento = Tema.acento("A"),
    })
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.pasajeroUI.menuMisiones, "titulo")
    -- Título 36 + dos filas de 44 + tres separaciones de 8.
    local lista = Componentes.desplazable(raiz, "Ofertas", UDim.new(1, -152))
    local f1 = Componentes.fila(raiz)
    local abandonar = Componentes.boton(
        f1,
        Textos.pasajeroUI.abandonar,
        { variante = "peligro", ancho = Componentes.enFila(2) }
    )
    local reaparecer = Componentes.boton(
        f1,
        Textos.pasajeroUI.reaparecer,
        { variante = "secundario", ancho = Componentes.enFila(2) }
    )
    local f2 = Componentes.fila(raiz)
    local cambiarRol = Componentes.boton(
        f2,
        Textos.pasajeroUI.cambiarRol,
        { variante = "secundario", ancho = Componentes.enFila(2) }
    )
    local cerrar = Componentes.boton(
        f2,
        Textos.pasajeroUI.cerrar,
        { variante = "secundario", ancho = Componentes.enFila(2) }
    )
    return {
        raiz = raiz,
        lista = lista,
        abandonar = abandonar,
        reaparecer = reaparecer,
        cambiarRol = cambiarRol,
        cerrar = cerrar,
    }
end

export type Oferta = { id: any, tipo: string?, origen: string?, destino: string?, recompensa: number? }

-- Rehace la lista de ofertas. Devuelve los botones «Aceptar» con su oferta.
function HUDPasajero.ofertas(m: Menu, ofertas: { Oferta }): { { boton: TextButton, oferta: Oferta } }
    for _, x in m.lista:GetChildren() do
        if x:IsA("GuiObject") then
            x:Destroy()
        end
    end
    m.lista:SetAttribute("SiguienteOrden", 1)
    local salida = {}
    for _, o in ofertas do
        local fila = Componentes.tarjeta(m.lista, "Oferta", { fraccion = 1 })
        if o.tipo == "objeto" then
            Componentes.etiqueta(fila, Textos.f(Textos.pasajero.misionSecundaria, { estacion = o.origen }))
        else
            Componentes.etiqueta(fila, Textos.f(Textos.pasajero.mision, { destino = o.destino }))
            Componentes.etiqueta(
                fila,
                Textos.f(Textos.pasajero.recompensa, { pesos = o.recompensa }),
                "secundario"
            )
        end
        local b = Componentes.boton(fila, Textos.pasajeroUI.aceptar)
        table.insert(salida, { boton = b, oferta = o })
    end
    return salida
end

export type Resumen = {
    raiz: Frame,
    completada: TextLabel,
    bono: TextLabel,
    selladas: TextLabel,
    cerrar: TextButton,
}

function HUDPasajero.resumen(padre: Instance): Resumen
    local raiz = Componentes.tarjeta(
        padre,
        "Resumen",
        { ancho = Tema.ancho.dialogo, acento = Tema.color.exito, centrada = true }
    )
    raiz.Visible = false
    local completada = Componentes.etiqueta(raiz, "", "subtitulo", true)
    local bono = Componentes.etiqueta(raiz, "", "cuerpo", true)
    local selladas = Componentes.etiqueta(raiz, "", "secundario", true)
    local cerrar = Componentes.boton(raiz, Textos.pasajeroUI.cerrar, { variante = "secundario" })
    return { raiz = raiz, completada = completada, bono = bono, selladas = selladas, cerrar = cerrar }
end

function HUDPasajero.mostrarResumen(r: Resumen, d: { [string]: any })
    r.completada.Text = Textos.f(Textos.pasajero.misionCompletada, { destino = d.destino, pesos = d.pago })
    r.bono.Text = if d.bono and d.bono > 0 then Textos.f(Textos.pasajero.bono, { pesos = d.bono }) else ""
    r.selladas.Text = if d.estaciones
        then Textos.f(
            Textos.pasajeroUI.estacionesSelladas,
            { estaciones = table.concat(d.estaciones, " · ") }
        )
        else ""
    r.bono.Visible = r.bono.Text ~= ""
    r.selladas.Visible = r.selladas.Text ~= ""
    r.raiz.Visible = true
end

export type Confirmar = { raiz: Frame, si: TextButton, no: TextButton }

function HUDPasajero.confirmar(padre: Instance): Confirmar
    local raiz = Componentes.tarjeta(padre, "Confirmar", { ancho = 400, centrada = true })
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.pasajeroUI.confirmarCambio, "cuerpo", true)
    local f = Componentes.fila(raiz)
    local si =
        Componentes.boton(f, Textos.pasajeroUI.si, { variante = "peligro", ancho = Componentes.enFila(2) })
    local no =
        Componentes.boton(f, Textos.pasajeroUI.no, { variante = "secundario", ancho = Componentes.enFila(2) })
    return { raiz = raiz, si = si, no = no }
end

return HUDPasajero
