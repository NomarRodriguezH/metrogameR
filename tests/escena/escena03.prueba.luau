-- N3: escena en gris de la Fase 03 construida fuera del motor en las 3 escalas y 2 hipótesis.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")
    local Escena03 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena03")
    local presupuesto = Config.v.PresupuestoInstanciasPorBloque

    local function partes(inst)
        local n = 0
        for _, x in inst:GetDescendants() do
            if x:IsA("BasePart") then
                n += 1
            end
        end
        return n
    end

    for _, F in Config.v.EscalasCandidatas do
        for _, hip in { "A", "B" } do
            local nombre = string.format("F = %s, hipótesis %s", tostring(F), hip)
            local ok, escena = pcall(Escena03.generar, ws, { escala = F, hipotesis = hip })
            t.probar(nombre .. ": la escena se genera sin errores", function()
                if not ok then
                    error(escena)
                end
                t.esperar(escena.Name).igual("Escena03")
            end)
            if ok then
                t.probar(
                    nombre .. ": bloques de vía Via_<idTramo> de tramos reales y en presupuesto",
                    function()
                        for _, linea in { "Via_A", "Via_9" } do
                            local via = escena:FindFirstChild(linea)
                            t.esperar(via ~= nil).verdadero()
                            for _, b in via:GetChildren() do
                                local id = string.match(b.Name, "^Via_(.+)$")
                                t.esperar(DatosRed.Tramos[id] ~= nil).verdadero()
                                t.esperar(partes(b) <= presupuesto).verdadero()
                            end
                        end
                    end
                )
                t.probar(nombre .. ": andenes según su tipo (laterales, isla, tres vías)", function()
                    local andenes = escena.Andenes
                    local function cuenta(id)
                        local n = 0
                        for _, p in andenes["Estacion_" .. id]:GetChildren() do
                            if p.Name == "Anden" then
                                n += 1
                                t.esperar(p.Size.Z * Config.v.MetrosPorStud)
                                    .cerca(Config.v.LongitudAndenMetros, 0.01)
                            end
                        end
                        return n
                    end
                    t.esperar(cuenta("LA-01")).igual(2)
                    t.esperar(cuenta("LA-02")).igual(1)
                    t.esperar(cuenta("LA-03")).igual(1)
                    t.esperar(cuenta("L9-01")).igual(2)
                    local central = false
                    for _, p in escena.Via_9:GetDescendants() do
                        if p.Name == "LosaCentral" then
                            central = true
                        end
                    end
                    t.esperar(central).verdadero()
                end)
                t.probar(nombre .. ": pasillo A–9 de longitud_recorrido_m / F (±1 %)", function()
                    local pasillo = escena:FindFirstChild("Pasillo_LA-01_L9-01")
                    t.esperar(pasillo ~= nil).verdadero()
                    local largo = pasillo:GetAttribute("LargoRecorridoStuds")
                    local objetivo = pasillo:GetAttribute("LargoObjetivoStuds")
                    t.esperar(objetivo).cerca(375 / F / Config.v.MetrosPorStud, 1e-6)
                    t.esperar(math.abs(largo / objetivo - 1) <= 0.01).verdadero()
                end)
                t.probar(nombre .. ": portales de retorno, aparición y ciudad", function()
                    local portales = 0
                    for _, p in escena:GetDescendants() do
                        if p:GetAttribute("PortalRetorno") then
                            portales += 1
                        end
                    end
                    t.esperar(portales).igual(2)
                    t.esperar(escena:FindFirstChild("Aparicion_LA-01") ~= nil).verdadero()
                    t.esperar(escena.Ciudad:GetAttribute("Edificios") > 1000).verdadero()
                    t.esperar(escena.Ciudad:GetAttribute("Hipotesis")).igual(hip)
                end)
                escena:Destroy()
            end
        end
    end
end
