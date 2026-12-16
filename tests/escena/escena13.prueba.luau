-- N3 (Fase 13, criterios 1 y 4): escena de Jamaica Línea 4 generada desde el ADN.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local Escena13 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena13")

    local ok, escena = pcall(Escena13.generar, ws, { escala = 2, hipotesis = "A" })
    t.probar("la escena de Jamaica se genera sin errores", function()
        if not ok then
            error(escena)
        end
        t.esperar(escena:GetAttribute("Linea")).igual("4")
        t.esperar(typeof(escena:GetAttribute("Aparicion"))).igual("Vector3")
    end)
    if not ok then
        return
    end
    local est = escena.Andenes13["Estacion_L4-02"]

    local function contar(raiz, nombre)
        local n = 0
        for _, x in raiz:GetDescendants() do
            if x.Name == nombre then
                n += 1
            end
        end
        return n
    end

    t.probar("viaducto de la Línea 4 con un portal en cada sentido", function()
        local via = escena:FindFirstChild("Via_4")
        t.esperar(via ~= nil).verdadero()
        local portales = 0
        for _, p in via:GetDescendants() do
            if p:GetAttribute("PortalRetorno") then
                portales += 1
            end
        end
        t.esperar(portales).igual(2)
        t.esperar(contar(via, "FondoPortal")).igual(2)
    end)

    t.probar("estación desde el ADN: familia L4 elevada, andenes laterales y sus rasgos", function()
        t.esperar(est:GetAttribute("Familia")).igual("cuatro_elevada")
        local andenes = 0
        for _, p in est:GetChildren() do
            if p.Name == "Anden" then
                andenes += 1
            end
        end
        t.esperar(andenes).igual(2)
        t.esperar(contar(est, "PanelBajo")).igual(2)
        for _, p in est:GetChildren() do
            if p.Name == "PanelBajo" then
                t.esperar(p.Color:ToHex():lower()).igual("d96c1e")
            end
        end
        t.esperar(contar(est, "Lucernario") >= 2).verdadero()
        t.esperar(contar(est, "EscaleraElectrica") >= 2).verdadero()
        t.esperar(contar(est, "Torniquete") > 0).verdadero()
        t.esperar(contar(est, "LetreroNombre") > 0).verdadero()
    end)

    t.probar("correspondencia a la Línea 9 señalizada y cerrada", function()
        local cerrada = false
        for _, p in est:GetDescendants() do
            if p.Name == "AccesoCerrado" and p:GetAttribute("Correspondencia") == "L9-06" then
                cerrada = p:GetAttribute("Barrera") == Textos.anden.accesoCerrado
            end
        end
        t.esperar(cerrada).verdadero()
        t.esperar(contar(est, "Correspondencia") > 0).verdadero()
    end)

    t.probar("provisionales rotulados (H-03): tipo de andén, paleta y cubierta de familia", function()
        local campos = {}
        for _, x in est:GetDescendants() do
            local c = x:GetAttribute("Provisional")
            if c then
                campos[c] = true
            end
        end
        t.esperar(campos.paleta).verdadero()
        t.esperar(campos.cubierta).verdadero()
        t.esperar(campos.tipo_anden).verdadero()
    end)

    t.probar("presupuesto de piezas por bloque (§3.6)", function()
        for _, bloque in escena:GetDescendants() do
            if
                bloque:IsA("Model")
                and (string.match(bloque.Name, "^Via_4") or string.match(bloque.Name, "^Estacion_"))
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

    t.probar("con las mallas de JAM importadas: mercado, flores y calles reales; sin avenida gris", function()
        local CiudadMallas = mundo.modulo("ReplicatedStorage.Compartido.CiudadMallas")
        local roblox = mundo.roblox
        local carpeta = roblox.Instance.new("Folder")
        for _, m in CiudadMallas.mallas("JAM") do
            local p = roblox.Instance.new("MeshPart")
            p.Name = m.nombre
            p.Parent = carpeta
        end
        local e = Escena13.generar(ws, { escala = 2, hipotesis = "A", mallas = carpeta })
        t.esperar(e.CiudadMallas:GetAttribute("Estado_JAM")).igual("completo")
        t.esperar(e.CiudadMallas:FindFirstChild("Horizonte")).igual(nil) -- el horizonte lo pone la Escena03
        local materiales = {}
        for _, x in e.CiudadMallas:GetDescendants() do
            local mat = x:GetAttribute("Material")
            if mat then
                materiales[string.match(mat, "^[a-z]+")] = true
            end
        end
        t.esperar(materiales.mercado).verdadero()
        t.esperar(materiales.flores).verdadero()
        t.esperar(materiales.escultura).verdadero()
        t.esperar(e.Suelo13:FindFirstChild("Calzada")).igual(nil)
        e:Destroy()
    end)
end
