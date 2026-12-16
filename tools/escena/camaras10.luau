--!nocheck
-- Fase 10 (N4): agua en su nivel máximo en el segmento inundable de la Línea A (con un tren
-- pasando por ella) y objeto en la vía con su zona marcada y el trabajador.
return function(mundo, escena)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
    local Eventos = mundo.modulo("ReplicatedStorage.Compartido.Eventos")
    local ModeloEventos = mundo.modulo("ReplicatedStorage.Compartido.ModeloEventos")
    local ModeloTren = mundo.modulo("ReplicatedStorage.Compartido.ModeloTren")
    local roblox = require("@lune/roblox")
    local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
    local mps = Config.v.MetrosPorStud
    local g = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local traza = g.geo.trazas.A
    local camaras = {}
    local function camara(nombre, ojo, mira, fov)
        table.insert(camaras, {
            nombre = nombre,
            posicion = { ojo.X, ojo.Y, ojo.Z },
            mira = { mira.X, mira.Y, mira.Z },
            fov = fov or 65,
            suelo = 0,
        })
    end

    -- Agua al máximo.
    local d0, d1 = Eventos.segmentoInundable(g)
    local agua = ModeloEventos.agua(traza, d0, d1)
    ModeloEventos.nivel(agua, 1)
    agua.modelo.Parent = escena
    -- Un tren de ida pasando por el agua (A-ida: s = d).
    local a = g:arista("A-ida")
    local medio = (d0 + d1) / 2
    local tren = ModeloTren.nuevo("TrenEnAgua")
    -- El tren entra al agua: cabeza dentro del segmento, el resto atrás.
    ModeloTren.colocar(tren, g:marcos(a.id, d0 + 40 / mps - g.largoTren / 2), 0, 0)
    tren.modelo.Parent = escena
    local centro = traza:posicion(medio, 0)
    local t = traza:tangente(medio)
    local lado = Vector3.new(-t.Z, 0, t.X)
    camara(
        "fase10-agua-maxima",
        centro + lado * (18 / mps) + t * (45 / mps) + Vector3.new(0, 20 / mps, 0),
        centro - t * (15 / mps)
    )
    camara(
        "fase10-agua-cerca",
        centro + lado * (5 / mps) + t * (30 / mps) + Vector3.new(0, 3.5 / mps, 0),
        centro - t * (25 / mps),
        60
    )

    -- Objeto en la vía con su zona y el trabajador, entre Agrícola Oriental y Canal de San Juan.
    local p = a.paradas[1]
    local s0 = p.s + 260 / mps
    local marcos = g:marcos(a.id, s0)
    local cf = marcos[math.ceil(#marcos / 2)]
    ModeloEventos.objeto(cf, Config.v.LongitudZonaObjetoStuds).Parent = escena
    ModeloEventos.trabajador(cf * CFrame.new(1.5, 0, 6)).Parent = escena
    local pos = cf.Position
    camara(
        "fase10-objeto-en-via",
        (cf * CFrame.new(4 / mps, 3.5 / mps, 14 / mps)).Position,
        pos + Vector3.new(0, 0.6 / mps, 0),
        50
    )
    print(string.format("Agua: %d tramos, nivel %.1f studs", #agua.tramos, Config.v.NivelAguaMaxStuds))
    return camaras
end
