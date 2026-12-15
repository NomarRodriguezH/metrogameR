-- N1/N3: módulos puros de la Fase 03 (cinemática del tren simple, entreeje, mapeo de ciudad,
-- tráfico y datos de ciudad).
return function(t)
    local Vector3 = t.roblox.Vector3
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Traza = mundo.modulo("ReplicatedStorage.Compartido.Traza")
    local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.CinematicaSimple")
    local MapeoCiudad = mundo.modulo("ReplicatedStorage.Compartido.MapeoCiudad")
    local DatosCiudad = mundo.modulo("ReplicatedStorage.Compartido.DatosCiudad")
    local Trafico = mundo.modulo("ReplicatedStorage.Compartido.Trafico")
    local mps = Config.v.MetrosPorStud

    local ESPERADO = {
        "LA-01→LA-02",
        "LA-02→LA-03",
        "LA-03→portal",
        "portal→LA-03",
        "LA-03→LA-02",
        "LA-02→LA-01",
    }

    t.probar(
        "ciclo Pantitlán → portal → Pantitlán completo con la escala fijada y las comparadas (criterio 1, N3)",
        function()
            for _, F in { 1.5, 2, 2.5 } do
                local ruta = Cinematica.ruta(Traza.nuevo("A", F))
                local e = Cinematica.simular(ruta, 2)
                t.esperar(#e.registro).igual(12)
                for i, r in e.registro do
                    t.esperar(r.desde .. "→" .. r.hasta).igual(ESPERADO[(i - 1) % 6 + 1])
                    t.esperar(r.llegada > r.salida).verdadero()
                end
            end
        end
    )

    t.probar("el tren no pasa de la velocidad máxima ni de sus paradas", function()
        local ruta = Cinematica.ruta(Traza.nuevo("A", 2))
        local e = Cinematica.nuevoEstado("x", ruta)
        local vmax = 70 / 3.6 / mps + 1e-6
        local dmin, dmax = math.huge, -math.huge
        for _, p in ruta.paradas do
            dmin, dmax = math.min(dmin, p.d), math.max(dmax, p.d)
        end
        local dt = 1 / Config.v.TasaSimulacionServidorHz
        for _ = 1, 20000 do
            local llego = Cinematica.paso(e, ruta, dt)
            t.esperar(e.v <= vmax).verdadero()
            t.esperar(e.d >= dmin - 1e-6 and e.d <= dmax + 1e-6).verdadero()
            if llego then
                local p = ruta.paradas[e.indice]
                t.esperar(math.abs(e.d - p.d) < 1e-6).verdadero()
            end
        end
    end)

    t.probar("determinista: dos simulaciones dan los mismos tiempos", function()
        local ruta = Cinematica.ruta(Traza.nuevo("A", 2))
        local a, b = Cinematica.simular(ruta, 1), Cinematica.simular(ruta, 1)
        for i, r in a.registro do
            t.esperar(r.llegada).igual(b.registro[i].llegada)
        end
    end)

    t.probar("aceleración y frenado dentro de Config (sin tirones)", function()
        local ruta = Cinematica.ruta(Traza.nuevo("A", 2))
        local e = Cinematica.nuevoEstado("x", ruta)
        local dt = 1 / Config.v.TasaSimulacionServidorHz
        local v0 = e.v
        for _ = 1, 8000 do
            Cinematica.paso(e, ruta, dt)
            if e.fase == "marcha" then
                local a = (e.v - v0) / dt * mps
                t.esperar(a <= Config.v.AceleracionTren + 1e-6).verdadero()
                t.esperar(a >= -Config.v.FrenadoEmergencia - 1e-6).verdadero()
            end
            v0 = e.v
        end
    end)

    t.probar("carros a su paso y en la vía 1 al llegar a Pantitlán por el cruce", function()
        local ruta = Cinematica.ruta(Traza.nuevo("A", 2))
        local e = Cinematica.simular(ruta, 1)
        t.esperar(e.via).igual(1)
        local marcos = Cinematica.marcos(ruta, e)
        t.esperar(#marcos).igual(Config.v.CantidadCochesTren)
        for k = 2, #marcos do
            local sep = (marcos[k].Position - marcos[k - 1].Position).Magnitude
            t.esperar(math.abs(sep / ruta.pasoCarro - 1) < 0.02).verdadero()
        end
        local tr = ruta.traza
        for k, m in marcos do
            local d = e.d + (k - (#marcos + 1) / 2) * ruta.pasoCarro
            local via1 = tr:posicionLateral(d, tr:lateralVia(d, 1))
            t.esperar(
                (Vector3.new(m.Position.X, 0, m.Position.Z) - Vector3.new(via1.X, 0, via1.Z)).Magnitude < 0.5
            )
                .verdadero()
        end
    end)

    t.probar(
        "entreeje: isla en Agrícola Oriental, tres vías en Pantitlán 9, normal entre estaciones",
        function()
            local tr = Traza.nuevo("A", 2)
            local isla = Config.v.AnchoAndenMetros
                + Config.v.AnchoCarroMetros
                + 2 * Config.v.HolguraAndenMetros
            t.esperar(tr:entreeje(tr:estacion("LA-02").d)).cerca(isla, 1e-6)
            t.esperar(tr:entreeje(tr:estacion("LA-01").d)).cerca(Config.v.EntreejeViasMetros, 1e-6)
            local medio = (tr:estacion("LA-02").d + tr:estacion("LA-03").d) / 2
            t.esperar(tr:entreeje(medio)).cerca(Config.v.EntreejeViasMetros, 1e-6)
            local t9 = Traza.nuevo("9", 2)
            t.esperar(t9:estacion("L9-01").tipoAnden).igual("tres_vias")
            t.esperar(t9:entreeje(t9:estacion("L9-01").d)).cerca(2 * isla, 1e-6)
        end
    )

    t.probar("datos de ciudad: radios iguales a Config y referencias A y 9", function()
        t.esperar(DatosCiudad.Meta.radioCercanaMetros).igual(Config.v.RadioCorredorCiudadCercanaMetros)
        t.esperar(DatosCiudad.Meta.radioMediaMetros).igual(Config.v.RadioCorredorCiudadMediaMetros)
        t.esperar(DatosCiudad.Referencias.A ~= nil and DatosCiudad.Referencias["9"] ~= nil).verdadero()
        t.esperar(#DatosCiudad.Edificios > 1000).verdadero()
    end)

    t.probar("hipótesis A: lateral real en la capa cercana y continuidad con la media", function()
        local mapeo = MapeoCiudad.nuevo(2, "A")
        t.esperar(mapeo:lateralJuego(120)).igual(120)
        t.esperar(mapeo:lateralJuego(-300)).igual(-300)
        t.esperar(mapeo:lateralJuego(1500)).cerca(300 + 1200 / 2, 1e-9)
        local tr = mapeo.trazas.A
        for _, s in { 1500, 2500, 3500 } do
            local p = mapeo:punto("A", s, 80, 0)
            local d = tr:dDesdeSBase(s)
            local eje = tr:posicion(d, 0)
            local lateral = Vector3.new(p.X - eje.X, 0, p.Z - eje.Z).Magnitude * mps
            t.esperar(lateral).cerca(80, 0.05)
        end
    end)

    t.probar("hipótesis B: compresión uniforme (punto del plano / F)", function()
        local mapeo = MapeoCiudad.nuevo(2.5, "B")
        local p = mapeo:plano(1000, -2000, 0)
        t.esperar(p.X).cerca(1000 / 2.5 / mps, 1e-3)
        t.esperar(p.Z).cerca(2000 / 2.5 / mps, 1e-3)
    end)

    t.probar("raleo de la hipótesis A: sin traslapes en la capa cercana", function()
        local cajas = MapeoCiudad.nuevo(2, "A"):edificios()
        local cercanas = {}
        for _, c in cajas do
            if c.banda == "cercana" then
                table.insert(cercanas, c)
            end
        end
        t.esperar(#cercanas > 500).verdadero()
        -- Muestra: ninguna de las primeras 300 se traslapa (AABB reducida 8 %) con otra.
        local function caja(c)
            local r, f = c.cframe.RightVector, c.cframe.LookVector
            local mx = (math.abs(r.X) * c.tamano.X + math.abs(f.X) * c.tamano.Z) / 2 * 0.92
            local mz = (math.abs(r.Z) * c.tamano.X + math.abs(f.Z) * c.tamano.Z) / 2 * 0.92
            local p = c.cframe.Position
            return p.X - mx, p.Z - mz, p.X + mx, p.Z + mz
        end
        local traslapes = 0
        for i = 1, math.min(300, #cercanas) do
            local a0, a1, a2, a3 = caja(cercanas[i])
            for j = 1, #cercanas do
                if j ~= i then
                    local b0, b1, b2, b3 = caja(cercanas[j])
                    if a0 < b2 and a2 > b0 and a1 < b3 and a3 > b1 then
                        traslapes += 1
                    end
                end
            end
        end
        t.esperar(traslapes).igual(0)
    end)

    t.probar("tráfico en Zaragoza: ambos sentidos sin cruzarse ni alcanzarse (criterio 5, N1)", function()
        local mapeo = MapeoCiudad.nuevo(2, "A")
        local zaragoza = {}
        for _, v in mapeo:vialidades() do
            if v.nombre == "Calzada General Ignacio Zaragoza" then
                table.insert(zaragoza, v)
            end
        end
        t.esperar(#zaragoza > 4).verdadero()
        local carriles = Trafico.carriles(zaragoza)
        local minimoMismo = (Config.v.SeparacionVehiculosMetros + 4.5) * 0.85 / mps
        local ancho = Trafico.TAMANO_METROS.X / mps
        local sentidos = { [1] = 0, [-1] = 0 }
        -- En el mismo carril la separación sobre el carril (arco) nunca baja de la mínima, ni al
        -- dar la vuelta (en curvas cerradas la distancia en línea recta puede ser menor).
        for _, c in carriles do
            t.esperar(c.largo / Trafico.cantidad(c) >= minimoMismo * 0.85).verdadero()
        end
        for _, tiempo in { 0, 17, 45 } do
            local vehiculos = {}
            for ic, c in carriles do
                for k = 0, Trafico.cantidad(c) - 1 do
                    table.insert(vehiculos, { cf = Trafico.vehiculo(c, k, tiempo), c = ic })
                end
            end
            for i = 1, #vehiculos do
                local a = vehiculos[i]
                for j = i + 1, #vehiculos do
                    local b = vehiculos[j]
                    local dist = (a.cf.Position - b.cf.Position).Magnitude
                    -- Calzadas principales (los retornos y enlaces cortos cruzan a nivel: sin
                    -- semáforos todavía, vista-ciudad §4.1 completo llega con la ciudad).
                    local principales = carriles[a.c].largo > 400 and carriles[b.c].largo > 400
                    if principales and a.cf.LookVector:Dot(b.cf.LookVector) < -0.5 then
                        t.esperar(dist >= ancho * 0.9).verdadero()
                    end
                end
            end
        end
        -- Zaragoza circula en ambos sentidos respecto a la vía.
        local tr = mapeo.trazas.A
        for _, c in carriles do
            local a, b = c.puntos[1], c.puntos[#c.puntos]
            local da = (b - a).Unit
            local mitad = tr:tangente(zaragoza[c.via].d)
            sentidos[if da:Dot(mitad) >= 0 then 1 else -1] += 1
        end
        t.esperar(sentidos[1] > 0 and sentidos[-1] > 0).verdadero()
    end)
end
