--!strict
-- Perfil vertical de una línea (vista-ciudad §3): altura del riel en metros, sin comprimir, en
-- función de la distancia s en metros reales sobre la traza SGIRPC.
--
-- - Andenes planos: ±LongitudAndenMetros/2 de juego alrededor de cada estación (en s real eso es
--   ±L/2 · F, porque el andén va a escala de avatar y el cadenamiento está comprimido).
-- - Nivel por tramo según el tipo de segmento (Fase 01); en túnel entre estaciones subterráneas
--   se interpola su nivel, para no inventar rampas en las líneas profundas.
-- - Rampas centradas en cada cambio de nivel, con largo suficiente para no pasar de
--   PendienteMaximaJuego (con perfil suave, pendiente máxima = 1.5 · Δh / largo). Si una rampa no
--   cabe entre andenes, se acorta y se anota en `advertencias` con el tramo.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local DatosRed = require(script.Parent.DatosRed)

export type Rampa = {
    desde: number,
    hasta: number,
    h0: number,
    h1: number,
    pendienteJuego: number,
    cabe: boolean,
}
export type Perfil = {
    linea: string,
    F: number,
    rampas: { Rampa },
    advertencias: { string },
    altura: (self: Perfil, s: number) -> number,
}

local Perfil = {}
Perfil.__index = Perfil

local PASO_M = 10

local function suave(t: number): number
    return t * t * (3 - 2 * t)
end

