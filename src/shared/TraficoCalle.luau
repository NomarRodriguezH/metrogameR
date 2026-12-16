--!strict
-- Tráfico de calle de la Fase 12 (fase-12 §3.3; vista-ciudad §4.1). Decorado del cliente: no
-- pasa por la red ni por el servidor.
--
-- - Carriles de DatosCarriles (studs del mundo, hipótesis A, F = 2): uno por sentido y carril,
--   circulando en el sentido de sus puntos. Un carril sigue en otro cuyo inicio está junto a su
--   fin (conexiones).
-- - Semáforos en los cruces: dos ejes (este–oeste y norte–sur, según el rumbo del carril al
--   llegar). Verde de CicloSemaforoSegundos por eje con 3 s de ámbar y todo rojo entre ejes, así
--   que dos ejes nunca tienen paso a la vez.
-- - Seguimiento tipo IDM simplificado: velocidad deseada del carril, hueco mínimo
--   (DistanciaSeguimientoMetros) más hueco de tiempo (TiempoSeguimientoSegundos), aceleración y
--   frenado acotados (DesaceleracionTraficoMS2). Un vehículo frena ante el de adelante y ante la
--   línea de alto en rojo; nunca se encima con el de adelante.
-- - Reserva fija: solo se simulan los carriles cerca de la cámara; el cupo depende de la franja
--   (DensidadTraficoPorFranja). Al llegar al final sin conexión, el vehículo reaparece al inicio
--   de otro carril activo con espacio (reciclaje).
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Parada = { s: number, cruce: number, eje: number }

export type Carril = {
    id: string,
    tipo: string,
    nombre: string,
    puntos: { Vector3 },
    acum: { number },
    largo: number,
    velocidad: number, -- studs/s
    paradas: { Parada },
    siguientes: { number },
    min: Vector3,
    max: Vector3,
}

export type Cruce = { punto: Vector3, fase: number }

export type Vehiculo = {
    id: number,
    tipo: string,
    largo: number, -- studs
    carril: number, -- 0 = libre (en la reserva)
    s: number, -- defensa delantera sobre el carril (studs)
    v: number, -- studs/s
}

export type Sim = {
    carriles: { Carril },
    cruces: { Cruce },
    vehiculos: { Vehiculo },
    activos: { [number]: boolean },
    porCarril: { [number]: { Vehiculo } },
    semilla: number,
    tiempo: number,
}

local TraficoCalle = {}

TraficoCalle.AMBAR = 3 -- s
TraficoCalle.RADIO_CRUCE_METROS = 25 -- un carril «pasa» por un cruce si se acerca a menos de esto
TraficoCalle.ALTO_MARGEN_METROS = 4 -- la línea de alto va antes del borde de la calle transversal
TraficoCalle.CONEXION_STUDS = 20

-- Mezcla de tipos (vista-ciudad §4.1): autos, taxis, microbuses, autobuses, carga y motos.
TraficoCalle.MEZCLA = {
    { tipo = "compacto", peso = 0.24 },
    { tipo = "sedan", peso = 0.22 },
    { tipo = "taxi", peso = 0.16 },
    { tipo = "microbus", peso = 0.12 },
    { tipo = "autobus", peso = 0.06 },
    { tipo = "carga", peso = 0.12 },
    { tipo = "moto", peso = 0.08 },
}

local function azar(a: number, b: number): number
    local x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
    return x - math.floor(x)
end

local function plano(v: Vector3): Vector3
    return Vector3.new(v.X, 0, v.Z)
end

-- Eje del semáforo según el rumbo: 0 = este–oeste, 1 = norte–sur.
function TraficoCalle.eje(direccion: Vector3): number
    return if math.abs(direccion.X) >= math.abs(direccion.Z) then 0 else 1
end

