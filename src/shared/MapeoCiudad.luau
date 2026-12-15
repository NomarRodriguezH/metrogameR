--!strict
-- Mapeo de la ciudad de cajas al mundo (resolucion-huecos H-13; Fase 03 §3.5).
--
-- Cada edificio y vialidad de DatosCiudad viene relativo a su vía de referencia (A o 9):
-- cadenamiento s (m reales en la traza SGIRPC) y distancia lateral l (+ a la derecha).
--
-- Hipótesis A (por defecto):
-- - Capa cercana (|l| ≤ RadioCorredorCiudadCercanaMetros): posición (s/F, l real). El frente
--   (dimensión a lo largo de la vía) se escala por F^-ExponenteFrenteCercano y el sobrante se
--   ralea por prioridad: referencias y altos, esquinas, resto.
-- - Capa media: compresión uniforme con F a partir del borde de la capa cercana (continua), y
--   altura × FactorExageracionAlturaEdificios.
-- Hipótesis B: compresión uniforme con F en todas las capas; la capa media con exageración.
-- Las vialidades conservan su sección real en ambas (son objetos a escala de avatar).
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosCiudad = require(script.Parent.DatosCiudad)
local Polilinea = require(script.Parent.Polilinea)
local Traza = require(script.Parent.Traza)

export type Caja = {
    cframe: CFrame,
    tamano: Vector3,
    banda: string, -- "cercana" | "media"
    osm: boolean,
    prio: number,
    ref: string,
    d: number, -- cadenamiento de juego (studs) en su vía de referencia
}

export type Vialidad = {
    nombre: string,
    tipo: string,
    carriles: number,
    sentido: string,
    velocidad: number,
    puente: boolean,
    puntos: { Vector3 }, -- eje en el mundo (Y = altura de la calzada)
    anchoStuds: number,
    ref: string,
    d: number,
}

local REFS = { "A", "9" }

local MapeoCiudad = {}
MapeoCiudad.__index = MapeoCiudad

function MapeoCiudad.nuevo(
    F: number,
    hipotesis: string,
    trazas: { [string]: any }?,
    rangos: { [string]: { number } }?
)
    assert(hipotesis == "A" or hipotesis == "B", "MapeoCiudad: hipótesis " .. tostring(hipotesis))
    local tr = trazas or {}
    for _, ref in REFS do
        if not tr[ref] then
            tr[ref] = Traza.nuevo(ref, F)
        end
    end
    return setmetatable({
        F = F,
        hipotesis = hipotesis,
        trazas = tr,
        radio = Config.v.RadioCorredorCiudadCercanaMetros,
        rangos = rangos,
    }, MapeoCiudad)
end

-- Lateral de juego (m) para una lateral real l.
function MapeoCiudad.lateralJuego(self: any, l: number): number
    local r = self.radio
    local a = math.abs(l)
    if a <= r then
        return l
    end
    local signo = if l < 0 then -1 else 1
    return signo * (r + (a - r) / self.F)
end

-- (ref, s, l, h) → posición en el mundo, rumbo de la vía en el plano (rad) y d (studs).
function MapeoCiudad.punto(self: any, ref: string, s: number, l: number, h: number): (Vector3, number, number)
    local tr = self.trazas[ref]
    local mps = Config.v.MetrosPorStud
    local d = tr:dDesdeSBase(s)
    if self.hipotesis == "A" then
        local p = tr:posicionLateral(d, self:lateralJuego(l))
        local t = tr:tangente(d)
        return Vector3.new(p.X, h / mps, p.Z), math.atan2(-t.Z, t.X), d
    end
    local x, y, dx, dy = Polilinea.punto(tr.base, s)
    local px, py = x + l * dy, y - l * dx
    return Vector3.new(px / self.F / mps, h / mps, -py / self.F / mps), math.atan2(dy, dx), d
end

