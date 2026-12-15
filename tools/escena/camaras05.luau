--!nocheck
-- Fase 05 criterio 5 (N4): ciclo de luz. La misma vista desde el andén de Agrícola Oriental con el
-- cielo, el ambiente, el brillo y el sol de cada franja (PreajustesAtmosfera); las luminarias
-- de las estaciones van encendidas (de día el cliente las apaga).
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Geo = mundo.modulo("ReplicatedStorage.Compartido.GeometriaRebanada")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local geo = Geo.nuevo(Config.v.EscalaCandidataActiva)
    local tr = geo.trazas.A
    local info = tr:estacion("LA-02")
    local ojo = tr:posicionLateral(info.d - 60 / mps, 0)
        + Vector3.new(0, (Config.v.AlturaPisoCarroMetros + 1.6) / mps, 0)
    local mira = tr:posicionLateral(info.d + 30 / mps, 40) + Vector3.new(0, 8 / mps, 0)
    for _, x in escena:GetDescendants() do
        if x.Name == "Luminaria" then
            x.Material = roblox.Enum.Material.Neon
            x.Color = roblox.Color3.fromRGB(255, 240, 215)
        end
    end
    -- Hora representativa de cada franja y elevación del sol (grados).
    local franjas = {
        { "apertura", 6.0, 8 },
        { "pico_manana", 8.0, 30 },
        { "valle", 13.0, 70 },
        { "pico_tarde", 18.5, 10 },
        { "noche", 22.0, -20 },
    }
    local camaras = {}
    for _, f in franjas do
        local p = Config.v.PreajustesAtmosfera[f[1]]
        local elev = math.rad(f[3])
        local azimut = math.rad((f[2] - 12) * 15)
        local sol = {
            math.sin(azimut) * math.cos(elev) * 1000,
            math.sin(elev) * 1000,
            -math.cos(azimut) * math.cos(elev) * 300,
        }
        table.insert(camaras, {
            nombre = "fase05-luz-" .. f[1],
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = 75,
            suelo = 0,
            cielo = p.color,
            ambiente = p.ambiente,
            brillo = math.max(p.brillo / 2.4, 0.15),
            sol = sol,
            colorSol = if f[3] < 15 then "#ffb27a" else "#ffffff",
            niebla = 400 + 1600 / p.bruma,
        })
    end
    return camaras
end
