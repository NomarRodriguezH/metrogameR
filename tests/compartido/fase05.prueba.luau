-- N1: servicio automático de la Fase 05 (§3.8): reloj y franjas, horario ideal igual a la
-- simulación, 2 horas de servicio sin atascos con intervalos por franja, y llegadas estimadas
-- para las pantallas.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local Reloj = mundo.modulo("ReplicatedStorage.Compartido.Reloj")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local Llegadas = mundo.modulo("ReplicatedStorage.Compartido.Llegadas")
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A"), ["9"] = Horario.perfil(grafo, "9") }

    t.probar("reloj: un día dura DuracionDiaJuegoSegundos y las franjas salen de FranjasHorarias", function()
        local r = Reloj.nuevo(0)
        for _ = 1, Config.v.DuracionDiaJuegoSegundos do
            Reloj.avanzar(r, 1)
        end
        t.esperar(math.abs(r.minutos % 1440) < 1e-6 or math.abs(r.minutos - 1440) < 1e-6).verdadero()
        t.esperar(Reloj.franjaDeHora(3)).igual("cierre")
        t.esperar(Reloj.franjaDeHora(5.5)).igual("apertura")
        t.esperar(Reloj.franjaDeHora(7)).igual("pico_manana")
        t.esperar(Reloj.franjaDeHora(12)).igual("valle")
        t.esperar(Reloj.franjaDeHora(18)).igual("pico_tarde")
        t.esperar(Reloj.franjaDeHora(22)).igual("noche")
        t.esperar(Reloj.texto(7 * 60 + 5)).igual("07:05")
    end)

    t.probar("horario: intervalos por franja y trenes necesarios sin pasar del tope", function()
        t.esperar(Horario.intervalo("pico_manana")).igual(Config.v.IntervaloTrenesPicoSegundos)
        t.esperar(Horario.intervalo("valle")).igual(Config.v.IntervaloTrenesValleSegundos)
        for _, p in perfiles do
            local n = Horario.trenesNecesarios(p)
            t.esperar(n >= 1 and n <= Config.v.TrenesMaximosPorLinea).verdadero()
            t.esperar(
                n * Config.v.IntervaloTrenesPicoSegundos >= p.ciclo - 1e-6
                    or n == Config.v.TrenesMaximosPorLinea
            ).verdadero()
        end
        local function horaEn(x)
            return (7 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
        end
        local salidas = Horario.generar("A", perfiles.A, 0, 1200, horaEn)
        for i = 2, #salidas do
            local franja = Reloj.franjaDeHora(horaEn(salidas[i - 1].t))
            t.esperar(salidas[i].t - salidas[i - 1].t).igual(Horario.intervalo(franja))
        end
    end)

    t.probar("horario ideal igual a la simulación ±1 s por tramo (H-20)", function()
        for linea, p in perfiles do
            -- Simulación independiente: un tren solo, sin servicio, un ciclo.
            local m = MotorTrenes.nuevo(grafo)
            m:crear(linea, if linea == "A" then "A-ida" else "9-ida", 0)
            local salida, i = 0, 0
            local medidos = {}
            for _ = 1, 20000 do
                for _, e in m:paso(dt) do
                    local sale = e.tipo == "salida" or (e.tipo == "portal" and e.fase == "sale")
                    if sale then
                        salida = m.t
                    elseif e.tipo == "llegada" or (e.tipo == "portal" and e.fase == "entra") then
                        i += 1
                        medidos[i] = m.t - salida
                    end
                end
                if i >= #p.tramos then
                    break
                end
            end
            for k, tramo in p.tramos do
                t.esperar(math.abs(medidos[k] - tramo.marcha) <= 1).verdadero()
            end
        end
    end)

    -- Dos horas de servicio con horario (reloj desde las 7:00).
    local motor = MotorTrenes.nuevo(grafo)
    local function horaEn(x)
        return (Config.v.HoraInicioServidor + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
    end
    local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
    servicio:poblar("A")
    servicio:poblar("9")
    local quieto, peor = {}, 0
    local llegadas = {} -- [estacion..arista] = { tiempos }
    local muestras = {} -- { clave, prediccion }
    local destinos = {
        { "LA-02", grafo:arista("A-ida") },
        { "LA-02", grafo:arista("A-vuelta") },
        { "LA-03", grafo:arista("A-ida") },
        { "LA-03", grafo:arista("A-vuelta") },
    }
    local pasos = math.floor(2 * 3600 / dt)
    for paso = 1, pasos do
        local eventos = motor:paso(dt)
        for _, tren in motor.trenes do
            if tren.fase == "marcha" and tren.est.v < 0.05 then
                quieto[tren.id] = (quieto[tren.id] or 0) + dt
                peor = math.max(peor, quieto[tren.id])
            else
                quieto[tren.id] = 0
            end
        end
        for _, e in eventos do
            if e.tipo == "llegada" then
                local clave = e.estacion .. ":" .. motor.trenes[e.tren].est.arista
                llegadas[clave] = llegadas[clave] or {}
                table.insert(llegadas[clave], motor.t)
            end
        end
        -- Cada 7 s, lo que mostrarían las pantallas con el estado exacto.
        if paso % 70 == 0 and motor.t > 600 then
            for _, d in destinos do
                local mejor = nil
                for _, tren in motor.trenes do
                    if tren.linea == "A" then
                        local eta = Llegadas.estimar(grafo, perfiles.A, {
                            arista = tren.est.arista,
                            s = tren.est.s,
                            oculto = tren.oculto,
                            enParada = tren.fase == "parada",
                            restante = motor:restante(tren.id),
                        }, d[1], d[2].id)
                        if eta and (not mejor or eta < mejor) then
                            mejor = eta
                        end
                    end
                end
                if mejor and mejor > 0 and mejor <= 120 then
                    table.insert(muestras, { clave = d[1] .. ":" .. d[2].id, prediccion = motor.t + mejor })
                end
            end
        end
    end

    t.probar("2 horas de servicio: ningún tren detenido más de 60 s fuera de una parada", function()
        t.esperar(peor <= 60).verdadero()
    end)

    t.probar("intervalo medio por franja dentro de ±10 % del objetivo", function()
        local porFranja = {}
        local ultima = {}
        for _, s in servicio.salidas do
            if ultima[s.linea] then
                local franja = Reloj.franjaDeHora(horaEn(ultima[s.linea]))
                local clave = s.linea .. ":" .. franja
                porFranja[clave] = porFranja[clave] or { franja = franja, lista = {} }
                table.insert(porFranja[clave].lista, s.t - ultima[s.linea])
            end
            ultima[s.linea] = s.t
        end
        local revisadas = 0
        for _, f in porFranja do
            if #f.lista >= 3 then
                local suma = 0
                for _, x in f.lista do
                    suma += x
                end
                local objetivo = Horario.intervalo(f.franja)
                t.esperar(math.abs(suma / #f.lista / objetivo - 1) <= 0.1).verdadero()
                revisadas += 1
            end
        end
        t.esperar(revisadas >= 6).verdadero()
    end)

    t.probar("desvíos contra el horario: medio menor a 5 s", function()
        local suma = 0
        for _, d in servicio.desvios do
            suma += math.abs(d.retraso)
        end
        t.esperar(#servicio.desvios > 50).verdadero()
        t.esperar(suma / #servicio.desvios < 5).verdadero()
    end)

    t.probar("pantallas: el 95 % de las estimaciones de hasta 2 min aciertan la llegada ±2 s", function()
        local buenas = 0
        for _, m in muestras do
            local real = nil
            for _, tt in llegadas[m.clave] or {} do
                if
                    tt >= m.prediccion - 30
                    and (not real or math.abs(tt - m.prediccion) < math.abs(real - m.prediccion))
                then
                    real = tt
                end
            end
            if real and math.abs(real - m.prediccion) <= 2 then
                buenas += 1
            end
        end
        t.esperar(#muestras > 200).verdadero()
        t.esperar(buenas / #muestras >= 0.95).verdadero()
    end)

    t.probar("anuncios: la siguiente estación sale de la ruta del tren", function()
        local m = MotorTrenes.nuevo(grafo)
        local id = m:crear("A", "A-ida", 0)
        t.esperar(m:siguienteParada(id)).igual("LA-02")
        local id2 = m:crear("A", "A-vuelta", grafo:arista("A-vuelta").paradas[2].s + 50)
        t.esperar(m:siguienteParada(id2)).igual("LA-01")
    end)
end
