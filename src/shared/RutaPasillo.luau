--!strict
-- Ruta del pasillo de transbordo en caja (Fase 03 §3.3): andén A → escalera → vestíbulo →
-- pasillo en zigzag → vestíbulo → escalera → andén 9. El zigzag absorbe lo que falta para que el
-- recorrido 3D mida exactamente longitud_recorrido_m / F (m de juego).
-- El tiempo a pie se calcula con la longitud horizontal y VelocidadCaminataAvatar (WalkSpeed es
-- horizontal también en escaleras).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Ruta = {
    puntos: { Vector3 },
    pasillo: { Vector3 }, -- solo el tramo entre vestíbulos (lo que construye el generador)
    largo3D: number, -- studs
    largoHorizontal: number, -- studs
    objetivo: number, -- studs
    tiempoSegundos: number,
    alcanzaObjetivo: boolean,
}

local RutaPasillo = {}

local function largo(puntos: { Vector3 }): (number, number)
    local l3, lh = 0, 0
    for i = 2, #puntos do
        local d = puntos[i] - puntos[i - 1]
        l3 += d.Magnitude
        lh += Vector3.new(d.X, 0, d.Z).Magnitude
    end
    return l3, lh
end

-- desde/hasta: { anden, escaleraAbajo, escaleraArriba, vestibulo } en el mundo (studs).
-- objetivoMetros: longitud de recorrido en m de juego. lado: +1/-1 para el lado del zigzag.
function RutaPasillo.calcular(
    desde: { Vector3 },
    hasta: { Vector3 },
    objetivoMetros: number,
    lado: number?
): Ruta
    local mps = Config.v.MetrosPorStud
    local objetivo = objetivoMetros / mps
    local inicio = { desde[1], desde[2], desde[3], desde[4] }
    local fin = { hasta[4], hasta[3], hasta[2], hasta[1] }
    local fijo3 = largo(inicio) + largo(fin)
    local va, vb = desde[4], hasta[4]
    local D = Vector3.new(vb.X - va.X, 0, vb.Z - va.Z)
    local dist = D.Magnitude
    local resto = objetivo - fijo3
    local u = if dist > 1e-6 then D / dist else Vector3.xAxis
    local n = Vector3.new(-u.Z, 0, u.X) * (lado or 1)
    local pasillo: { Vector3 } = { va }
    local dientes = 4
    if resto > dist + 1 then
        local A = (resto - dist) / dientes
        local s = dist / dientes
        -- Dientes: sube A, avanza s, baja A, avanza s… (M par: largo = dist + A·M).
        local base = va
        for k = 0, dientes - 1 do
            local x0 = base + u * (s * k)
            local x1 = base + u * (s * (k + 1))
            if k % 2 == 0 then
                table.insert(pasillo, x0 + n * A) -- sube
                table.insert(pasillo, x1 + n * A) -- avanza arriba
            else
                table.insert(pasillo, x0) -- baja
                table.insert(pasillo, x1) -- avanza abajo
            end
        end
    end
    table.insert(pasillo, vb)
    -- Quita puntos repetidos y alinea la altura con la de los vestíbulos (interpolada).
    local limpio: { Vector3 } = {}
    for _, p in pasillo do
        local ultimo = limpio[#limpio]
        if not ultimo or (p - ultimo).Magnitude > 0.01 then
            table.insert(limpio, p)
        end
    end
    for i, p in limpio do
        local t = if #limpio > 1 then (i - 1) / (#limpio - 1) else 0
        limpio[i] = Vector3.new(p.X, va.Y + (vb.Y - va.Y) * t, p.Z)
    end
    local puntos = table.clone(inicio)
    for i = 2, #limpio - 1 do
        table.insert(puntos, limpio[i])
    end
    for _, p in fin do
        table.insert(puntos, p)
    end
    local l3, lh = largo(puntos)
    return {
        puntos = puntos,
        pasillo = limpio,
        largo3D = l3,
        largoHorizontal = lh,
        objetivo = objetivo,
        tiempoSegundos = lh / Config.v.VelocidadCaminataAvatar,
        alcanzaObjetivo = math.abs(l3 - objetivo) <= math.max(1, objetivo * 0.01),
    }
end

return RutaPasillo
