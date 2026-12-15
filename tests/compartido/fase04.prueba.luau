-- N1: motor de tren de la Fase 04 (§3.13): cinemática determinista, piloto, cantones, portal,
-- maniobra, validación de abordaje, paquete y clientes virtuales.
return function(t)
    local CFrame, Vector3 = t.roblox.CFrame, t.roblox.Vector3
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local FichaTren = mundo.modulo("ReplicatedStorage.Compartido.FichaTren")
    local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.Cinematica")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local PaqueteTrenes = mundo.modulo("ReplicatedStorage.Compartido.PaqueteTrenes")
    local Reconstruccion = mundo.modulo("ReplicatedStorage.Compartido.Reconstruccion")
    local ValidacionAbordo = mundo.modulo("ReplicatedStorage.Compartido.ValidacionAbordo")
    local mps = Config.v.MetrosPorStud
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local F = Config.v.EscalaCandidataActiva
    local grafo = GrafoVia.nuevo(F)
    local ficha = FichaTren.desde("fm-86")
    local tol = Config.v.ToleranciaParadaJuegoM / mps / 2

    -- Generador determinista (congruencial) para mandos y pérdidas.
    local function azar(semilla)
        local x = semilla
        return function()
            x = (x * 1103515245 + 12345) % 2147483648
            return x / 2147483648
        end
    end

    t.probar("manipulador: T5 = +1, N = 0, F6 = −1, FU = emergencia; señal P de la ficha", function()
        t.esperar((FichaTren.mandoDesdePosicion(ficha, 5))).igual(1)
        t.esperar((FichaTren.mandoDesdePosicion(ficha, 0))).igual(0)
        t.esperar((FichaTren.mandoDesdePosicion(ficha, -6))).igual(-1)
        local _, fu = FichaTren.mandoDesdePosicion(ficha, -7)
        t.esperar(fu).verdadero()
        t.esperar(FichaTren.nombrePosicion(-3)).igual("F3")
        t.esperar(ficha.frenoEmergencia).igual(1.27)
    end)

    t.probar("determinismo: la misma secuencia de mandos da el mismo estado bit a bit", function()
        local lim = { ficha = ficha, vmaxArista = 70 / 3.6 / mps, pendiente = 0.01 }
        local r = azar(7)
        local registro = { pasos = {} }
        local e = Cinematica.nuevo(1, 0)
        for _ = 1, 3000 do
            local m = r() * 2 - 1
            local fu = r() < 0.01
            Cinematica.grabar(registro, m, fu)
            e = Cinematica.paso(e, m, dt, lim, fu)
        end
        local repetido = Cinematica.reproducir(Cinematica.nuevo(1, 0), registro, dt, lim)
        t.esperar(repetido.s).igual(e.s)
        t.esperar(repetido.v).igual(e.v)
        t.esperar(repetido.aNeumatico).igual(e.aNeumatico)
    end)

    t.probar("jerk limitado y regulador en la velocidad de la arista", function()
        local lim = { ficha = ficha, vmaxArista = 40 / 3.6 / mps }
        local e = Cinematica.nuevo(1, 0)
        local maxV = 0
        for i = 1, 1200 do
            local m = if i < 900 then 1 else -1
            local n = Cinematica.paso(e, m, dt, lim)
            t.esperar(math.abs(n.aMando - e.aMando) <= ficha.jerk * dt + 1e-9).verdadero()
            maxV = math.max(maxV, n.v)
            e = n
        end
        t.esperar(maxV * mps * 3.6 <= 40.5).verdadero() -- regulador con banda de anticipación
    end)

    t.probar("conjugación de frenos: bajo 6 km/h entra el neumático y el tren se detiene", function()
        local lim = { ficha = ficha, vmaxArista = 70 / 3.6 / mps }
        local e = Cinematica.nuevo(1, 0)
        e.v = 20 / 3.6 / mps
        local neumaticoAlto = false
        for _ = 1, 400 do
            e = Cinematica.paso(e, -1, dt, lim)
            if e.v * mps * 3.6 < 2 and e.aNeumatico > 0.5 then
                neumaticoAlto = true
            end
        end
        t.esperar(e.v).igual(0)
        t.esperar(neumaticoAlto).verdadero()
    end)

    t.probar("lados de puertas según el andén (H-18)", function()
        local function lados(arista, i)
            local p = grafo:arista(arista).paradas[i]
            return (if p.izquierda then "I" else "") .. (if p.derecha then "D" else "")
        end
        t.esperar(lados("A-ida", 1)).igual("I") -- Agrícola: isla a la izquierda en vía 1
        t.esperar(lados("A-ida", 2)).igual("I") -- Canal de San Juan
        t.esperar(lados("A-vuelta", 1)).igual("D")
        t.esperar(lados("A-llega1", 1)).igual("D") -- Pantitlán A: andén lateral exterior
        t.esperar(lados("A-llega2", 1)).igual("I")
        t.esperar(lados("9-vuelta", 1)).igual("ID") -- vía central entre dos islas
    end)

    -- Simulación larga compartida por varias pruebas: 5 trenes en la A y 1 en la 9, 2 horas.
    local motor = MotorTrenes.nuevo(grafo)
    local ida, vuelta = grafo:arista("A-ida"), grafo:arista("A-vuelta")
    motor:crear("A", "A-ida", 0)
    motor:crear("A", "A-ida", ida.paradas[1].s)
    motor:crear("A", "A-ida", ida.paradas[2].s)
    motor:crear("A", "A-vuelta", vuelta.paradas[1].s)
    motor:crear("A", "A-vuelta", vuelta.paradas[2].s)
    motor:crear("9", "9-ida", 0)
    local llegadas, errores, alcances, portales, terminal = {}, {}, 0, {}, {}
    local pasos = math.floor(2 * 3600 / dt)
    for _ = 1, pasos do
        local eventos = motor:paso(dt)
        -- Ningún cantón compartido por dos trenes visibles.
        local duenos = {}
        for _, tren in motor.trenes do
            if not tren.oculto then
                for c in grafo:ocupacion(tren.est.arista, tren.est.s) do
                    if duenos[c] and duenos[c] ~= tren.id then
                        alcances += 1
                    end
                    duenos[c] = tren.id
                end
            end
        end
        for _, e in eventos do
            if e.tipo == "llegada" then
                llegadas[e.estacion] = (llegadas[e.estacion] or 0) + 1
                table.insert(errores, math.abs(e.error))
                if e.estacion == "LA-01" then
                    local tren = motor.trenes[e.tren]
                    table.insert(
                        terminal,
                        { t = motor.t, arista = grafo.aristas[tren.est.arista].nombre, tren = e.tren }
                    )
                end
            elseif e.tipo == "portal" then
                portales[e.tren] = portales[e.tren] or {}
                table.insert(portales[e.tren], { fase = e.fase, t = motor.t })
            end
        end
    end

    t.probar("2 horas con 6 trenes: ningún alcance ni cantón compartido", function()
        t.esperar(alcances).igual(0)
    end)

    t.probar("parada automática dentro de tolerancia en las 4 estaciones", function()
        for _, est in { "LA-01", "LA-02", "LA-03", "L9-01" } do
            t.esperar((llegadas[est] or 0) > 10).verdadero()
        end
        for _, e in errores do
            t.esperar(e <= tol).verdadero()
        end
    end)

    t.probar("portal y retorno: fuera de escena el tiempo configurado y de vuelta", function()
        local vistos = 0
        for _, lista in portales do
            for i = 1, #lista - 1 do
                if lista[i].fase == "entra" and lista[i + 1].fase == "sale" then
                    vistos += 1
                    t.esperar(
                        lista[i + 1].t - lista[i].t >= Config.v.TiempoRecorridoFueraRebanadaSegundos - 1e-6
                    )
                        .verdadero()
                end
            end
        end
        t.esperar(vistos > 10).verdadero()
    end)

    t.probar("maniobra en terminal: llegada alternada por las dos vías", function()
        local porVia = {}
        for _, l in terminal do
            porVia[l.arista] = (porVia[l.arista] or 0) + 1
        end
        t.esperar((porVia["A-llega1"] or 0) > 3).verdadero()
        t.esperar((porVia["A-llega2"] or 0) > 3).verdadero()
    end)

    t.probar("maniobra: sale en sentido contrario tras TiempoManiobraTerminalSegundos", function()
        local m = MotorTrenes.nuevo(grafo)
        local llega = grafo:arista("A-llega1")
        local id = m:crear("A", "A-llega1", llega.largo)
        local salida = nil
        for _ = 1, 2000 do
            m:paso(dt)
            local tren = m.trenes[id]
            if not salida and tren.fase == "marcha" then
                salida = m.t
                t.esperar(grafo.aristas[tren.est.arista].nombre).igual("A-ida")
            end
        end
        t.esperar(salida ~= nil and salida >= Config.v.TiempoManiobraTerminalSegundos).verdadero()
    end)

    t.probar("validación de abordaje: válido, puerta cerrada, fuera del carro y teletransporte", function()
        local carro = CFrame.new(100, 5, 200)
        local W = Config.v.AnchoCarroMetros / mps
        local z = ValidacionAbordo.puertasZ()[2]
        local afuera = carro:PointToWorldSpace(Vector3.new(-(W / 2 + 2), 4, z))
        local adentro = carro:PointToWorldSpace(Vector3.new(-(W / 2 - 2), 4, z))
        t.esperar(ValidacionAbordo.validar(carro, carro, afuera, adentro, true, false, 0.1).valido)
            .verdadero()
        local r = ValidacionAbordo.validar(carro, carro, afuera, adentro, false, true, 0.1)
        t.esperar(r.valido).falso()
        t.esperar(r.motivo).igual("puerta cerrada")
        local lejos = carro:PointToWorldSpace(Vector3.new(0, 4, 400))
        t.esperar(ValidacionAbordo.validar(carro, carro, afuera, lejos, true, false, 0.1).motivo)
            .igual("teletransporte")
        local muro = carro:PointToWorldSpace(Vector3.new(-(W / 2 + 2), 4, 0))
        t.esperar(ValidacionAbordo.validar(carro, carro, muro, adentro, true, false, 0.1).valido).falso()
        local salto = carro:PointToWorldSpace(Vector3.new(-(W / 2 + 30), 4, z))
        t.esperar(ValidacionAbordo.validar(carro, carro, salto, adentro, true, false, 0.1).valido).falso()
    end)

    t.probar("paquete: ida y vuelta exacta y ≤ BytesMaxPorJugadorSegundo con 6 trenes", function()
        local lista = {}
        for _, tren in motor.trenes do
            table.insert(lista, PaqueteTrenes.desdeMotor(tren))
        end
        local b = PaqueteTrenes.codificar(1234.5, lista)
        local tt, l2 = PaqueteTrenes.decodificar(b)
        t.esperar(tt).igual(1234.5)
        t.esperar(#l2).igual(6)
        t.esperar(l2[3].arista).igual(lista[3].arista)
        t.esperar(math.abs(l2[3].s - lista[3].s) < 1e-3).verdadero()
        local porSegundo = buffer.len(b) * Config.v.TasaSimulacionServidorHz
        t.esperar(porSegundo <= Config.v.BytesMaxPorJugadorSegundo).verdadero()
    end)

    t.probar(
        "8 clientes virtuales con 150 ms y 5 % de pérdida: error < 1 stud el 99 % del tiempo",
        function()
            local m = MotorTrenes.nuevo(grafo)
            m:crear("A", "A-ida", 0)
            m:crear("A", "A-vuelta", vuelta.paradas[1].s)
            -- Verdad del servidor a 10 Hz durante 10 minutos.
            local historia = {}
            for _ = 1, 6000 do
                m:paso(dt)
                local fila = { t = m.t }
                for _, tren in m.trenes do
                    local a = grafo.aristas[tren.est.arista]
                    fila[tren.id] = {
                        d = grafo:d(tren.est.arista, tren.est.s),
                        vd = tren.est.v * a.sentido,
                        ad = tren.est.a * a.sentido,
                        oculto = tren.oculto,
                    }
                end
                table.insert(historia, fila)
            end
            local function verdad(id, tiempo)
                local i = math.clamp(math.floor(tiempo / dt), 1, #historia - 1)
                local a, b = historia[i], historia[i + 1]
                local u = math.clamp((tiempo - a.t) / (b.t - a.t), 0, 1)
                return a[id].d + (b[id].d - a[id].d) * u, a[id].oculto or b[id].oculto
            end
            local buenos, total = 0, 0
            for cliente = 1, 8 do
                local r = azar(100 + cliente)
                local rec = { Reconstruccion.nuevo(), Reconstruccion.nuevo() }
                local entregas = {}
                for _, fila in historia do
                    if r() >= 0.05 then
                        table.insert(entregas, { tLlega = fila.t + 0.15 + r() * 0.02, fila = fila })
                    end
                end
                local k = 1
                local cuadro = 1 / 60
                local tiempo = 1
                while tiempo < historia[#historia].t - 1 do
                    while entregas[k] and entregas[k].tLlega <= tiempo do
                        local f = entregas[k].fila
                        for id = 1, 2 do
                            Reconstruccion.recibir(rec[id], f[id].d, f[id].vd, f[id].ad, f.t)
                        end
                        k += 1
                    end
                    for id = 1, 2 do
                        local d = Reconstruccion.avanzar(rec[id], tiempo, cuadro)
                        local real, oculto = verdad(id, tiempo)
                        if not oculto and tiempo > 5 then
                            total += 1
                            if math.abs(d - real) < 1 then
                                buenos += 1
                            end
                        end
                    end
                    tiempo += cuadro
                end
            end
            t.esperar(buenos / total >= 0.99).verdadero()
        end
    )
end
