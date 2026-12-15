-- N1: NPC de la Fase 08 (§3.8): la ocupación cuadra en 2 horas, ningún NPC bloquea una puerta más
-- del máximo, el tren lleno detiene el abordaje, densidades por franja y bytes de la réplica.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local Reloj = mundo.modulo("ReplicatedStorage.Compartido.Reloj")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local NPC = mundo.modulo("ReplicatedStorage.Compartido.NPC")
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A"), ["9"] = Horario.perfil(grafo, "9") }

    -- Corre servicio + NPC; `capacidad` opcional reemplaza CapacidadTrenNPC (prueba de tren lleno).
    local function correr(segundos, ajustar)
        local motor = MotorTrenes.nuevo(grafo)
        local function horaEn(x)
            return (Config.v.HoraInicioServidor + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
        end
        local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
        servicio:poblar("A")
        servicio:poblar("9")
        local sim = NPC.nuevo(motor, 99)
        local r = {
            sim = sim,
            motor = motor,
            bytes = 0,
            duplicados = 0,
            descuadres = 0,
            porFranja = {},
            maxOcupacion = 0,
        }
        local acum = 0
        for paso = 1, math.floor(segundos / dt) do
            local eventos = motor:paso(dt)
            local franja = Reloj.franjaDeHora(horaEn(motor.t))
            sim:eventos(eventos, franja, motor.t)
            acum += dt
            if acum >= 0.25 - 1e-9 then
                acum = 0
                if ajustar then
                    ajustar(sim, motor)
                end
                sim:paso(0.25, motor.t, franja, {})
                local cambios, retirados = sim:tomarCambios()
                r.bytes += NPC.BYTES_ENCABEZADO + (#cambios + #retirados) * NPC.BYTES_NPC
                -- Cuadre: presentes = creados − salidos; a bordo por tren = NPC con ese tren.
                if sim:cuantos() ~= sim.creados - sim.salieron then
                    r.descuadres += 1
                end
                for _, tren in motor.trenes do
                    local aBordo = sim:cuantos(function(x)
                        return x.tren == tren.id and (x.estado == "aBordo" or x.estado == "abordando")
                    end)
                    if (tren.ocupacion or 0) ~= aBordo then
                        r.descuadres += 1
                    end
                    r.maxOcupacion = math.max(r.maxOcupacion, aBordo)
                end
                if paso % 600 == 0 then
                    local esperando = sim:cuantos(function(x)
                        return x.estado == "esperando"
                    end)
                    r.porFranja[franja] = r.porFranja[franja] or {}
                    table.insert(r.porFranja[franja], esperando)
                end
            end
        end
        return r
    end

    local largo = correr(2 * 3600)

    t.probar("2 horas: la ocupación cuadra (nadie se duplica ni se pierde)", function()
        t.esperar(largo.descuadres).igual(0)
        t.esperar(largo.sim.creados > 1000).verdadero()
        t.esperar(largo.sim:cuantos() <= Config.v.TopeGlobalNPC).verdadero()
        for _, n in largo.sim.npc do
            t.esperar(table.find(NPC.ESTADOS, n.estado) ~= nil).verdadero()
        end
    end)

    t.probar("ningún NPC bloquea una puerta más del máximo", function()
        t.esperar(largo.sim.bloqueoMax <= Config.v.TiempoMaxBloqueoPuertaSegundos + 0.25 + 1e-6).verdadero()
    end)

    t.probar("densidades por franja: pico > valle > noche y dentro del tope", function()
        local function media(f)
            local l = largo.porFranja[f]
            if not l then
                return nil
            end
            local s = 0
            for _, x in l do
                s += x
            end
            return s / #l
        end
        local pico = media("pico_manana") or media("pico_tarde")
        local valle = media("valle")
        local noche = media("noche") or media("cierre")
        t.esperar(pico ~= nil and valle ~= nil and noche ~= nil).verdadero()
        t.esperar(pico > valle and valle > noche).verdadero()
        t.esperar(pico <= Config.v.TopeGlobalNPC).verdadero()
    end)

    t.probar("réplica: bytes por segundo de NPC ≤ 1 KB/s", function()
        t.esperar(largo.bytes / (2 * 3600) <= 1024).verdadero()
    end)

    t.probar("tren lleno: el abordaje se detiene en la capacidad y regresan al andén", function()
        -- Capacidad efectiva baja: se simulan jugadores a bordo para llenar el tren.
        local envuelto = false
        local lleno = correr(900, function(sim, motor)
            if envuelto then
                return
            end
            envuelto = true
            local paso = sim.paso
            sim.paso = function(s, d, tt, f, _)
                -- Jugadores a bordo que dejan lugar para solo 5 NPC por tren.
                local jugadores = {}
                for _, tren in motor.trenes do
                    jugadores[tren.id] = Config.v.CapacidadTrenNPC - 5
                end
                return paso(s, d, tt, f, jugadores)
            end
        end)
        t.esperar(lleno.sim.abordajesDetenidos > 0).verdadero()
        -- Con el tren lleno nadie terminó de subir: las subidas se detuvieron en la puerta.
        t.esperar(lleno.sim.subieron < largo.sim.subieron).verdadero()
        t.esperar(lleno.sim.bloqueoMax <= Config.v.TiempoMaxBloqueoPuertaSegundos + 0.25 + 1e-6).verdadero()
    end)

    t.probar("paquete NPC: ida y vuelta, y retirados", function()
        local n = {
            id = 77,
            estado = "aBordo",
            estacion = "LA-02",
            sentido = "vuelta",
            destino = "pasillo",
            tren = 3,
            coche = 5,
            lugar = 12,
            puerta = 0,
            linea = "A",
            t = 0,
        }
        local b = NPC.codificar(1.5, { n }, { 9 })
        local tt, lista = NPC.decodificar(b)
        t.esperar(tt).igual(1.5)
        t.esperar(lista[1].estado).igual("aBordo")
        t.esperar(lista[1].estacion).igual("LA-02")
        t.esperar(lista[1].vuelta and lista[1].pasillo).verdadero()
        t.esperar(lista[2].id).igual(9)
        t.esperar(lista[2].estado).igual(nil)
    end)
end
