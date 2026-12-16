--!strict
-- Personas de la calle (fase-12 §3.4; vista-ciudad §4.2). Solo en el cliente: cero tráfico de
-- red. Posiciones como función del tiempo (sin estado), así que dos clientes ven lo mismo.
--
-- - Caminantes en las rutas peatonales (banquetas y puentes) de DatosCarriles, de ida y vuelta.
-- - Cruces peatonales (`crossing`) junto a un semáforo: se cruza solo con el verde del mismo eje
--   que el del rumbo del cruce (los vehículos de la calle cruzada tienen rojo) y se espera en la
--   banqueta el resto del ciclo. El cruce dura menos que el verde, así que nadie queda a media
--   calle cuando cambia.
-- - Filas en los paraderos (a lo largo del rumbo de la parada) y en los andenes del CETRAM.
-- - Densidad por franja (DensidadPersonasPorFranja) y, con lluvia, más rápido y con paraguas.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local TraficoCalle = require(script.Parent.TraficoCalle)

export type Ruta = {
    tipo: string, -- "footway" | "puente" | "crossing"
    puntos: { Vector3 },
    acum: { number },
    largo: number,
    velocidad: number, -- studs/s
    cruce: number?, -- índice del cruce con semáforo (solo crossing)
    eje: number,
    min: Vector3,
    max: Vector3,
}

export type Fila = { inicio: Vector3, direccion: Vector3, separacion: number, capacidad: number }

export type Persona = {
    clase: string, -- "camina" | "cruza" | "fila"
    indice: number, -- ruta o fila
    k: number, -- posición en la fila o semilla del caminante
}

local PersonasCalle = {}

PersonasCalle.RADIO_CRUCE_METROS = 40
PersonasCalle.SEPARACION_FILA_METROS = 0.9
PersonasCalle.FACTOR_LLUVIA = 1.3

local function azar(a: number, b: number): number
    local x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
    return x - math.floor(x)
end

local function puntos(lista: { number }): { Vector3 }
    local r = {}
    for i = 1, #lista, 3 do
        table.insert(r, Vector3.new(lista[i], lista[i + 1], lista[i + 2]))
    end
    return r
end

-- Cruces peatonales en cada semáforo: uno por calle y lado, justo después de las líneas de alto,
-- a todo lo ancho de la calle (de las líneas de alto de sus carriles). Quien cruza la calle del eje
-- e camina con el verde del otro eje.
local function pasosDeSemaforo(
    carriles: { TraficoCalle.Carril },
    cruces: { TraficoCalle.Cruce },
    rutas: { Ruta }
)
    local mps = Config.v.MetrosPorStud
    local porCruce: { [number]: { { pos: Vector3, dir: Vector3, eje: number } } } = {}
    for _, c in carriles do
        for _, pa in c.paradas do
            local pos, dir = TraficoCalle.sobre(c.puntos, c.acum, pa.s)
            local lista = porCruce[pa.cruce] or {}
            porCruce[pa.cruce] = lista
            table.insert(lista, { pos = pos, dir = Vector3.new(dir.X, 0, dir.Z).Unit, eje = pa.eje })
        end
    end
    local cruceIds = {}
    for ic in porCruce do
        table.insert(cruceIds, ic)
    end
    table.sort(cruceIds)
    for _, ic in cruceIds do
        local centro = cruces[ic].punto
        for eje = 0, 1 do
            local ref: Vector3? = nil
            for _, x in porCruce[ic] do
                if x.eje == eje then
                    ref = x.dir
                    break
                end
            end
            if ref then
                local dir = ref :: Vector3
                local perp = Vector3.new(-dir.Z, 0, dir.X)
                local ancho = 0
                local lados: { [number]: { number } } = { [1] = {}, [-1] = {} }
                for _, x in porCruce[ic] do
                    if x.eje == eje then
                        local rel = x.pos - centro
                        ancho = math.max(ancho, math.abs(rel:Dot(perp)))
                        local lado = if x.dir:Dot(dir) >= 0 then 1 else -1
                        table.insert(lados[lado], rel:Dot(dir))
                    end
                end
                ancho += 1.5 / mps
                for lado, lista in lados do
                    if #lista > 0 then
                        local a = 0
                        for _, v in lista do
                            a += v
                        end
                        -- Paso de cebra 1.5 m después de la línea de alto, hacia el cruce.
                        a = a / #lista + lado * 1.5 / mps
                        local base = centro + dir * a
                        local p0 = Vector3.new(base.X, centro.Y, base.Z) - perp * ancho
                        local p1 = Vector3.new(base.X, centro.Y, base.Z) + perp * ancho
                        table.insert(rutas, {
                            tipo = "crossing",
                            puntos = { p0, p1 },
                            acum = { 0, (p1 - p0).Magnitude },
                            largo = (p1 - p0).Magnitude,
                            velocidad = 1.3 / mps,
                            cruce = ic,
                            eje = 1 - eje,
                            min = p0:Min(p1),
                            max = p0:Max(p1),
                        })
                    end
                end
            end
        end
    end