-- Punto del plano local (x, y en m reales) en hipótesis B (uniforme).
function MapeoCiudad.plano(self: any, x: number, y: number, h: number): Vector3
    local mps = Config.v.MetrosPorStud
    return Vector3.new(x / self.F / mps, h / mps, -y / self.F / mps)
end

-- Cajas de edificios ya mapeadas y raleadas. filtro opcional: function(ref, d) -> boolean.
function MapeoCiudad.edificios(self: any): { Caja }
    local mps = Config.v.MetrosPorStud
    local F = self.F
    local frente = F ^ -Config.v.ExponenteFrenteCercano
    local exagera = Config.v.FactorExageracionAlturaEdificios
    local candidatas: { Caja } = {}
    for _, e in DatosCiudad.Edificios do
        local ref = REFS[e[1]]
        local s, l, ang, a, b, h = e[2], e[3], e[4], e[5], e[6], e[7]
        local cercana = math.abs(l) <= self.radio
        local p, rumbo, d = self:punto(ref, s, l, 0)
        local sa, sb, sh = a, b, h
        if self.hipotesis == "A" and cercana then
            if math.abs(math.cos(ang)) >= math.abs(math.sin(ang)) then
                sa = a * frente
            else
                sb = b * frente
            end
        else
            sa, sb = a / F, b / F
        end
        if not cercana then
            sh = h * exagera
        end
        local tamano = Vector3.new(math.max(sa, 1) / mps, sh / mps, math.max(sb, 1) / mps)
        local cf = CFrame.new(p + Vector3.new(0, tamano.Y / 2, 0)) * CFrame.Angles(0, rumbo + ang, 0)
        table.insert(candidatas, {
            cframe = cf,
            tamano = tamano,
            banda = if cercana then "cercana" else "media",
            osm = e[8] == 1,
            prio = e[9],
            ref = ref,
            d = d,
        })
    end
    candidatas = MapeoCiudad.despejar(self, candidatas)
    if self.hipotesis ~= "A" then
        return candidatas
    end
    return MapeoCiudad.ralear(candidatas)
end

-- Despeje de vías: quita las cajas que caen sobre la vía o los andenes de A o de 9. En el nodo
-- de Pantitlán las dos referencias se mapean distinto y un edificio ubicado respecto a una línea
-- puede caer sobre la otra. rangos: { [linea] = { d0, d1 } } en studs; sin rangos, toda la traza.
function MapeoCiudad.despejar(self: any, cajas: { Caja }, rangos: { [string]: { number } }?): { Caja }
    local mps = Config.v.MetrosPorStud
    local libre = 12 / mps -- medio ancho de vía y andenes, con holgura
    local CELDA = 64
    local rejilla: { [number]: { Vector3 } } = {}
    local function clave(i: number, j: number): number
        return (i + 100000) * 200000 + (j + 100000)
    end
    for _, ref in REFS do
        local tr = self.trazas[ref]
        local r = (rangos and rangos[ref]) or (self.rangos and self.rangos[ref])
        local d0 = if r then math.min(r[1], r[2]) else 0
        local d1 = if r then math.max(r[1], r[2]) else tr:longitud()
        local d = d0
        while d <= d1 do
            local p = tr:posicion(d, 0)
            local k = clave(math.floor(p.X / CELDA), math.floor(p.Z / CELDA))
            local lista = rejilla[k]
            if not lista then
                lista = {}
                rejilla[k] = lista
            end
            table.insert(lista, p)
            d += 8
        end
    end
    local quedan: { Caja } = {}
    for _, c in cajas do
        local p = c.cframe.Position
        local radio = libre + math.sqrt(c.tamano.X ^ 2 + c.tamano.Z ^ 2) / 2
        local i0, i1 = math.floor((p.X - radio) / CELDA), math.floor((p.X + radio) / CELDA)
        local j0, j1 = math.floor((p.Z - radio) / CELDA), math.floor((p.Z + radio) / CELDA)
        local choca = false
        for i = i0, i1 do
            for j = j0, j1 do
                for _, q in rejilla[clave(i, j)] or {} do
                    if (Vector3.new(q.X - p.X, 0, q.Z - p.Z)).Magnitude < radio then
                        choca = true
                        break
                    end
                end
                if choca then
                    break
                end
            end
            if choca then
                break
            end
        end
        if not choca then
            table.insert(quedan, c)
        end
    end
    return quedan
