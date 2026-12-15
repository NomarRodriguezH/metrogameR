-- N1: los módulos generados por el importador cargan en Luau y traen lo esperado.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local t0 = os.clock()
    local D = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")
    local T = mundo.modulo("ReplicatedStorage.Compartido.DatosTrenes")
    local V = mundo.modulo("ReplicatedStorage.Compartido.DatosVialidades")
    local ms = (os.clock() - t0) * 1000

    t.probar("DatosRed trae 195 estaciones y 12 líneas", function()
        local n, l = 0, 0
        for _ in D.Estaciones do
            n += 1
        end
        for _ in D.Lineas do
            l += 1
        end
        t.esperar(n).igual(195)
        t.esperar(l).igual(12)
    end)
    t.probar("encabezado con hash de datos", function()
        t.esperar(#D.Meta.hashDatos).igual(16)
    end)
    t.probar("las estaciones de la rebanada existen", function()
        for _, id in D.Rebanada do
            t.esperar(D.Estaciones[id] ~= nil).verdadero()
        end
    end)
    t.probar("los vacíos llegan como nil con su lista de ausentes", function()
        local e = D.Estaciones["L1-02"]
        t.esperar(e.tipo_anden).igual(nil)
        t.esperar(table.find(e.ausentes, "tipo_anden") ~= nil).verdadero()
    end)
    t.probar("trazas planas de las 12 líneas", function()
        t.esperar(#D.Trazas.A % 2).igual(0)
        t.esperar(#D.Trazas["12"] > 100).verdadero()
    end)
    t.probar("fichas de tren y vialidades", function()
        t.esperar(T.Trenes["fm-86"].dinamica.frenado_emergencia.valor).igual(1.27)
        t.esperar(T.Control.sacem.sistema).igual("SACEM")
        t.esperar(#V["linea-a"].vias > 100).verdadero()
    end)
    t.probar(string.format("carga en tiempo razonable (%.0f ms)", ms), function()
        t.esperar(ms < 3000).verdadero()
    end)
end
