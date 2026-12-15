--!nocheck
-- Fase 08 (N4): andenes en hora pico con los NPC que espera la simulación (servicio de la Fase 05
-- y NPC.luau corridos 15 minutos desde las 7:30), en las posiciones que calcula el cliente.
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
    local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
    local Reloj = mundo.modulo("ReplicatedStorage.Compartido.Reloj")
    local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
    local NPC = mundo.modulo("ReplicatedStorage.Compartido.NPC")
    local PoseNPC = mundo.modulo("ReplicatedStorage.Compartido.PoseNPC")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A"), ["9"] = Horario.perfil(grafo, "9") }
    local motor = MotorTrenes.nuevo(grafo)
    local function horaEn(x)
        return (7.5 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
    end
    local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
    servicio:poblar("A")
    servicio:poblar("9")
    local sim = NPC.nuevo(motor, 2026)
    local acum = 0
    for _ = 1, 6000 do
        local ev = motor:paso(0.1)
        local franja = Reloj.franjaDeHora(horaEn(motor.t))
        sim:eventos(ev, franja, motor.t)
        acum += 0.1
        if acum >= 0.25 then
            acum = 0
            sim:paso(0.25, motor.t, franja, {})
        end
    end
    local andenes = escena.Andenes
    local carpeta = roblox.Instance.new("Model")
    carpeta.Name = "NPCInstantanea"
    local n = 0
    for _, x in sim.npc do
        if x.estado == "esperando" then
            local b = andenes:FindFirstChild("Estacion_" .. x.estacion)
            local cf = b and PoseNPC.puntoEspera(x.id, x.sentido == "vuelta", b)
            if cf then
                PoseNPC.armar(carpeta, x.id, cf)
                n += 1
            end
        end
    end
    carpeta.Parent = escena
    print(string.format("NPC esperando dibujados: %d (%d en la simulación)", n, sim:cuantos()))
    local camaras = {}
    for _, id in { "LA-01", "LA-02", "L9-01" } do
        local b = andenes["Estacion_" .. id]
        local centro = b:GetAttribute("Centro")
        local t
        for _, x in b:GetChildren() do
            if x.Name == "Anden" then
                t = x.CFrame.LookVector
                break
            end
        end
        local ojo = centro
            - t * (28 / mps)
            + Vector3.new(0, 3.4 / mps, 0)
            + Vector3.new(-t.Z, 0, t.X) * (1.6 / mps)
        local mira = centro + t * (6 / mps) + Vector3.new(0, -0.5 / mps, 0)
        table.insert(camaras, {
            nombre = "fase08-" .. string.lower(id) .. "-pico",
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = 75,
            suelo = 0,
        })
    end
    return camaras
end
