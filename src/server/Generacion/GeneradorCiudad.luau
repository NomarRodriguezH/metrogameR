--!strict
-- Ciudad de cajas de la rebanada (Fase 03 §3.5). Contrato:
-- generar(padre, { escala?, hipotesis?, geometria?, aberturas? }) -> Model.
--
-- - Suelo en losas (árbol cuaternario) con huecos en trincheras y andenes subterráneos.
-- - Vialidades del corredor con su sección real; los puentes (el Periférico sobre la Línea A
--   en Canal de San Juan) como tablero con columnas.
-- - Edificios de DatosCiudad mapeados con MapeoCiudad (hipótesis A o B), en bloques
--   `Ciudad_<idTramo>` (capa cercana) y `CiudadMedia_<idTramo>`.
-- No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)
local MapeoCiudad = require(Compartido.MapeoCiudad)

local Cajas = require(script.Parent.Cajas)
local G = Cajas.GRIS

local GeneradorCiudad = {}

export type Abertura = { a: Vector3, b: Vector3, medio: number }
export type Opciones = {
    escala: number?,
    hipotesis: string?,
    geometria: any?,
    aberturas: { Abertura }?,
}

local function distSegmento(p: Vector3, a: Vector3, b: Vector3): number
    local ab = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
    local ap = Vector3.new(p.X - a.X, 0, p.Z - a.Z)
    local l2 = ab:Dot(ab)
    local t = if l2 > 0 then math.clamp(ap:Dot(ab) / l2, 0, 1) else 0
    return (ap - ab * t).Magnitude
end

-- ¿La caja cuadrada (centro c, medio lado h) toca alguna abertura?
local function tocaAbertura(c: Vector3, h: number, aberturas: { Abertura }): boolean
    local radio = h * math.sqrt(2)
    for _, ab in aberturas do
        if distSegmento(c, ab.a, ab.b) < ab.medio + radio then
            return true
        end
    end
    return false
end

local function suelo(
    padre: Instance,
    x0: number,
    z0: number,
    lado: number,
    aberturas: { Abertura },
    minimo: number
): number
    local h = lado / 2
    local c = Vector3.new(x0 + h, 0, z0 + h)
    if not tocaAbertura(c, h, aberturas) then
        Cajas.caja(padre, "Suelo", CFrame.new(c - Vector3.new(0, 1, 0)), Vector3.new(lado, 2, lado), {
            color = G.suelo,
            material = Enum.Material.Concrete,
        })
        return 1
    end
    if lado <= minimo then
        -- Dentro de una abertura: se deja libre si el centro está dentro; si no, se pone.
        for _, ab in aberturas do
            if distSegmento(c, ab.a, ab.b) < ab.medio then
                return 0
            end
        end
        Cajas.caja(padre, "Suelo", CFrame.new(c - Vector3.new(0, 1, 0)), Vector3.new(lado, 2, lado), {
            color = G.suelo,
            material = Enum.Material.Concrete,
        })
        return 1
    end
    local n = 0
    for _, dx in { 0, h } do
        for _, dz in { 0, h } do
            n += suelo(padre, x0 + dx, z0 + dz, h, aberturas, minimo)
        end
    end
    return n
end

