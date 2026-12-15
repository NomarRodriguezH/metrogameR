--!strict
-- Traza 3D de una línea (resolucion-huecos H-08, H-18, H-23; Fase 02 §3.7).
--
-- d: distancia en studs a lo largo de la vía (cadenamiento de juego).
-- Construcción:
-- 1. Traza SGIRPC (DatosRed.Trazas) suavizada con Catmull-Rom centrípeto, remuestreada cada
--    PasoRemuestreoTrazaMetros de juego.
-- 2. Ajuste por tramo (H-08): entre estaciones consecutivas, d avanza exactamente
--    metrosAStuds(distancia_traza_m); fuera de las estaciones extremas, uniforme.
-- 3. Planta comprimida con F (Escala.planoAMundo); altura del Perfil (sin comprimir).
-- 4. Vía 1 (sentido de orden creciente) a la derecha del eje y vía 2 a la izquierda, separadas
--    EntreejeViasMetros a escala de avatar (circulación por la derecha).
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)
local Escala = require(script.Parent.Escala)
local Perfil = require(script.Parent.Perfil)
local Polilinea = require(script.Parent.Polilinea)

export type InfoEstacion = {
    id: string,
    d: number,
    sBase: number,
    ladoAnden: string,
    tipoAnden: string,
    provisional: boolean,
}

local Traza = {}
Traza.__index = Traza

-- Tipo de andén desde el ADN (tipo_anden) o provisional por defecto.
local function tipoAnden(e: any): (string, boolean)
    local t = e.tipo_anden
    if type(t) ~= "string" then
        return "laterales", true
    end
    local l = string.lower(t)
    -- «lateral» primero: «dos andenes laterales y dos vías centrales» es de andenes laterales.
    if string.find(l, "lateral") then
        return "laterales", false
    end
    if string.find(l, "tres v") then
        return "tres_vias", false -- dos andenes isla y tres vías (H-17)
    end
    if string.find(l, "isla") or string.find(l, "central") then
        return "isla", false
    end
    return "laterales", false
end

