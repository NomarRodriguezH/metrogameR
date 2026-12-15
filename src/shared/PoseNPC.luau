--!strict
-- Geometría compartida de los NPC (Fase 08): punto de espera en el andén, lugares a bordo y el
-- muñeco de 6 piezas con su ropa. La usan NPCCliente y la exportación de escenas, para que la
-- evidencia N4 muestre lo mismo que el juego. Crea instancias solo en armar(); sin servicios.

local Config = require(script.Parent.Config)
local ModeloTren = require(script.Parent.ModeloTren)

local PoseNPC = {}

local mps = Config.v.MetrosPorStud
local function m(x: number): number
    return x / mps
end

function PoseNPC.hash(id: number, k: number): number
    local x = math.sin(id * 12.9898 + k * 78.233) * 43758.5453
    return x - math.floor(x)
end
local hash = PoseNPC.hash

-- Punto de espera: a lo largo de un andén del bloque, detrás de la línea amarilla del lado de su
-- vía. vuelta: sentido del NPC (en un andén isla, cada sentido espera de un lado).
function PoseNPC.puntoEspera(id: number, vuelta: boolean, bloque: Instance): CFrame?
    local andenes = {}
    for _, x in bloque:GetChildren() do
        if x.Name == "Anden" and x:IsA("BasePart") then
            table.insert(andenes, x)
        end
    end
    if #andenes == 0 then
        return nil
    end
    local anden = andenes[(id % #andenes) + 1]
    -- La gente espera sobre todo en el 60 % central del andén (cerca de las escaleras).
    local z = (hash(id, 1) - 0.5) * (anden.Size.Z * 0.6)
    local lado = if #andenes == 1 then (if vuelta then -1 else 1) else (if hash(id, 2) < 0.5 then -1 else 1)
    local x = lado * (anden.Size.X / 2 - m(1.4 + hash(id, 3) * 1.2))
    local p = anden.CFrame * CFrame.new(x, anden.Size.Y / 2 + m(0.9), z)
    return CFrame.lookAt(p.Position, p.Position + anden.CFrame.RightVector * lado)
end

-- Lugar a bordo en el marco del carro: primero 8 asientos, luego de pie junto a los tubos.
function PoseNPC.lugarCarro(lugar: number): (CFrame, boolean)
    local puertasZ = ModeloTren.puertasZ()
    local W = m(Config.v.AnchoCarroMetros)
    local piso = m(Config.v.AlturaPisoCarroMetros)
    local k = lugar % 20
    if k < 8 then
        local lado = if k % 2 == 0 then -1 else 1
        local z = puertasZ[(k // 2) % 4 + 1] + m(2.2)
        return CFrame.new(lado * (W / 2 - m(0.45)), piso + m(0.75), z) * CFrame.Angles(
            0,
            if lado < 0 then -math.pi / 2 else math.pi / 2,
            0
        ),
            true
    end
    local j = k - 8
    local z = puertasZ[(j % 4) + 1] + (if j >= 4 then m(0.6) else -m(0.6))
    local x = (if j % 2 == 0 then -1 else 1) * m(0.45)
    return CFrame.new(x, piso + m(0.9), z) * CFrame.Angles(0, hash(lugar, 5) * 6.28, 0), false
end

-- Piezas del muñeco: nombre, tamaño (m) y desplazamiento (m) desde la cadera.
PoseNPC.PIEZAS = {
    { "Torso", Vector3.new(0.5, 0.65, 0.28), Vector3.new(0, 0.2, 0) },
    { "Cabeza", Vector3.new(0.26, 0.28, 0.26), Vector3.new(0, 0.7, 0) },
    { "PiernaI", Vector3.new(0.2, 0.75, 0.22), Vector3.new(-0.13, -0.5, 0) },
    { "PiernaD", Vector3.new(0.2, 0.75, 0.22), Vector3.new(0.13, -0.5, 0) },
    { "BrazoI", Vector3.new(0.14, 0.6, 0.16), Vector3.new(-0.33, 0.2, 0) },
    { "BrazoD", Vector3.new(0.14, 0.6, 0.16), Vector3.new(0.33, 0.2, 0) },
}
-- 6 variaciones de ropa (color por pieza) y tres tonos de piel.
PoseNPC.ROPA = {
    Color3.fromRGB(40, 60, 110),
    Color3.fromRGB(150, 40, 40),
    Color3.fromRGB(60, 120, 70),
    Color3.fromRGB(200, 200, 195),
    Color3.fromRGB(35, 35, 38),
    Color3.fromRGB(190, 140, 60),
}
PoseNPC.PIEL = { Color3.fromRGB(200, 160, 120), Color3.fromRGB(160, 115, 80), Color3.fromRGB(120, 85, 60) }

-- Colores de cada pieza para un id.
function PoseNPC.colores(id: number): { Color3 }
    local ropa = PoseNPC.ROPA[(id % #PoseNPC.ROPA) + 1]
    local piel = PoseNPC.PIEL[(id // 7) % #PoseNPC.PIEL + 1]
    local pantalon = PoseNPC.ROPA[((id // 3) % #PoseNPC.ROPA) + 1]:Lerp(Color3.new(0.1, 0.1, 0.12), 0.6)
    return { ropa, piel, pantalon, pantalon, ropa, ropa }
end

-- Muñeco estático en cf (exportación de escenas).
function PoseNPC.armar(padre: Instance, id: number, cf: CFrame, sentado: boolean?): Model
    local modelo = Instance.new("Model")
    modelo.Name = "NPC_" .. id
    local colores = PoseNPC.colores(id)
    for i, pz in PoseNPC.PIEZAS do
        local p = Instance.new("Part")
        p.Name = pz[1]
        p.Size = pz[2] / mps
        p.Anchored = true
        p.CanCollide = false
        p.Color = colores[i]
        local rot = if sentado and (i == 3 or i == 4)
            then CFrame.Angles(math.rad(-90), 0, 0)
            else CFrame.identity
        local ajuste = if sentado then CFrame.new(0, -m(0.35), 0) else CFrame.identity
        p.CFrame = cf * ajuste * CFrame.new(pz[3] / mps) * rot
        p.Parent = modelo
    end
    modelo.Parent = padre
    return modelo
end

return PoseNPC
