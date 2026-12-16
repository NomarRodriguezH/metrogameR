--!strict
-- Piezas de los eventos de la Fase 10 (low poly; el arte final es de la fase de arte):
-- - agua: tramos de un plano de agua sobre la traza del segmento inundable, con su nivel;
-- - objeto en la vía con la zona marcada (postes amarillo y negro al inicio y al fin);
-- - trabajador con chaleco naranja y casco, que camina por la vía.
-- La usan el cliente y la exportación de escenas. Crea instancias, pero no usa servicios.

local Config = require(script.Parent.Config)

local ModeloEventos = {}

local AGUA = Color3.fromRGB(70, 95, 105)
local NARANJA = Color3.fromRGB(240, 110, 20)
local AMARILLO = Color3.fromRGB(245, 200, 30)

local function m(x: number): number
    return x / Config.v.MetrosPorStud
end

local function parte(padre: Instance, nombre: string, tam: Vector3, cf: CFrame, color: Color3): BasePart
    local p = Instance.new("Part")
    p.Name = nombre
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Size = tam
    p.CFrame = cf
    p.Color = color
    p.Parent = padre
    return p
end

export type Agua = { modelo: Model, tramos: { { parte: BasePart, base: CFrame } } }

-- Plano de agua entre d0 y d1 de la traza (studs), del ancho de las dos vías más un margen.
-- `base` de cada tramo es el nivel del riel; nivel() lo sube.
function ModeloEventos.agua(traza: any, d0: number, d1: number): Agua
    local modelo = Instance.new("Model")
    modelo.Name = "AguaInundacion"
    local tramos = {}
    local paso = m(8)
    local d = d0
    while d < d1 do
        local dn = math.min(d + paso, d1)
        local a, b = traza:posicion(d, 0), traza:posicion(dn, 0)
        local medio = (a + b) / 2
        local ancho = m(traza:entreeje((d + dn) / 2) + Config.v.AnchoCarroMetros + 2)
        local largo = (b - a).Magnitude + 0.2
        local base = CFrame.lookAt(medio, medio + (b - a)) -- nivel del riel
        local p = parte(modelo, "Agua", Vector3.new(ancho, 0.05, largo), base, AGUA)
        p.Material = Enum.Material.Glass
        p.Transparency = 0.25
        p.Reflectance = 0.15
        table.insert(tramos, { parte = p, base = base })
        d = dn
    end
    return { modelo = modelo, tramos = tramos }
end

-- Sube el agua a `nivel` (0–1 de NivelAguaMaxStuds). Con nivel 0 se oculta.
function ModeloEventos.nivel(agua: Agua, nivel: number)
    local alto = math.max(nivel * Config.v.NivelAguaMaxStuds, 0.05)
    for _, t in agua.tramos do
        t.parte.Size = Vector3.new(t.parte.Size.X, alto, t.parte.Size.Z)
        t.parte.CFrame = t.base * CFrame.new(0, alto / 2 - 0.1, 0)
        t.parte.Transparency = if nivel <= 0.01 then 1 else 0.25
    end
end

-- Objeto en la vía (una llanta y una caja) en `cf` (sobre el eje de la vía, mirando al sentido de
-- marcha) y la zona marcada de `zona` studs hacia adelante.
function ModeloEventos.objeto(cf: CFrame, zona: number): Model
    local modelo = Instance.new("Model")
    modelo.Name = "ObjetoEnVia"
    local llanta = parte(
        modelo,
        "Llanta",
        Vector3.new(m(0.25), m(0.75), m(0.75)),
        cf * CFrame.new(m(-0.3), m(0.4), 0),
        Color3.fromRGB(25, 25, 25)
    )
    local rueda = llanta :: Part
    rueda.Shape = Enum.PartType.Cylinder
    parte(
        modelo,
        "Caja",
        Vector3.new(m(0.6), m(0.45), m(0.5)),
        cf * CFrame.new(m(0.35), m(0.25), m(0.2)) * CFrame.Angles(0, 0.4, 0),
        Color3.fromRGB(150, 110, 70)
    )
    -- Postes de la zona marcada (amarillo y negro) a ambos lados, al inicio y al fin.
    local lado = m(Config.v.AnchoCarroMetros / 2 + 0.6)
    for _, z in { 0, -zona } do
        for _, x in { -lado, lado } do
            for k = 0, 3 do
                parte(
                    modelo,
                    "PosteZona",
                    Vector3.new(m(0.12), m(0.25), m(0.12)),
                    cf * CFrame.new(x, m(0.125 + k * 0.25), z),
                    if k % 2 == 0 then AMARILLO else Color3.fromRGB(20, 20, 20)
                )
            end
        end
    end
    return modelo
end

-- Trabajador con chaleco naranja y casco (6 piezas, sin Humanoid); `cf` en los pies.
function ModeloEventos.trabajador(cf: CFrame): Model
    local modelo = Instance.new("Model")
    modelo.Name = "Trabajador"
    local piel = Color3.fromRGB(150, 105, 75)
    local pantalon = Color3.fromRGB(40, 50, 80)
    local raiz =
        parte(modelo, "Torso", Vector3.new(m(0.45), m(0.6), m(0.25)), cf * CFrame.new(0, m(1.15), 0), NARANJA)
    modelo.PrimaryPart = raiz
    parte(
        modelo,
        "Franja",
        Vector3.new(m(0.47), m(0.06), m(0.27)),
        cf * CFrame.new(0, m(1.0), 0),
        Color3.fromRGB(220, 220, 210)
    )
    parte(modelo, "Cabeza", Vector3.new(m(0.22), m(0.24), m(0.22)), cf * CFrame.new(0, m(1.58), 0), piel)
    parte(modelo, "Casco", Vector3.new(m(0.26), m(0.1), m(0.26)), cf * CFrame.new(0, m(1.74), 0), AMARILLO)
    parte(
        modelo,
        "PiernaI",
        Vector3.new(m(0.18), m(0.85), m(0.2)),
        cf * CFrame.new(m(-0.11), m(0.425), 0),
        pantalon
    )
    parte(
        modelo,
        "PiernaD",
        Vector3.new(m(0.18), m(0.85), m(0.2)),
        cf * CFrame.new(m(0.11), m(0.425), 0),
        pantalon
    )
    return modelo
end

return ModeloEventos