end

function PersonasCalle.preparar(
    corredores: { any },
    cruces: { TraficoCalle.Cruce },
    carriles: { TraficoCalle.Carril }?
): ({ Ruta }, { Fila })
    local mps = Config.v.MetrosPorStud
    local rutas: { Ruta } = {}
    local filas: { Fila } = {}
    for _, datos in corredores do
        for _, r in datos.Peatonales do
            local pts = puntos(r.puntos)
            if #pts >= 2 then
                local acum = { 0 }
                local mn, mx = pts[1], pts[1]
                for i = 2, #pts do
                    acum[i] = acum[i - 1] + (pts[i] - pts[i - 1]).Magnitude
                    mn = mn:Min(pts[i])
                    mx = mx:Max(pts[i])
                end
                if acum[#acum] > 1 then
                    local _, dir = TraficoCalle.sobre(pts, acum, acum[#acum] / 2)
                    local cruce: number? = nil
                    if r.tipo == "crossing" then
                        local medio = TraficoCalle.sobre(pts, acum, acum[#acum] / 2)
                        local mejor = PersonasCalle.RADIO_CRUCE_METROS / mps
                        for ic, c in cruces do
                            local d = (
                                Vector3.new(c.punto.X, 0, c.punto.Z) - Vector3.new(medio.X, 0, medio.Z)
                            ).Magnitude
                            if d < mejor then
                                mejor, cruce = d, ic
                            end
                        end
                    end
                    table.insert(rutas, {
                        tipo = r.tipo,
                        puntos = pts,
                        acum = acum,
                        largo = acum[#acum],
                        velocidad = r.velocidad,
                        cruce = cruce,
                        eje = TraficoCalle.eje(dir),
                        min = mn,
                        max = mx,
                    })
                end
            end
        end
        local sep = PersonasCalle.SEPARACION_FILA_METROS / mps
        for _, p in datos.Paraderos do
            -- El paradero mira a lo largo de la calle (rumbo); la fila corre a lo largo de él.
            local dir = Vector3.new(math.cos(p[4]), 0, -math.sin(p[4]))
            table.insert(
                filas,
                { inicio = Vector3.new(p[1], p[2], p[3]), direccion = dir, separacion = sep, capacidad = 8 }
            )
        end
        for _, a in datos.Cetram do
            local i0, i1 = Vector3.new(a[1], a[2], a[3]), Vector3.new(a[4], a[5], a[6])
            local d = i1 - i0
            if d.Magnitude > 1 then
                -- Una fila por andén, al inicio de la banqueta (donde se aborda).
                table.insert(filas, { inicio = i0, direccion = d.Unit, separacion = sep, capacidad = 14 })
            end
        end
    end
    if carriles then
        pasosDeSemaforo(carriles, cruces, rutas)
    end
    return rutas, filas
end

-- Cuántas personas hay en la franja.
function PersonasCalle.cupo(total: number, franja: string?): number
    local d = Config.v.DensidadPersonasPorFranja
    local f = if franja and d[franja] then d[franja] else 0.5
    return math.floor(total * f + 0.5)
end

local function dentro(min: Vector3, max: Vector3, c: Vector3, r: number): boolean
    return c.X > min.X - r and c.X < max.X + r and c.Z > min.Z - r and c.Z < max.Z + r
end

-- Reparte el cupo entre filas (hasta su capacidad, según la densidad) y rutas cercanas.
function PersonasCalle.asignar(
    rutas: { Ruta },
    filas: { Fila },
    centro: Vector3,
    radio: number,
    cupo: number,
    densidad: number
): { Persona }
    local r: { Persona } = {}
    for i, f in filas do
        if dentro(f.inicio, f.inicio, centro, radio) then
            local n = math.floor(f.capacidad * densidad + 0.5)
            for k = 0, n - 1 do
                if #r >= cupo then
                    return r
                end
                table.insert(r, { clase = "fila", indice = i, k = k })
            end
        end
    end
    local cercanas = {}
    for i, ruta in rutas do
        if dentro(ruta.min, ruta.max, centro, radio) then
            table.insert(cercanas, i)
        end
    end
    if #cercanas == 0 then
        return r
    end
    local k = 0
    while #r < cupo do
        local i = cercanas[(k % #cercanas) + 1]
        table.insert(r, { clase = if rutas[i].cruce then "cruza" else "camina", indice = i, k = k })
        k += 1
        if k > cupo * 4 then
            break
        end
    end
    return r
end

-- Posición (pies) y dirección de la persona en el tiempo t. factor: 1 seco, mayor con lluvia.
function PersonasCalle.pose(
    p: Persona,
    rutas: { Ruta },
    filas: { Fila },
    cruces: { TraficoCalle.Cruce },
    t: number,
    factor: number?
): (Vector3, Vector3)
    if p.clase == "fila" then
        local f = filas[p.indice]
        -- Quien está formado mira hacia el frente de la fila, con un vaivén mínimo.
        local pos = f.inicio + f.direccion * (p.k * f.separacion)
        local vaiven = (azar(p.indice, p.k) - 0.5) * f.separacion * 0.3
        return pos + Vector3.new(-f.direccion.Z, 0, f.direccion.X) * vaiven, -f.direccion
    end
    local ruta = rutas[p.indice]
    local v = ruta.velocidad * (0.8 + 0.4 * azar(p.k, p.indice)) * (factor or 1)
    local fase = azar(p.indice, p.k) * 1000
    local s: number
    local adelante: boolean
    if p.clase == "cruza" and ruta.cruce then
        -- Cruza al empezar el verde de su eje; una vez por ciclo, alternando de lado.
        local C = Config.v.CicloSemaforoSegundos
        local cruce = cruces[ruta.cruce]
        v = math.max(v, ruta.largo / (C - TraficoCalle.AMBAR - 1)) -- termina antes del ámbar
        local u = (t + cruce.fase) % (2 * C) - ruta.eje * C
        local ciclo = math.floor((t + cruce.fase) / (2 * C))
        local avance = if u >= 0 and u < C then math.min(u * v, ruta.largo) else ruta.largo
        if u < 0 then
            avance = 0 -- todavía no le toca en este ciclo
        end
        adelante = (ciclo + p.k) % 2 == 0
        s = if adelante then avance else ruta.largo - avance
    else
        local recorrido = (fase + v * t) % (2 * ruta.largo)
        adelante = recorrido < ruta.largo
        s = if adelante then recorrido else 2 * ruta.largo - recorrido
    end
    local pos, dir = TraficoCalle.sobre(ruta.puntos, ruta.acum, s)
    -- Los caminantes van un poco a la derecha de la línea (no todos en fila india).
    local lado = (azar(p.k, 3) - 0.5) * 1.6 / Config.v.MetrosPorStud
    pos += Vector3.new(-dir.Z, 0, dir.X) * lado
    return pos, if adelante then dir else -dir
end

return PersonasCalle
