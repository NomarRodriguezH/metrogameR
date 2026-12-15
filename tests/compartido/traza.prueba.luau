-- N1: Escala, Perfil y Traza (Fase 02, criterios 2 a 5).
return function(t)
    local Vector3 = t.roblox.Vector3
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Escala = mundo.modulo("ReplicatedStorage.Compartido.Escala")
    local Traza = mundo.modulo("ReplicatedStorage.Compartido.Traza")
    local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")

    t.probar("proporción 1556.4 : 1247.2 en las tres escalas (±0.5 studs por tramo)", function()
        for _, F in Config.v.EscalasCandidatas do
            local tr = Traza.nuevo("A", F)
            local d1, d2 = tr:tramo("LA-01", "LA-02")
            local _, d3 = tr:tramo("LA-02", "LA-03")
            local esperado1 = 1556.4 / F / Config.v.MetrosPorStud
            local esperado2 = 1247.2 / F / Config.v.MetrosPorStud
            t.esperar(math.abs((d2 - d1) - esperado1) <= 0.5).verdadero()
            t.esperar(math.abs((d3 - d2) - esperado2) <= 0.5).verdadero()
            t.esperar((d2 - d1) / (d3 - d2)).cerca(1556.4 / 1247.2, 1e-3)
        end
    end)

    local tr = Traza.nuevo("A", 2)
    local dPant, dCanal = tr:tramo("LA-01", "LA-03")

    t.probar("la longitud geométrica del tramo se aproxima a su d (±3 %)", function()
        local suma, p0 = 0, tr:posicion(dPant)
        for d = dPant + 10, dCanal, 10 do
            local p = tr:posicion(d)
            suma += Vector3.new(p.X - p0.X, 0, p.Z - p0.Z).Magnitude
            p0 = p
        end
        t.esperar(math.abs(suma / (dCanal - dPant) - 1) < 0.03).verdadero()
    end)

    t.probar("rumbo continuo: el giro por muestra no supera el del radio mínimo", function()
        local paso = 5 / Config.v.MetrosPorStud
        -- Giro máximo en 5 m de juego para el radio mínimo configurado (curva, no salto).
        local maximo = math.deg(5 / Config.v.RadioMinimoCurvaMetros)
        local anterior = nil
        for d = dPant, dCanal - paso, paso do
            local a, b = tr:posicion(d), tr:posicion(d + paso)
            local rumbo = math.deg(math.atan2(b.Z - a.Z, b.X - a.X))
            if anterior then
                local dif = math.abs((rumbo - anterior + 180) % 360 - 180)
                if dif > maximo then
                    error(string.format("salto de %.2f° en d=%.0f", dif, d))
                end
            end
            anterior = rumbo
        end
    end)

    t.probar("radio mínimo de curva en el tramo jugable de la Línea A", function()
        local r, donde = tr:radioMinimo(dPant, dCanal)
        if r < Config.v.RadioMinimoCurvaMetros then
            error(string.format("radio %.0f m < %d m en d=%.0f", r, Config.v.RadioMinimoCurvaMetros, donde))
        end
    end)

    t.probar(
        "lado del andén: LA-02 y LA-03 a la izquierda (isla); LA-01 a la derecha (laterales)",
        function()
            t.esperar(tr:estacion("LA-02").ladoAnden).igual("izquierda")
            t.esperar(tr:estacion("LA-03").ladoAnden).igual("izquierda")
            t.esperar(tr:estacion("LA-01").ladoAnden).igual("derecha")
            t.esperar(tr:estacion("LA-01").provisional).falso()
        end
    )

    t.probar("perfil de la Línea A: Pantitlán a −6 m, superficie en Agrícola Oriental", function()
        local mps = Config.v.MetrosPorStud
        t.esperar(tr:posicion(dPant).Y * mps).cerca(-6, 0.01)
        local dAgri = tr:estacion("LA-02").d
        t.esperar(tr:posicion(dAgri).Y * mps).cerca(0, 0.01)
        t.esperar(#tr.perfil.advertencias).igual(0)
    end)

    t.probar("perfil de la Línea 9: elevado en Pantitlán y Puebla, en túnel en Mixiuhca", function()
        local t9 = Traza.nuevo("9", 2)
        local mps = Config.v.MetrosPorStud
        t.esperar(t9:posicion(t9:estacion("L9-01").d).Y * mps).cerca(9, 0.01)
        t.esperar(t9:posicion(t9:estacion("L9-02").d).Y * mps).cerca(9, 0.01)
        t.esperar(t9:posicion(t9:estacion("L9-05").d).Y * mps).cerca(-6, 0.01)
        -- hay una rampa de bajada entre Velódromo y Mixiuhca
        local dV, dM = t9:tramo("L9-04", "L9-05")
        local hay = false
        for d = dV, dM, 20 do
            local h = t9:posicion(d).Y * mps
            if h < 8 and h > -5 then
                hay = true
            end
        end
        t.esperar(hay).verdadero()
        t.esperar(#t9.perfil.advertencias).igual(0)
    end)

    t.probar("ninguna rampa de la rebanada excede la pendiente de juego", function()
        for _, ln in { "A", "9" } do
            local tz = Traza.nuevo(ln, 2)
            for _, r in tz.perfil.rampas do
                t.esperar(r.pendienteJuego <= Config.v.PendienteMaximaJuego * 1.001).verdadero()
            end
        end
    end)

    t.probar("factibilidad de escala: F = 2 sin tramos inviables; F = 2.5 con 3", function()
        t.esperar(#Escala.tramosInviables(DatosRed.Tramos, 2)).igual(0)
        t.esperar(#Escala.tramosInviables(DatosRed.Tramos, 2.5)).igual(3)
    end)

    t.probar("cambio de escala en caliente avisa a los oyentes; las descartadas se rechazan", function()
        local recibido = nil
        local desconectar = Escala.cambio(function(f)
            recibido = f
        end)
        Escala.fijarCandidata(2)
        t.esperar(recibido).igual(2)
        t.esperar(Escala.metrosAStuds(1556.4)).cerca(1556.4 / 2 / 0.28, 1e-6)
        desconectar()
        for _, descartada in { 1.5, 2.5, 3 } do
            t.esperar(function()
                Escala.fijarCandidata(descartada)
            end).lanza("no es candidata")
        end
    end)

    t.probar("velocidad del HUD a escala de avatar (H-10)", function()
        t.esperar(Escala.kmhDesdeStudsPorSegundo(Escala.studsPorSegundoDesdeKmh(80))).cerca(80, 1e-9)
    end)
end
