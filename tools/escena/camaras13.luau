--!nocheck
-- Fase 13 (N3/N4): Jamaica Línea 4. Coloca el tren de paso detenido en el andén con las puertas
-- abiertas (estado de TrenPaso) y define las vistas: andén, vestíbulo bajo el viaducto, viaducto
-- desde Congreso de la Unión y la correspondencia cerrada.
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local ModeloTren = mundo.modulo("ReplicatedStorage.Compartido.ModeloTren")
    local TrenPaso = mundo.modulo("ReplicatedStorage.Compartido.TrenPaso")
    local GeometriaRebanada = mundo.modulo("ReplicatedStorage.Compartido.GeometriaRebanada")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local function m(x)
        return x / mps
    end

    -- Tren detenido (primer instante con las puertas abiertas del todo).
    local e = TrenPaso.ESCENA
    local geo = GeometriaRebanada.tramoCorto(2, e.linea, e.estacion, e.mitadMetros, e.carros)
    local plan = TrenPaso.plan(geo, e.linea, e.estacion, e.carros)
    local estado
    local t = 0
    while t < plan.periodo do
        estado = TrenPaso.estado(plan, t)
        if estado.fase == "parado" and estado.apertura >= 1 then
            break
        end
        t += 0.25
    end
    local tren = ModeloTren.nuevo("TrenPasoL4", e.carros)
    for _, p in tren.partes do
        if p.Color == roblox.Color3.fromRGB(120, 60, 120) then
            p.Color = roblox.Color3.fromHex("6BBBAE")
        end
    end
    ModeloTren.colocar(tren, TrenPaso.marcos(plan, estado), 0, estado.apertura)
    tren.modelo.Parent = escena

    local camaras = {}
    local function camara(nombre, ojo, mira, fov)
        table.insert(camaras, {
            nombre = "fase13-" .. nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 75,
            suelo = 0,
        })
    end
    local b = escena.Andenes13["Estacion_L4-02"]
    local centro = b:GetAttribute("Centro")
    local tv, derecha
    local andenes = {}
    for _, x in b:GetChildren() do
        if x.Name == "Anden" then
            tv = x.CFrame.LookVector
            derecha = x.CFrame.RightVector
            table.insert(andenes, x)
        end
    end
    table.sort(andenes, function(a, c)
        return derecha:Dot(a.CFrame.Position - centro) < derecha:Dot(c.CFrame.Position - centro)
    end)
    local piso = andenes[1].CFrame.Position.Y + andenes[1].Size.Y / 2
    -- Andén poniente (izquierdo) desde un extremo, con el tren a la vista.
    local lat = andenes[1].CFrame.Position - centro
    lat = Vector3.new(lat.X, 0, lat.Z)
    local ojo = Vector3.new(centro.X, piso, centro.Z) + lat - tv * m(50) + Vector3.new(0, m(1.6), 0)
    camara("anden", ojo, ojo + tv * m(40) + derecha * m(4), 80)
    -- Desde el andén hacia la ciudad, por encima de los paneles bajos.
    camara("anden-ciudad", ojo + tv * m(30), ojo + tv * m(30) - derecha * m(60) + Vector3.new(0, m(1), 0), 70)
    -- Vestíbulo bajo el viaducto: torniquetes, escaleras y la correspondencia cerrada.
    local vest = b:GetAttribute("Vestibulo")
    camara(
        "vestibulo",
        vest + tv * m(10) + derecha * m(6) + Vector3.new(0, m(1.7), 0),
        vest - derecha * m(6) + Vector3.new(0, m(1.8), 0),
        85
    )
    -- Viaducto desde Congreso de la Unión (a nivel de calle, al costado).
    local calle = Vector3.new(centro.X, m(1.7), centro.Z) + derecha * m(45) - tv * m(60)
    camara("viaducto", calle, Vector3.new(centro.X, m(9), centro.Z), 70)
    return camaras
end
