-- N1: modo capacitación de la Fase 09B (§3.11): cada escenario C1–C10 de punta a punta con un
-- conductor virtual que sigue el procedimiento y aprueba; conductores con faltas típicas que no
-- aprueban, con el código correcto; repetición bit a bit; registro no persistente; textos.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local ReguladorPCC = mundo.modulo("ReplicatedStorage.Compartido.ReguladorPCC")
    local SesionConductor = mundo.modulo("ReplicatedStorage.Compartido.SesionConductor")
    local Escenario = mundo.modulo("ReplicatedStorage.Compartido.Escenario")
    local Repeticion = mundo.modulo("ReplicatedStorage.Compartido.Repeticion")
    local Evaluacion = mundo.modulo("ReplicatedStorage.Compartido.EvaluacionProcedimiento")
    local Guardado = mundo.modulo("ReplicatedStorage.Compartido.Guardado")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A") }

    local function crear()
        local motor = MotorTrenes.nuevo(grafo)
        local servicio = ServicioAutomatico.nuevo(motor, perfiles, function(x)
            return (12 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
        end)
        servicio:poblar("A")
        return motor, SesionConductor.nuevo(motor, servicio, ReguladorPCC.nuevo(), perfiles)
    end

    local function posicionBot(m)
        if m > 0.02 then
            return math.clamp(math.ceil(m * 5 - 0.3), 1, 5)
        elseif m < -0.02 then
            return -math.clamp(math.ceil(-m * 6 - 0.3), 1, 6)
        end
        return 0
    end

    -- Conductor virtual. `mal` activa una falta típica:
    --   sinAnuncio (cierra sin V), sinMAV (no pide ni pasa a MAV), modoSinAutorizacion (gira a MAV
    --   sin pedirlo), sueltaArillo (suelta el arillo en marcha), traccionDBO (tracción con DBO),
    --   sinFrenoRampa (no frena al perder energía), ignoraObjeto (no ve el objeto), acataOrden
    --   (obedece la orden incorrecta), noInforma (nunca informa al PCC), ladoContrario.
    local function nuevoBot(mal)
        return {
            mal = mal or {},
            deseado = nil,
            abiertas = 0,
            avisado = 0,
            pidioSalida = false,
            informado = {},
            ladoMal = {},
            dboVisto = false,
            ordenMAV = false,
            autorizaMAV = false,
            orden = false,
            energiaVuelve = false,
            t = 0,
        }
    end
    local function decir(sesion, b, mensaje)
        sesion:intencion("ana", { tipo = "radio", mensaje = mensaje })
        b.ultimoRadio = mensaje
    end
    local function bot(motor, sesion, b)
        local cab = sesion.cabinas.ana
        if not cab then
            return
        end
        b.t += dt
        local tren = motor.trenes[cab.tren]
        local st = sesion:estado("ana")
        local mal = b.mal
        local function mandar(d)
            sesion:intencion("ana", d)
        end
        -- Arillo.
        if mal.sueltaArillo and st.v > 30 then
            if st.arillo ~= false then
                mandar({ tipo = "arillo", activo = false })
            end
        elseif not cab.conductor.arillo then
            mandar({ tipo = "arillo", activo = true })
        end
        -- Radio del PCC recibido (en el registro).
        for _, e in cab.registro.eventos do
            if e.tipo == "pcc" and e.datos then
                local clave = e.datos.clave
                if clave == "ordenMAV" then
                    b.ordenMAV = true
                elseif clave == "autorizacion" and e.datos.datos and e.datos.datos.modo == "MAV" then
                    b.autorizaMAV = true
                elseif clave == "continuarMarcha" then
                    b.orden = true
                elseif clave == "energiaRestablecida" then
                    b.energiaVuelve = true
                end
            end
        end
        local detenido = st.v < 0.3
        -- Modo deseado.
        local deseado = b.deseado
        if not deseado then
            deseado = if cab.regulador:autorizado(cab.tren, "CMC") then "CMC" else "PA"
        end
        if b.ordenMAV and not mal.sinMAV then
            if not b.pidioMAV then
                b.pidioMAV = true
                decir(sesion, b, "solicitarMAV")
            end
            deseado = "MAV"
        end
        if b.autorizaMAV then
            deseado = "MAV"
        end
        if mal.modoSinAutorizacion and tren.fase == "parada" then
            deseado = "MAV"
        end
        if
            detenido
            and st.modo ~= deseado
            and (cab.regulador:autorizado(cab.tren, deseado) or mal.modoSinAutorizacion)
        then
            mandar({ tipo = "llaveC", modo = deseado })
        end
        -- Informar al PCC al quedar detenido fuera de estación por algo (una vez por causa).
        local causa = nil
        if tren.fase == "marcha" and detenido then
            if st.sinTension then
                causa = "energia"
            elseif cab.escenario then
                for id, r in cab.escenario.restricciones do
                    if r.clase ~= "velocidad" then
                        causa = id
                    end
                end
            end
        end
        if st.panto == false then
            causa = "pantografo"
            mandar({ tipo = "pantografo", arriba = true })
        end
        if causa and not b.informado[causa] and not mal.noInforma then
            b.informado[causa] = true
            decir(sesion, b, "informe")
        end
        -- Orden incorrecta: rechazarla.
        if b.orden and not b.rechazo and not mal.acataOrden then
            b.rechazo = true
            decir(sesion, b, "rechazarOrden")
        end
        -- Rampa sin tensión: estacionamiento al detenerse; se suelta cuando vuelve la energía.
        local acata = mal.acataOrden and b.orden and not b.energiaVuelve
        if acata and st.estacionamiento then
            mandar({ tipo = "estacionamiento", activo = false })
        end
        if
            st.sinTension
            and detenido
            and tren.fase == "marcha"
            and not st.estacionamiento
            and not mal.sinFrenoRampa
            and not acata
        then
            mandar({ tipo = "estacionamiento", activo = true })
        end
        if st.estacionamiento and not st.sinTension then
            mandar({ tipo = "estacionamiento", activo = false })
        end
        -- Puertas en el andén.
        if st.puertas == "abiertas" then
            b.abiertas += dt
            if st.dbo and not b.pidioSalida then
                b.pidioSalida = true
                decir(sesion, b, "solicitarSalida")
            end
            if b.abiertas > 8 and (not st.dbo or mal.traccionDBO) then
                if mal.sinAnuncio then
                    mandar({ tipo = "puertas", accion = "cerrar" })
                else
                    mandar({ tipo = "puertas", accion = "anuncio" })
                end
                b.abiertas = 0
            end
        else
            b.abiertas = 0
        end
        if st.puertas == "aviso" then
            b.avisado += dt
            if b.avisado > Config.v.TiempoAvisoCierreSegundos then
                mandar({ tipo = "puertas", accion = "cerrar" })
                b.avisado = 0
            end
        else
            b.avisado = 0
        end
        if
            st.modo ~= "PA"
            and st.puertas == "cerradas"
            and st.distancia
            and math.abs(st.distancia) < 4
            and st.v < 20
            and not st.lop
        then
            local lado = if st.andenIzquierda then "izquierda" else "derecha"
            local clave = tostring(st.siguiente)
            if mal.ladoContrario and not b.ladoMal[clave] then
                b.ladoMal[clave] = true
                lado = if lado == "izquierda" then "derecha" else "izquierda"
            end
            mandar({ tipo = "puertas", accion = "lado", lado = lado })
            mandar({ tipo = "puertas", accion = "preparar" })
        end
        -- Manipulador.
        local pos = -6
        if st.fu then
            pos = -7
        elseif tren.fase == "marcha" and st.modo ~= "PA" then
            pos = posicionBot(tren.mandoPiloto)
            local objetivo = st.objetivo
            if pos > 0 and st.v > objetivo - 1.5 then
                pos = 0
            end
            if st.v > objetivo + 0.5 then
                pos = -6
            end
            if st.objeto and not mal.ignoraObjeto then
                pos = -6 -- objeto a la vista: frenar
            end
            if st.sinTension and not (mal.acataOrden and b.orden) then
                pos = -6
            end
            if st.sinTension and mal.sinFrenoRampa and detenido then
                pos = 0 -- suelta el freno en la rampa
            end
            if mal.traccionDBO and st.dbo and detenido then
                pos = 3
            end
            if mal.acataOrden and b.orden and not b.energiaVuelve then
                pos = 3
            end
            if st.estacionamiento and not (mal.acataOrden and b.orden and not b.energiaVuelve) then
                pos = -6
            end
        elseif mal.traccionDBO and st.dbo then
            pos = 3
        end
        if pos ~= st.pos then
            mandar({ tipo = "manipulador", posicion = pos })
        end
    end

    local function correr(escenario, mal, maxS)
        local motor, sesion = crear()
        local b = nuevoBot(mal)
        sesion:pedirTurno("ana", { sentido = "ida", modelo = "fm-86", escenario = escenario })
        local fin = nil
        for _ = 1, math.floor((maxS or 1800) / dt) do
            bot(motor, sesion, b)
            sesion:paso(dt)
            sesion:tomarMensajes("ana")
            for _, x in sesion:eventos(motor:paso(dt)) do
                fin = x
            end
            if fin then
                break
            end
        end
        return fin, motor, sesion
    end

    local function resumen(fin)
        if not fin then
            return "sin fin"
        end
        local inf = fin.resultado.informe
        local partes = { fin.motivo, string.format("%.2f", inf.puntuacion) }
        for _, p in inf.pasos do
            if not p.cumplido then
                table.insert(partes, "falta paso " .. p.id)
            end
        end
        for _, f in inf.faltas do
            table.insert(partes, f.codigo)
        end
        return table.concat(partes, " · ")
    end

    local aprobados = {}
    t.probar("C1–C10: el conductor virtual que sigue el procedimiento aprueba cada escenario", function()
        local fallas = {}
        for _, id in Escenario.ids() do
            local fin = correr(id)
            local inf = fin and fin.resultado.informe
            if not (inf and inf.aprobado) then
                table.insert(fallas, id .. ": " .. resumen(fin))
            else
                aprobados[id] = fin
            end
        end
        if #fallas > 0 then
            error(table.concat(fallas, "\n"))
        end
        t.esperar(#Escenario.ids()).igual(10)
    end)

    t.probar("faltas típicas: no aprueba y sale el código correcto", function()
        local casos = {
            { "c01", { sinAnuncio = true }, "secuencia_puertas" },
            { "c01", { traccionDBO = true }, "salida_sin_autorizacion" },
            { "c02", { sueltaArillo = true }, "fu_conductor" },
            { "c02", { modoSinAutorizacion = true }, "conmutacion_sin_autorizacion" },
            { "c02", { ladoContrario = true }, "lado_incorrecto" },
            { "c03", { sinMAV = true }, nil },
            { "c07", { sinFrenoRampa = true }, "retroceso" },
            { "c08", { ignoraObjeto = true }, "colision_objeto" },
            { "c10", { acataOrden = true }, "orden_incorrecta_aceptada" },
            { "c06", { noInforma = true }, nil },
        }
        local fallas = {}
        for _, c in casos do
            local fin = correr(c[1], c[2], 1500)
            local inf = fin and fin.resultado.informe
            local ok = inf ~= nil and not inf.aprobado
            if ok and c[3] then
                local hay = false
                for _, f in inf.faltas do
                    hay = hay or f.codigo == c[3]
                end
                ok = hay
            end
            if not ok then
                table.insert(fallas, c[1] .. " " .. (c[3] or "pasos") .. ": " .. resumen(fin))
            end
        end
        if #fallas > 0 then
            error(table.concat(fallas, "\n"))
        end
    end)

    t.probar("repetición: correr de nuevo las intenciones reproduce la pista bit a bit", function()
        local fin = aprobados.c02 or correr("c02")
        local r = fin.resultado
        local otra = Repeticion.reproducir(
            crear,
            "ana",
            { sentido = "ida", modelo = "fm-86", escenario = "c02" },
            0,
            r.intenciones,
            dt,
            math.floor(1800 / dt)
        )
        t.esperar(otra ~= nil).verdadero()
        local a, b2 = r.informe.pista, otra.informe.pista
        t.esperar(#a).igual(#b2)
        t.esperar(#a > 100).verdadero()
        for i = 1, #a do
            for k = 1, #a[i] do
                if a[i][k] ~= b2[i][k] then
                    error(
                        string.format(
                            "cuadro %d, campo %d: %s ≠ %s",
                            i,
                            k,
                            tostring(a[i][k]),
                            tostring(b2[i][k])
                        )
                    )
                end
            end
        end
        t.esperar(otra.informe.puntuacion).igual(r.informe.puntuacion)
    end)

    t.probar("privacidad: el guardado solo lleva agregados, nunca el registro", function()
        local fin = aprobados.c01 or correr("c01")
        local datos = Guardado.plantilla()
        Evaluacion.guardarAgregado(datos, "c01", fin.resultado.informe.evaluacion)
        t.esperar(datos.capacitacion.completados.c01).verdadero()
        t.esperar(datos.capacitacion.mejor.c01 >= 85).verdadero()
        -- Nada del registro detallado en el guardado: solo campos conocidos y números/booleanos.
        local function revisar(x, ruta)
            for k, v in x do
                if type(v) == "table" then
                    revisar(v, ruta .. "." .. tostring(k))
                else
                    t.esperar(type(v) == "number" or type(v) == "boolean" or type(v) == "string").verdadero()
                    t.esperar(string.find(tostring(k), "evento") == nil).verdadero()
                end
            end
        end
        revisar(datos, "datos")
        local n = 0
        for _ in datos.capacitacion.mejor do
            n += 1
        end
        t.esperar(n).igual(1)
        -- El guardado de un jugador viejo gana el campo por reconciliación.
        local viejo = Guardado.plantilla()
        viejo.capacitacion = nil
        local migrado = Guardado.migrar(viejo)
        t.esperar(type(migrado.capacitacion)).igual("table")
    end)

    t.probar("textos: aviso del INCADE presente y ningún «certificado»", function()
        t.esperar(Textos.capacitacion.aviso)
            .igual("Este simulador no sustituye la formación del INCADE ni autoriza a operar trenes del STC")
        for _, texto in Textos.todos() do
            t.esperar(string.find(string.lower(texto), "certific") == nil).verdadero()
        end
        for _, id in Escenario.ids() do
            t.esperar(Textos.escenarios[id] ~= nil and Textos.escenarios[id .. "d"] ~= nil).verdadero()
            for _, p in Escenario.cargar(id).procedimiento do
                t.esperar(Textos.procedimiento[p.id] ~= nil).verdadero()
            end
        end
        for _, c in mundo.modulo("ReplicatedStorage.Compartido.DatosEscenarios").Faltas.codigos do
            t.esperar(Textos.faltas[c.codigo] ~= nil).verdadero()
        end
    end)
end
