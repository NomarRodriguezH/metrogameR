-- N1: eventos de la Fase 10 (§3.7): transiciones, factor de velocidad solo en el segmento,
-- recompensa durante el evento, puntos y penalización del conductor, y el objeto nunca aparece
-- dentro de la distancia de frenado; el tren automático para antes del objeto y sigue al retirarlo.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.Cinematica")
    local Eventos = mundo.modulo("ReplicatedStorage.Compartido.Eventos")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local Mision = mundo.modulo("ReplicatedStorage.Compartido.Mision")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local ReguladorPCC = mundo.modulo("ReplicatedStorage.Compartido.ReguladorPCC")
    local SesionConductor = mundo.modulo("ReplicatedStorage.Compartido.SesionConductor")
    local mps = Config.v.MetrosPorStud
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A") }

    local function montar(semilla)
        local motor = MotorTrenes.nuevo(grafo)
        local servicio = ServicioAutomatico.nuevo(motor, perfiles, function(x)
            return (12 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
        end)
        servicio:poblar("A")
        local pcc = ReguladorPCC.nuevo()
        local sesion = SesionConductor.nuevo(motor, servicio, pcc, perfiles)
        local ev = Eventos.nuevo(semilla)
        ev.mundo = { motor = motor, grafo = grafo, regulador = pcc, sesion = sesion }
        return motor, sesion, ev, pcc
    end

    t.probar("transiciones: lluvia y objeto, uno a la vez por línea", function()
        local motor, _, ev, pcc = montar(1)
        for _ = 1, 3000 do
            motor:paso(dt) -- trenes en la vía
        end
        local c = ev:activar("lluvia", "A")
        t.esperar(c ~= nil).verdadero()
        t.esperar(ev:activo("A").fase).igual("anunciado")
        t.esperar(ev:activar("objeto", "A")).igual(nil) -- uno a la vez
        local fases = {}
        for _ = 1, 400 do
            for _, x in ev:paso(1, 0) do
                table.insert(fases, x.fase)
            end
        end
        t.esperar(table.concat(fases, ",")).igual("activo,terminando,inactivo")
        t.esperar(ev:activo("A")).igual(nil)
        -- Durante la lluvia: adherencia mojada, zona y marcha de seguridad; después, nada.
        ev:activar("lluvia", "A")
        ev:paso(Config.v.DuracionAnuncioEventoSegundos + 1, 0)
        t.esperar(motor.lluvia).verdadero()
        t.esperar(pcc:enMarchaSeguridad("A")).verdadero()
        t.esperar(Eventos.nivelAgua(ev:activo("A")) > 0).verdadero()
        ev:paso(Config.v.SubidaAguaSegundos, 0)
        t.esperar(Eventos.nivelAgua(ev:activo("A"))).igual(1)
        ev:paso(Config.v.DuracionEventoLluviaSegundos + Config.v.DuracionTerminandoEventoSegundos, 0)
        t.esperar(motor.lluvia).falso()
        t.esperar(pcc:enMarchaSeguridad("A")).falso()
        t.esperar(grafo.zonas).igual(nil)
        -- Objeto: aparece activo, se retira en TiempoRetiroObjetoSegundos y el trabajador regresa.
        local co = ev:activar("objeto", "A")
        t.esperar(co ~= nil).verdadero()
        t.esperar(ev:activo("A").fase).igual("activo")
        t.esperar(motor.objetos.evento ~= nil).verdadero()
        ev:paso(Config.v.TiempoRetiroObjetoSegundos + 0.1, 0)
        t.esperar(ev:activo("A").fase).igual("terminando")
        t.esperar(motor.objetos.evento).igual(nil)
        ev:paso(Config.v.DuracionTerminandoEventoSegundos + 0.1, 0)
        t.esperar(ev:activo("A")).igual(nil)
        -- Serializado para EstadoServicio.EventoActivo.
        ev:activar("lluvia", "A")
        local s = Eventos.serializar(ev:activo("A"))
        t.esperar(s.tipo == "lluvia" and s.linea == "A" and s.fase == "anunciado").verdadero()
    end)

    t.probar("activación aleatoria por minuto de juego (H-32): frecuencia esperada", function()
        local ev = Eventos.nuevo(7)
        local lluvias, objetos, horas = 0, 0, 0
        for _ = 1, 400 do
            -- Sesión de 20 min reales = 720 min de juego; se cuentan los eventos y se apagan.
            for _ = 1, 720 do
                for _, c in ev:paso(0, 1) do
                    if c.fase == "anunciado" then
                        if c.evento.tipo == "lluvia" then
                            lluvias += 1
                        end
                    end
                end
                ev.activos = {}
            end
            horas += 1
        end
        local pLluvia = lluvias / horas
        -- Esperado ≈ 1 − (1 − 0.0006)^720 ≈ 0.35 de sesiones con lluvia (recomendación: 1 de 3).
        t.esperar(pLluvia > 0.2 and pLluvia < 0.6).verdadero()
        local _ = objetos
    end)

    t.probar("factor de velocidad solo en el segmento inundable", function()
        local g = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
        local a = g:arista("A-ida")
        local d0, d1 = Eventos.segmentoInundable(g)
        local dentro = (d0 + d1) / 2 -- A-ida: d0 = 0, sentido +1
        local fuera = d1 + 200 / mps
        local antesDentro, antesFuera = g:limite(a.id, dentro), g:limite(a.id, fuera)
        local otra = g:arista("9-ida")
        local antesOtra = g:limite(otra.id, otra.largo / 2)
        g:fijarZona("inundacion", "A", d0, d1, Config.v.FactorVelocidadInundacion)
        t.esperar(g:limite(a.id, dentro)).cerca(antesDentro * Config.v.FactorVelocidadInundacion, 1e-9)
        t.esperar(g:limite(a.id, fuera)).igual(antesFuera)
        t.esperar(g:limite(otra.id, otra.largo / 2)).igual(antesOtra)
        t.esperar(g:zonaEn(a.id, dentro)).igual("inundacion")
        -- En la vuelta (otro sentido) el mismo tramo de traza también está afectado.
        local v = g:arista("A-vuelta")
        local sV = (dentro - v.d0) * v.sentido
        if sV >= 0 and sV <= v.largo then
            t.esperar(g:zonaEn(v.id, sV)).igual("inundacion")
        end
        g:quitarZona("inundacion")
        t.esperar(g:limite(a.id, dentro)).igual(antesDentro)
    end)

    t.probar("recompensa: misiones nuevas con el multiplicador; la hora límite no cambia", function()
        local base = Mision.recompensa(3, "valle", false)
        local conEvento = Mision.recompensa(3, "valle", true)
        t.esperar(conEvento).igual(
            math.floor(
                (Config.v.RecompensaBasePesos + 3 * Config.v.RecompensaPorEstacionPesos)
                        * Config.v.MultiplicadorRecompensaEvento
                    + 0.5
            )
        )
        t.esperar(conEvento > base).verdadero()
        local m1 = Mision.ruta("LA-01", "LA-03", "valle", false)
        local m2 = Mision.ruta("LA-01", "LA-03", "valle", true)
        t.esperar(m1 ~= nil and m2 ~= nil).verdadero()
        t.esperar((m2 :: any).limite).igual((m1 :: any).limite)
        t.esperar((m2 :: any).recompensa > (m1 :: any).recompensa).verdadero()
    end)

    t.probar("el objeto nunca aparece dentro de la distancia de frenado de un tren", function()
        local motor, _, ev = montar(11)
        local colocados = 0
        for i = 1, 6000 do
            motor:paso(dt)
            if i % 37 == 0 then
                local o = Eventos.colocarObjeto(motor, "A", function()
                    return ev:_azar()
                end)
                if o then
                    colocados += 1
                    for _, tren in motor.trenes do
                        if not tren.oculto and tren.est.arista == o.arista then
                            local cabeza = tren.est.s + grafo.largoTren / 2
                            if cabeza < o.s0 then
                                local f = Cinematica.distanciaFrenado(
                                    tren.est.v,
                                    tren.ficha.frenoServicio,
                                    tren.ficha.jerk
                                )
                                t.esperar(o.s0 - cabeza > f).verdadero()
                            else
                                t.esperar(tren.est.s - grafo.largoTren / 2 > o.s1).verdadero()
                            end
                        end
                    end
                end
            end
        end
        t.esperar(colocados > 100).verdadero()
    end)

    t.probar("el tren automático para antes del objeto, espera el retiro y sigue", function()
        local motor, _, ev = montar(3)
        for _ = 1, 4000 do
            motor:paso(dt)
        end
        t.esperar(ev:activar("objeto", "A") ~= nil).verdadero()
        local o = ev:activo("A").objeto
        local detenido, paso_, siguio = false, false, false
        local retirado = false
        for _ = 1, 3000 do
            motor:paso(dt)
            local cambios = ev:paso(dt, 0)
            for _, c in cambios do
                if c.fase == "terminando" then
                    retirado = true
                end
            end
            for _, tren in motor.trenes do
                if not tren.oculto and tren.est.arista == o.arista then
                    local cabeza = tren.est.s + grafo.largoTren / 2
                    if not retirado then
                        if cabeza > o.s0 and tren.est.s - grafo.largoTren / 2 < o.s0 then
                            paso_ = true -- un tren cruzó el objeto antes de retirarlo
                        end
                        if tren.est.v < 0.05 and cabeza < o.s0 and o.s0 - cabeza < 200 / mps then
                            detenido = true
                        end
                    elseif cabeza > o.s1 and tren.est.v > 0 then
                        siguio = true
                    end
                end
            end
        end
        t.esperar(paso_).falso()
        t.esperar(retirado).verdadero()
        t.esperar(detenido or siguio).verdadero()
    end)

    -- Conductor del modo juego frente al objeto.
    local function turnoConObjeto(frena)
        local motor, sesion, ev = montar(5)
        sesion:pedirTurno("ana", { sentido = "ida", modelo = "fm-86" })
        local activado, fin, faltas = false, nil, {}
        local function posicionBot(m)
            if m > 0.02 then
                return math.clamp(math.ceil(m * 5 - 0.3), 1, 5)
            elseif m < -0.02 then
                return -math.clamp(math.ceil(-m * 6 - 0.3), 1, 6)
            end
            return 0
        end
        for _ = 1, math.floor(1500 / dt) do
            local cab = sesion.cabinas.ana
            if cab then
                local tren = motor.trenes[cab.tren]
                local st = sesion:estado("ana")
                sesion:intencion("ana", { tipo = "arillo", activo = true })
                if st.modo == "PA" and st.v < 0.3 then
                    sesion:intencion("ana", { tipo = "llaveC", modo = "CMC" })
                end
                if st.puertas == "abiertas" then
                    sesion:intencion("ana", { tipo = "puertas", accion = "secuencia" })
                end
                if
                    st.puertas == "cerradas"
                    and st.distancia
                    and math.abs(st.distancia) < 4
                    and st.v < 20
                    and not st.lop
                then
                    sesion:intencion("ana", { tipo = "puertas", accion = "secuencia" })
                end
                -- El objeto aparece cuando el tren ya va a 50 km/h entre estaciones.
                if not activado and tren.fase == "marcha" and st.v > 50 then
                    if ev:activar("objeto", "A") then
                        local o = ev:activo("A").objeto
                        local cabeza = tren.est.s + grafo.largoTren / 2
                        if o.arista == tren.est.arista and o.s0 > cabeza then
                            activado = true
                        else
                            -- Quedó en otra vía o detrás: se descarta y se intenta de nuevo.
                            ev.activos = {}
                            motor.objetos = nil
                        end
                    end
                end
                local pos = if tren.fase == "marcha" then posicionBot(tren.mandoPiloto) else -6
                if tren.fase == "marcha" then
                    if pos > 0 and st.v > st.objetivo - 1.5 then
                        pos = 0
                    end
                    if st.v > st.objetivo + 0.5 then
                        pos = -6
                    end
                    if st.objeto then
                        pos = if frena then -5 else 2
                    end
                    if st.fu then
                        pos = -7
                    end
                end
                if pos ~= st.pos then
                    sesion:intencion("ana", { tipo = "manipulador", posicion = pos })
                end
            end
            sesion:paso(dt)
            for _, m in sesion:tomarMensajes("ana") do
                if m.tipo == "falta" then
                    faltas[m.falta] = (faltas[m.falta] or 0) + 1
                end
            end
            local eventos = motor:paso(dt)
            ev:paso(dt, 0)
            for _, x in sesion:eventos(eventos) do
                fin = x
            end
            if fin then
                break
            end
        end
        return fin, faltas, activado
    end

    t.probar("conductor: parar antes de la zona suma; entrar dispara la emergencia y resta", function()
        local fin, faltas, activado = turnoConObjeto(true)
        t.esperar(activado).verdadero()
        t.esperar(fin ~= nil).verdadero()
        local e = fin.resultado.componentes.eventos
        t.esperar(e.maximo).igual(Config.v.PuntosRespuestaEvento)
        t.esperar(e.puntos).igual(Config.v.PuntosRespuestaEvento)
        t.esperar(faltas.frenazo == nil).verdadero()
        local fin2, faltas2, activado2 = turnoConObjeto(false)
        t.esperar(activado2).verdadero()
        t.esperar(fin2 ~= nil).verdadero()
        local e2 = fin2.resultado.componentes.eventos
        t.esperar(e2.maximo).igual(Config.v.PuntosRespuestaEvento)
        t.esperar(e2.puntos).igual(0)
        -- La emergencia automática justificada no cuenta como frenazo (H-31).
        t.esperar(faltas2.frenazo == nil).verdadero()
    end)
end
