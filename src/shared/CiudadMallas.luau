--!strict
-- Mallas de la ciudad generadas en la Fase 11 (fase-12 §3.1). Lógica pura sobre
-- DatosCiudadMallas: qué mallas hay por corredor, cómo se llaman en el paquete importado, dónde
-- van, de qué color, qué bloques forman y cuánto cuestan. IntegracionCiudad (servidor) la usa
-- para colocar las MeshParts que importó la sesión de Studio.
--
-- Las mallas se generaron para F = 2 con la hipótesis A (decisión del dueño, Fase 03): con otra
-- escala o hipótesis no aplican y se queda la ciudad de cajas.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosCiudadMallas = require(script.Parent.DatosCiudadMallas)

export type Malla = {
    nombre: string, -- objeto del paquete .glb: <bloque>__<material>_<k>
    bloque: string,
    capa: string, -- "cercana" | "media" | "horizonte" | "lejana"
    material: string,
    color: Color3,
    centro: Vector3,
    tamano: Vector3,
    triangulos: number,
}

export type Bloque = {
    id: string,
    capa: string,
    mallas: { Malla },
    triangulos: number,
    min: Vector3,
    max: Vector3,
}

local CiudadMallas = {}

CiudadMallas.CORREDORES = { "LA", "L9", "JAM", "LB" }

local cache: { [string]: { Malla } } = {}

local function colorHex(h: string): Color3
    local r = tonumber(string.sub(h, 1, 2), 16) or 136
    local g = tonumber(string.sub(h, 3, 4), 16) or 136
    local b = tonumber(string.sub(h, 5, 6), 16) or 136
    return Color3.fromRGB(r, g, b)
end

-- ¿Las mallas valen para esta escala e hipótesis?
function CiudadMallas.aplica(F: number, hipotesis: string): boolean
    local meta = DatosCiudadMallas.Meta
    return math.abs(F - meta.F) < 1e-6
        and hipotesis == meta.hipotesis
        and math.abs(Config.v.MetrosPorStud - meta.metrosPorStud) < 1e-9
end

-- Mallas de un corredor ("LA", "L9" o "horizonte").
function CiudadMallas.mallas(corredor: string): { Malla }
    local hecho = cache[corredor]
    if hecho then
        return hecho
    end
    local datos = (DatosCiudadMallas.Corredores :: any)[corredor]
    assert(datos, "CiudadMallas: corredor desconocido " .. corredor)
    local lista: { Malla } = {}
    for i, m in datos.Mallas do
        local v = m.v
        lista[i] = {
            nombre = m.n,
            bloque = m.b,
            capa = m.c,
            material = m.m,
            color = colorHex(m.h),
            centro = Vector3.new(v[1], v[2], v[3]),
            -- Una malla plana (calle) tiene alto 0: MeshPart necesita un mínimo positivo.
            tamano = Vector3.new(math.max(v[4], 0.05), math.max(v[5], 0.05), math.max(v[6], 0.05)),
            triangulos = v[7],
        }
    end
    cache[corredor] = lista
    return lista
end

-- Bloques de un corredor con su caja envolvente (studs) y triángulos.
function CiudadMallas.bloques(corredor: string): { Bloque }
    local por: { [string]: Bloque } = {}
    local orden: { string } = {}
    for _, m in CiudadMallas.mallas(corredor) do
        local b = por[m.bloque]
        local a, z = m.centro - m.tamano / 2, m.centro + m.tamano / 2
        if not b then
            b = { id = m.bloque, capa = m.capa, mallas = {}, triangulos = 0, min = a, max = z }
            por[m.bloque] = b
            table.insert(orden, m.bloque)
        end
        table.insert(b.mallas, m)
        b.triangulos += m.triangulos
        b.min = b.min:Min(a)
        b.max = b.max:Max(z)
    end
    table.sort(orden)
    local lista = {}
    for i, id in orden do
        lista[i] = por[id]
    end
    return lista
end

-- ¿El punto (X, Z) cae bajo un bloque de la capa cercana o media del corredor? Se usa para
-- retirar las cajas grises que la ciudad de mallas reemplaza.
function CiudadMallas.cubre(bloques: { Bloque }, p: Vector3, margen: number?): boolean
    local m = margen or 0
    for _, b in bloques do
        if b.capa == "cercana" or b.capa == "media" then
            if p.X >= b.min.X - m and p.X <= b.max.X + m and p.Z >= b.min.Z - m and p.Z <= b.max.Z + m then
                return true
            end
        end
    end
    return false
end

-- Presupuestos (fase-12 §3.7): triángulos y piezas por bloque contra Config.
export type Revision = { bloque: string, triangulos: number, piezas: number, dentro: boolean }

function CiudadMallas.presupuestos(corredor: string): ({ Revision }, Revision?)
    local maxTri = Config.v.PresupuestoTriangulosPorBloque
    local maxPiezas = Config.v.PresupuestoInstanciasPorBloque
    local maxMalla = Config.v.TriangulosMaxMalla
    local lista: { Revision } = {}
    local peor: Revision? = nil
    for _, b in CiudadMallas.bloques(corredor) do
        local mallaOk = true
        for _, m in b.mallas do
            if m.triangulos > maxMalla then
                mallaOk = false
            end
        end
        local r = {
            bloque = b.id,
            triangulos = b.triangulos,
            piezas = #b.mallas,
            dentro = mallaOk and b.triangulos <= maxTri and #b.mallas <= maxPiezas,
        }
        table.insert(lista, r)
        if not peor or r.triangulos > (peor :: Revision).triangulos then
            peor = r
        end
    end
    return lista, peor
end

return CiudadMallas
