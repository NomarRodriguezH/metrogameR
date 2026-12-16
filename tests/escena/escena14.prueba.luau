-- N3 (Fase 14, criterios 1 y 5): Auditorio Línea 7, túnel profundo, generado desde el ADN.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local Traza = mundo.modulo("ReplicatedStorage.Compartido.Traza")
    local Escena14 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena14")
    local mps = Config.v.MetrosPorStud
    local Vector3 = mundo.roblox.Vector3

    local ok, escena = pcall(Escena14.generar, ws, { escala = 2 })
    t.probar("la escena de Auditorio se genera sin errores", function()
        if not ok then
            error(escena)
        end
        t.esperar(escena:GetAttribute("Linea")).igual("7")
    end)
    if not ok then
        return
    end
    local est = escena.Andenes14["Estacion_L7-08"]
    local function hijos(nombre)
        local r = {}
        for _, x in est:GetDescendants() do
            if x.Name == nombre then
                table.insert(r, x)
            end
        end
        return r
    end

    t.probar("familia L7 profunda desde el ADN, andenes laterales y portales en ambos sentidos", function()
        t.esperar(est:GetAttribute("Familia")).igual("siete_profunda")
        t.esperar(#hijos("Anden")).igual(2)
        local portales = 0
        for _, p in escena.Via_7:GetDescendants() do
            if p:GetAttribute("PortalRetorno") then
                portales += 1
            end
        end
        t.esperar(portales).igual(2)
        t.esperar(#hijos("Lucernario")).igual(0) -- túnel profundo: sin lucernario a la calle
    end)

    t.probar("profundidad real sin comprimir y acceso largo de la calle al andén", function()
        t.esperar(est:GetAttribute("ProfundidadMetros") >= 24).verdadero()
        t.esperar(est:GetAttribute("RecorridoMetros") >= 90).verdadero()
        local escaleras = hijos("EscaleraElectrica")
        t.esperar(#escaleras >= 4).verdadero()
        local yMin, yMax = math.huge, -math.huge
        for _, e in escaleras do
            t.esperar(e:GetAttribute("Velocidad")).igual(Config.v.VelocidadEscaleraElectricaStuds)
            local d = e:GetAttribute("Direccion")
            t.esperar(d.Y > 0).verdadero() -- todas suben
            yMin = math.min(yMin, e.CFrame.Position.Y)
            yMax = math.max(yMax, e.CFrame.Position.Y)
        end
        -- De la mitad del primer tramo (andén) a la del último (calle): más de 15 m de desnivel.
        t.esperar((yMax - yMin) * mps > 15).verdadero()
        local ap = escena:GetAttribute("Aparicion")
        t.esperar(math.abs(ap.Y) * mps < 2).verdadero() -- aparece arriba, a nivel de calle
    end)

    t.probar("muro central con ventanas entre sentidos que cabe entre los trenes", function()
        t.esperar(est:GetAttribute("VentanasMuroCentral") > 10).verdadero()
        local tr = Traza.nuevo("7", 2)
        local E = tr:entreeje(tr:estacion("L7-08").d)
        for _, m in hijos("MuroCentral") do
            t.esperar(m.Size.X * mps < E - Config.v.AnchoCarroMetros).verdadero()
        end
    end)

    t.probar("luz: sombras solo en el andén; accesos con tiras emisivas", function()
        local nivelAnden = est:GetAttribute("Centro").Y
        for _, x in est:GetDescendants() do
            if x:IsA("PointLight") and x.Shadows then
                t.esperar((x.Parent.CFrame.Position.Y - nivelAnden) * mps < 6).verdadero()
            end
        end
        t.esperar(#hijos("TiraLuz") > 5).verdadero()
    end)

    t.probar("arte como paneles de motivo y vitrales del acceso", function()
        t.esperar(#hijos("MuralMusical")).igual(1)
        t.esperar(#hijos("MuralDeidades")).igual(2)
        local motivos = {}
        for _, v in hijos("Vitral") do
            motivos[v:GetAttribute("Motivo")] = true
        end
        for _, m in { "colibri", "mazorca", "nopal", "ajolote" } do
            t.esperar(motivos[m]).verdadero()
        end
    end)

    t.probar("acceso a la calle cerrado con letrero y hueco en el suelo de la calle", function()
        local cerrado = false
        for _, x in hijos("AccesoCerrado") do
            cerrado = cerrado or x:GetAttribute("Barrera") == Textos.anden.salidaCerrada
        end
        t.esperar(cerrado).verdadero()
        -- Ninguna losa del suelo cubre el centro de la boca.
        local a, b = est:GetAttribute("BocaA"), est:GetAttribute("BocaB")
        local centro = (a + b) / 2
        for _, s in escena.Suelo14:GetChildren() do
            local rel = s.CFrame:PointToObjectSpace(Vector3.new(centro.X, s.CFrame.Position.Y, centro.Z))
            local dentro = math.abs(rel.X) < s.Size.X / 2 and math.abs(rel.Z) < s.Size.Z / 2
            t.esperar(dentro).falso()
        end
    end)

    t.probar("presupuesto de piezas por bloque (§3.6)", function()
        for _, bloque in escena:GetDescendants() do
            if
                bloque:IsA("Model")
                and (string.match(bloque.Name, "^Via_7") or string.match(bloque.Name, "^Estacion_"))
            then
                local n = 0
                for _, x in bloque:GetDescendants() do
                    if x:IsA("BasePart") then
                        n += 1
                    end
                end
                t.esperar(n <= Config.v.PresupuestoInstanciasPorBloque).verdadero()
            end
        end
    end)
    escena:Destroy()
end
