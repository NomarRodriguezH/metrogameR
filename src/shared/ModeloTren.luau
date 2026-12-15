--!strict
-- Tren en caja gris (Fase 04 §3.7 e interior básico): carros con ventanas recortadas, piso
-- transitable, asientos longitudinales, tubos y pasamanos, y puertas de dos hojas que se deslizan.
-- Las hojas cerradas tienen colisión: no se puede atravesar una puerta cerrada (en el modelo local
-- del cliente; el servidor valida el abordaje aparte).
-- Lo dibuja el cliente desde el estado replicado (H-14) y lo usa la exportación de escenas.
-- Crea instancias, pero no usa servicios.

local Config = require(script.Parent.Config)

export type Carro = {
    partes: { BasePart },
    offsets: { CFrame },
    hojas: { [number]: { lado: number, dz: number } }, -- índice de parte → lado (−1 izq, +1 der) y recorrido
    piso: BasePart,
}
export type Tren = { modelo: Model, carros: { Carro }, partes: { BasePart } }

local ModeloTren = {}

local COLOR = Color3.fromRGB(165, 168, 172)
local COLOR_FRENTE = Color3.fromRGB(120, 60, 120)
local COLOR_INTERIOR = Color3.fromRGB(205, 205, 200)
local COLOR_ASIENTO = Color3.fromRGB(70, 90, 140)
local COLOR_TUBO = Color3.fromRGB(210, 210, 215)
local COLOR_PUERTA = Color3.fromRGB(140, 142, 148)

-- Centros z (studs, marco del carro) de las cuatro puertas por lado.
function ModeloTren.puertasZ(): { number }
    local Lc = Config.v.LongitudCarroMetros / Config.v.MetrosPorStud
    return { -0.375 * Lc, -0.125 * Lc, 0.125 * Lc, 0.375 * Lc }
