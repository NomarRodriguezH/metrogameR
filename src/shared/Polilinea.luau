--!strict
-- Polilínea 2D en metros reales (plano local): cadenamiento, punto por distancia y proyección.
-- Pura: sin servicios de Roblox.

export type Polilinea = {
    x: { number },
    y: { number },
    acum: { number },
    longitud: number,
}

local Polilinea = {}

-- Crea una polilínea desde una lista plana { x1, y1, x2, y2, ... }.
function Polilinea.desdePlano(plano: { number }): Polilinea
    local x, y, acum = {}, {}, { 0 }
    for i = 1, #plano, 2 do
        table.insert(x, plano[i])
        table.insert(y, plano[i + 1])
    end
    for i = 2, #x do
        acum[i] = acum[i - 1] + math.sqrt((x[i] - x[i - 1]) ^ 2 + (y[i] - y[i - 1]) ^ 2)
    end
    return { x = x, y = y, acum = acum, longitud = acum[#acum] }
end

function Polilinea.desdePuntos(xs: { number }, ys: { number }): Polilinea
    local acum = { 0 }
    for i = 2, #xs do
        acum[i] = acum[i - 1] + math.sqrt((xs[i] - xs[i - 1]) ^ 2 + (ys[i] - ys[i - 1]) ^ 2)
    end
    return { x = xs, y = ys, acum = acum, longitud = acum[#acum] }
end

-- Índice del segmento que contiene la distancia s (búsqueda binaria).
local function segmento(p: Polilinea, s: number): number
    local lo, hi = 1, #p.acum - 1
    while lo < hi do
        local m = (lo + hi + 1) // 2
        if p.acum[m] <= s then
            lo = m
        else
            hi = m - 1
        end
    end
    return lo
end

-- Punto y dirección unitaria a la distancia s (se acota a [0, longitud]).
function Polilinea.punto(p: Polilinea, s: number): (number, number, number, number)
    s = math.clamp(s, 0, p.longitud)
    local i = segmento(p, s)
    local l = p.acum[i + 1] - p.acum[i]
    local dx, dy = p.x[i + 1] - p.x[i], p.y[i + 1] - p.y[i]
    local t = if l > 0 then (s - p.acum[i]) / l else 0
    local n = math.max(math.sqrt(dx * dx + dy * dy), 1e-9)
    return p.x[i] + t * dx, p.y[i] + t * dy, dx / n, dy / n
end

-- Proyección del punto (x, y): devuelve (s, distancia).
function Polilinea.proyectar(p: Polilinea, x: number, y: number): (number, number)
    local mejorD, mejorS = math.huge, 0
    for i = 1, #p.x - 1 do
        local ax, ay = p.x[i], p.y[i]
        local dx, dy = p.x[i + 1] - ax, p.y[i + 1] - ay
        local l2 = dx * dx + dy * dy
        local t = if l2 > 0 then math.clamp(((x - ax) * dx + (y - ay) * dy) / l2, 0, 1) else 0
        local px, py = ax + t * dx, ay + t * dy
        local d = math.sqrt((px - x) ^ 2 + (py - y) ^ 2)
        if d < mejorD then
            mejorD, mejorS = d, p.acum[i] + t * math.sqrt(l2)
        end
    end
    return mejorS, mejorD
end

-- Suavizado Catmull-Rom centrípeto (alfa 0.5), remuestreado cada `paso` metros aproximadamente.
function Polilinea.suavizar(p: Polilinea, paso: number): Polilinea
    local n = #p.x
    if n < 3 then
        return p
    end
    local function pt(i: number): (number, number)
        i = math.clamp(i, 1, n)
        return p.x[i], p.y[i]
    end
    local xs, ys = { p.x[1] }, { p.y[1] }
    for i = 1, n - 1 do
        local x0, y0 = pt(i - 1)
        local x1, y1 = pt(i)
        local x2, y2 = pt(i + 1)
        local x3, y3 = pt(i + 2)
        local function tj(ti: number, xa: number, ya: number, xb: number, yb: number): number
            return ti + math.max(((xb - xa) ^ 2 + (yb - ya) ^ 2) ^ 0.25, 1e-6)
        end
        local t0 = 0
        local t1 = tj(t0, x0, y0, x1, y1)
        local t2 = tj(t1, x1, y1, x2, y2)
        local t3 = tj(t2, x2, y2, x3, y3)
        local largo = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
        local pasos = math.max(1, math.ceil(largo / paso))
        for k = 1, pasos do
            local t = t1 + (t2 - t1) * k / pasos
            local function interp(a0: number, a1: number, a2: number, a3: number): number
                local A1 = (t1 - t) / (t1 - t0) * a0 + (t - t0) / (t1 - t0) * a1
                local A2 = (t2 - t) / (t2 - t1) * a1 + (t - t1) / (t2 - t1) * a2
                local A3 = (t3 - t) / (t3 - t2) * a2 + (t - t2) / (t3 - t2) * a3
                local B1 = (t2 - t) / (t2 - t0) * A1 + (t - t0) / (t2 - t0) * A2
                local B2 = (t3 - t) / (t3 - t1) * A2 + (t - t1) / (t3 - t1) * A3
                return (t2 - t) / (t2 - t1) * B1 + (t - t1) / (t2 - t1) * B2
            end
            table.insert(xs, interp(x0, x1, x2, x3))
            table.insert(ys, interp(y0, y1, y2, y3))
        end
    end
    return Polilinea.desdePuntos(xs, ys)
end

return Polilinea
