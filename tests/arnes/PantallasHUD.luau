--!nocheck
-- Arma todas las pantallas del HUD (Fase 17) con datos de ejemplo, cada una en su ScreenGui.
-- Lo usan la prueba N1 de textos (tests/compartido/fase17) y el exportador de capturas
-- (tools/hud/exportar.luau). Devuelve una lista de { nombre, gui }.

local PantallasHUD = {}

-- Resoluciones de prueba (fase-17 §3.6), en pt y en horizontal. Insets (izquierda, arriba,
-- derecha, abajo): arriba la barra de Roblox (58 pt); en el teléfono grande, la muesca a los lados
-- y la barra de inicio abajo. `escala`: píxeles por pt de la captura.
PantallasHUD.DISPOSITIVOS = {
    {
        clave = "telefono-chico",
        nombre = "Teléfono chico 667 × 375",
        ancho = 667,
        alto = 375,
        insets = { 0, 58, 0, 0 },
        tactil = true,
        escala = 2,
    },
    {
        clave = "telefono-grande",
        nombre = "Teléfono grande 932 × 430",
        ancho = 932,
        alto = 430,
        insets = { 59, 58, 59, 21 },
        tactil = true,
        escala = 2,
    },
    {
        clave = "tableta",
        nombre = "Tableta 1180 × 820",
        ancho = 1180,
        alto = 820,
        insets = { 0, 58, 0, 20 },
        tactil = true,
        escala = 1,
    },
    {
        clave = "pc-1080p",
        nombre = "PC 1920 × 1080",
        ancho = 1920,
        alto = 1080,
        insets = { 0, 58, 0, 0 },
        tactil = false,
        escala = 1,
    },
}

local RAIZ_HUD = "StarterPlayer.StarterPlayerScripts.Cliente.HUD."

