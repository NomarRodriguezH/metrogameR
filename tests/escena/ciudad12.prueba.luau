-- N3 (Fase 12 §3.1, §3.2 y §3.7): integración de la ciudad de mallas en la escena, con una
-- importación simulada (MeshParts con los nombres del paquete, en posiciones y tamaños
-- arbitrarios, como las podría dejar el Importador 3D).
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local roblox = mundo.roblox
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local CiudadMallas = mundo.modulo("ReplicatedStorage.Compartido.CiudadMallas")
    local DatosCarriles = mundo.modulo("ReplicatedStorage.Compartido.DatosCarriles")
    local Traza = mundo.modulo("ReplicatedStorage.Compartido.Traza")
    local Escena03 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena03")

    local function importacion(omitir: string?)
        local carpeta = roblox.Instance.new("Folder")
        carpeta.Name = "CiudadImportada"
        local n = 0
        for _, corredor in { "LA", "L9", "horizonte" } do
            local modelo = roblox.Instance.new("Model")
            modelo.Name = corredor
            modelo.Parent = carpeta
            for _, m in CiudadMallas.mallas(corredor) do
                if m.nombre ~= omitir then
                    local p = roblox.Instance.new("MeshPart")
                    p.Name = m.nombre
                    n += 1
                    p.Size = roblox.Vector3.new(1, 2, 3)
                    p.CFrame = roblox.CFrame.new(n, 5, -n)
                    p.CanCollide = true
                    p.Parent = modelo
                end
            end
        end
        return carpeta
    end

    local function edificiosGrises(escena)
        local n = 0
        for _, b in escena.Ciudad:GetChildren() do
            if string.match(b.Name, "^Ciudad") then
                for _, p in b:GetChildren() do
                    if p.Name == "Edificio" then
                        n += 1
                    end
                end
            end
        end
        return n
    end

    local base = Escena03.generar(ws, { escala = 2, hipotesis = "A", mallas = roblox.Instance.new("Folder") })
    local grisesSinMallas = edificiosGrises(base)
    t.probar("sin modelos importados se queda la ciudad de cajas", function()
        t.esperar(base:FindFirstChild("CiudadMallas")).igual(nil)
        t.esperar(grisesSinMallas > 1000).verdadero()
    end)
    base:Destroy()

    local escena = Escena03.generar(ws, { escala = 2, hipotesis = "A", mallas = importacion() })
    local raiz = escena:FindFirstChild("CiudadMallas")
    t.probar("con la importación completa se integran LA, L9 y el horizonte", function()
        t.esperar(raiz ~= nil).verdadero()
        for _, c in { "LA", "L9", "horizonte" } do
            t.esperar(raiz:GetAttribute("Estado_" .. c)).igual("completo")
        end
    end)
    t.probar("cada malla en su centro y tamaño del manifiesto, sin física ni sombra", function()
        local por = {}
        for _, p in raiz:GetDescendants() do
            if p:IsA("BasePart") then
                por[p.Name] = p
            end
        end
        local total = 0
        for _, c in { "LA", "L9", "horizonte" } do
            for _, m in CiudadMallas.mallas(c) do
                local p = por[m.nombre]
                t.esperar(p ~= nil).verdadero()
                t.esperar((p.CFrame.Position - m.centro).Magnitude).cerca(0, 1e-3)
                t.esperar((p.Size - m.tamano).Magnitude).cerca(0, 1e-3)
                t.esperar(p.CanCollide or p.CanQuery or p.CanTouch or p.CastShadow).falso()
                t.esperar(p.Anchored).verdadero()
                t.esperar(p.Color == m.color).verdadero()
                total += 1
            end
        end
        t.esperar(total > 400).verdadero()
    end)
    t.probar("bloques con streaming atómico y horizonte persistente", function()
        t.esperar(raiz.Horizonte.ModelStreamingMode == roblox.Enum.ModelStreamingMode.Persistent).verdadero()
        local bloques = 0
        for _, b in raiz.Corredor_LA:GetChildren() do
            bloques += 1
            t.esperar(string.match(b.Name, "^Mallas_LA%-") ~= nil).verdadero()
            t.esperar(b.ModelStreamingMode == roblox.Enum.ModelStreamingMode.Atomic).verdadero()
        end
        t.esperar(bloques).igual(#CiudadMallas.bloques("LA"))
    end)
    t.probar("las cajas grises bajo la ciudad de mallas se retiran y las demás se quedan", function()
        local quedan = edificiosGrises(escena)
        t.esperar(quedan < grisesSinMallas).verdadero()
        t.esperar(raiz:GetAttribute("CajasRetiradas") > 0).verdadero()
        local bloques = {}
        for _, c in CiudadMallas.CORREDORES do
            for _, b in CiudadMallas.bloques(c) do
                table.insert(bloques, b)
            end
        end
        for _, b in escena.Ciudad:GetChildren() do
            for _, p in b:GetChildren() do
                if p.Name == "Edificio" or p.Name == "Calzada" then
                    t.esperar(CiudadMallas.cubre(bloques, p.CFrame.Position, 8)).falso()
                end
            end
        end
    end)
    escena:Destroy()

    t.probar("con una malla faltante el corredor no se integra (sin huecos)", function()
        local faltante = CiudadMallas.mallas("LA")[1].nombre
        local e = Escena03.generar(ws, { escala = 2, hipotesis = "A", mallas = importacion(faltante) })
        t.esperar(e.CiudadMallas:GetAttribute("Estado_LA")).igual("incompleto")
        t.esperar(e.CiudadMallas:GetAttribute("Estado_L9")).igual("completo")
        t.esperar(e.CiudadMallas:FindFirstChild("Corredor_LA")).igual(nil)
        e:Destroy()
    end)

    t.probar("con otra hipótesis las mallas no aplican", function()
        t.esperar(CiudadMallas.aplica(2, "B")).falso()
        t.esperar(CiudadMallas.aplica(2.5, "A")).falso()
        t.esperar(CiudadMallas.aplica(2, "A")).verdadero()
        local e = Escena03.generar(ws, { escala = 2, hipotesis = "B", mallas = importacion() })
        t.esperar(e:FindFirstChild("CiudadMallas")).igual(nil)
        e:Destroy()
    end)

    t.probar("presupuestos por bloque (§3.7) y bloque más denso", function()
        for _, c in { "LA", "L9", "horizonte" } do
            local lista, peor = CiudadMallas.presupuestos(c)
            t.esperar(#lista > 0).verdadero()
            for _, r in lista do
                t.esperar(r.dentro).verdadero()
            end
            t.esperar(peor.triangulos <= Config.v.PresupuestoTriangulosPorBloque).verdadero()
        end
    end)

    -- Las mallas se calcularon en Python con la traza SGIRPC sin suavizar; el juego usa Traza.
    -- Los paraderos van a 26 m de la vía de referencia: medidos contra la traza del juego deben
    -- quedar a 26 m ± 6 m (lo que mueve el suavizado más la mitad de un carril).
    t.probar("las mallas quedan alineadas con la vía del juego (paraderos a 26 m)", function()
        local mps = Config.v.MetrosPorStud
        for corredor, linea in { LA = "A", L9 = "9" } do
            local tr = Traza.nuevo(linea, 2)
            local largo = tr:longitud()
            for _, p in DatosCarriles[corredor].Paraderos do
                local q = roblox.Vector3.new(p[1], 0, p[3])
                local minimo = math.huge
                local d = 0
                while d <= largo do
                    local v = tr:posicion(d, 0)
                    minimo = math.min(minimo, (roblox.Vector3.new(v.X, 0, v.Z) - q).Magnitude)
                    d += 2
                end
                t.esperar(minimo * mps).cerca(26, 6)
            end
        end
    end)
end
