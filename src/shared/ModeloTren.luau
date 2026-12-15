--!strict
-- Tren en caja gris de la Fase 03: carros con ventanas recortadas (bandas y pilares), piso
-- transitable y bloqueos invisibles de puertas que el cliente activa en marcha.
-- Lo dibuja el cliente desde el estado replicado (H-14) y lo usa la exportación de escenas.
-- Crea instancias, pero no usa servicios.

local Config = require(script.Parent.Config)

export type Carro = { partes: { BasePart }, offsets: { CFrame }, piso: BasePart, puertas: { BasePart } }
export type Tren = { modelo: Model, carros: { Carro }, partes: { BasePart } }

local ModeloTren = {}

local COLOR = Color3.fromRGB(165, 168, 172)
local COLOR_FRENTE = Color3.fromRGB(120, 60, 120)

function ModeloTren.nuevo(nombre: string, carros: number?): Tren
    local mps = Config.v.MetrosPorStud
    local function m(x: number): number
        return x / mps
    end
    local n = carros or Config.v.CantidadCochesTren
    local W = m(Config.v.AnchoCarroMetros)
    local Lc = m(Config.v.LongitudCarroMetros)
    local piso = m(Config.v.AlturaPisoCarroMetros)
    local alto = m(Config.v.AltoCarroMetros)
    local ventanaAbajo = piso + m(1.0)
    local ventanaArriba = piso + m(1.9)
    local anchoPuerta = m(1.3)
    local puertasZ = { -0.375 * Lc, -0.125 * Lc, 0.125 * Lc, 0.375 * Lc }

    local modelo = Instance.new("Model")
    modelo.Name = nombre
    local tren: Tren = { modelo = modelo, carros = {}, partes = {} }

    for k = 1, n do
        local carpeta = Instance.new("Model")
        carpeta.Name = string.format("Carro_%d", k)
        carpeta.Parent = modelo
        local carro = { partes = {}, offsets = {}, puertas = {} } :: any
        local function parte(
            nombreParte: string,
            tam: Vector3,
            off: CFrame,
            color: Color3?,
            colision: boolean?,
            transparencia: number?
        ): BasePart
            local p = Instance.new("Part")
            p.Name = nombreParte
            p.Anchored = true
            p.CanCollide = if colision == nil then true else colision
            p.CanTouch = false
            p.CastShadow = false
            p.Material = Enum.Material.SmoothPlastic
            p.Color = color or COLOR
            p.Transparency = transparencia or 0
            p.Size = tam
            p.CFrame = off
            p.Parent = carpeta
            table.insert(carro.partes, p)
            table.insert(carro.offsets, off)
            table.insert(tren.partes, p)
            return p
        end
        carro.piso = parte("Piso", Vector3.new(W, m(0.3), Lc), CFrame.new(0, piso - m(0.15), 0))
        parte("Techo", Vector3.new(W, m(0.25), Lc), CFrame.new(0, alto - m(0.125), 0))
        for _, lado in { -1, 1 } do
            local x = lado * (W / 2 - m(0.06))
            -- Banda superior sobre las ventanas.
            parte(
                "Banda",
                Vector3.new(m(0.12), alto - ventanaArriba, Lc),
                CFrame.new(x, (alto + ventanaArriba) / 2, 0)
            )
            -- Faldón bajo las ventanas, cortado en las puertas.
            local bordes = { -Lc / 2 }
            for _, z in puertasZ do
                table.insert(bordes, z - anchoPuerta / 2)
                table.insert(bordes, z + anchoPuerta / 2)
            end
            table.insert(bordes, Lc / 2)
            for i = 1, #bordes, 2 do
                local z0, z1 = bordes[i], bordes[i + 1]
                parte(
                    "Faldon",
                    Vector3.new(m(0.12), ventanaAbajo - piso, z1 - z0),
                    CFrame.new(x, (piso + ventanaAbajo) / 2, (z0 + z1) / 2)
                )
            end
            -- Pilares en los bordes de cada puerta (dejan las ventanas recortadas).
            for _, z in puertasZ do
                for _, s in { -1, 1 } do
                    parte(
                        "Pilar",
                        Vector3.new(m(0.12), ventanaArriba - piso, m(0.15)),
                        CFrame.new(x, (piso + ventanaArriba) / 2, z + s * (anchoPuerta / 2 + m(0.075)))
                    )
                end
                local puerta = parte(
                    "Puerta",
                    Vector3.new(m(0.1), ventanaArriba - piso, anchoPuerta),
                    CFrame.new(x, (piso + ventanaArriba) / 2, z),
                    nil,
                    false,
                    1
                )
                table.insert(carro.puertas, puerta)
            end
        end
        -- Testeros de cabina en los extremos del tren (con parabrisas recortado).
        if k == 1 or k == n then
            local z = if k == 1 then Lc / 2 - m(0.06) else -Lc / 2 + m(0.06)
            -- k = 1 está en el extremo de d menor; los carros miran hacia d creciente (−Z local
            -- es «adelante»), así que su testero va en +Z local.
            parte(
                "Testero",
                Vector3.new(W, ventanaAbajo - piso, m(0.12)),
                CFrame.new(0, (piso + ventanaAbajo) / 2, z),
                COLOR_FRENTE
            )
            parte(
                "Testero",
                Vector3.new(W, alto - ventanaArriba, m(0.12)),
                CFrame.new(0, (alto + ventanaArriba) / 2, z),
                COLOR_FRENTE
            )
        end
        tren.carros[k] = carro :: Carro
    end
    return tren
end

-- Coloca cada carro en su marco (centro a nivel del riel). Devuelve listas para BulkMoveTo.
function ModeloTren.cframes(tren: Tren, marcos: { CFrame }): ({ BasePart }, { CFrame })
    local partes, cframes = {}, {}
    for k, carro in tren.carros do
        local marco = marcos[k]
        for i, p in carro.partes do
            table.insert(partes, p)
            table.insert(cframes, marco * carro.offsets[i])
        end
    end
    return partes, cframes
end

-- Coloca directamente (sin BulkMoveTo): exportación de escenas y pruebas.
function ModeloTren.colocar(tren: Tren, marcos: { CFrame })
    local partes, cframes = ModeloTren.cframes(tren, marcos)
    for i, p in partes do
        p.CFrame = cframes[i]
    end
end

-- Activa o desactiva los bloqueos de puertas (en marcha el jugador no puede salir).
function ModeloTren.puertas(tren: Tren, cerradas: boolean)
    for _, carro in tren.carros do
        for _, p in carro.puertas do
            p.CanCollide = cerradas
        end
    end
end

return ModeloTren
