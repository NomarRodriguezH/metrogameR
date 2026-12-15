-- N3: el generador de prueba de la Fase 00 construye su escena fuera del motor.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local ws = mundo.juego:GetService("Workspace")
    mundo.modulo("ServerScriptService.Servidor.Generacion.GeneradorPrueba").generar(ws)
    local escena = ws:FindFirstChild("EscenaPrueba_Fase00")

    t.probar("existe la escena de prueba", function()
        t.esperar(escena ~= nil).verdadero()
    end)
    t.probar("el andén mide 150 m a escala de avatar", function()
        local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
        t.esperar(escena.Anden.Size.X).cerca(150 / Config.v.MetrosPorStud, 0.01)
    end)
    t.probar("hay 3 carros", function()
        local n = 0
        for _, h in escena:GetChildren() do
            if h.Name:sub(1, 5) == "Carro" then
                n += 1
            end
        end
        t.esperar(n).igual(3)
    end)
    t.probar("se serializa como lugar .rbxl", function()
        local datos = t.roblox.serializePlace(mundo.juego)
        t.esperar(#datos > 1000).verdadero()
    end)
end
