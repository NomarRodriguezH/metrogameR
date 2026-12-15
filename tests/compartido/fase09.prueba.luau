-- N1: conductor de la Fase 09 (§3.13): señal P y esfuerzo por grado, frenado F1–F6 y FU contra la
-- ficha, arillo, sobrevelocidad, modos sin autorización, secuencia de puertas, patinaje con lluvia,
-- relevo sin salto, intenciones de un no conductor y un turno completo de ida y de regreso.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local FichaTren = mundo.modulo("ReplicatedStorage.Compartido.FichaTren")
    local DinamicaTren = mundo.modulo("ReplicatedStorage.Compartido.DinamicaTren")
    local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.Cinematica")
    local SACEM = mundo.modulo("ReplicatedStorage.Compartido.SACEM")
    local Conductor = mundo.modulo("ReplicatedStorage.Compartido.Conductor")
    local PuertasConductor = mundo.modulo("ReplicatedStorage.Compartido.PuertasConductor")
    local ReguladorPCC = mundo.modulo("ReplicatedStorage.Compartido.ReguladorPCC")
    local Calificacion = mundo.modulo("ReplicatedStorage.Compartido.Calificacion")
    local Turnos = mundo.modulo("ReplicatedStorage.Compartido.Turnos")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local SesionConductor = mundo.modulo("ReplicatedStorage.Compartido.SesionConductor")
    local DatosTrenes = mundo.modulo("ReplicatedStorage.Compartido.DatosTrenes")
    local mps = Config.v.MetrosPorStud
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local fm = FichaTren.desde("fm-86")
    local fe = FichaTren.desde("fe-07")
    local datosFM = DatosTrenes.Trenes["fm-86"].dinamica

    local function lim(ficha, extra)
        local l = { ficha = ficha, vmaxArista = 200 / mps }
        for k, v in extra or {} do
            l[k] = v
        end
        return l
    end
    -- Corre la dinámica con una posición fija del manipulador desde v0 (m/s) durante `seg` s.
    local function correr(ficha, posicion, v0, seg, extra)
        local e = Cinematica.nuevo(1, 0)
        e.v = v0 / mps
        local m, fu = FichaTren.mandoDesdePosicion(ficha, posicion)
        local l = lim(ficha, extra)
        local muestras = {}
        for i = 1, math.floor(seg / dt) do
            e = DinamicaTren.paso(e, m, dt, l, fu)
            muestras[i] = e
        end
        return e, muestras
    end
    local function resistencia(v)
        return Config.v.ResistenciaAvanceBase + Config.v.ResistenciaAvanceCuadratica * v * v
    end

    t.probar("señal P → esfuerzo por grado T1–T5 contra la ficha (curva y masa)", function()
        local masa = DinamicaTren.masa(fm, nil)
        for i = 1, 5 do
            local m = FichaTren.mandoDesdePosicion(fm, i)
            local frac = datosFM.traccion_por_grado.valor["T" .. i]
            t.esperar(m).cerca(frac, 1e-9)
            -- Esfuerzo constante hasta vBase (30 km/h) y potencia constante por encima.
            t.esperar(DinamicaTren.traccion(fm, m, 5, masa)).cerca(frac * datosFM.aceleracion.valor, 1e-9)
            t.esperar(DinamicaTren.traccion(fm, m, 2 * fm.vBase, masa))
                .cerca(frac * datosFM.aceleracion.valor / 2, 1e-9)
        end
        -- Vacío acelera más, hasta el limitador de 1.4 m/s²; lleno, menos.
        local vacio = DinamicaTren.traccion(fm, 1, 0, DinamicaTren.masa(fm, 0))
        local lleno = DinamicaTren.traccion(fm, 1, 0, DinamicaTren.masa(fm, fm.capacidad))
        t.esperar(vacio > 1.0 and vacio <= 1.4).verdadero()
        t.esperar(lleno < 1.0).verdadero()
        -- En la simulación, T5 desde parado alcanza la aceleración nominal (±5 %) tras el jerk.
        local _, m = correr(fm, 5, 0, 3)
        local a = m[30].a * mps + resistencia(m[30].v * mps)
        t.esperar(a).cerca(1.0, 0.05)
    end)

    t.probar("frenado F1–F6 y FU dentro de ±5 % de la ficha", function()
        for i = 1, 6 do
            local esperado = datosFM.frenado_por_grado.valor["F" .. i]
            local _, m = correr(fm, -i, 20, 4)
            local e = m[40]
            local b = -(e.a * mps) - resistencia(e.v * mps)
            t.esperar(math.abs(b / esperado - 1) <= 0.05).verdadero()
        end
        local _, m = correr(fm, -7, 20, 3)
        local e = m[25]
        local b = -(e.a * mps) - resistencia(e.v * mps)
        t.esperar(math.abs(b / datosFM.frenado_emergencia.valor - 1) <= 0.05).verdadero()
    end)

    t.probar(
        "conjugación: bajo 6 km/h el neumático sustituye al eléctrico; el frenado no cae bajo 60 %",
        function()
            local _, m = correr(fm, -6, 3, 6)
            local minimo, final = math.huge, nil
            for _, e in m do
                if e.v * mps > fm.vConjugacion then
                    if e.aMando <= -0.99 then
                        t.esperar(e.aNeumatico < 0.05).verdadero() -- solo eléctrico
                    end
                elseif e.v > 0 then
                    minimo = math.min(minimo, -(e.a * mps))
                    final = e
                end
            end
            t.esperar(minimo >= 0.6 * fm.frenoGrado.F6).verdadero()
            t.esperar(final.aNeumatico > 0.9).verdadero()
        end
    )

    t.probar("patinaje con lluvia en tramo descubierto al acelerar de más", function()
        local seco = correr(fm, 5, 0, 4)
        local mojado = correr(fm, 5, 0, 4, { lluvia = true, descubierto = true })
        local moderado = correr(fm, 3, 0, 4, { lluvia = true, descubierto = true })
        local tunel = correr(fm, 5, 0, 4, { lluvia = true, descubierto = false })
        t.esperar(seco.patina).falso()
        t.esperar(mojado.patina).verdadero()
        t.esperar(mojado.v < seco.v).verdadero()
        t.esperar(moderado.patina).falso()
        t.esperar(tunel.patina).falso()
        -- Frenar fuerte en mojado desliza; con F3, no.
        local d6 = correr(fm, -6, 15, 3, { lluvia = true, descubierto = true })
        local d3 = correr(fm, -3, 15, 3, { lluvia = true, descubierto = true })
        t.esperar(d6.desliza).verdadero()
        t.esperar(d3.desliza).falso()
    end)

    t.probar("FE-07 (PROVISIONAL): dinámica distinta, perceptible en arranque y frenado", function()
        t.esperar(fe.provisional).verdadero()
        t.esperar(fm.provisional).falso()
        local a = correr(fm, 5, 0, 15)
        local b = correr(fe, 5, 0, 15)
        t.esperar(b.v > a.v * 1.1).verdadero()
        local fa = correr(fm, -6, 15, 4)
        local fb = correr(fe, -6, 15, 4)
        t.esperar(fb.v < fa.v).verdadero()
    end)

    -- Cabina con contexto fijo.
    local function contexto(v, extra)
        local c = {
            vKmh = v,
            objetivoKmh = 60,
            limiteKmh = 70,
            reduccion = false,
            curva = false,
            marchaSeguridad = false,
            dbo = false,
            autorizado = function(modo)
                return modo == "CMC" or modo == "PA"
            end,
            puertas = {
                vKmh = v,
                detenido = v < 0.2,
                enAnden = false,
                andenIzquierda = true,
                andenDerecha = false,
                fase = "cerradas",
                preparacionKmh = 24,
                aperturaKmh = 6,
            },
        }
        for k, x in extra or {} do
            c[k] = x
        end
        return c
    end
    local opciones = { arillo = true, puertasAsistidas = true, guiaParada = true }
    local function buscar(eventos, tipo, campo, valor)
        for _, e in eventos do
            if e.tipo == tipo and (campo == nil or e[campo] == valor) then
                return e
            end
        end
        return nil
    end

    t.probar(
        "arillo: soltarlo en marcha da alarma y FU a los 3 s; tracción vuelve al frenado equivalente",
        function()
            local c = Conductor.nuevo(fm, "CMC", opciones)
            Conductor.intencion(c, { tipo = "arillo", activo = true }, contexto(30))
            Conductor.intencion(c, { tipo = "manipulador", posicion = 4 }, contexto(30))
            local ev = Conductor.intencion(c, { tipo = "arillo", activo = false }, contexto(30))
            t.esperar(c.posicion).igual(-4) -- T4 → F4
            t.esperar(buscar(ev, "manipulador") ~= nil).verdadero()
            local tFU, alarma = nil, false
            for i = 1, 50 do
                local _, emergencia, e2 = Conductor.paso(c, dt, contexto(30))
                if buscar(e2, "alarmaHombreMuerto", "activa", true) then
                    alarma = true
                end
                if buscar(e2, "fu", "causa", "hombreMuerto") then
                    tFU = i * dt
                    t.esperar(buscar(e2, "falta", "falta", "fuConductor") ~= nil).verdadero()
                end
                if tFU then
                    t.esperar(emergencia).verdadero()
                end
            end
            t.esperar(alarma).verdadero()
            t.esperar(tFU).cerca(3, dt + 1e-6)
            t.esperar(c.sacem.marco).igual("fu")
            -- Con el arillo desactivado (asistencia) no hay FU.
            local c2 =
                Conductor.nuevo(fm, "CMC", { arillo = false, puertasAsistidas = true, guiaParada = true })
            for _ = 1, 50 do
                local _, emergencia = Conductor.paso(c2, dt, contexto(30))
                t.esperar(emergencia).falso()
            end
        end
    )

    t.probar(
        "sobrevelocidad en CMC: marco naranja y pitido de 1 s, luego FU irreversible con triángulo",
        function()
            local c = Conductor.nuevo(fm, "CMC", opciones)
            Conductor.intencion(c, { tipo = "arillo", activo = true }, contexto(55))
            local _, _, ev = Conductor.paso(c, dt, contexto(63))
            t.esperar(buscar(ev, "pitido") ~= nil).verdadero()
            t.esperar(buscar(ev, "falta", "falta", "pitido") ~= nil).verdadero()
            t.esperar(c.sacem.marco).igual("naranja")
            -- Corrige a tiempo (baja del objetivo antes de que termine el pitido): sin FU.
            Conductor.paso(c, dt, contexto(59))
            t.esperar(c.sacem.marco).igual("verde")
            for _ = 1, 15 do
                Conductor.paso(c, dt, contexto(59))
            end
            t.esperar(c.sacem.fu).falso()
            -- Vuelve a excederse y no corrige: FU al terminar el pitido.
            local tFU, tPitido = nil, nil
            for i = 1, 20 do
                local _, emergencia, e2 = Conductor.paso(c, dt, contexto(63))
                if buscar(e2, "pitido") then
                    tPitido = i * dt
                end
                if buscar(e2, "fu", "causa", "sobrevelocidad") then
                    tFU = i * dt - tPitido
                end
                if tFU then
                    t.esperar(emergencia).verdadero()
                end
            end
            t.esperar(tFU).cerca(SACEM.PITIDO_S, dt + 1e-6)
            t.esperar(c.sacem.marco).igual("triangulo")
            -- Irreversible: bajar del objetivo no lo quita; detenido y manipulador en FU, sí.
            Conductor.paso(c, dt, contexto(40))
            t.esperar(c.sacem.fu).verdadero()
            Conductor.paso(c, dt, contexto(0))
            t.esperar(c.sacem.fu).verdadero()
            Conductor.intencion(c, { tipo = "manipulador", posicion = -7 }, contexto(0))
            local _, _, e3 = Conductor.paso(c, dt, contexto(0))
            t.esperar(buscar(e3, "rearme") ~= nil).verdadero()
            t.esperar(c.sacem.fu).falso()
            -- Rebasar por más del margen: FU inmediato.
            local _, _, e4 = Conductor.paso(c, dt, contexto(60 + SACEM.MARGEN_FU_KMH + 1))
            t.esperar(buscar(e4, "fu", "causa", "sobrevelocidad") ~= nil).verdadero()
        end
    )

    t.probar("VISUCAB: matriz de 512 LED con marco por estado y triángulo rojo", function()
        local st = SACEM.nuevo("CMC")
        local function marcoDe(e)
            SACEM.paso(st, dt, e)
            local m = SACEM.matriz(st)
            t.esperar(#m * #m[1]).igual(512)
            return st.marco, m[1][1], m
        end
        local base = {
            vKmh = 40,
            objetivoKmh = 60,
            limiteKmh = 70,
            reduccion = false,
            curva = false,
            marchaSeguridad = false,
            detenido = false,
            manipuladorFU = false,
        }
        local marco, esquina = marcoDe(base)
        t.esperar(marco).igual("verde")
        t.esperar(esquina).igual(1)
        base.reduccion = true
        marco, esquina = marcoDe(base)
        t.esperar(marco).igual("amarillo")
        t.esperar(esquina).igual(3)
        base.objetivoKmh, base.vKmh = 0, 0
        marco, esquina = marcoDe(base)
        t.esperar(marco).igual("cero")
        t.esperar(esquina).igual(0)
        base.objetivoKmh, base.vKmh = 30, 33.5
        marco, esquina = marcoDe(base)
        t.esperar(marco).igual("naranja")
        t.esperar(esquina).igual(2)
        base.vKmh = 60
        local _, _, m = marcoDe(base)
        t.esperar(st.marco).igual("triangulo")
        t.esperar(m[14][16]).igual(4)
        -- MAV: 35 km/h en recta y 15 en curva.
        local mav = SACEM.nuevo("MAV")
        base.vKmh, base.objetivoKmh = 10, 70
        SACEM.paso(mav, dt, base)
        t.esperar(mav.objetivo).igual(35)
        base.curva = true
        SACEM.paso(mav, dt, base)
        t.esperar(mav.objetivo).igual(15)
    end)

    t.probar(
        "llave C: cambio sin autorización es falta y FU; en marcha se rechaza; el PCC autoriza",
        function()
            local pcc = ReguladorPCC.nuevo()
            pcc:registrar(9, "A")
            local c = Conductor.nuevo(fm, "PA", opciones)
            local function ctxPCC(v)
                return contexto(v, {
                    autorizado = function(modo)
                        return pcc:autorizado(9, modo)
                    end,
                })
            end
            local ev = Conductor.intencion(c, { tipo = "llaveC", modo = "CMC" }, ctxPCC(0))
            t.esperar(buscar(ev, "falta", "falta", "modoSinAutorizacion") ~= nil).verdadero()
            t.esperar(c.sacem.fu).verdadero()
            local c2 = Conductor.nuevo(fm, "PA", opciones)
            pcc:autorizar(9, "CMC", "LA-03")
            ev = Conductor.intencion(c2, { tipo = "llaveC", modo = "CMC" }, ctxPCC(0))
            t.esperar(buscar(ev, "falta")).igual(nil)
            t.esperar(c2.sacem.modo).igual("CMC")
            ev = Conductor.intencion(c2, { tipo = "llaveC", modo = "PA" }, ctxPCC(20))
            t.esperar(buscar(ev, "rechazo", "motivo", "modoEnMarcha") ~= nil).verdadero()
            -- MAV solo con marcha de seguridad declarada.
            t.esperar(pcc:autorizado(9, "MAV")).falso()
            pcc:radio(9, "solicitarMAV")
            t.esperar(pcc:autorizado(9, "MAV")).falso()
            pcc:marchaSeguridad("A", "LA-01/LA-02", true)
            t.esperar(pcc:autorizado(9, "MAV")).verdadero()
            local claves = {}
            for _, m in pcc:tomarMensajes(9) do
                claves[m.clave] = true
            end
            t.esperar(claves.autorizacion and claves.modoNegado and claves.marchaSeguridad).verdadero()
            -- DBO: sin tracción detenido; el VG solo en CMC.
            pcc:dbo(9, true)
            local c3 = Conductor.nuevo(fm, "CMC", opciones)
            Conductor.intencion(c3, { tipo = "manipulador", posicion = 3 }, ctxPCC(0))
            local mando, _, e3 = Conductor.paso(c3, dt, contexto(0, { dbo = true }))
            t.esperar(mando).igual(0)
            t.esperar(buscar(e3, "inhibicion", "motivo", "dbo") ~= nil).verdadero()
            local c4 = Conductor.nuevo(fm, "MAV", opciones)
            local e4 = Conductor.intencion(c4, { tipo = "vg" }, ctxPCC(0))
            t.esperar(buscar(e4, "rechazo", "motivo", "vgFueraDeCMC") ~= nil).verdadero()
        end
    )

    t.probar(
        "puertas: OA sobre 24 km/h, lado incorrecto bloqueado, V y FD, sin tracción abiertas",
        function()
            local p = PuertasConductor.nuevo()
            local function ctx(v, extra)
                local c = contexto(v).puertas
                for k, x in extra or {} do
                    c[k] = x
                end
                return c
            end
            local ev = PuertasConductor.accion(p, "preparar", nil, ctx(10))
            t.esperar(buscar(ev, "rechazo", "motivo", "sinLado") ~= nil).verdadero()
            PuertasConductor.accion(p, "lado", "derecha", ctx(30))
            ev = PuertasConductor.accion(p, "preparar", nil, ctx(30))
            t.esperar(buscar(ev, "falta", "falta", "oaVelocidad") ~= nil).verdadero()
            t.esperar(p.preparada).falso()
            ev = PuertasConductor.accion(p, "preparar", nil, ctx(20))
            t.esperar(p.preparada).verdadero()
            t.esperar(buscar(ev, "lop", "encendida", true) ~= nil).verdadero()
            -- Andén a la izquierda, lado elegido derecha: no abre y se registra.
            local e2, cmd = PuertasConductor.paso(p, dt, ctx(0, { enAnden = true }))
            t.esperar(cmd).igual(nil)
            t.esperar(buscar(e2, "falta", "falta", "ladoIncorrecto") ~= nil).verdadero()
            -- Lado correcto: habilita a 6 km/h y abre al detenerse alineado.
            PuertasConductor.accion(p, "lado", "izquierda", ctx(0))
            PuertasConductor.accion(p, "preparar", nil, ctx(8))
            local _, c1 = PuertasConductor.paso(p, dt, ctx(8, { enAnden = true }))
            t.esperar(c1).igual(nil)
            local _, c2 = PuertasConductor.paso(p, dt, ctx(5, { detenido = false, enAnden = true }))
            t.esperar(c2).igual(nil)
            local _, c3 = PuertasConductor.paso(p, dt, ctx(0, { enAnden = true }))
            t.esperar(c3 and c3.accion).igual("abrir")
            t.esperar(c3.izquierda).verdadero()
            -- FD sin V es falta; con V, no.
            local e4, c4 = PuertasConductor.accion(p, "cerrar", nil, ctx(0, { fase = "abiertas" }))
            t.esperar(c4.accion).igual("cerrar")
            t.esperar(buscar(e4, "falta", "falta", "cierreSinAnuncio") ~= nil).verdadero()
            local q = PuertasConductor.nuevo()
            q.abrio = true
            local _, c5 = PuertasConductor.accion(q, "anuncio", nil, ctx(0, { fase = "abiertas" }))
            t.esperar(c5.accion).igual("aviso")
            local e6, c6 = PuertasConductor.accion(q, "cerrar", nil, ctx(0, { fase = "aviso" }))
            t.esperar(c6.accion).igual("cerrar")
            t.esperar(buscar(e6, "falta")).igual(nil)
            -- Tracción con puertas abiertas: cortada y penalizada.
            local c = Conductor.nuevo(fm, "CMC", opciones)
            Conductor.intencion(c, { tipo = "manipulador", posicion = 3 }, contexto(0))
            local ctxAbiertas = contexto(0)
            ctxAbiertas.puertas.fase = "abiertas"
            local mando, _, e7 = Conductor.paso(c, dt, ctxAbiertas)
            t.esperar(mando).igual(0)
            t.esperar(buscar(e7, "falta", "falta", "traccionConPuertas") ~= nil).verdadero()
        end
    )

    t.probar("calificación: turno limpio 100, faltas por componente y tope sin arillo", function()
        local c = Calificacion.nuevo(true)
        c:parada(0.5)
        c:puertasAbiertas()
        c:puntualidad(4)
        local r = c:resultado()
        t.esperar(r.total).igual(100)
        t.esperar(r.pesos)
            .igual(Config.v.RecompensaTurnoBasePesos + 100 * Config.v.RecompensaPorPuntoCalificacionPesos)
        c:falta("pitido")
        c:falta("ladoIncorrecto")
        c:falta("fuConductor")
        local r2 = c:resultado()
        t.esperar(r2.total < 100).verdadero()
        t.esperar(r2.componentes.seguridad.puntos).igual(0)
        local s = Calificacion.nuevo(false)
        s:parada(0)
        t.esperar(s:resultado().total).igual(100 * Config.v.TopeCalificacionSinArillo)
        t.esperar(s:resultado().topado).verdadero()
    end)

    t.probar("intenciones de conducción de un no conductor se rechazan", function()
        local turnos = Turnos.nuevo()
        turnos:asignar("ana", 3, "A", "LA-03", 0, "fm-86")
        for tipo in Turnos.INTENCIONES do
            local ok = turnos:validar("beto", { tipo = tipo })
            t.esperar(ok).falso()
            t.esperar((turnos:validar("ana", { tipo = tipo }))).verdadero()
        end
        t.esperar((turnos:validar("beto", { tipo = "aceptarMision" }))).verdadero()
        t.esperar(turnos.rechazos).igual(#(function()
            local l = {}
            for k in Turnos.INTENCIONES do
                table.insert(l, k)
            end
            return l
        end)())
        -- Un tren, un conductor.
        t.esperar(turnos:asignar("beto", 3, "A", "LA-03", 0, "fm-86")).igual(nil)
    end)

    -- Servicio de la línea A con una sesión de conductor y un conductor automático («bot») que
    -- mueve el manipulador hacia lo que haría el piloto (cuantizado a las 13 posiciones).
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A") }
    local function montar()
        local motor = MotorTrenes.nuevo(grafo)
        local function horaEn(x)
            return (12 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
        end
        local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
        servicio:poblar("A")
        local pcc = ReguladorPCC.nuevo()
        local sesion = SesionConductor.nuevo(motor, servicio, pcc, perfiles)
        return motor, sesion
    end
    local function posicionBot(m)
        if m > 0.02 then
            return math.clamp(math.ceil(m * 5 - 0.3), 1, 5)
        elseif m < -0.02 then
            return -math.clamp(math.ceil(-m * 6 - 0.3), 1, 6)
        end
        return 0
    end
    local function bot(motor, sesion, jugador, estadoBot)
        local function ajustar(pos, st)
            if st.fu then
                return -7 -- rearme: detenido y manipulador en FU
            end
            if pos > 0 and st.v > st.objetivo - 1.5 then
                pos = 0
            end
            if st.v > st.objetivo + 0.5 then
                pos = -6
            end
            return pos
        end
        local cab = sesion.cabinas[jugador]
        if not cab then
            return
        end
        local tren = motor.trenes[cab.tren]
        local st = sesion:estado(jugador)
        if not estadoBot.arillo then
            sesion:intencion(jugador, { tipo = "arillo", activo = true })
            estadoBot.arillo = true
        end
        if st.modo == "PA" and st.v < 0.3 then
            sesion:intencion(jugador, { tipo = "llaveC", modo = "CMC" })
        end
        if st.puertas == "abiertas" then
            estadoBot.abiertas = (estadoBot.abiertas or 0) + dt
            if estadoBot.abiertas > 8 then
                sesion:intencion(jugador, { tipo = "puertas", accion = "secuencia" })
                estadoBot.abiertas = 0
            end
        end
        if
            st.puertas == "cerradas"
            and st.distancia
            and math.abs(st.distancia) < 4
            and st.v < 20
            and not st.lop
        then
            sesion:intencion(jugador, { tipo = "puertas", accion = "secuencia" })
        end
        local pos = if tren.fase == "marcha" then ajustar(posicionBot(tren.mandoPiloto), st) else -6
        if pos ~= st.pos then
            sesion:intencion(jugador, { tipo = "manipulador", posicion = pos })
        end
    end
    local function turno(sentido, modelo, segundos, alPaso)
        local motor, sesion = montar()
        local fin, llegadas, faltas, estadoBot = nil, {}, {}, {}
        local muestras = {}
        sesion:pedirTurno("ana", { sentido = sentido, modelo = modelo })
        for paso = 1, math.floor(segundos / dt) do
            bot(motor, sesion, "ana", estadoBot)
            sesion:paso(dt)
            local cab = sesion.cabinas.ana
            if cab then
                table.insert(muestras, { t = motor.t, v = motor.trenes[cab.tren].est.v * mps * 3.6 })
            end
            for _, m in sesion:tomarMensajes("ana") do
                if m.tipo == "llegada" then
                    table.insert(llegadas, m)
                elseif m.tipo == "falta" then
                    faltas[m.falta] = (faltas[m.falta] or 0) + 1
                end
            end
            local ev = motor:paso(dt)
            for _, x in sesion:eventos(ev) do
                fin = x
                for _, m in x.resultado.mensajes do
                    if m.tipo == "llegada" then
                        table.insert(llegadas, m)
                    end
                end
            end
            if alPaso and alPaso(paso, motor, sesion) then
                break
            end
            if fin then
                break
            end
        end
        return fin, llegadas, faltas, muestras, motor
    end

    t.probar("turno completo de ida y de regreso en CMC con el FM-86 (conductor automático)", function()
        for _, sentido in { "ida", "vuelta" } do
            local fin, llegadas, faltas = turno(sentido, "fm-86", 1500)
            t.esperar(fin ~= nil).verdadero()
            t.esperar(fin.motivo).igual("destino")
            t.esperar(#llegadas).igual(2)
            for _, l in llegadas do
                t.esperar(math.abs(l.errorM) <= Config.v.ToleranciaAperturaPuertasM).verdadero()
            end
            t.esperar(faltas.fuConductor == nil).verdadero()
            t.esperar(faltas.traccionConPuertas == nil).verdadero()
            t.esperar(fin.resultado.total >= 70).verdadero()
            t.esperar(fin.resultado.pesos > Config.v.RecompensaTurnoBasePesos).verdadero()
        end
    end)

    t.probar("relevo y desconexión: el tren pasa a PA sin salto y llega a su parada", function()
        local saltoMax, tRelevo, llego = 0, nil, false
        local idTren, prev = nil, nil
        turno("ida", "fm-86", 1500, function(_, motor, sesion)
            local cab = sesion.cabinas.ana
            if cab then
                idTren = cab.tren
            end
            if not idTren then
                return false
            end
            local tren = motor.trenes[idTren]
            if prev and tren.est.arista == prev.arista then
                -- Avance contra la velocidad media del paso: sin teletransporte.
                local esperado = (prev.v + tren.est.v) / 2 * dt
                saltoMax = math.max(saltoMax, math.abs((tren.est.s - prev.s) - esperado))
            end
            prev = { arista = tren.est.arista, s = tren.est.s, v = tren.est.v }
            if cab and not tRelevo and tren.fase == "marcha" and tren.est.v * mps * 3.6 > 40 then
                tRelevo = motor.t
                local v0, s0 = tren.est.v, tren.est.s
                local r = sesion:terminar("ana", "desconexion")
                t.esperar(r.pesos).igual(0)
                t.esperar(r.motivo).igual("desconexion")
                t.esperar(tren.conducido).falso()
                t.esperar(tren.mandoExterno).igual(nil)
                t.esperar(tren.est.v).igual(v0)
                t.esperar(tren.est.s).igual(s0)
            end
            -- Tras el relevo, el piloto lo lleva a la siguiente parada y abre puertas.
            if tRelevo and tren.fase == "parada" then
                llego = true
                return true
            end
            return false
        end)
        t.esperar(tRelevo ~= nil).verdadero()
        t.esperar(llego).verdadero()
        t.esperar(saltoMax < 0.05).verdadero()
    end)

    t.probar(
        "FE-07 conducible: el mismo turno con dinámica distinta (gráfica velocidad–tiempo)",
        function()
            local finA, _, _, va = turno("ida", "fm-86", 1500)
            local finB, _, _, vb = turno("ida", "fe-07", 1500)
            t.esperar(finA ~= nil and finB ~= nil).verdadero()
            -- Primer arranque: el FE-07 llega antes a 30 km/h.
            local function hasta(muestras, kmh)
                local t0 = nil
                for _, m in muestras do
                    if not t0 and m.v > 0.5 then
                        t0 = m.t
                    end
                    if t0 and m.v >= kmh then
                        return m.t - t0
                    end
                end
                return math.huge
            end
            t.esperar(hasta(vb, 30) < hasta(va, 30)).verdadero()
        end
    )
end
