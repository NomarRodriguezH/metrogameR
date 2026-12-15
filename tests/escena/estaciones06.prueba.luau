-- N3: estaciones de la Fase 06 generadas desde el ADN (criterios 1 y 7).
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local ws = mundo.juego:GetService("Workspace")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")
    local Escena03 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena03")
    local escena =
        Escena03.generar(ws, { escala = Config.v.EscalaCandidataActiva, hipotesis = "A", ciudad = false })
    local andenes = escena.Andenes

    local function partes(est)
        local r, n = {}, 0
        for _, x in andenes["Estacion_" .. est]:GetDescendants() do
            if x:IsA("BasePart") then
                n += 1
                r[x.Name] = r[x.Name] or {}
                table.insert(r[x.Name], x)
            end
        end
        return r, n
    end
    local function hex(c)
        return string.format(
            "#%02X%02X%02X",
            math.floor(c.R * 255 + 0.5),
            math.floor(c.G * 255 + 0.5),
            math.floor(c.B * 255 + 0.5)
        )
    end

    t.probar("las 4 estaciones salen de su familia de ADN", function()
        for _, id in { "LA-01", "LA-02", "LA-03", "L9-01" } do
            t.esperar(andenes["Estacion_" .. id]:GetAttribute("Familia"))
                .igual(DatosRed.Estaciones[id].adn.familia)
        end
    end)

    t.probar("presupuesto por estación: instancias y triángulos (≈ 12 por caja)", function()
        for _, id in { "LA-01", "LA-02", "LA-03", "L9-01" } do
            local _, n = partes(id)
            t.esperar(n <= Config.v.PresupuestoInstanciasPorBloque).verdadero()
            t.esperar(n * 12 <= Config.v.PresupuestoTriangulosPorBloque).verdadero()
        end
    end)

    t.probar(
        "Agrícola Oriental y Canal de San Juan: bóveda, triadas rojas, cerámica y vista híbrida",
        function()
            for _, id in { "LA-02", "LA-03" } do
                local p = partes(id)
                t.esperar(#(p.Boveda or {}) >= 5).verdadero()
                t.esperar(hex(p.Columna[1].Color)).igual(DatosRed.Estaciones[id].adn.paleta.columna)
                t.esperar(#p.Columna % 3).igual(0)
                t.esperar(hex(p.MuroBajo[1].Color)).igual(DatosRed.Estaciones[id].adn.paleta.ceramica)
                t.esperar(hex(p.Pasarela[1].Color)).igual(DatosRed.Estaciones[id].adn.paleta.puente)
                t.esperar(#p.Barrera >= 2).verdadero()
                local conos = andenes["Estacion_" .. id]:GetAttribute("ConosVista")
                t.esperar(#string.split(conos, ";")).igual(2)
                t.esperar(p.Provisional).igual(nil)
            end
            -- Se distinguen por el ícono: espigas y canoa.
            local p2, p3 = partes("LA-02"), partes("LA-03")
            t.esperar(#p2.Trazo ~= #p3.Trazo).verdadero()
        end
    )

    t.probar(
        "Pantitlán A: lucernario, puente central, escaleras piramidales, torniquetes, mapa y accesos cerrados",
        function()
            local p = partes("LA-01")
            t.esperar(#p.Lucernario).igual(1)
            t.esperar(#p.PuenteCentral).igual(1)
            t.esperar(#p.EscaleraPiramidal).igual(4)
            t.esperar(#p.Torniquete >= 5).verdadero()
            t.esperar(#p.MapaRebanada).igual(1)
            t.esperar(#p.AccesoCerrado).igual(2)
            t.esperar(#p.EscaleraElectrica).igual(2)
            for _, acc in p.AccesoCerrado do
                t.esperar(acc:GetAttribute("Barrera")).igual("Acceso fuera de la rebanada de prueba")
            end
            -- Provisionales de familia (H-03) con rótulo oculto.
            local campos = {}
            for _, x in andenes["Estacion_LA-01"]:GetDescendants() do
                if x:IsA("BasePart") and x:GetAttribute("Provisional") then
                    campos[x:GetAttribute("Provisional")] = true
                    t.esperar(x:FindFirstChild("RotuloProvisional").Enabled).falso()
                end
            end
            t.esperar(campos["paleta.muro"] and campos["columnas"] and campos["paleta.piso"]).verdadero()
        end
    )

    t.probar(
        "Pantitlán 9: plafón perforado, damero, correspondencia A·5·1, placas y Dirección Tacubaya",
        function()
            local p = partes("L9-01")
            t.esperar(#p.Plafon).igual(1)
            t.esperar(p.Plafon[1]:GetAttribute("Perforado")).verdadero()
            local colores = {}
            for _, l in p.Loseta do
                colores[hex(l.Color)] = true
            end
            t.esperar(
                colores[DatosRed.Estaciones["L9-01"].adn.paleta.piso_a]
                    and colores[DatosRed.Estaciones["L9-01"].adn.paleta.piso_b]
            ).verdadero()
            t.esperar(#p.FranjaCorrespondencia).igual(6)
            t.esperar(#p.PanelArte).igual(2)
            for _, l in p.LetreroDireccion do
                t.esperar(l.Texto.TextLabel.Text).igual("Dirección Tacubaya")
            end
        end
    )

    t.probar(
        "letreros de nombre en BuilderSansBold, escaleras eléctricas y franja de la Línea 9",
        function()
            for _, id in { "LA-01", "LA-02", "LA-03", "L9-01" } do
                local p = partes(id)
                t.esperar(#p.LetreroNombre >= 10).verdadero()
                local etiqueta = p.LetreroNombre[1].Texto.TextLabel
                t.esperar(etiqueta.Text).igual(DatosRed.Estaciones[id].nombre)
                t.esperar(string.find(etiqueta.FontFace.Family, "BuilderSans", 1, true) ~= nil).verdadero()
            end
            for _, e in partes("L9-01").EscaleraElectrica do
                t.esperar(typeof(e:GetAttribute("Direccion"))).igual("Vector3")
                t.esperar(e:GetAttribute("Direccion").Y > 0).verdadero()
            end
            local franja = 0
            for _, x in escena["Pasillo_LA-01_L9-01"]:GetChildren() do
                if x.Name == "FranjaLinea9" then
                    franja += 1
                end
            end
            t.esperar(franja >= 5).verdadero()
        end
    )
    escena:Destroy()
end