function GeneradorCiudad.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local hip = (opciones and opciones.hipotesis) or Escala.hipotesis()
    local geo = (opciones and opciones.geometria) or GeometriaRebanada.nuevo(F)
    local aberturas = (opciones and opciones.aberturas) or {}
    local mps = Config.v.MetrosPorStud
    local rangos = {}
    for linea, r in geo.rangos do
        rangos[linea] = { r.d0, r.d1 }
    end
    local mapeo = MapeoCiudad.nuevo(F, hip, geo.trazas, rangos)

    local modelo = Instance.new("Model")
    modelo.Name = "Ciudad"

    -- Edificios.
    local edificios = mapeo:edificios()
    local xmin, xmax, zmin, zmax = math.huge, -math.huge, math.huge, -math.huge
    for _, c in edificios do
        local nombre = (if c.banda == "cercana" then "Ciudad_" else "CiudadMedia_") .. geo:tramo(c.ref, c.d)
        local bloque = Cajas.bloque(modelo, nombre)
        local p = Cajas.caja(bloque, "Edificio", c.cframe, c.tamano, {
            color = if c.osm then G.edificioOsm else G.edificio,
            material = Enum.Material.Concrete,
        })
        if c.prio >= 2 then
            p:SetAttribute("Prioridad", c.prio)
        end
        local pos = c.cframe.Position
        xmin, xmax = math.min(xmin, pos.X), math.max(xmax, pos.X)
        zmin, zmax = math.min(zmin, pos.Z), math.max(zmax, pos.Z)
    end

    -- Vialidades: calzada a ras de suelo; puentes con tablero y columnas.
    local vialidades = mapeo:vialidades()
    local bloqueCalles = Cajas.bloque(modelo, "Vialidades")
    for _, v in vialidades do
        local pts = {}
        for i, p in v.puntos do
            pts[i] = p + Vector3.new(0, if v.puente then -0.6 / mps else 0.03, 0)
        end
        local alto = if v.puente then 1.2 / mps else 0.1
        Cajas.cinta(bloqueCalles, if v.puente then "Puente" else "Calzada", pts, v.anchoStuds, alto, {
            color = if v.puente then G.concreto else G.calle,
            material = Enum.Material.Asphalt,
            colision = v.puente,
        }, 0.5)
        if v.puente then
            -- Columnas cada 30 m de juego; rampas de acceso: tramo de 40 m que baja a 0.
            local largo = 0
            for i = 2, #v.puntos do
                local a, b = v.puntos[i - 1], v.puntos[i]
                local seg = (b - a).Magnitude
                local x = math.ceil(largo / (30 / mps)) * (30 / mps) - largo
                while x < seg do
                    local p = a + (b - a).Unit * x
                    Cajas.caja(
                        bloqueCalles,
                        "ColumnaPuente",
                        CFrame.new(Vector3.new(p.X, p.Y / 2 - 0.6 / mps, p.Z)),
                        Vector3.new(4, math.max(p.Y - 1.2 / mps, 1), 4),
                        {
                            color = G.concreto,
                        }
                    )
                    x += 30 / mps
                end
                largo += seg
            end
            for _, extremo in { 1, #v.puntos } do
                local p = v.puntos[extremo]
                local otro = v.puntos[if extremo == 1 then 2 else #v.puntos - 1]
                local fuera = (p - otro)
                fuera = Vector3.new(fuera.X, 0, fuera.Z).Unit
                local suelo0 = Vector3.new(p.X, 0, p.Z) + fuera * (40 / mps)
                Cajas.escalera(bloqueCalles, "RampaPuente", suelo0, p, v.anchoStuds, {
                    color = G.concreto,
                    colision = false,
                })
            end
        end
    end

    -- Suelo: cubre la extensión de la ciudad y la vía con losas de hasta 2048 studs.
    local bloqueSuelo = Cajas.bloque(modelo, "Suelo")
    for _, linea in { "A", "9" } do
        local r = geo.rangos[linea]
        for _, d in { r.d0, r.d1 } do
            local p = geo.trazas[linea]:posicion(d, 0)
            xmin, xmax = math.min(xmin, p.X), math.max(xmax, p.X)
            zmin, zmax = math.min(zmin, p.Z), math.max(zmax, p.Z)
        end
    end
    local margen = 200
    xmin, zmin, xmax, zmax = xmin - margen, zmin - margen, xmax + margen, zmax + margen
    local lado = 2048
    local losas = 0
    local x = math.floor(xmin / lado) * lado
    while x < xmax do
        local z = math.floor(zmin / lado) * lado
        while z < zmax do
            losas += suelo(bloqueSuelo, x, z, lado, aberturas, 32)
            z += lado
        end
        x += lado
    end

    modelo:SetAttribute("Escala", F)
    modelo:SetAttribute("Hipotesis", hip)
    modelo:SetAttribute("Edificios", #edificios)
    modelo:SetAttribute("Vialidades", #vialidades)
    modelo:SetAttribute("LosasSuelo", losas)
    modelo.Parent = padre
    return modelo
end

return GeneradorCiudad
