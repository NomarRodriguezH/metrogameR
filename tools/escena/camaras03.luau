--!nocheck
-- Fase 03: agrega a la escena exportada un tren detenido a la salida del túnel y una instantánea
-- del tráfico (t = 30 s), y calcula las cuatro cámaras de §3.9 desde la traza de cada escala.
return function(mundo, escena, F, hip)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local Geo = mundo.modulo("ReplicatedStorage.Compartido.GeometriaRebanada")
    local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.CinematicaSimple")
    local ModeloTren = mundo.modulo("ReplicatedStorage.Compartido.ModeloTren")
    local MapeoCiudad = mundo.modulo("ReplicatedStorage.Compartido.MapeoCiudad")
    local Trafico = mundo.modulo("ReplicatedStorage.Compartido.Trafico")
    local roblox = require("@lune/roblox")
    local Vector3 = roblox.Vector3
    local CFrame = roblox.CFrame
    local Instance = roblox.Instance

    local mps = Config.v.MetrosPorStud
    local function m(x)
        return x / mps
    end
    local geo = Geo.nuevo(F)
    local tr = geo.trazas.A
    local sl = geo.rangos.A.sentido
    local etiqueta = string.format("fase03-F%s-%s", tostring(F), hip)
    local camaras = {}
    local function camara(nombre, pos, mira, fov)
        table.insert(camaras, {
            nombre = etiqueta .. "-" .. nombre,
            posicion = { pos.X, pos.Y, pos.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 70,
            suelo = 0,
        })
    end

    -- 1. Cabina al salir del túnel: primer punto en superficie después del portal del túnel.
    local dSalida = nil
    for _, p in escena.Via_A:GetDescendants() do
        if p.Name == "PortalTunel" then
            local d = p:GetAttribute("DistanciaStuds")
            if dSalida == nil or d * sl > dSalida * sl then
                dSalida = d
            end
        end
    end
    assert(dSalida, "camaras03: no hay PortalTunel en la Línea A")
    -- Primer punto a nivel de calle después del portal, más 25 m.
    local dSuperficie = dSalida
    while tr:posicion(dSuperficie, 0).Y * mps < -0.05 do
        dSuperficie += sl * m(2)
    end
    local dCabeza = dSuperficie + sl * m(25)
    local estado = { d = dCabeza - sl * (geo.ruta.largoTren / 2), via = 1, cruce = false }
    local tren = ModeloTren.nuevo("Tren_A1")
    ModeloTren.colocar(tren, Cinematica.marcos(geo.ruta, estado))
    tren.modelo.Parent = escena
    local lat = tr:lateralVia(dCabeza, 1)
    local ojo = tr:posicionLateral(dCabeza - sl * m(1.2), lat)
        + Vector3.new(0, m(Config.v.AlturaPisoCarroMetros + 1.7), 0)
    local adelante = tr:posicionLateral(dCabeza + sl * m(150), tr:lateralVia(dCabeza + sl * m(150), 1))
        + Vector3.new(0, m(2.5), 0)
    camara("cabina-salida-tunel", ojo, adelante, 75)

    local function enAnden(linea, id, lateral, alto)
        local t2 = geo.trazas[linea]
        local info = t2:estacion(id)
        return t2:posicionLateral(info.d, lateral) + Vector3.new(
            0,
            m(Config.v.AlturaPisoCarroMetros + (alto or 1.6)),
            0
        ),
            info,
            t2
    end

    -- 2. Andén de Agrícola Oriental mirando a Zaragoza (a la derecha del sentido creciente).
    do
        local ojo2, info, t2 = enAnden("A", "LA-02", 0)
        local mira = t2:posicionLateral(info.d + sl * m(20), 45) + Vector3.new(0, m(4), 0)
        camara("anden-agricola-zaragoza", ojo2, mira, 80)
    end

    -- 3. Andén de Canal de San Juan con el puente del Periférico.
    local mapeo = MapeoCiudad.nuevo(F, hip, geo.trazas)
    local vialidades = mapeo:vialidades()
    do
        local ojo3 = enAnden("A", "LA-03", 0)
        local mejor, dist = nil, math.huge
        for _, v in vialidades do
            if v.puente then
                local p = v.puntos[math.ceil(#v.puntos / 2)]
                local d = (p - ojo3).Magnitude
                if d < dist then
                    mejor, dist = p, d
                end
            end
        end
        assert(mejor, "camaras03: no hay puente cerca de Canal de San Juan")
        camara("anden-canal-periferico", ojo3, mejor + Vector3.new(0, m(2), 0), 75)
    end

    -- 4. Andén de Pantitlán L9 mirando al oriente.
    do
        local libre = Config.v.AnchoCarroMetros / 2
            + Config.v.HolguraAndenMetros
            + Config.v.AnchoAndenMetros / 2
        local ojo4 = enAnden("9", "L9-01", libre)
        camara("anden-l9-oriente", ojo4, ojo4 + Vector3.new(400, -m(6), 0), 80)
    end

    -- Instantánea del tráfico alrededor de las cámaras (cajas de 4.5 × 1.8 × 1.5 m).
    local carriles = Trafico.carriles(vialidades)
    local carpeta = Instance.new("Model")
    carpeta.Name = "TraficoInstantanea"
    local tam =
        Vector3.new(m(Trafico.TAMANO_METROS.X), m(Trafico.TAMANO_METROS.Y), m(Trafico.TAMANO_METROS.Z))
    local vistos = {}
    local colores = {
        roblox.Color3.fromRGB(200, 60, 60),
        roblox.Color3.fromRGB(60, 90, 190),
        roblox.Color3.fromRGB(230, 230, 230),
        roblox.Color3.fromRGB(40, 40, 40),
        roblox.Color3.fromRGB(235, 120, 170),
    }
    for _, c in camaras do
        local centro = Vector3.new(c.posicion[1], c.posicion[2], c.posicion[3])
        for _, v in Trafico.cercanos(carriles, centro, Config.v.RadioTraficoStuds * 2, 150, 30) do
            local clave = v.carril .. ":" .. v.k
            if not vistos[clave] then
                vistos[clave] = true
                local p = Instance.new("Part")
                p.Name = "Vehiculo"
                p.Anchored = true
                p.Size = tam
                p.CFrame = v.cframe
                p.Color = colores[(v.carril + v.k) % #colores + 1]
                p.Parent = carpeta
            end
        end
    end
    carpeta.Parent = escena
    return camaras
end
