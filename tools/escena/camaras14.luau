--!nocheck
-- Fase 14 (N3/N4): Auditorio Línea 7. Coloca el tren de paso detenido con las puertas abiertas y
-- define las vistas: boca del acceso en Reforma, pasillo de vitrales, vestíbulo profundo, andén con
-- el techo de vigas y el mural, y la ventana del muro central hacia el otro sentido.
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

    local e = TrenPaso.ESCENAS.L7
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
    local tren = ModeloTren.nuevo("TrenPasoL7", e.carros)
    for _, p in tren.partes do
        if p.Color == roblox.Color3.fromRGB(120, 60, 120) then
            p.Color = roblox.Color3.fromHex(e.frente)
        elseif p.Color == roblox.Color3.fromRGB(165, 168, 172) then
            p.Color = roblox.Color3.fromHex(e.carroceria)
        end
    end
    ModeloTren.colocar(tren, TrenPaso.marcos(plan, estado), 0, estado.apertura)
    tren.modelo.Parent = escena

    local camaras = {}
    local function camara(nombre, ojo, mira, fov)
        table.insert(camaras, {
            nombre = "fase14-" .. nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 75,
            suelo = -1000,
        })
    end
    local b = escena.Andenes14["Estacion_L7-08"]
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
    local function ojoAnden(k, a)
        local p = andenes[k]
        local base = p.CFrame.Position + Vector3.new(0, p.Size.Y / 2 + m(1.6), 0)
        return base + tv * m(a)
    end
    -- Andén con el tren, el techo de vigas y el mural (andén derecho, mirando a −t).
    local ojo = ojoAnden(2, 45)
    camara("anden", ojo, ojo - tv * m(40) - derecha * m(3) + Vector3.new(0, m(0.8), 0), 80)
    -- Ventana del muro central desde el andén izquierdo, hacia el otro sentido.
    local o2 = ojoAnden(1, 10)
    camara("ventanas", o2, o2 + derecha * m(8) - tv * m(3), 70)
    -- Vestíbulo profundo con los torniquetes.
    local vest = b:GetAttribute("Vestibulo")
    camara(
        "vestibulo",
        vest + tv * m(6) + Vector3.new(0, m(1.7), 0),
        vest - tv * m(12) + Vector3.new(0, m(1.5), 0),
        80
    )
    -- Pasillo de vitrales.
    local pv = vest - tv * m(22) + Vector3.new(0, m(1.7), 0)
    camara("vitrales", pv, pv - tv * m(20) + derecha * m(1.5), 75)
    -- Boca del acceso en Reforma, mirando hacia abajo por las escaleras.
    local calle = b:GetAttribute("Calle")
    local oc = calle + Vector3.new(0, m(1.7), 0)
    camara("acceso", oc, oc + tv * m(16) - Vector3.new(0, m(7), 0), 75)
    return camaras
end