function Traza.nuevo(linea: string, F: number?)
    local f = F or Escala.factor()
    local mps = Config.v.MetrosPorStud
    local function aStuds(m: number): number
        return m / f / mps
    end
    local base = Polilinea.desdePlano(DatosRed.Trazas[linea])
    local paso = Config.v.PasoRemuestreoTrazaMetros * f
    local suave = Polilinea.suavizar(base, paso)

    -- Estaciones ordenadas con su distancia en la traza base y en la suavizada.
    local ids = DatosRed.Lineas[linea].estaciones
    local estaciones = {}
    for _, id in ids do
        local e = DatosRed.Estaciones[id]
        local sBase = Polilinea.proyectar(base, e.x_m, e.y_m)
        local sSuave = Polilinea.proyectar(suave, e.x_m, e.y_m)
        table.insert(estaciones, { id = id, e = e, sBase = sBase, sSuave = sSuave })
    end
    table.sort(estaciones, function(a, b)
        return a.sSuave < b.sSuave
    end)

    -- Nudos del cadenamiento de juego: d en cada estación.
    local nudosS, nudosD, nudosB = {}, {}, {}
    local d0 = aStuds(estaciones[1].sSuave)
    for i, est in estaciones do
        local d = d0
        if i > 1 then
            local a, b = estaciones[i - 1], est
            local tramo = DatosRed.Tramos[string.format(
                "%s-%02d-%02d",
                a.e.linea == "A" and "LA" or a.e.linea == "B" and "LB" or "L" .. a.e.linea,
                math.min(a.e.orden, b.e.orden),
                math.max(a.e.orden, b.e.orden)
            )]
            local real = if tramo then tramo.distancia_traza_m else (b.sSuave - a.sSuave)
            d = nudosD[i - 1] + aStuds(real)
        end
        nudosS[i], nudosD[i], nudosB[i] = est.sSuave, d, est.sBase
    end

    local perfilEst = {}
    for _, est in estaciones do
        table.insert(
            perfilEst,
            { id = est.id, s = est.sBase, nivel = est.e.nivel_riel_m, tipo = est.e.tipo_estacion }
        )
    end
    table.sort(perfilEst, function(a, b)
        return a.s < b.s
    end)
    local perfil = Perfil.nuevo(linea, perfilEst, f)

    -- Entreeje por estación (Fase 03): las vías se abren para un andén isla o una terminal de
    -- tres vías con dos islas; los andenes laterales quedan por fuera del entreeje normal.
    local libre = Config.v.AnchoAndenMetros + Config.v.AnchoCarroMetros + 2 * Config.v.HolguraAndenMetros
    local aperturas = {}
    for i, est in estaciones do
        local tipo = tipoAnden(est.e)
        local e = nil
        if tipo == "isla" then
            e = libre
        elseif tipo == "tres_vias" then
            e = 2 * libre
        end
        if e and e > Config.v.EntreejeViasMetros then
            -- En una terminal, del lado de la cola las vías siguen abiertas hasta su fin.
            local cola = 0
            if est.e.es_terminal then
                cola = if i == 1 then -1 elseif i == #estaciones then 1 else 0
            end
            table.insert(aperturas, { d = nudosD[i], entreeje = e, cola = cola })
        end
    end

    local self = setmetatable({
        aperturas = aperturas,
        linea = linea,
        F = f,
        base = base,
        suave = suave,
        perfil = perfil,
        nudosS = nudosS,
        nudosD = nudosD,
        nudosB = nudosB,
        estaciones = estaciones,
        _largoD = nudosD[#nudosD] + aStuds(suave.longitud - nudosS[#nudosS]),
    }, Traza)
    return self
end

-- Punto de la polilínea con extrapolación recta más allá de sus extremos (colas de terminal y
-- portales que salen de la traza).
local function puntoExtendido(p: any, s: number): (number, number, number, number)
    local x, y, dx, dy = Polilinea.punto(p, s)
    if s < 0 then
        return x + dx * s, y + dy * s, dx, dy
    elseif s > p.longitud then
        local e = s - p.longitud
        return x + dx * e, y + dy * e, dx, dy
    end
    return x, y, dx, dy
end

-- Interpolación lineal por nudos (xs crecientes).
local function interp(xs: { number }, ys: { number }, x: number, pendienteFuera: number): number
    if x <= xs[1] then
        return ys[1] + (x - xs[1]) * pendienteFuera
    end
    if x >= xs[#xs] then
        return ys[#ys] + (x - xs[#xs]) * pendienteFuera
    end
    for i = 1, #xs - 1 do
        if x <= xs[i + 1] then
            local t = (x - xs[i]) / (xs[i + 1] - xs[i])
            return ys[i] + t * (ys[i + 1] - ys[i])
        end
    end
    return ys[#ys]
end

function Traza.longitud(self: any): number
    return self._largoD
end

-- d (studs) → s en la traza suavizada (m reales).
function Traza.sReal(self: any, d: number): number
    return interp(self.nudosD, self.nudosS, d, self.F * Config.v.MetrosPorStud)
end

-- s suavizada → d (studs).
function Traza.dDesdeSReal(self: any, s: number): number
    return interp(self.nudosS, self.nudosD, s, 1 / (self.F * Config.v.MetrosPorStud))
end

-- s en la traza base (SGIRPC, la de los datos) → d (studs).
function Traza.dDesdeSBase(self: any, sBase: number): number
    return interp(self.nudosB, self.nudosD, sBase, 1 / (self.F * Config.v.MetrosPorStud))
end

-- s suavizada → s en la traza base (para el Perfil y los segmentos).
function Traza.sBase(self: any, s: number): number
    return interp(self.nudosS, self.nudosB, s, 1)
end

-- Posición en el mundo. via: 0 = eje, 1 = sentido creciente (derecha), 2 = decreciente.
function Traza.posicion(self: any, d: number, via: number?): Vector3
    local s = self:sReal(d)
    local x, y, dx, dy = puntoExtendido(self.suave, s)
    local h = self.perfil:altura(self:sBase(s))
    local mps = Config.v.MetrosPorStud
    local p = Vector3.new(x / self.F / mps, h / mps, -y / self.F / mps)
    local lateral = self:lateralVia(d, via or 0)
    if lateral ~= 0 then
        local derecha = Vector3.new(dy, 0, dx) -- a la derecha del sentido creciente
        p += derecha * (lateral / mps)
    end
    return p
end

-- Entreeje (m, escala de avatar) en d: normal, o abierto en andenes isla y terminales de tres
-- vías, con transición suave de LongitudTransicionEntreejeMetros (en studs de juego).
function Traza.entreeje(self: any, d: number): number
    local base = Config.v.EntreejeViasMetros
    local mps = Config.v.MetrosPorStud
    local medio = Config.v.LongitudAndenMetros / 2 / mps
    local transicion = Config.v.LongitudTransicionEntreejeMetros / mps
    local e = base
    for _, a in self.aperturas do
        local x = math.abs(d - a.d)
        local k = 0
        if x <= medio or (a.cola ~= 0 and (d - a.d) * a.cola > 0) then
            k = 1
        elseif x < medio + transicion then
            local u = 1 - (x - medio) / transicion
            k = u * u * (3 - 2 * u)
        end
        e = math.max(e, base + (a.entreeje - base) * k)
    end
    return e
end

-- Desplazamiento lateral (m, + a la derecha del sentido creciente) de una vía en d.
-- via: 0 = eje (y vía central de una terminal de tres vías), 1 = derecha, 2 = izquierda.
function Traza.lateralVia(self: any, d: number, via: number): number
    if via == 1 then
        return self:entreeje(d) / 2
    elseif via == 2 then
        return -self:entreeje(d) / 2
    end
    return 0
end

-- Posición en el mundo con un desplazamiento lateral arbitrario (m) respecto al eje.
function Traza.posicionLateral(self: any, d: number, lateral: number): Vector3
    local p = self:posicion(d, 0)
    if lateral == 0 then
        return p
    end
    local s = self:sReal(d)
    local _, _, dx, dy = puntoExtendido(self.suave, s)
    return p + Vector3.new(dy, 0, dx) * (lateral / Config.v.MetrosPorStud)
end

-- Rumbo horizontal (vector unitario en el mundo) del sentido creciente en d.
function Traza.tangente(self: any, d: number): Vector3
    local s = self:sReal(d)
    local _, _, dx, dy = puntoExtendido(self.suave, s)
    return Vector3.new(dx, 0, -dy)
end

-- Marco (posición y orientación con rumbo y cabeceo) mirando en el sentido de marcha de la vía.
function Traza.marco(self: any, d: number, via: number?): CFrame
    local v = via or 1
    local delta = if v == 2 then -1 else 1
    local a = self:posicion(d, v)
    local b = self:posicion(d + delta, v)
    if (b - a).Magnitude < 1e-6 then
        return CFrame.new(a)
    end
    return CFrame.lookAt(a, b)
end

-- Información de una estación de la línea: d del centro y lado del andén por vía (H-18).
function Traza.estacion(self: any, id: string): InfoEstacion
    for i, est in self.estaciones do
        if est.id == id then
            local tipo, provisional = tipoAnden(est.e)
            -- Isla entre las vías: queda a la izquierda del sentido de marcha en ambas vías.
            -- Laterales: a la derecha.
            return {
                id = id,
                d = self.nudosD[i],
                sBase = est.sBase,
                ladoAnden = if tipo == "laterales" then "derecha" else "izquierda",
                tipoAnden = tipo,
                provisional = provisional,
            }
        end
    end
    error("Traza: la estación " .. id .. " no es de la línea " .. self.linea)
end

-- Distancias de dos estaciones.
function Traza.tramo(self: any, idA: string, idB: string): (number, number)
    return self:estacion(idA).d, self:estacion(idB).d
end

-- Radio mínimo de curva en planta (m de juego, escala de avatar) entre d0 y d1.
function Traza.radioMinimo(self: any, d0: number, d1: number, paso: number?): (number, number)
    local mps = Config.v.MetrosPorStud
    local p = paso or 20
    local minimo, donde = math.huge, d0
    local d = d0 + p
    while d < d1 - p do
        local a, b, c = self:posicion(d - p), self:posicion(d), self:posicion(d + p)
        local ab, bc, ca = (b - a).Magnitude, (c - b).Magnitude, (a - c).Magnitude
        local area2 = ((b - a):Cross(c - a)).Magnitude
        if area2 > 1e-6 then
            local r = ab * bc * ca / (2 * area2) * mps
            if r < minimo then
                minimo, donde = r, d
            end
        end
        d += p
    end
    return minimo, donde
end

return Traza