-- ¿El eje tiene verde en el cruce en el tiempo t? (Con ámbar cuenta como rojo para quien
-- todavía puede frenar; el que ya cruzó la línea sigue.)
function TraficoCalle.verde(cruce: Cruce, eje: number, t: number, conAmbar: boolean?): boolean
    local C = Config.v.CicloSemaforoSegundos
    local u = (t + cruce.fase) % (2 * C)
    local inicio = eje * C
    local fin = inicio + C - (if conAmbar then 0 else TraficoCalle.AMBAR)
    return u >= inicio and u < fin
end

-- Punto y dirección en el cadenamiento s de una polilínea.
local function sobre(puntos: { Vector3 }, acum: { number }, s: number): (Vector3, Vector3)
    local lo, hi = 1, #acum - 1
    while lo < hi do
        local m = (lo + hi + 1) // 2
        if acum[m] <= s then
            lo = m
        else
            hi = m - 1
        end
    end
    local a, b = puntos[lo], puntos[lo + 1]
    local l = acum[lo + 1] - acum[lo]
    local u = if l > 0 then math.clamp((s - acum[lo]) / l, 0, 1) else 0
    local d = b - a
    return a + d * u, if d.Magnitude > 1e-6 then d.Unit else Vector3.xAxis
end
TraficoCalle.sobre = sobre

local function puntos(lista: { number }): { Vector3 }
    local r = {}
    for i = 1, #lista, 3 do
        table.insert(r, Vector3.new(lista[i], lista[i + 1], lista[i + 2]))
    end
    return r
end