end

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
    local puertasZ = ModeloTren.puertasZ()

    local modelo = Instance.new("Model")
    modelo.Name = nombre
    local tren: Tren = { modelo = modelo, carros = {}, partes = {} }

    for k = 1, n do
        local carpeta = Instance.new("Model")
        carpeta.Name = string.format("Carro_%d", k)
        carpeta.Parent = modelo
        local carro = { partes = {}, offsets = {}, hojas = {} } :: any
        local function parte(
            nombreParte: string,
            tam: Vector3,
            off: CFrame,
            color: Color3?,
            colision: boolean?
        ): BasePart
            local p = Instance.new("Part")
            p.Name = nombreParte
            p.Anchored = true
            p.CanCollide = if colision == nil then true else colision
            p.CanTouch = false
            p.CanQuery = p.CanCollide
            p.CastShadow = false
            p.Material = Enum.Material.SmoothPlastic
            p.Color = color or COLOR
            p.Size = tam
            p.CFrame = off
            p.Parent = carpeta
            table.insert(carro.partes, p)
            table.insert(carro.offsets, off)
            table.insert(tren.partes, p)
            return p
        end
        carro.piso =
            parte("Piso", Vector3.new(W, m(0.3), Lc), CFrame.new(0, piso - m(0.15), 0), COLOR_INTERIOR)
        parte("Techo", Vector3.new(W, m(0.25), Lc), CFrame.new(0, alto - m(0.125), 0))
        -- Bordes entre puertas (tramos de pared y de asiento).
        local bordes = { -Lc / 2 }
        for _, z in puertasZ do
            table.insert(bordes, z - anchoPuerta / 2)
            table.insert(bordes, z + anchoPuerta / 2)
        end
        table.insert(bordes, Lc / 2)
        for _, lado in { -1, 1 } do
            local x = lado * (W / 2 - m(0.06))
            parte(
                "Banda",
                Vector3.new(m(0.12), alto - ventanaArriba, Lc),
                CFrame.new(x, (alto + ventanaArriba) / 2, 0)
            )
            for i = 1, #bordes, 2 do
                local z0, z1 = bordes[i], bordes[i + 1]
                parte(
                    "Faldon",
                    Vector3.new(m(0.12), ventanaAbajo - piso, z1 - z0),
                    CFrame.new(x, (piso + ventanaAbajo) / 2, (z0 + z1) / 2)
                )
                -- Asiento longitudinal (caja) contra la pared, dejando libres las puertas.
                if z1 - z0 > m(1.5) then
                    local banca = parte(
                        "Asiento",
                        Vector3.new(m(0.5), m(0.45), z1 - z0 - m(0.3)),
                        CFrame.new(lado * (W / 2 - m(0.37)), piso + m(0.225), (z0 + z1) / 2),
                        COLOR_ASIENTO
                    )
                    banca:SetAttribute("Lado", lado)
                    -- Dos lugares por banca (Fase 07 §3.6): Seat desactivado hasta «Sentarse».
                    for _, s in { -0.25, 0.25 } do
                        local seat = Instance.new("Seat")
                        seat.Name = "Lugar"
                        seat.Anchored = true
                        seat.CanCollide = false
                        seat.CanTouch = false
                        seat.Disabled = true
                        seat.Transparency = 1
                        seat.Size = Vector3.new(m(0.5), m(0.1), m(0.6))
                        local off = CFrame.new(
                            lado * (W / 2 - m(0.37)),
                            piso + m(0.5),
                            (z0 + z1) / 2 + s * (z1 - z0)
                        ) * CFrame.Angles(
                            0,
                            if lado < 0 then -math.pi / 2 else math.pi / 2,
                            0
                        )
                        seat.CFrame = off
                        seat.Parent = carpeta
                        table.insert(carro.partes, seat)
                        table.insert(carro.offsets, off)
                        table.insert(tren.partes, seat)
                    end
                end
            end
            -- Pasamanos a lo largo, sobre los asientos.
            parte(
                "Pasamanos",
                Vector3.new(m(0.04), m(0.04), Lc - m(0.4)),
                CFrame.new(lado * (W / 2 - m(0.55)), piso + m(1.85), 0),
                COLOR_TUBO,
                false
            )
            for _, z in puertasZ do
                -- Marcos de puerta.
                for _, s in { -1, 1 } do
                    parte(
                        "Pilar",
                        Vector3.new(m(0.12), ventanaArriba - piso, m(0.15)),
                        CFrame.new(x, (piso + ventanaArriba) / 2, z + s * (anchoPuerta / 2 + m(0.075)))
                    )
                    -- Hoja de puerta: cerrada cubre su mitad del hueco; abierta se guarda en la
                    -- pared (recorrido de media puerta hacia afuera del hueco).
                    local hoja = parte(
                        "Puerta",
                        Vector3.new(m(0.06), ventanaArriba - piso - m(0.05), anchoPuerta / 2),
                        CFrame.new(
                            lado * (W / 2 - m(0.15)),
                            (piso + ventanaArriba) / 2,
                            z + s * anchoPuerta / 4
                        ),
                        COLOR_PUERTA
                    )
                    hoja:SetAttribute("Lado", if lado < 0 then "izquierda" else "derecha")
                    carro.hojas[#carro.partes] = { lado = lado, dz = s * anchoPuerta / 2 }
                end
            end
        end
        -- Letrero interior para los anuncios (Fase 05 §3.6), bajo el techo en medio del carro.
        local letrero = parte(
            "Letrero",
            Vector3.new(m(1.6), m(0.25), m(0.05)),
            CFrame.new(0, alto - m(0.45), 0),
            Color3.fromRGB(15, 15, 18),
            false
        )
        letrero:SetAttribute("Carro", k)
        -- Tubos verticales en el pasillo central, frente a cada puerta.
        for _, z in puertasZ do
            parte(
                "Tubo",
                Vector3.new(m(0.04), alto - piso, m(0.04)),
                CFrame.new(0, (alto + piso) / 2, z),
                COLOR_TUBO,
                false
            )
        end
        -- Testeros de cabina en los extremos del tren (con parabrisas recortado).
        if k == 1 or k == n then
            -- Los carros miran a d creciente (−Z local adelante); el carro 1 está en el extremo de
            -- d menor, así que su testero va en +Z local.
            local z = if k == 1 then Lc / 2 - m(0.06) else -Lc / 2 + m(0.06)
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

-- CFrames de todas las partes para BulkMoveTo, con la apertura (0..1) de cada lado.
function ModeloTren.cframes(
    tren: Tren,
    marcos: { CFrame },
    aperturaIzquierda: number?,
    aperturaDerecha: number?
): ({ BasePart }, { CFrame })
    local ai, ad = aperturaIzquierda or 0, aperturaDerecha or 0
    local partes, cframes = {}, {}
    for k, carro in tren.carros do
        local marco = marcos[k]
        for i, p in carro.partes do
            local off = carro.offsets[i]
            local hoja = carro.hojas[i]
            if hoja then
                local apertura = if hoja.lado < 0 then ai else ad
                off = off * CFrame.new(0, 0, hoja.dz * apertura)
            end
            table.insert(partes, p)
            table.insert(cframes, marco * off)
        end
    end
    return partes, cframes
end

-- Coloca directamente (sin BulkMoveTo): exportación de escenas y pruebas.
function ModeloTren.colocar(
    tren: Tren,
    marcos: { CFrame },
    aperturaIzquierda: number?,
    aperturaDerecha: number?
)
    local partes, cframes = ModeloTren.cframes(tren, marcos, aperturaIzquierda, aperturaDerecha)
    for i, p in partes do
        p.CFrame = cframes[i]
    end
end

return ModeloTren
