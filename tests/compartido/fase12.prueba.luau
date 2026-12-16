-- N1 (Fase 12 §3.3, criterio 2): tráfico de calle sobre los carriles de LA y L9.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local DatosCarriles = mundo.modulo("ReplicatedStorage.Compartido.DatosCarriles")
    local TraficoCalle = mundo.modulo("ReplicatedStorage.Compartido.TraficoCalle")
    local roblox = mundo.roblox

    local carriles, cruces = TraficoCalle.preparar({ DatosCarriles.LA, DatosCarriles.L9 })

    t.probar("carriles, paradas en los cruces y conexiones", function()
        t.esperar(#carriles).igual(#DatosCarriles.LA.Carriles + #DatosCarriles.L9.Carriles)
        t.esperar(#cruces).igual(#DatosCarriles.LA.Cruces + #DatosCarriles.L9.Cruces)
        local paradas, conexiones = 0, 0
        for _, c in carriles do
            paradas += #c.paradas
            conexiones += #c.siguientes
            t.esperar(c.velocidad > 0).verdadero()
        end
        t.esperar(paradas > 0).verdadero()
        t.esperar(conexiones > 50).verdadero()
    end)

    t.probar("semáforo: nunca dos ejes con paso a la vez, con todo rojo entre ellos", function()
        local C = Config.v.CicloSemaforoSegundos
        for _, cruce in cruces do
            local verdes = { 0, 0 }
            local tt = 0
            while tt < 4 * C do
                local a = TraficoCalle.verde(cruce, 0, tt, true)
                local b = TraficoCalle.verde(cruce, 1, tt, true)
                t.esperar(a and b).falso()
                verdes[1] += if TraficoCalle.verde(cruce, 0, tt) then 1 else 0
                verdes[2] += if TraficoCalle.verde(cruce, 1, tt) then 1 else 0
                tt += 0.25
            end
            t.esperar(verdes[1]).igual(verdes[2])
        end
    end)

    t.probar("hora pico más densa que valle y madrugada", function()
        local total = Config.v.CantidadTraficoVisible
        t.esperar(TraficoCalle.cupo(total, "pico_manana") > TraficoCalle.cupo(total, "valle")).verdadero()
        t.esperar(TraficoCalle.cupo(total, "valle") > TraficoCalle.cupo(total, "cierre")).verdadero()
    end)

    -- Simulación de 4 minutos cerca de Canal de San Juan (paraderos de LA-03).
    local p = DatosCarriles.LA.Paraderos[5]
    local centro = roblox.Vector3.new(p[1], 0, p[3])
    local radio = Config.v.RadioTraficoStuds * 2
    local function simular(factor, segundos, semilla)
        local sim = TraficoCalle.nuevo(carriles, cruces, 80, DatosCarriles.Vehiculos, semilla)
        local registro =
            { encimados = 0, rojo = 0, cruzan = 0, conflictos = 0, detenidosEnRojo = 0, sentidos = {} }
        local velocidades, muestras = 0, 0
        local dt = 0.1
        local tt = 1000
        local paso = 0
        while paso * dt < segundos do
            if paso % 20 == 0 then
                TraficoCalle.poblar(sim, centro, radio, TraficoCalle.cupo(80, "pico_manana"))
            end
            local antes = {}
            for _, v in sim.vehiculos do
                antes[v.id] = { carril = v.carril, s = v.s }
            end
            TraficoCalle.paso(sim, dt, tt, factor)
            tt += dt
            paso += 1
            for ic, lista in sim.porCarril do
                table.sort(lista, function(a, b)
                    return a.s > b.s
                end)
                for i = 2, #lista do
                    if lista[i - 1].s - lista[i - 1].largo - lista[i].s < -1e-6 then
                        registro.encimados += 1
                    end
                end
                local c = carriles[ic]
                for _, v in lista do
                    velocidades += v.v
                    muestras += 1
                    -- Sentidos de la Calz. Ignacio Zaragoza: rumbo este u oeste.
                    if string.find(c.nombre, "Zaragoza") and v.v > 0 then
                        local _, dir = TraficoCalle.sobre(c.puntos, c.acum, v.s)
                        registro.sentidos[if dir.X > 0 then "este" else "oeste"] = true
                    end
                    local a = antes[v.id]
                    if a and a.carril == ic then
                        for _, pa in c.paradas do
                            if a.s < pa.s and v.s >= pa.s then
                                registro.cruzan += 1
                                if not TraficoCalle.verde(cruces[pa.cruce], pa.eje, tt, true) then
                                    registro.rojo += 1
                                end
                            end
                            if
                                v.v < 0.05
                                and pa.s - v.s >= 0
                                and pa.s - v.s < 3 / Config.v.MetrosPorStud
                                and not TraficoCalle.verde(cruces[pa.cruce], pa.eje, tt)
                            then
                                registro.detenidosEnRojo += 1
                            end
                        end
                    end
                end
            end
            -- Conflictos: dos vehículos de ejes distintos a menos de 3 m dentro de un cruce.
            if paso % 10 == 0 then
                local cerca = {}
                for _, v in sim.vehiculos do
                    if v.carril ~= 0 then
                        -- Solo los carriles que ese semáforo regula (tienen parada en ese cruce).
                        local c = carriles[v.carril]
                        local pos = TraficoCalle.sobre(c.puntos, c.acum, v.s)
                        for _, pa in c.paradas do
                            if (pos - cruces[pa.cruce].punto).Magnitude < 15 / Config.v.MetrosPorStud then
                                table.insert(cerca, { ic = pa.cruce, pos = pos, eje = pa.eje })
                            end
                        end
                    end
                end
                for i = 1, #cerca do
                    for j = i + 1, #cerca do
                        local a, b = cerca[i], cerca[j]
                        if
                            a.ic == b.ic
                            and a.eje ~= b.eje
                            and (a.pos - b.pos).Magnitude < 3 / Config.v.MetrosPorStud
                        then
                            registro.conflictos += 1
                        end
                    end
                end
            end
        end
        registro.velocidad = velocidades / math.max(muestras, 1)
        registro.activos = muestras / paso
        return registro, sim
    end

    local res = simular(1, 240, 1)
    t.probar("nadie se encima con el de adelante", function()
        t.esperar(res.encimados).igual(0)
    end)
    t.probar(
        "se detienen en rojo y casi nadie cruza la línea en rojo (solo quien no alcanzó a frenar en ámbar)",
        function()
            t.esperar(res.cruzan > 20).verdadero()
            t.esperar(res.detenidosEnRojo > 0).verdadero()
            t.esperar(res.rojo <= math.max(1, res.cruzan * 0.03)).verdadero()
        end
    )
    t.probar("sin cruces imposibles entre ejes", function()
        t.esperar(res.conflictos).igual(0)
    end)
    t.probar("tráfico en ambos sentidos y la reserva llena en hora pico", function()
        t.esperar(res.sentidos.este).verdadero()
        t.esperar(res.sentidos.oeste).verdadero()
        t.esperar(res.activos >= TraficoCalle.cupo(80, "pico_manana") * 0.8).verdadero()
    end)
    t.probar("con lluvia (factor de la Fase 10) va más lento", function()
        local lluvia = simular(Config.v.FactorTraficoLluvia, 120, 1)
        local seco = simular(1, 120, 1)
        t.esperar(lluvia.velocidad < seco.velocidad * 0.95).verdadero()
    end)
    t.probar("determinista: la misma semilla da lo mismo", function()
        local _, a = simular(1, 20, 7)
        local _, b = simular(1, 20, 7)
        for i, v in a.vehiculos do
            t.esperar(v.carril).igual(b.vehiculos[i].carril)
            t.esperar(v.s).cerca(b.vehiculos[i].s, 1e-9)
        end
    end)

    -- Personas (§3.4, criterio 2b).
    local PersonasCalle = mundo.modulo("ReplicatedStorage.Compartido.PersonasCalle")
    local rutas, filas = PersonasCalle.preparar({ DatosCarriles.LA, DatosCarriles.L9 }, cruces, carriles)

    t.probar("personas: rutas, cruces con semáforo y filas en paraderos y el CETRAM", function()
        t.esperar(#rutas > 50).verdadero()
        local conSemaforo = 0
        for _, r in rutas do
            if r.cruce then
                conSemaforo += 1
            end
        end
        t.esperar(conSemaforo > 0).verdadero()
        t.esperar(#filas)
            .igual(#DatosCarriles.LA.Paraderos + #DatosCarriles.L9.Paraderos + #DatosCarriles.L9.Cetram)
        t.esperar(#DatosCarriles.L9.Cetram > 0).verdadero()
    end)

    t.probar("personas: nadie a media calle sin su verde (sincronía con el semáforo)", function()
        local revisadas = 0
        for i, r in rutas do
            if r.cruce then
                for k = 0, 5 do
                    local persona = { clase = "cruza", indice = i, k = k }
                    local tt = 500
                    while tt < 500 + 4 * Config.v.CicloSemaforoSegundos do
                        for _, factor in { 1, PersonasCalle.FACTOR_LLUVIA } do
                            local pos = PersonasCalle.pose(persona, rutas, filas, cruces, tt, factor)
                            local inicio, fin = r.puntos[1], r.puntos[#r.puntos]
                            -- (el caminante va hasta 0.8 m a un lado de la línea: 1 m de tolerancia en las orillas)
                            local tol = 1 / Config.v.MetrosPorStud
                            local enCalle = (pos - inicio).Magnitude > tol and (pos - fin).Magnitude > tol
                            if enCalle then
                                t.esperar(TraficoCalle.verde(cruces[r.cruce], r.eje, tt, true)).verdadero()
                                t.esperar(TraficoCalle.verde(cruces[r.cruce], 1 - r.eje, tt, true)).falso()
                                revisadas += 1
                            end
                        end
                        tt += 0.5
                    end
                end
            end
        end
        t.esperar(revisadas > 0).verdadero()
    end)

    t.probar("personas: filas ordenadas junto al paradero y más gente en hora pico", function()
        local f = filas[1]
        local junto = f.inicio
        local pico = PersonasCalle.asignar(
            rutas,
            filas,
            junto,
            Config.v.RadioPersonasStuds,
            PersonasCalle.cupo(120, "pico_manana"),
            1
        )
        local valle = PersonasCalle.asignar(
            rutas,
            filas,
            junto,
            Config.v.RadioPersonasStuds,
            PersonasCalle.cupo(120, "valle"),
            0.6
        )
        t.esperar(#pico > #valle).verdadero()
        local enFila = 0
        for _, pe in pico do
            if pe.clase == "fila" and pe.indice == 1 then
                local pos = PersonasCalle.pose(pe, rutas, filas, cruces, 0)
                t.esperar((pos - f.inicio).Magnitude <= (f.capacidad + 1) * f.separacion).verdadero()
                enFila += 1
            end
        end
        t.esperar(enFila > 0).verdadero()
    end)

    t.probar("personas: cero tráfico de red (todo en el cliente)", function()
        local fs = require("@lune/fs")
        for _, ruta in
            {
                "src/client/PersonasCliente.client.luau",
                "src/shared/PersonasCalle.luau",
                "src/client/TraficoCliente.client.luau",
                "src/shared/TraficoCalle.luau",
            }
        do
            local texto = fs.readFile(ruta)
            for _, prohibido in
                { "FireServer", "InvokeServer", "RemoteEvent", "RemoteFunction", "FireAllClients" }
            do
                t.esperar(string.find(texto, prohibido, 1, true)).igual(nil)
            end
        end
    end)

    -- Luz de la ciudad (§3.2 y §3.6).
    local CiudadLuz = mundo.modulo("ReplicatedStorage.Compartido.CiudadLuz")
    local DatosCielos = mundo.modulo("ReplicatedStorage.Compartido.DatosCielos")

    t.probar("luz: familia de cielo por hora y variante por zona", function()
        t.esperar(CiudadLuz.familia(12)).igual("dia")
        t.esperar(CiudadLuz.familia(18.5)).igual("atardecer")
        t.esperar(CiudadLuz.familia(6)).igual("atardecer")
        t.esperar(CiudadLuz.familia(22)).igual("noche")
        t.esperar(CiudadLuz.familia(3)).igual("noche")
        -- En cada estación de referencia se elige la variante que la contiene.
        for familia, lista in DatosCielos do
            for _, v in lista do
                for _, pos in v.posiciones do
                    t.esperar(CiudadLuz.variante(familia, pos.x, pos.z)).igual(v.base)
                end
            end
        end
    end)

    t.probar("luz: cielo de respaldo solo con sus seis imágenes subidas", function()
        t.esperar(CiudadLuz.caras("dia", "LA-03")).igual(nil)
        t.esperar(CiudadLuz.caras("dia", nil)).igual(nil)
        for familia, porBase in Config.v.CielosRespaldo do
            for base in porBase do
                local existe = false
                for _, v in DatosCielos[familia] do
                    existe = existe or v.base == base
                end
                t.esperar(existe).verdadero()
            end
        end
    end)

    t.probar("luz: aire limpio tras la lluvia que vuelve a lo normal", function()
        t.esperar(CiudadLuz.aireLimpio(nil)).igual(1)
        local justo = CiudadLuz.aireLimpio(0)
        t.esperar(justo).cerca(1 - Config.v.ReduccionBrumaAireLimpio, 1e-9)
        t.esperar(CiudadLuz.aireLimpio(Config.v.DuracionAireLimpioSegundos) > justo).verdadero()
        t.esperar(CiudadLuz.aireLimpio(Config.v.DuracionAireLimpioSegundos * 10)).cerca(1, 1e-3)
    end)

    t.probar("luz: ventanas apagadas de día, encendidas de noche, con transición", function()
        t.esperar(CiudadLuz.ventanas(12)).igual(0)
        t.esperar(CiudadLuz.ventanas(22)).igual(Config.v.IntensidadVentanasNoche)
        t.esperar(CiudadLuz.ventanas(2)).igual(Config.v.IntensidadVentanasNoche)
        local medio = CiudadLuz.ventanas(19)
        t.esperar(medio > 0 and medio < Config.v.IntensidadVentanasNoche).verdadero()
    end)
end
