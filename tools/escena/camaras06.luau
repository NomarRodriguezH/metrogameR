--!nocheck
-- Fase 06 criterio 2 (N4): vistas de cada estación construida desde el ADN, más el vestíbulo y el
-- pasillo de Pantitlán. Las luminarias se dejan apagadas (luz de día).
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local function m(x)
        return x / mps
    end
    local camaras = {}
    local function camara(nombre, ojo, mira, fov)
        table.insert(camaras, {
            nombre = "fase06-" .. nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 75,
            suelo = 0,
        })
    end
    local andenes = escena.Andenes
    local function marco(id)
        local b = andenes["Estacion_" .. id]
        local centro = b:GetAttribute("Centro")
        local t, derecha
        for _, x in b:GetChildren() do
            if x.Name == "Anden" then
                t = x.CFrame.LookVector
                derecha = x.CFrame.RightVector
                break
            end
        end
        return b, centro, t, derecha
    end
    -- Andenes: desde un extremo, a la altura de los ojos, mirando a lo largo y un poco al costado.
    for _, c in { { "LA-01", 0.15 }, { "LA-02", 0.35 }, { "LA-03", 0.1 }, { "L9-01", 0.3 } } do
        local _, centro, t, derecha = marco(c[1])
        local ojo = centro - t * m(55) + Vector3.new(0, m(1.6), 0)
        local mira = centro + t * m(20) + derecha * m(c[2] * 40) + Vector3.new(0, m(2.2), 0)
        camara(string.lower(c[1]) .. "-anden", ojo, mira, 80)
    end
    -- Vestíbulo de Pantitlán A: torniquetes, taquilla y mapa.
    local b = andenes["Estacion_LA-01"]
    local vest = b:GetAttribute("Vestibulo")
    local _, _, t, derecha = marco("LA-01")
    local ojo = vest + t * m(8) + derecha * m(4) + Vector3.new(0, m(1.7), 0)
    camara("la-01-vestibulo", ojo, vest - derecha * m(8) + Vector3.new(0, m(1.8), 0), 85)
    -- Pasillo A–9 con la franja café.
    local pasillo = escena["Pasillo_LA-01_L9-01"]
    local pisos = {}
    for _, x in pasillo:GetChildren() do
        if x.Name == "Piso" then
            table.insert(pisos, x)
        end
    end
    local p = pisos[2] or pisos[1]
    local a = p.CFrame.Position - p.CFrame.LookVector * (p.Size.Z / 2 - m(2)) + Vector3.new(0, m(1.9), 0)
    camara("pasillo", a, a + p.CFrame.LookVector * m(20) - Vector3.new(0, m(0.6), 0), 80)
    for _, x in escena:GetDescendants() do
        if x.Name == "Luminaria" then
            x.Material = roblox.Enum.Material.SmoothPlastic
        end
    end
    return camaras
end
