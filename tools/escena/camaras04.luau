--!nocheck
-- Fase 04 criterio 2: un tren detenido en cada estación de la rebanada con las puertas abiertas
-- del lado del andén (según GrafoVia), y una cámara por estación desde el andén.
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local ModeloTren = mundo.modulo("ReplicatedStorage.Compartido.ModeloTren")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local F = Config.v.EscalaCandidataActiva
    local grafo = GrafoVia.nuevo(F)
    local casos = {
        { "LA-01", "A-llega1", 1 },
        { "LA-02", "A-ida", 1 },
        { "LA-03", "A-vuelta", 1 },
        { "L9-01", "9-vuelta", 1 },
    }
    local camaras = {}
    local resumen = {}
    for i, c in casos do
        local estacion, nombre, ip = c[1], c[2], c[3]
        local a = grafo:arista(nombre)
        local p = a.paradas[ip]
        local tren = ModeloTren.nuevo("Tren_" .. i)
        local marcos = grafo:marcos(a.id, p.s)
        ModeloTren.colocar(tren, marcos, if p.izquierda then 1 else 0, if p.derecha then 1 else 0)
        tren.modelo:SetAttribute("Estacion", estacion)
        tren.modelo:SetAttribute("PuertasIzquierda", p.izquierda)
        tren.modelo:SetAttribute("PuertasDerecha", p.derecha)
        tren.modelo.Parent = escena
        -- Cámara: en el andén del lado que abre, mirando las puertas del carro 4.
        local lado = if p.derecha then 1 else -1
        local carro = marcos[4]
        local ojo = carro
            * roblox.CFrame.new(
                lado * (Config.v.AnchoCarroMetros / 2 + 1.3) / mps,
                (Config.v.AlturaPisoCarroMetros + 1.6) / mps,
                9 / mps
            )
        local mira = carro
            * roblox.CFrame.new(lado * 0.5 / mps, (Config.v.AlturaPisoCarroMetros + 1.1) / mps, -3 / mps)
        table.insert(camaras, {
            nombre = "fase04-" .. string.lower(estacion) .. "-puertas",
            posicion = { ojo.Position.X, ojo.Position.Y, ojo.Position.Z },
            mira = { mira.Position.X, mira.Position.Y, mira.Position.Z },
            fov = 70,
            suelo = 0,
        })
        table.insert(
            resumen,
            string.format(
                "%s: %s%s",
                estacion,
                p.izquierda and "izquierda " or "",
                p.derecha and "derecha" or ""
            )
        )
    end
    print("Puertas abiertas por estación: " .. table.concat(resumen, " · "))
    return camaras
end
