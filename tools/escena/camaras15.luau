--!nocheck
-- Fase 15 (N3/N4): corredor B en Ecatepec. Vistas de las tres estaciones en volumen simple y de la
-- vía sobre la Av. Central (sin las mallas de ciudad, que se importan en Studio).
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
            nombre = "fase15-" .. nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 70,
            suelo = 0,
        })
    end
    for _, id in { "LB-17", "LB-18", "LB-19" } do
        local b = escena.Andenes15["Estacion_" .. id]
        local centro = b:GetAttribute("Centro")
        local tv, derecha
        for _, x in b:GetChildren() do
            if x.Name == "Anden" then
                tv = x.CFrame.LookVector
                derecha = x.CFrame.RightVector
                break
            end
        end
        local ojo = Vector3.new(centro.X, m(14), centro.Z) + derecha * m(45) - tv * m(70)
        camara(string.lower(id), ojo, centro + Vector3.new(0, m(2), 0), 65)
    end
    return camaras
end
