-- N1 (Fase 17 §3.2, criterio 1): cada texto visible del HUD sale de Textos (o de datos: nombres
-- de estación y posiciones del manipulador), ningún script del cliente escribe cadenas sueltas y
-- todo botón mide al menos 44 pt de alto.
return function(t)
    local fs = t.fs
    local mundo = t.Cargador.nuevo(".")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")
    local FichaTren = mundo.modulo("ReplicatedStorage.Compartido.FichaTren")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    -- Todas las pantallas en los cuatro dispositivos.
    local pantallas = {}
    for _, d in t.PantallasHUD.DISPOSITIVOS do
        for _, p in t.PantallasHUD.armar(mundo, d) do
            table.insert(pantallas, p)
        end
    end

    -- Plantillas de Textos como patrones: «{x}» acepta cualquier valor.
    local patrones = {}
    for _, plantilla in Textos.todos() do
        if type(plantilla) == "string" then
            local p = plantilla:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("{%w+}", ".-")
            table.insert(patrones, "^" .. p .. "$")
        end
    end
    local datos = {}
    for _, e in DatosRed.Estaciones do
        datos[e.nombre] = true
    end
    for _, n in FichaTren.POSICIONES do
        datos[n] = true
    end
    local function deTextos(s: string): boolean
        if s == "" or datos[s] then
            return true
        end
        for _, p in patrones do
            if string.find(s, p) then
                return true
            end
        end
        return false
    end

    local function textosDe(gui)
        local salida = {}
        for _, x in gui:GetDescendants() do
            if x:IsA("TextLabel") or x:IsA("TextButton") or x:IsA("TextBox") then
                table.insert(salida, { x = x, texto = x.Text })
                if x:IsA("TextBox") then
                    table.insert(salida, { x = x, texto = x.PlaceholderText })
                end
            end
        end
        return salida
    end

    t.probar("se arman todas las pantallas del HUD", function()
        t.esperar(#pantallas >= 80).verdadero()
        local nombres = {}
        for _, p in pantallas do
            nombres[p.nombre] = true
        end
        for _, n in
            {
                "inicio",
                "como-jugar",
                "creditos",
                "pasajero-hud",
                "pasajero-vista",
                "conductor-cabina",
                "conductor-fu",
                "como-jugar-mando",
                "conductor-pa135",
                "conductor-cbtc",
                "capacitacion-informe",
                "instructor",
                "menu-pruebas",
            }
        do
            t.esperar(nombres[n]).verdadero()
        end
    end)

    t.probar("cada texto visible coincide con Textos", function()
        local malos = {}
        for _, p in pantallas do
            for _, e in textosDe(p.gui) do
                if not deTextos(e.texto) then
                    table.insert(malos, p.nombre .. ": «" .. e.texto .. "»")
                end
            end
        end
        if #malos > 0 then
            error(table.concat(malos, "\n"))
        end
    end)

    t.probar("los créditos traen atribuciones, no afiliación y versión con hash de datos", function()
        local todo = {}
        for _, p in pantallas do
            if p.nombre == "creditos" then
                for _, e in textosDe(p.gui) do
                    table.insert(todo, e.texto)
                end
            end
        end
        local texto = table.concat(todo, "\n")
        for _, buscado in
            {
                "OpenStreetMap",
                "Overture",
                "Microsoft",
                "Google Open Buildings",
                "Copernicus",
                "SGIRPC",
                "ProfileStore",
                Textos.resoluciones.creditosNoAfiliado,
                DatosRed.Meta.hashDatos,
                Config.v.VersionJuego,
            }
        do
            t.esperar(string.find(texto, buscado, 1, true) ~= nil).verdadero()
        end
    end)

    t.probar("todo botón mide al menos 44 pt de alto", function()
        local minimo = Config.v.TamanoToqueMinimo
        local malos = {}
        for _, p in pantallas do
            for _, x in p.gui:GetDescendants() do
                if x:IsA("GuiButton") or x:IsA("TextBox") then
                    local grid = x.Parent and x.Parent:FindFirstChildOfClass("UIGridLayout")
                    local alto
                    if grid then
                        alto = grid.CellSize.Y.Offset
                    elseif x.Size.Y.Scale == 0 then
                        alto = x.Size.Y.Offset
                    else
                        local padre = x.Parent
                        alto = padre.Size.Y.Offset * 1 + x.Size.Y.Offset
                    end
                    if alto < minimo then
                        table.insert(malos, p.nombre .. ": " .. x.Text .. " (" .. alto .. ")")
                    end
                end
            end
        end
        if #malos > 0 then
            error(table.concat(malos, "\n"))
        end
    end)

    t.probar("ningún script del cliente escribe textos visibles sueltos", function()
        local malos = {}
        local function revisar(dir)
            for _, n in fs.readDir(dir) do
                local ruta = dir .. "/" .. n
                if fs.isDir(ruta) then
                    revisar(ruta)
                elseif n:sub(-5) == ".luau" then
                    local i = 0
                    for linea in (fs.readFile(ruta) .. "\n"):gmatch("([^\n]*)\n") do
                        i += 1
                        local suelto = linea:match('Text%s*=%s*"([^"]+)"')
                            or linea:match('SetTitle%([^,]+,%s*"([^"]+)"')
                            or linea:match('Componentes%.etiqueta%([^,]+,%s*"([^"]+)"')
                            or linea:match('Componentes%.boton%([^,]+,%s*"([^"]+)"')
                            or linea:match('Componentes%.aviso%([^,]+,%s*"([^"]+)"')
                        if suelto and not deTextos(suelto) then
                            table.insert(malos, ruta .. ":" .. i .. ": " .. suelto)
                        end
                    end
                end
            end
        end
        revisar("src/client")
        if #malos > 0 then
            error(table.concat(malos, "\n"))
        end
    end)

    t.probar("el sistema de control de la cabina sale de los datos de la línea", function()
        local HUDConductor = mundo.modulo("StarterPlayer.StarterPlayerScripts.Cliente.HUD.HUDConductor")
        t.esperar(HUDConductor.sistema("A")).igual("SACEM")
        t.esperar(HUDConductor.sistema("9")).igual("PA135")
        t.esperar(HUDConductor.sistema("1")).igual("CBTC")
    end)

    t.probar("modo vista del pasajero: queda la siguiente estación y la hora límite", function()
        local HUDPasajero = mundo.modulo("StarterPlayer.StarterPlayerScripts.Cliente.HUD.HUDPasajero")
        local l = HUDPasajero.lineas(
            { MisionEstado = "enCurso", MisionDestino = "X", MisionOrigen = "Y", MisionSiguiente = "Z" },
            30,
            "08:00"
        )
        t.esperar(l.urgente).verdadero()
        for _, p in pantallas do
            if p.nombre == "pasajero-vista" then
                local mision = p.gui:FindFirstChild("HUDMision", true)
                local compacto = p.gui:FindFirstChild("HUDCompacto", true)
                t.esperar(mision.Visible).falso()
                t.esperar(compacto.Visible).verdadero()
            end
        end
    end)
end