end

-- Raleo (H-13): orden por prioridad y altura; se descarta lo que se traslapa con lo aceptado.
function MapeoCiudad.ralear(cajas: { Caja }): { Caja }
    local orden = table.create(#cajas)
    for i = 1, #cajas do
        orden[i] = i
    end
    table.sort(orden, function(i, j)
        local a, b = cajas[i], cajas[j]
        if a.prio ~= b.prio then
            return a.prio > b.prio
        end
        if a.tamano.Y ~= b.tamano.Y then
            return a.tamano.Y > b.tamano.Y
        end
        return i < j
    end)
    local CELDA = 40
    local rejilla: { [number]: { { number } } } = {}
    local function clave(i: number, j: number): number
        return (i + 100000) * 200000 + (j + 100000)
    end
    local aceptadas: { Caja } = {}
    for _, k in orden do
        local c = cajas[k]
        local r = c.cframe.RightVector
        local f = c.cframe.LookVector
        local mx = (math.abs(r.X) * c.tamano.X + math.abs(f.X) * c.tamano.Z) / 2 * 0.92
        local mz = (math.abs(r.Z) * c.tamano.X + math.abs(f.Z) * c.tamano.Z) / 2 * 0.92
        local p = c.cframe.Position
        local caja = { p.X - mx, p.Z - mz, p.X + mx, p.Z + mz }
        local i0, i1 = math.floor(caja[1] / CELDA), math.floor(caja[3] / CELDA)
        local j0, j1 = math.floor(caja[2] / CELDA), math.floor(caja[4] / CELDA)
        local choca = false
        for i = i0, i1 do
            for j = j0, j1 do
                for _, o in rejilla[clave(i, j)] or {} do
                    if caja[1] < o[3] and caja[3] > o[1] and caja[2] < o[4] and caja[4] > o[2] then
                        choca = true
                        break
                    end
                end
                if choca then
                    break
                end
            end
            if choca then
                break
            end
        end
        if not choca or c.banda ~= "cercana" then
            table.insert(aceptadas, c)
            for i = i0, i1 do
                for j = j0, j1 do
                    local kk = clave(i, j)
                    local lista = rejilla[kk]
                    if not lista then
                        lista = {}
                        rejilla[kk] = lista
                    end
                    table.insert(lista, caja)
                end
            end
        end
    end
    return aceptadas
end

-- Vialidades mapeadas: eje en el mundo con su altura (puentes) y ancho real.
function MapeoCiudad.vialidades(self: any): { Vialidad }
    local mps = Config.v.MetrosPorStud
    local ancho = Config.v.AnchoCarrilMetros
    local lista: { Vialidad } = {}
    for _, v in DatosCiudad.Vias do
        local puntos = {}
        local dMedio = 0
        local n = #v.puntos // 2
        for i = 1, n do
            local p, d
            if self.hipotesis == "A" then
                p, _, d = self:punto(v.ref, v.sl[2 * i - 1], v.sl[2 * i], v.h)
            else
                p = self:plano(v.puntos[2 * i - 1], v.puntos[2 * i], v.h)
                d = self.trazas[v.ref]:dDesdeSBase(v.sl[2 * i - 1])
            end
            puntos[i] = p
            if i == (n + 1) // 2 then
                dMedio = d
            end
        end
        table.insert(lista, {
            nombre = v.nombre,
            tipo = v.tipo,
            carriles = v.carriles,
            sentido = v.sentido,
            velocidad = v.velocidad,
            puente = v.puente,
            puntos = puntos,
            anchoStuds = v.carriles * ancho / mps,
            ref = v.ref,
            d = dMedio,
        })
    end
    return lista
end

return MapeoCiudad
