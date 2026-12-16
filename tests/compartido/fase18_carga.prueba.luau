-- N1 (Fase 18 §3.3 y §3.6, criterio 2): carga lógica de 30 jugadores con lluvia y hora pico, y
-- estado de cabina en diferencias. La corrida larga (30 min) está en tools/rendimiento/carga.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local EstadoDelta = mundo.modulo("ReplicatedStorage.Compartido.EstadoDelta")

    t.probar(
        "diferencias: reconstruye el estado, quita campos y se corrige si se pierde un paquete",
        function()
            local em, rx = EstadoDelta.emisor(), EstadoDelta.receptor()
            local a =
                { v = 40.04, pos = 2, modo = "CMC", distancia = 120.33, asistencias = { puertas = true } }
            local m1 = EstadoDelta.mensaje(em, a, 0, 1)
            t.esperar(EstadoDelta.esDiferencia(m1)).falso()
            t.esperar(EstadoDelta.recibir(rx, m1).v).igual(40)
            local b = { v = 42.27, pos = 3, modo = "CMC", asistencias = { puertas = true } } -- sin distancia
            local m2 = EstadoDelta.mensaje(em, b, 0.1, 1)
            t.esperar(EstadoDelta.esDiferencia(m2)).verdadero()
            t.esperar(m2.modo).igual(nil) -- no cambió
            t.esperar(m2.asistencias).igual(nil)
            -- m2 se pierde; m3 trae todo lo que cambió desde el último completo.
            local c = { v = 45, pos = 3, modo = "MAV", asistencias = { puertas = false } }
            local m3 = EstadoDelta.mensaje(em, c, 0.2, 1)
            local e = EstadoDelta.recibir(rx, m3)
            t.esperar(e.v).igual(45)
            t.esperar(e.pos).igual(3)
            t.esperar(e.modo).igual("MAV")
            t.esperar(e.distancia).igual(nil)
            t.esperar(e.asistencias.puertas).falso()
            -- Pasado el periodo va completo otra vez.
            t.esperar(EstadoDelta.esDiferencia(EstadoDelta.mensaje(em, c, 1.3, 1))).falso()
        end
    )

    t.probar("diferencias: sin un completo previo, el cliente espera", function()
        local rx = EstadoDelta.receptor()
        t.esperar(EstadoDelta.recibir(rx, EstadoDelta.diferencia({}, { v = 1 }))).igual(nil)
    end)

    t.probar("30 jugadores, lluvia y pico: paso estable y ≤ 4 KB/s por jugador", function()
        local r = t.CargaServidor.correr(
            mundo,
            { jugadores = 30, conductores = 6, segundos = 240, lluvia = true, pico = true }
        )
        local s = r.resumen
        t.esperar(r.pasos).igual(math.floor(240 * Config.v.TasaSimulacionServidorHz))
        t.esperar(r.maxTrenes > 0).verdadero()
        t.esperar(r.maxNPC > 0).verdadero()
        t.esperar(s.bytesPasajeroPorSegundo <= 4096).verdadero()
        t.esperar(s.bytesConductorPorSegundo <= 4096).verdadero()
        -- CPU de Luau en Lune: el p99 debe quedar muy por debajo del paso (100 ms a 10 Hz).
        t.esperar(s.pasoP99Ms < s.presupuestoPasoMs * 0.2).verdadero()
    end)
end
