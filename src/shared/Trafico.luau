--!strict
-- Tráfico en gris (Fase 03 §3.6; vista-ciudad §4.1 en versión mínima). Lo calcula el cliente:
-- es decorado, no pasa por la red.
-- - Carriles por vialidad: sentido único (todos los carriles en el sentido de los puntos, o al
--   revés con "-1") o doble sentido (mitad a la derecha de cada sentido; se circula por la
--   derecha). Cada carril es una polilínea desplazada del eje.
-- - Vehículos en cada carril a velocidad constante del tipo de vía y separación fija; su
--   posición es una función del tiempo (determinista, sin estado), así que no se cruzan.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Carril = {
    puntos: { Vector3 },
    acum: { number },
    largo: number,
    velocidad: number, -- studs/s
    paso: number, -- studs entre vehículos
    fase: number,
    min: Vector3,
    max: Vector3,
    via: number, -- índice de la vialidad
    sentido: number, -- +1 en el sentido de los puntos de la vialidad, −1 al revés
}

export type Vehiculo = { cframe: CFrame, carril: number, k: number }

local Trafico = {}

Trafico.TAMANO_METROS = Vector3.new(1.8, 1.5, 4.5) -- ancho, alto, largo (Fase 03 §3.6)

local function desplazar(puntos: { Vector3 }, lateral: number): { Vector3 }
    local n = #puntos
    local r = table.create(n)
    for i = 1, n do
        local a = puntos[math.max(i - 1, 1)]
        local b = puntos[math.min(i + 1, n)]
        local t = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
        if t.Magnitude < 1e-6 then
            t = Vector3.xAxis
        end
        t = t.Unit
        local derecha = Vector3.new(-t.Z, 0, t.X)
        r[i] = puntos[i] + derecha * lateral
    end
    return r
end

local function azar(a: number, b: number): number
    local x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
    return x - math.floor(x)
end

-- Construye los carriles de una lista de vialidades mapeadas (MapeoCiudad.vialidades).
function Trafico.carriles(vialidades: { any }): { Carril }
    local mps = Config.v.MetrosPorStud
    local w = Config.v.AnchoCarrilMetros / mps
    local paso = (Config.v.SeparacionVehiculosMetros + Trafico.TAMANO_METROS.Z) / mps
    local lista: { Carril } = {}
    for iv, v in vialidades do
        if #v.puntos >= 2 then
            local c = math.max(1, v.carriles)
            local definiciones = {} -- { lateral, sentido }
            if v.sentido == "yes" or v.sentido == "-1" then
                local s = if v.sentido == "-1" then -1 else 1
                for i = 1, c do
                    table.insert(definiciones, { (i - (c + 1) / 2) * w, s })
                end
            else
                local ida = math.max(1, math.ceil(c / 2))
                local vuelta = math.max(1, c - ida)
                for i = 1, ida do
                    table.insert(definiciones, { (i - 0.5) * w, 1 })
                end
                for i = 1, vuelta do
                    table.insert(definiciones, { -(i - 0.5) * w, -1 })
                end
            end
            for j, def in definiciones do
                local pts = desplazar(v.puntos, def[1])
                if def[2] < 0 then
                    local inv = table.create(#pts)
                    for i = 1, #pts do
                        inv[i] = pts[#pts - i + 1]
                    end
                    pts = inv
                end
                local acum = { 0 }
                local mn = pts[1]
                local mx = pts[1]
                for i = 2, #pts do
                    acum[i] = acum[i - 1] + (pts[i] - pts[i - 1]).Magnitude
                    mn = mn:Min(pts[i])
                    mx = mx:Max(pts[i])
                end
                local largo = acum[#acum]
                if largo > paso then
                    table.insert(lista, {
                        puntos = pts,
                        acum = acum,
                        largo = largo,
                        velocidad = v.velocidad * 0.8 / 3.6 / mps,
                        paso = paso * (0.85 + 0.5 * azar(iv, j)),
                        fase = azar(j, iv) * paso,
                        min = mn,
                        max = mx,
                        via = iv,
                        sentido = def[2],
                    })
                end
            end
        end
    end
    return lista
end

-- Número de vehículos del carril.
function Trafico.cantidad(c: Carril): number
    return math.max(1, math.floor(c.largo / c.paso))
end

-- Posición y orientación del vehículo k (0 .. cantidad−1) del carril en el tiempo t.
function Trafico.vehiculo(c: Carril, k: number, t: number): CFrame
    -- Paso real = largo / cantidad (≥ paso): la separación se mantiene también al dar la vuelta.
    local s = (c.fase + k * (c.largo / Trafico.cantidad(c)) + c.velocidad * t) % c.largo
    local lo, hi = 1, #c.acum - 1
    while lo < hi do
        local m = (lo + hi + 1) // 2
        if c.acum[m] <= s then
            lo = m
        else
            hi = m - 1
        end
    end
    local a, b = c.puntos[lo], c.puntos[lo + 1]
    local l = c.acum[lo + 1] - c.acum[lo]
    local u = if l > 0 then (s - c.acum[lo]) / l else 0
    local p = a + (b - a) * u
    local alto = Trafico.TAMANO_METROS.Y / Config.v.MetrosPorStud
    if (b - a).Magnitude < 1e-6 then
        return CFrame.new(p + Vector3.new(0, alto / 2, 0))
    end
    return CFrame.lookAt(p + Vector3.new(0, alto / 2, 0), b + Vector3.new(0, alto / 2, 0))
end

-- Vehículos visibles cerca de un punto: los `maximo` más cercanos dentro de `radio`.
function Trafico.cercanos(
    carriles: { Carril },
    centro: Vector3,
    radio: number,
    maximo: number,
    t: number
): { Vehiculo }
    local candidatos = {}
    for ic, c in carriles do
        if
            centro.X > c.min.X - radio
            and centro.X < c.max.X + radio
            and centro.Z > c.min.Z - radio
            and centro.Z < c.max.Z + radio
        then
            for k = 0, Trafico.cantidad(c) - 1 do
                local cf = Trafico.vehiculo(c, k, t)
                local d = (cf.Position - centro).Magnitude
                if d <= radio then
                    table.insert(candidatos, { cframe = cf, carril = ic, k = k, d = d })
                end
            end
        end
    end
    table.sort(candidatos, function(a, b)
        return a.d < b.d
    end)
    local r: { Vehiculo } = {}
    for i = 1, math.min(maximo, #candidatos) do
        local x = candidatos[i]
        r[i] = { cframe = x.cframe, carril = x.carril, k = x.k }
    end
    return r
end

return Trafico
