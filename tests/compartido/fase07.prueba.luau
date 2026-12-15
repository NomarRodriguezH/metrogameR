-- N1: pasajero de la Fase 07 (§3.10): hora límite y recompensa, transiciones, dirección
-- contraria, generador sin misiones imposibles, rutas, guardado con migración v0→v1 y sesión
-- duplicada.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Mision = mundo.modulo("ReplicatedStorage.Compartido.Mision")
    local Rutas = mundo.modulo("ReplicatedStorage.Compartido.Rutas")
    local Guardado = mundo.modulo("ReplicatedStorage.Compartido.Guardado")
    local SesionGuardado = mundo.modulo("ReplicatedStorage.Compartido.SesionGuardado")

    t.probar("tabla de hora límite y recompensa de las misiones de §10.2.1", function()
        local esperadas = {
            -- origen, destino, n estaciones, transbordos
            { "LA-01", "LA-03", 2, 0 },
            { "LA-03", "LA-01", 2, 0 },
            { "LA-02", "L9-01", 2, 1 },
            { "LA-03", "L9-01", 3, 1 },
        }
        for _, e in esperadas do
            for _, franja in { "valle", "pico_manana" } do
                local m = Mision.ruta(e[1], e[2], franja, false)
                t.esperar(m ~= nil).verdadero()
                t.esperar(#m.ruta.estaciones - 1).igual(e[3])
                t.esperar(m.ruta.transbordos).igual(e[4])
                -- Más la espera máxima del tren (intervalo de la franja).
                local espera = if franja == "pico_manana"
                    then Config.v.IntervaloTrenesPicoSegundos
                    else Config.v.IntervaloTrenesValleSegundos
                local base = Config.v.TiempoLimiteMisionBaseSegundos
                    + e[3] * Config.v.TiempoLimitePorEstacionSegundos
                    + espera
                local mult = if franja == "pico_manana"
                    then Config.v.MultiplicadorTiempoLimiteFranja.pico_manana
                    else 1
                t.esperar(m.limiteSegundos).cerca(base * mult, 1e-9)
                local r = Config.v.RecompensaBasePesos + e[3] * Config.v.RecompensaPorEstacionPesos
                if franja == "pico_manana" then
                    r *= Config.v.MultiplicadorRecompensaHoraPico
                end
                t.esperar(m.recompensa).igual(math.floor(r + 0.5))
            end
        end
        -- Evento activo: multiplicador de evento.
        local conEvento = Mision.ruta("LA-01", "LA-03", "valle", true)
        t.esperar(conEvento.recompensa).igual(math.floor(40 * Config.v.MultiplicadorRecompensaEvento + 0.5))
    end)

    t.probar("transiciones de estado válidas e inválidas, y vencimiento", function()
        local m = Mision.ruta("LA-01", "LA-03", "valle", false)
        t.esperar(Mision.pasar(m, "completada", 0)).falso()
        t.esperar(Mision.pasar(m, "aceptada", 100)).verdadero()
        t.esperar(Mision.vencida(m, 100 + m.limiteSegundos - 1)).falso()
        t.esperar(Mision.vencida(m, 100 + m.limiteSegundos + 1)).verdadero()
        t.esperar(Mision.pasar(m, "enCurso", 110)).verdadero()
        t.esperar(Mision.pasar(m, "aceptada", 120)).falso()
        t.esperar(Mision.completar(m, 130) > 0).verdadero()
        t.esperar(m.estado).igual("completada")
        t.esperar(Mision.pasar(m, "abandonada", 140)).falso()
        t.esperar(Mision.completar(m, 150)).igual(0)
        local v = Mision.ruta("LA-01", "LA-02", "valle", false)
        Mision.pasar(v, "aceptada", 0)
        t.esperar(Mision.pasar(v, "vencida", 999)).verdadero()
        local a = Mision.ruta("LA-01", "LA-02", "valle", false)
        Mision.pasar(a, "aceptada", 0)
        t.esperar(Mision.pasar(a, "abandonada", 5)).verdadero()
    end)

    t.probar("pago: llegada temprana y transbordo completo o a la mitad (H-30)", function()
        local m = Mision.ruta("LA-02", "L9-01", "valle", false)
        Mision.pasar(m, "aceptada", 0)
        Mision.pasar(m, "enCurso", 10)
        local pago = Mision.completar(m, m.limiteSegundos * 0.75)
        t.esperar(pago).igual(m.recompensa + math.floor(Config.v.RecompensaTransbordoPesos / 2))
        local m2 = Mision.ruta("LA-02", "L9-01", "valle", false)
        Mision.pasar(m2, "aceptada", 0)
        Mision.pasar(m2, "enCurso", 10)
        m2.abordoOtraLinea = true
        local pago2 = Mision.completar(m2, m2.limiteSegundos * 0.4)
        t.esperar(pago2)
            .igual(m2.recompensa + Config.v.RecompensaTransbordoPesos + Config.v.BonoLlegadaTempranaPesos)
    end)

    t.probar("dirección contraria: aviso con la terminal hacia la que debe ir", function()
        local m = Mision.ruta("LA-01", "LA-03", "valle", false)
        local ok = Mision.direccion(m, "LA-01", "A", "LA-02")
        t.esperar(ok).verdadero()
        local m2 = Mision.ruta("LA-03", "LA-01", "valle", false)
        local bien, terminal = Mision.direccion(m2, "LA-03", "A", nil) -- tren rumbo al portal
        t.esperar(bien).falso()
        t.esperar(terminal).igual("Pantitlán")
        local bien2 = Mision.direccion(m2, "LA-02", "A", "LA-01")
        t.esperar(bien2).verdadero()
        local m3 = Mision.ruta("LA-02", "LA-03", "valle", false)
        local mal, t3 = Mision.direccion(m3, "LA-02", "A", "LA-01")
        t.esperar(mal).falso()
        t.esperar(t3).igual("La Paz")
        local otraLinea = Mision.direccion(m3, "LA-02", "9", nil)
        t.esperar(otraLinea).falso()
    end)

    t.probar("generador: ofertas sin misiones imposibles desde cada estación construida", function()
        local construidas = {}
        for _, id in Mision.CONSTRUIDAS do
            construidas[id] = true
        end
        for _, origen in Mision.CONSTRUIDAS do
            for _, franja in { "valle", "pico_tarde", "noche" } do
                for semilla = 1, 5 do
                    local ofertas = Mision.ofertas(origen, franja, false, semilla)
                    t.esperar(#ofertas >= 1 and #ofertas <= Config.v.CantidadMisionesOfrecidas).verdadero()
                    for _, m in ofertas do
                        t.esperar(m.destino ~= origen).verdadero()
                        t.esperar(m.ruta ~= nil).verdadero()
                        for _, id in m.ruta.estaciones do
                            t.esperar(construidas[id] == true).verdadero()
                        end
                        t.esperar(m.limiteSegundos > 0 and m.recompensa > 0).verdadero()
                    end
                end
            end
        end
        -- Las fijas de §10.2.1 aparecen desde su origen.
        local desdePantitlan = Mision.ofertas("LA-01", "valle", false, 1)
        local hayCanal = false
        for _, m in desdePantitlan do
            hayCanal = hayCanal or m.destino == "LA-03"
        end
        t.esperar(hayCanal).verdadero()
    end)

    t.probar("rutas en la red completa: Pantitlán A → Zócalo con transbordo", function()
        local r = Rutas.buscar("LA-01", "L2-13")
        t.esperar(r ~= nil).verdadero()
        t.esperar(r.transbordos >= 1).verdadero()
        t.esperar(r.estaciones[1]).igual("LA-01")
        t.esperar(r.estaciones[#r.estaciones]).igual("L2-13")
        t.esperar(Rutas.buscar("LA-01", "L2-13", { ["LA-01"] = true, ["LA-02"] = true })).igual(nil)
    end)

    t.probar("guardado: migración v0 → v1, reconciliación y misión completada", function()
        local v1, origen =
            Guardado.migrar({ Pesos = 50, Estaciones = { "LA-01", "LA-02" }, Rol = "Pasajero" })
        t.esperar(origen).igual(0)
        t.esperar(v1.version).igual(1)
        t.esperar(v1.pesos).igual(50)
        t.esperar(v1.estacionesVisitadas["LA-02"]).verdadero()
        t.esperar(v1.ultimoRol).igual("pasajero")
        local incompleto = Guardado.migrar({ version = 1, pesos = 7 })
        t.esperar(incompleto.misionesRuta).igual(0)
        t.esperar(type(incompleto.estacionesVisitadas)).igual("table")
        local vacio, o2 = Guardado.migrar({})
        t.esperar(o2).igual(-1)
        t.esperar(vacio.pesos).igual(0)
        t.esperar(function()
            Guardado.migrar({ version = 99 })
        end).lanza("versión desconocida")
        Guardado.misionCompletada(v1, "ruta", 45, { "LA-03" })
        t.esperar(v1.pesos).igual(95)
        t.esperar(v1.misionesRuta).igual(1)
        t.esperar(v1.estacionesVisitadas["LA-03"]).verdadero()
    end)

    t.probar("sesión duplicada: el servidor viejo saca al jugador y los datos siguen en el nuevo", function()
        -- Almacén falso con el comportamiento de ProfileStore: una sesión nueva para la misma clave
        -- termina la anterior (guardando sus datos) y la nueva recibe los datos guardados.
        local tabla = {}
        local activas = {}
        local almacen = {}
        function almacen.StartSessionAsync(_almacen, clave, _parametros)
            local vieja = activas[clave]
            if vieja then
                tabla[clave] = table.clone(vieja.Data)
                activas[clave] = nil
                for _, fn in vieja.oyentes do
                    fn()
                end
            end
            local perfil = { Data = if tabla[clave] then table.clone(tabla[clave]) else {}, oyentes = {} }
            perfil.OnSessionEnd = {
                Connect = function(_, fn)
                    table.insert(perfil.oyentes, fn)
                end,
            }
            function perfil:AddUserId() end
            function perfil:Save()
                tabla[clave] = table.clone(self.Data)
            end
            function perfil:EndSession()
                tabla[clave] = table.clone(self.Data)
                activas[clave] = nil
            end
            activas[clave] = perfil
            return perfil
        end
        local expulsado = nil
        local jugador = {
            UserId = 42,
            Kick = function(_, texto)
                expulsado = texto
            end,
        }
        local servidorA = SesionGuardado.nuevo(almacen, function()
            return true
        end, "duplicada")
        local datosA = servidorA:cargar(jugador)
        datosA.pesos = 120
        servidorA:guardar(jugador)
        local servidorB = SesionGuardado.nuevo(almacen, function()
            return true
        end, "duplicada")
        local datosB = servidorB:cargar(jugador)
        t.esperar(expulsado).igual("duplicada")
        t.esperar(servidorA:datos(jugador)).igual(nil)
        t.esperar(datosB.pesos).igual(120)
        t.esperar(datosB.version).igual(1)
    end)
end