-- Carriles y cruces de uno o varios corredores de DatosCarriles.
function TraficoCalle.preparar(corredores: { any }): ({ Carril }, { Cruce })
    local mps = Config.v.MetrosPorStud
    local velocidades = Config.v.VelocidadesPorTipoVia
    local carriles: { Carril } = {}
    local cruces: { Cruce } = {}
    for _, datos in corredores do
        for _, c in datos.Cruces do
            table.insert(cruces, { punto = Vector3.new(c[1], c[2], c[3]), fase = c[5] or 0 })
        end
        for _, k in datos.Carriles do
            local pts = puntos(k.puntos)
            if #pts >= 2 then
                local acum = { 0 }
                local mn, mx = pts[1], pts[1]
                for i = 2, #pts do
                    acum[i] = acum[i - 1] + (pts[i] - pts[i - 1]).Magnitude
                    mn = mn:Min(pts[i])
                    mx = mx:Max(pts[i])
                end
                local vel = k.velocidad
                if not vel or vel <= 0 then
                    vel = (velocidades[k.tipo] or 30) * 0.8 / 3.6 / mps
                end
                table.insert(carriles, {
                    id = k.id,
                    tipo = k.tipo,
                    nombre = k.nombre or "",
                    puntos = pts,
                    acum = acum,
                    largo = acum[#acum],
                    velocidad = vel,
                    paradas = {},
                    siguientes = {},
                    min = mn,
                    max = mx,
                })
            end
        end
    end
    -- Paradas: dónde cada carril pasa por un cruce (el punto más cercano del carril al cruce).
    local radio = TraficoCalle.RADIO_CRUCE_METROS / mps
    local margen = TraficoCalle.ALTO_MARGEN_METROS / mps
    for _, c in carriles do
        for ic, cruce in cruces do
            local p = cruce.punto
            if
                p.X >= c.min.X - radio
                and p.X <= c.max.X + radio
                and p.Z >= c.min.Z - radio
                and p.Z <= c.max.Z + radio
            then
                local mejor, sMejor = math.huge, 0
                for i = 1, #c.puntos - 1 do
                    local a, b = plano(c.puntos[i]), plano(c.puntos[i + 1])
                    local ab = b - a
                    local l2 = ab:Dot(ab)
                    local u = if l2 > 0 then math.clamp((plano(p) - a):Dot(ab) / l2, 0, 1) else 0
                    local d = (a + ab * u - plano(p)).Magnitude
                    if d < mejor then
                        mejor, sMejor = d, c.acum[i] + math.sqrt(l2) * u
                    end
                end
                if mejor <= radio then
                    local _, dir = sobre(c.puntos, c.acum, sMejor)
                    -- s guarda por ahora el punto más cercano al cruce; abajo se recorre a la línea.
                    table.insert(
                        c.paradas,
                        { s = sMejor, cruce = ic, eje = TraficoCalle.eje(dir), d = mejor } :: any
                    )
                end
            end
        end
    end
    -- Medio ancho de cada calle en el cruce: el carril más alejado del punto en ese eje. La línea
    -- de alto de un eje va antes del borde de la calle del otro eje.
    local medio: { [number]: { number } } = {}
    for _, c in carriles do
        for _, p in c.paradas do
            local m = medio[p.cruce] or { 0, 0 }
            medio[p.cruce] = m
            m[p.eje + 1] = math.max(m[p.eje + 1], (p :: any).d)
        end
    end
    for _, c in carriles do
        local validas = {}
        for _, p in c.paradas do
            local otro = medio[p.cruce][2 - p.eje]
            local s = p.s - otro - margen
            if s > 0 then
                table.insert(validas, { s = s, cruce = p.cruce, eje = p.eje })
            end
        end
        table.sort(validas, function(a, b)
            return a.s < b.s
        end)
        c.paradas = validas
    end
    -- Conexiones: el fin de un carril junto al inicio de otro (sin dar la vuelta en U).
    for i, c in carriles do
        local fin = c.puntos[#c.puntos]
        local _, dirFin = sobre(c.puntos, c.acum, c.largo)
        for j, o in carriles do
            if i ~= j and (plano(o.puntos[1]) - plano(fin)).Magnitude <= TraficoCalle.CONEXION_STUDS then
                local _, dirIni = sobre(o.puntos, o.acum, 0)
                if dirIni:Dot(dirFin) > -0.5 then
                    table.insert(c.siguientes, j)
                end
            end
        end
    end
    return carriles, cruces
end

-- Largo (studs) por tipo: de las medidas de los modelos (DatosCarriles.Vehiculos) si están.
function TraficoCalle.nuevo(
    carriles: { Carril },
    cruces: { Cruce },
    cupoMax: number,
    medidas: any?,
    semilla: number?
): Sim
    local vehiculos: { Vehiculo } = {}
    for i = 1, cupoMax do
        local r = azar(i, semilla or 1)
        local tipo = TraficoCalle.MEZCLA[1].tipo
        local acumulado = 0
        for _, m in TraficoCalle.MEZCLA do
            acumulado += m.peso
            if r <= acumulado then
                tipo = m.tipo
                break
            end
        end
        local largo = if medidas and medidas[tipo] then medidas[tipo].largo else 4.5 / Config.v.MetrosPorStud
        vehiculos[i] = { id = i, tipo = tipo, largo = largo, carril = 0, s = 0, v = 0 }
    end
    return {
        carriles = carriles,
        cruces = cruces,
        vehiculos = vehiculos,
        activos = {},
        porCarril = {},
        semilla = semilla or 1,
        tiempo = 0,
    }
end

-- Cupo de vehículos activos en la franja.
function TraficoCalle.cupo(total: number, franja: string?): number
    local d = Config.v.DensidadTraficoPorFranja
    local f = if franja and d[franja] then d[franja] else 0.6
    return math.floor(total * f + 0.5)
end

local function huecoMinimo(v: number): number
    local mps = Config.v.MetrosPorStud
    return Config.v.DistanciaSeguimientoMetros / mps + v * Config.v.TiempoSeguimientoSegundos
end

-- ¿Cabe un vehículo de largo L con la defensa en s del carril?
local function cabe(lista: { Vehiculo }, s: number, L: number): boolean
    local margen = Config.v.DistanciaSeguimientoMetros / Config.v.MetrosPorStud
    for _, o in lista do
        -- o ocupa [o.s − o.largo, o.s]; el nuevo ocuparía [s − L, s].
        if s - L < o.s + margen and o.s - o.largo < s + margen then
            return false
        end
    end
    return true
end

local function insertar(sim: Sim, veh: Vehiculo, ic: number, s: number)
    veh.carril = ic
    veh.s = s
    local lista = sim.porCarril[ic]
    if not lista then
        lista = {}
        sim.porCarril[ic] = lista
    end
    table.insert(lista, veh)
end

local function quitar(sim: Sim, veh: Vehiculo)
    local lista = sim.porCarril[veh.carril]
    if lista then
        local i = table.find(lista, veh)
        if i then
            table.remove(lista, i)
        end
    end
    veh.carril = 0
end

-- Reaparece el vehículo al inicio de un carril activo con espacio. Devuelve si pudo.
local function reaparecer(sim: Sim, veh: Vehiculo, intento: number): boolean
    local lista = {}
    for ic in sim.activos do
        table.insert(lista, ic)
    end
    if #lista == 0 then
        return false
    end
    table.sort(lista)
    for k = 0, math.min(#lista, 6) - 1 do
        local ic = lista[1 + math.floor(azar(veh.id + k, intento + sim.tiempo) * #lista) % #lista]
        local c = sim.carriles[ic]
        local s = veh.largo
        if c.largo > veh.largo * 2 and cabe(sim.porCarril[ic] or {}, s, veh.largo) then
            insertar(sim, veh, ic, s)
            veh.v = c.velocidad * 0.5
            return true
        end
    end
    return false
end

-- Elige los carriles activos (cerca de `centro`) y reparte el cupo. Los vehículos de carriles que
-- salen del radio vuelven a la reserva; los libres entran a carriles activos con espacio.
function TraficoCalle.poblar(sim: Sim, centro: Vector3, radio: number, cupo: number)
    local activos: { [number]: boolean } = {}
    for ic, c in sim.carriles do
        if
            centro.X > c.min.X - radio
            and centro.X < c.max.X + radio
            and centro.Z > c.min.Z - radio
            and centro.Z < c.max.Z + radio
        then
            activos[ic] = true
        end
    end
    sim.activos = activos
    local enUso = 0
    for _, veh in sim.vehiculos do
        if veh.carril ~= 0 and not activos[veh.carril] then
            quitar(sim, veh)
        end
        if veh.carril ~= 0 then
            enUso += 1
        end
    end
    -- Sobra cupo (bajó la franja): se retiran los que sobran, los de id más alto.
    for i = #sim.vehiculos, 1, -1 do
        if enUso <= cupo then
            break
        end
        local veh = sim.vehiculos[i]
        if veh.carril ~= 0 then
            quitar(sim, veh)
            enUso -= 1
        end
    end
    -- Falta: se colocan en carriles activos, repartidos a lo largo.
    local lista = {}
    for ic in activos do
        table.insert(lista, ic)
    end
    table.sort(lista)
    if #lista == 0 then
        return
    end
    for _, veh in sim.vehiculos do
        if enUso >= cupo then
            break
        end
        if veh.carril == 0 then
            for k = 0, 7 do
                local ic = lista[1 + math.floor(azar(veh.id, k + sim.tiempo) * #lista) % #lista]
                local c = sim.carriles[ic]
                local s = veh.largo + azar(k, veh.id) * math.max(c.largo - veh.largo, 0)
                if c.largo > veh.largo and cabe(sim.porCarril[ic] or {}, s, veh.largo) then
                    insertar(sim, veh, ic, s)
                    veh.v = c.velocidad * 0.6
                    enUso += 1
                    break
                end
            end
        end
    end
end

-- Avanza la simulación dt segundos en el tiempo absoluto t (para los semáforos).
-- factor: velocidad deseada × factor (lluvia, Fase 10).
function TraficoCalle.paso(sim: Sim, dt: number, t: number, factor: number?)
    local mps = Config.v.MetrosPorStud
    local A = Config.v.DesaceleracionTraficoMS2 / mps
    local f = factor or 1
    sim.tiempo = t
    local transferir: { { Vehiculo } } = {}
    for ic, lista in sim.porCarril do
        local c = sim.carriles[ic]
        table.sort(lista, function(a, b)
            return a.s > b.s
        end)
        for i, veh in lista do
            local v0 = c.velocidad * f
            local hueco = math.huge
            local vLider = 0
            if i > 1 then
                local lider = lista[i - 1]
                hueco = lider.s - lider.largo - veh.s
                vLider = lider.v
            end
            -- Línea de alto delante. En rojo siempre se detiene; en ámbar, solo si alcanza a frenar
            -- (el que ya no puede, pasa en ámbar). La línea cuenta como un vehículo detenido cuyo
            -- hueco mínimo ya está incluido: se detiene a ~1 m de ella.
            for _, p in c.paradas do
                if p.s >= veh.s - 0.5 then
                    local cruce = sim.cruces[p.cruce]
                    if not TraficoCalle.verde(cruce, p.eje, t) then
                        local d = p.s - veh.s
                        local ambar = TraficoCalle.verde(cruce, p.eje, t, true)
                        local frenado = veh.v * veh.v / (2 * A * 2)
                        if not ambar or d >= frenado then
                            local h = math.max(d, 0) + huecoMinimo(0) - 1 / mps
                            if h < hueco then
                                hueco, vLider = h, 0
                            end
                        end
                    end
                    break
                end
            end
            -- Al final del carril sigue de largo: pasa a una conexión libre o reaparece (abajo).
            local deseado = huecoMinimo(veh.v) + veh.v * (veh.v - vLider) / (2 * A)
            local a = A * (1 - (veh.v / math.max(v0, 0.1)) ^ 4)
            if hueco < math.huge then
                a -= A * (math.max(deseado, 0) / math.max(hueco, 0.01)) ^ 2
            end
            a = math.clamp(a, -4 * A, A)
            veh.v = math.max(0, veh.v + a * dt)
            local avance = veh.v * dt
            -- Nunca encima del de adelante.
            if i > 1 then
                local lider = lista[i - 1]
                avance = math.min(avance, math.max(lider.s - lider.largo - veh.s - 0.5, 0))
            end
            veh.s += avance
            if avance <= 0 and veh.v > 0 then
                veh.v = 0
            end
            if veh.s >= c.largo then
                table.insert(transferir, { veh })
            end
        end
    end
    for k, x in transferir do
        local veh = x[1]
        local c = sim.carriles[veh.carril]
        local exceso = veh.s - c.largo
        local ok = false
        for _, j in c.siguientes do
            if sim.activos[j] and cabe(sim.porCarril[j] or {}, math.max(exceso, 0), veh.largo) then
                quitar(sim, veh)
                insertar(sim, veh, j, math.max(exceso, 0))
                ok = true
                break
            end
        end
        if not ok then
            quitar(sim, veh)
            if not reaparecer(sim, veh, k) then
                veh.carril = 0
            end
        end
    end
end

-- CFrame de la caja del vehículo (centro, con su +X hacia adelante como los modelos de la
-- Fase 11). medidas: DatosCarriles.Vehiculos (cx = centro de la caja desde el eje trasero).
function TraficoCalle.cframe(sim: Sim, veh: Vehiculo, alto: number): CFrame
    local c = sim.carriles[veh.carril]
    local centro = math.max(veh.s - veh.largo / 2, 0)
    local p, dir = sobre(c.puntos, c.acum, centro)
    local base = CFrame.lookAt(p, p + Vector3.new(dir.X, 0, dir.Z))
    return base * CFrame.new(0, alto / 2, 0) * CFrame.Angles(0, math.pi / 2, 0)
end

return TraficoCalle
