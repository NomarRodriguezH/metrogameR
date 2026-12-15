--!nocheck
-- Fase 09 (N3, N4): cabina del FM-86 en la escena de la rebanada.
-- - N3: el tren de ida 60 m antes de Agrícola Oriental, con la cabina en el carro de cabeza; vista
--   desde el puesto del conductor (andén al frente) y vista del pupitre.
-- - N4: cinco cabinas fuera de la escena con el VISUCAB (LED como partes) en sus estados: verde,
--   amarillo, naranja, «0» y triángulo rojo con FU, y una cámara cerrada al pupitre de cada una.
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local ModeloTren = mundo.modulo("ReplicatedStorage.Compartido.ModeloTren")
    local ModeloCabina = mundo.modulo("ReplicatedStorage.Compartido.ModeloCabina")
    local roblox = require("@lune/roblox")
    local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)

    local function colocar(cab, origen)
        local partes, cfs = ModeloCabina.cframes(cab, origen)
        for i, p in partes do
            p.CFrame = cfs[i]
        end
        cab.modelo.Parent = escena
    end
    local function camara(nombre, ojo, mira, fov)
        return {
            nombre = nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 70,
            suelo = 0,
        }
    end
    local camaras = {}

    -- N3: tren de ida antes de Agrícola Oriental.
    local a = grafo:arista("A-ida")
    local p = a.paradas[1]
    local s = p.s - 60 / mps
    local tren = ModeloTren.nuevo("TrenConductor")
    local marcos = grafo:marcos(a.id, s)
    ModeloTren.colocar(tren, marcos, 0, 0)
    tren.modelo.Parent = escena
    local cab = ModeloCabina.nuevo({ ledsComoPartes = true })
    local estado = {
        v = 38,
        pos = -3,
        modo = "CMC",
        objetivo = 35,
        marco = "amarillo",
        mf = 1.2,
        me = 8.8,
        volt = 750,
        arillo = true,
        panto = true,
        lop = false,
        puertas = "cerradas",
    }
    ModeloCabina.actualizar(cab, estado)
    local origen = ModeloCabina.origen(marcos, a.sentido)
    colocar(cab, origen)
    local ojo = origen * cab.ojo
    table.insert(
        camaras,
        camara("fase09-cabina-conductor", ojo.Position, (ojo * CFrame.new(0, 0, -40)).Position, 75)
    )
    local tablero = origen * CFrame.new(-0.35 / mps, 1.0 / mps, 0.55 / mps)
    table.insert(
        camaras,
        camara(
            "fase09-pupitre",
            (origen * CFrame.new(-0.1 / mps, 1.75 / mps, 1.45 / mps)).Position,
            tablero.Position,
            55
        )
    )

    -- N4: VISUCAB en sus estados, en cabinas aisladas lejos de la escena.
    local estados = {
        { "verde", { marco = "verde", objetivo = 70, v = 62, pos = 2 } },
        { "amarillo", { marco = "amarillo", objetivo = 45, v = 47, pos = -2 } },
        { "naranja", { marco = "naranja", objetivo = 30, v = 35, pos = 0 } },
        { "cero", { marco = "cero", objetivo = 0, v = 0, pos = -6, lop = true, puertas = "abiertas" } },
        {
            "triangulo",
            { marco = "triangulo", objetivo = 30, v = 41, pos = -7, fu = true, fuCausa = "sobrevelocidad" },
        },
    }
    for i, e in estados do
        local c = ModeloCabina.nuevo({ ledsComoPartes = true })
        local st = { modo = "CMC", mf = 0.5, me = 8.9, volt = 750, arillo = true, panto = true }
        for k, x in e[2] do
            st[k] = x
        end
        if st.fu then
            st.mf = 3.8
        end
        ModeloCabina.actualizar(c, st)
        local o = CFrame.new(i * 40, 600, 0)
        colocar(c, o)
        -- Fondo oscuro para el contraste de los LED.
        local fondo = roblox.Instance.new("Part")
        fondo.Name = "Fondo"
        fondo.Anchored = true
        fondo.Size = Vector3.new(30, 30, 1)
        fondo.CFrame = o * CFrame.new(0, 3, -6)
        fondo.Color = roblox.Color3.fromRGB(30, 34, 40)
        fondo.Parent = escena
        local visucab = c.visucab.CFrame
        local ojoV = visucab * CFrame.new(0.2 / mps, 0.12 / mps, 0.75 / mps)
        table.insert(
            camaras,
            camara(
                "fase09-visucab-" .. e[1],
                ojoV.Position,
                (visucab * CFrame.new(0, -0.05 / mps, 0)).Position,
                50
            )
        )
    end
    print(string.format("Cabina: %d partes (con 512 LED)", #cab.partes))
    return camaras
end
