-- N1 (Fase 13 §3.2 y Fase 14 §3.4, criterio 2/3): trenes de paso de la Línea 4 en Jamaica y de la
-- Línea 7 en Auditorio.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GeometriaRebanada = mundo.modulo("ReplicatedStorage.Compartido.GeometriaRebanada")
    local TrenPaso = mundo.modulo("ReplicatedStorage.Compartido.TrenPaso")
    for clave, e in TrenPaso.ESCENAS do
        local geo = GeometriaRebanada.tramoCorto(2, e.linea, e.estacion, e.mitadMetros, e.carros)
        local plan = TrenPaso.plan(geo, e.linea, e.estacion, e.carros)
        local mps = Config.v.MetrosPorStud
        local rango = geo.rangos[e.linea]

        -- Recorre un periodo completo cada 0.1 s.
        local muestras = {}
        local tt = 0
        while tt <= plan.periodo do
            table.insert(muestras, { t = tt, e = TrenPaso.estado(plan, tt) })
            tt += 0.1
        end

        t.probar(clave .. ": para en el centro del andén en ambos sentidos el tiempo de puertas", function()
            for _, sentido in { 1, -1 } do
                local parado = 0
                for _, m in muestras do
                    if m.e.fase == "parado" and m.e.sentido == sentido then
                        t.esperar(m.e.d).cerca(plan.dE, 1e-6)
                        t.esperar(m.e.v).igual(0)
                        parado += 0.1
                    end
                end
                t.esperar(parado >= Config.v.TiempoPuertasAbiertasSegundos).verdadero()
            end
        end)

        t.probar(
            clave .. ": puertas: solo abren detenido, del lado del andén, y se abren por completo",
            function()
                local tr = plan.traza
                local E = tr:entreeje(plan.dE)
                local libre = Config.v.AnchoCarroMetros / 2 + Config.v.HolguraAndenMetros
                local maxima = 0
                for _, m in muestras do
                    if m.e.apertura > 0 then
                        t.esperar(m.e.fase).igual("parado")
                        maxima = math.max(maxima, m.e.apertura)
                        -- El andén de la vía del tren queda a la derecha del sentido de marcha.
                        local signo = if tr:lateralVia(plan.dE, m.e.via) > 0 then 1 else -1
                        local anden = tr:posicionLateral(
                            plan.dE,
                            signo * (E / 2 + libre + Config.v.AnchoAndenMetros / 2)
                        )
                        local marco = TrenPaso.marcos(plan, m.e)[1]
                        local derecha = marco.RightVector:Dot(anden - marco.Position) > 0
                        t.esperar(derecha == (m.e.lado == "derecha")).verdadero()
                    end
                end
                t.esperar(maxima).cerca(1, 1e-6)
            end
        )

        t.probar(
            clave .. ": sigue de largo: entra y sale por los portales, sin saltos ni exceso de velocidad",
            function()
                local vmax = Config.v.VelocidadMaximaPorTipoKmh.elevado / 3.6 / mps
                local previo = nil
                local salidas = 0
                for _, m in muestras do
                    t.esperar(m.e.v <= vmax + 1e-6).verdadero()
                    if m.e.visible and previo and previo.visible and previo.sentido == m.e.sentido then
                        t.esperar(math.abs(m.e.d - previo.d) <= vmax * 0.1 + 1e-6).verdadero()
                    end
                    if previo and previo.visible and not m.e.visible then
                        salidas += 1
                        -- Desaparece con todo el tren dentro de un portal.
                        local dentro = (
                            m.e.sentido > 0 and previo.d - plan.carros * plan.paso / 2 >= rango.portal
                        )
                            or (m.e.sentido < 0 and previo.d + plan.carros * plan.paso / 2 <= rango.portal0)
                        t.esperar(dentro).verdadero()
                    end
                    previo = m.e
                end
                t.esperar(salidas).igual(2)
            end
        )

        t.probar(clave .. ": aparece desde dentro del portal (nunca de la nada a la vista)", function()
            for _, m in muestras do
                if m.e.visible and m.e.fase == "llega" and m.e.v == 0 then
                    local mitad = plan.carros * plan.paso / 2
                    if m.e.sentido > 0 then
                        t.esperar(m.e.d + mitad <= rango.portal0).verdadero()
                    else
                        t.esperar(m.e.d - mitad >= rango.portal).verdadero()
                    end
                end
            end
        end)

        t.probar(clave .. ": determinista y periódico", function()
            local a = TrenPaso.estado(plan, 123.4)
            local b = TrenPaso.estado(plan, 123.4 + 3 * plan.periodo)
            t.esperar(a.d).cerca(b.d, 1e-6)
            t.esperar(a.via).igual(b.via)
        end)
    end
end
