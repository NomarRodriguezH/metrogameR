-- N3 (Fase 15, criterios 1 y 3): corredor B en Ecatepec generado sin edición manual.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local roblox = mundo.roblox
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local CiudadMallas = mundo.modulo("ReplicatedStorage.Compartido.CiudadMallas")
    local Escena15 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena15")

    local ok, escena =
        pcall(Escena15.generar, ws, { escala = 2, hipotesis = "A", mallas = roblox.Instance.new("Folder") })
    t.probar("el corredor B se genera sin errores", function()
        if not ok then
            error(escena)
        end
        t.esperar(escena:GetAttribute("Linea")).igual("B")
        t.esperar(typeof(escena:GetAttribute("Aparicion"))).igual("Vector3")
    end)
    if not ok then
        return
    end

    t.probar("vía de superficie con portales en ambos extremos", function()
        local portales = 0
        for _, p in escena.Via_B:GetDescendants() do
            if p:GetAttribute("PortalRetorno") then
                portales += 1
            end
        end
        t.esperar(portales).igual(2)
    end)

    t.probar("Múzquiz, Ecatepec y Olímpica como volumen simple gris y verde, provisional", function()
        for _, id in { "LB-17", "LB-18", "LB-19" } do
            local est = escena.Andenes15:FindFirstChild("Estacion_" .. id)
            t.esperar(est ~= nil).verdadero()
            t.esperar(est:GetAttribute("Familia")).igual("b_simple")
            local cubierta, franja = nil, nil
            for _, p in est:GetChildren() do
                if p.Name == "Cubierta" then
                    cubierta = p
                elseif p.Name == "Franja" then
                    franja = p
                end
            end
            t.esperar(cubierta.Color:ToHex():lower()).igual("b1b3b3")
            t.esperar(franja.Color:ToHex():lower()).igual("00843d")
            t.esperar(cubierta:GetAttribute("Provisional")).igual("volumen")
        end
    end)

    t.probar("bloques de vía y estación dentro del presupuesto de piezas", function()
        for _, bloque in escena:GetDescendants() do
            if
                bloque:IsA("Model")
                and (string.match(bloque.Name, "^Via_B") or string.match(bloque.Name, "^Estacion_"))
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

    t.probar("ciudad del corredor LB: presupuestos y bloque más denso (criterio 3)", function()
        local lista, peor = CiudadMallas.presupuestos("LB")
        t.esperar(#lista > 0).verdadero()
        for _, r in lista do
            t.esperar(r.dentro).verdadero()
        end
        t.esperar(peor.triangulos <= Config.v.PresupuestoTriangulosPorBloque).verdadero()
    end)

    t.probar("con las mallas de LB importadas se integra y se quita la avenida gris", function()
        local carpeta = roblox.Instance.new("Folder")
        for _, m in CiudadMallas.mallas("LB") do
            local p = roblox.Instance.new("MeshPart")
            p.Name = m.nombre
            p.Parent = carpeta
        end
        local e = Escena15.generar(ws, { escala = 2, hipotesis = "A", mallas = carpeta })
        t.esperar(e.CiudadMallas:GetAttribute("Estado_LB")).igual("completo")
        t.esperar(e.Suelo15:FindFirstChild("Calzada")).igual(nil)
        e:Destroy()
    end)
    escena:Destroy()
end