function PantallasHUD.armar(mundo: any, dispositivo: any?): { { nombre: string, gui: any } }
    local disp = dispositivo or PantallasHUD.DISPOSITIVOS[4]
    -- Área segura: lo que ven los módulos al ajustarse.
    local anchoPt = disp.ancho - disp.insets[1] - disp.insets[3]
    local altoPt = disp.alto - disp.insets[2] - disp.insets[4]
    -- Unidades de la interfaz tras la UIScale de Tema (lo que ven las funciones `ajustar`).
    local anchoUtil, altoUtil
    local function hud(n: string)
        return mundo.modulo(RAIZ_HUD .. n)
    end
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local Componentes = hud("Componentes")
    local Inicio = hud("Inicio")
    local ComoJugar = hud("ComoJugar")
    local Creditos = hud("Creditos")
    local HUDPasajero = hud("HUDPasajero")
    local HUDConductor = hud("HUDConductor")
    local InformeCapacitacion = hud("InformeCapacitacion")
    local PanelInstructor = hud("PanelInstructor")
    local MenuPruebas = hud("MenuPruebas")

    local lista = {}
    local function pantalla(nombre: string, fn: (any) -> ())
        local gui = Componentes.pantalla(nombre, 1)
        anchoUtil, altoUtil = Componentes.escalar(gui, anchoPt, altoPt)
        fn(gui)
        table.insert(lista, { nombre = nombre, gui = gui })
    end

    pantalla("inicio", function(g)
        local r = Inicio.construir(g)
        Inicio.mostrarEstado(r, '{"tipo":"lluvia","linea":"A","fase":"lluvia"}')
    end)
    pantalla("como-jugar", function(g)
        ComoJugar.construir(g, if disp.tactil then "celular" else "pc").raiz.Visible = true
    end)
    pantalla("como-jugar-mando", function(g)
        ComoJugar.construir(g, "mando").raiz.Visible = true
    end)
    pantalla("creditos", function(g)
        Creditos.construir(g).raiz.Visible = true
    end)

    local atributos = {
        MisionEstado = "enCurso",
        MisionOrigen = "Pantitlán",
        MisionDestino = "Canal de San Juan",
        MisionRecompensa = 35,
        MisionSiguiente = "Agrícola Oriental",
        MisionRestantes = 2,
        ObjetoEstado = "aceptada",
        ObjetoEn = "Agrícola Oriental",
        Pesos = 120,
    }
    pantalla("pasajero-hud", function(g)
        local r = HUDPasajero.construir(g)
        HUDPasajero.ajustar(r, anchoUtil, altoUtil)
        HUDPasajero.aplicar(r, HUDPasajero.lineas(atributos, 125, "08:14"), false)
        HUDPasajero.avisar(r, Textos.anden.lluvia, "info", 3)
        HUDPasajero.avisar(r, Textos.pasajero.trenLleno, "info", 3)
    end)
    pantalla("pasajero-vista", function(g)
        local r = HUDPasajero.construir(g)
        HUDPasajero.ajustar(r, anchoUtil, altoUtil)
        HUDPasajero.aplicar(r, HUDPasajero.lineas(atributos, 42, "08:14"), true)
    end)
    pantalla("pasajero-menu", function(g)
        local m = HUDPasajero.menu(g)
        HUDPasajero.ofertas(m, {
            { id = 1, destino = "Canal de San Juan", recompensa = 35 },
            { id = 2, destino = "Auditorio", recompensa = 60 },
            { id = 3, tipo = "objeto", origen = "Agrícola Oriental" },
        })
        m.raiz.Visible = true
    end)
    pantalla("pasajero-resumen", function(g)
        local r = HUDPasajero.resumen(g)
        HUDPasajero.mostrarResumen(r, {
            destino = "Canal de San Juan",
            pago = 35,
            bono = 10,
            estaciones = { "Pantitlán", "Agrícola Oriental", "Canal de San Juan" },
        })
    end)
    pantalla("pasajero-confirmar", function(g)
        HUDPasajero.confirmar(g).raiz.Visible = true
    end)

    pantalla("conductor-turno", function(g)
        local m = HUDConductor.menuTurno(g)
        HUDConductor.pintarMenu(m, "ida", "fm-86")
        m.ayuda.Text = Textos.cabina.ayudaPC
        m.estado.Text = Textos.f(Textos.cabina.esperandoTren, { estacion = "Pantitlán" })
        m.raiz.Visible = true
    end)
    pantalla("conductor-escenarios", function(g)
        local s = HUDConductor.selector(g)
        HUDConductor.elegirEscenario(s, "c03")
        s.raiz.Visible = true
    end)
    local estado = {
        v = 47.6,
        objetivo = 60,
        modo = "CMC",
        pos = 3,
        siguiente = "LA-02",
        destino = "LA-03",
        asistencias = { guiaParada = true },
        distancia = 182.4,
        puertas = "cerradas",
        lado = "derecha",
        lop = true,
        provisional = false,
    }
    local celular = disp.tactil
    local function cabina(g, sistema, vista, e)
        local c = HUDConductor.cabina(g, sistema)
        c.raiz.Visible = true
        HUDConductor.ajustar(c, anchoUtil, altoUtil, celular)
        HUDConductor.pintar(c, e)
        HUDConductor.vista(c, vista, celular)
        c.ayuda.Text = if celular then Textos.cabina.ayudaCelular else Textos.cabina.ayudaPC
        HUDConductor.linea(
            c.radioLog,
            Textos.f(Textos.radio.autorizacion, { tren = 12, modo = "CMC", estacion = "Agrícola Oriental" }),
            "radio",
            4
        )
        HUDConductor.linea(c.avisos, Textos.conductor.paradaCorrecta, "info", 3)
        return c
    end
    pantalla("conductor-cabina", function(g)
        cabina(g, "SACEM", false, estado)
    end)
    pantalla("conductor-fu", function(g)
        local e = table.clone(estado)
        e.fu, e.fuCausa, e.v, e.pos = true, "sobrevelocidad", 0, -7
        cabina(g, "SACEM", false, e)
    end)
    pantalla("conductor-vista-exterior", function(g)
        cabina(g, "SACEM", true, estado)
    end)
    pantalla("conductor-pa135", function(g)
        cabina(g, "PA135", false, estado)
    end)
    pantalla("conductor-cbtc", function(g)
        cabina(g, "CBTC", false, estado)
    end)
    pantalla("conductor-resultado", function(g)
        local r = HUDConductor.resultado(g)
        local comp = {}
        for _, k in
            { "paradas", "puertas", "puntualidad", "velocidad", "modos", "seguridad", "suavidad", "eventos" }
        do
            comp[k] = { puntos = 8, maximo = 10 }
        end
        HUDConductor.mostrarResultado(r, { total = 86, pesos = 140, componentes = comp })
    end)

    pantalla("capacitacion-informe", function(g)
        local muestras = {}
        for i = 0, 60 do
            table.insert(muestras, { i * 2, math.min(60, i * 3), 60, 70 })
        end
        InformeCapacitacion.construir(g, {
            escenario = "c03",
            motivo = "exito",
            aprobado = true,
            puntuacion = 0.88,
            criterios = { parada = 0.9, puertas = 1, velocidad = 0.8, suavidad = 0.85 },
            pasos = { { id = (next(Textos.procedimiento)), cumplido = true } },
            faltas = { { t = 31.5, codigo = (next(Textos.faltas)), dam = true } },
            linea = {
                { t = 0, tipo = "modo", detalle = "CMC" },
                { t = 12.5, tipo = "radio", detalle = "solicitarSalida" },
                { t = 80, tipo = "llegada", detalle = "LA-02" },
            },
            muestras = muestras,
        })
    end)
    pantalla("capacitacion-repeticion", function(g)
        local b = InformeCapacitacion.barra(g)
        b.raiz.Visible = true
        b.tiempo.Text = Textos.f(Textos.capacitacionUI.tiempoRepeticion, { tiempo = "42", velocidad = "57" })
        b.progreso.Size = mundo.roblox.UDim2.fromScale(0.35, 1)
    end)
    pantalla("instructor", function(g)
        local r = PanelInstructor.construir(g)
        PanelInstructor.pintar(r, {
            nombre = "Aprendiz",
            escenario = "c03",
            v = 38,
            modo = "CMC",
            siguiente = "LA-02",
            dbo = true,
            pausado = false,
        })
    end)
    pantalla("menu-pruebas", function(g)
        local m = MenuPruebas.construir(g)
        m.raiz.Visible = true
        m.abrir.Visible = false
        m.escala.Text = Textos.f(Textos.pruebas.escalaActiva, { factor = 2 })
        m.hipotesis.Text = Textos.f(Textos.pruebas.hipotesisActiva, { hipotesis = "A" })
        m.reloj.Text = Textos.f(Textos.pruebas.relojActual, { hora = "08:14", franja = "pico" })
        m.botones.irEstacion.Text = Textos.f(Textos.pruebas.irEstacionNombre, { estacion = "Pantitlán" })
        m.botones.acelerarReloj.Text = Textos.f(Textos.pruebas.acelerarReloj, { factor = 10 })
    end)
    return lista
end

return PantallasHUD