-- estaciones: lista ordenada { id, s, nivel, tipo } con s en la traza base (m reales).
function Perfil.nuevo(
    linea: string,
    estaciones: { { id: string, s: number, nivel: number, tipo: string } },
    F: number
): Perfil
    local segmentos = DatosRed.Segmentos[linea]
    local largo = segmentos[#segmentos].hasta_m
    local medioAnden = Config.v.LongitudAndenMetros / 2 * F
    local pend = Config.v.PendienteMaximaJuego
    local niveles = DatosRed.NivelPorTipoSegmento

    local function tipoEn(s: number): string
        for _, g in segmentos do
            if s >= g.desde_m and s < g.hasta_m then
                return g.tipo
            end
        end
        return segmentos[#segmentos].tipo
    end

    -- Nivel objetivo por bin.
    local n = math.floor(largo / PASO_M) + 1
    local objetivo: { number } = table.create(n, 0)
    local fijo: { boolean } = table.create(n, false)
    for k = 1, n do
        local s = (k - 1) * PASO_M
        -- estación anterior y siguiente
        local a, b = estaciones[1], estaciones[#estaciones]
        for i = 1, #estaciones - 1 do
            if s >= estaciones[i].s and s <= estaciones[i + 1].s then
                a, b = estaciones[i], estaciones[i + 1]
                break
            end
        end
        local tipo = tipoEn(s)
        local h
        if tipo == "tunel" then
            if a.nivel < 0 and b.nivel < 0 and b.s > a.s then
                h = a.nivel + (b.nivel - a.nivel) * math.clamp((s - a.s) / (b.s - a.s), 0, 1)
            elseif a.nivel < 0 then
                h = a.nivel
            elseif b.nivel < 0 then
                h = b.nivel
            else
                h = niveles.tunel
            end
        elseif tipo == "elevado" then
            h = math.max(if a.nivel > 0 then a.nivel else 0, if b.nivel > 0 then b.nivel else 0)
            if h == 0 then
                h = niveles.elevado
            end
        else
            h = niveles[tipo] or 0
        end
        objetivo[k] = h
    end
    for _, e in estaciones do
        for k = math.max(1, math.floor((e.s - medioAnden) / PASO_M) + 1), math.min(n, math.floor((e.s + medioAnden) / PASO_M) + 1) do
            objetivo[k] = e.nivel
            fijo[k] = true
        end
    end

    -- Cambios de nivel → rampas centradas.
    local rampas: { Rampa } = {}
    local advertencias: { string } = {}
    for k = 2, n do
        local dh = objetivo[k] - objetivo[k - 1]
        if math.abs(dh) > 0.5 then
            local c = (k - 1) * PASO_M
            local l = 1.5 * math.abs(dh) / pend * F -- largo en m reales
            table.insert(rampas, {
                desde = c - l / 2,
                hasta = c + l / 2,
                h0 = objetivo[k - 1],
                h1 = objetivo[k],
                pendienteJuego = pend,
                cabe = true,
            })
        end
    end
    -- Une rampas que se traslapan (por ejemplo, túnel → trinchera → superficie).
    local unidas: { Rampa } = {}
    for _, r in rampas do
        local u = unidas[#unidas]
        if u and r.desde <= u.hasta then
            local h0, h1 = u.h0, r.h1
            local l = 1.5 * math.abs(h1 - h0) / pend * F
            local c = (u.desde + r.hasta) / 2
            unidas[#unidas] = {
                desde = math.min(u.desde, c - l / 2),
                hasta = math.max(r.hasta, c + l / 2),
                h0 = h0,
                h1 = h1,
                pendienteJuego = pend,
                cabe = true,
            }
        else
            table.insert(unidas, r)
        end
    end
    -- Desplaza las rampas fuera de los andenes; si no caben, se acortan y se anota.
    for _, r in unidas do
        for i, e in estaciones do
            local a0, a1 = e.s - medioAnden, e.s + medioAnden
            if r.hasta > a0 and r.desde < a1 then
                local l = r.hasta - r.desde
                if (r.desde + r.hasta) / 2 < e.s then
                    r.hasta, r.desde = a0, a0 - l
                else
                    r.desde, r.hasta = a1, a1 + l
                end
                -- ¿choca con el andén vecino?
                local vecino = if (r.desde + r.hasta) / 2 < e.s then estaciones[i - 1] else estaciones[i + 1]
                if vecino then
                    local v0, v1 = vecino.s - medioAnden, vecino.s + medioAnden
                    if r.hasta > v0 and r.desde < v1 then
                        r.desde, r.hasta =
                            math.max(r.desde, math.min(v1, a1)), math.min(r.hasta, math.max(v0, a0))
                        r.cabe = false
                    end
                end
            end
        end
        local lJuego = (r.hasta - r.desde) / F
        if lJuego > 0 then
            r.pendienteJuego = 1.5 * math.abs(r.h1 - r.h0) / lJuego
        end
        if not r.cabe or r.pendienteJuego > pend * 1.001 then
            r.cabe = false
            local nombre = "?"
            for i = 1, #estaciones - 1 do
                if
                    r.desde >= estaciones[i].s - medioAnden
                    and r.hasta <= estaciones[i + 1].s + medioAnden
                then
                    nombre = estaciones[i].id .. "→" .. estaciones[i + 1].id
                end
            end
            table.insert(
                advertencias,
                string.format(
                    "%s: rampa de %.1f m no cabe con %.1f%% (queda %.1f%%)",
                    nombre,
                    r.h1 - r.h0,
                    pend * 100,
                    r.pendienteJuego * 100
                )
            )
        end
    end

    local self = setmetatable({
        linea = linea,
        F = F,
        rampas = unidas,
        advertencias = advertencias,
        _objetivo = objetivo,
        _n = n,
    }, Perfil)
    return (self :: any) :: Perfil
end

function Perfil.altura(self: any, s: number): number
    for _, r in self.rampas do
        if s >= r.desde and s <= r.hasta then
            local t = if r.hasta > r.desde then (s - r.desde) / (r.hasta - r.desde) else 1
            return r.h0 + (r.h1 - r.h0) * suave(t)
        end
    end
    -- Fuera de rampas: nivel objetivo del bin, pero sin escalones (el anterior a la rampa siguiente).
    local k = math.clamp(math.floor(s / PASO_M) + 1, 1, self._n)
    local h = self._objetivo[k]
    -- si el bin quedó entre un cambio y su rampa desplazada, usar el nivel de la rampa más cercana
    local mejor, dist = nil, math.huge
    for _, r in self.rampas do
        if s < r.desde and r.desde - s < dist then
            mejor, dist = r.h0, r.desde - s
        elseif s > r.hasta and s - r.hasta < dist then
            mejor, dist = r.h1, s - r.hasta
        end
    end
    if mejor ~= nil and math.abs(h - mejor) > 0.5 and dist < 400 then
        return mejor
    end
    return h
end

return Perfil
