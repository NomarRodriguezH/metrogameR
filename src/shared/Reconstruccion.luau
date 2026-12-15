--!strict
-- Reconstrucción del tren en el cliente (Fase 04 §3.6; H-14): a partir del último estado recibido
-- (d, velocidad y aceleración con signo sobre la Traza, hora del servidor) extrapola con la
-- cinemática y corrige el dibujo suavemente en SuavizadoCorreccionSegundos, con una corrección
-- máxima por cuadro. Si el error es enorme (portal, primer paquete) salta.
-- Trabaja en d porque es continuo entre aristas consecutivas.
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Estado = {
    d: number, -- d dibujada
    vd: number, -- velocidad con signo usada para avanzar el dibujo
    ultimo: { d: number, vd: number, ad: number, t: number }?,
    iniciado: boolean,
}

local Reconstruccion = {}

function Reconstruccion.nuevo(): Estado
    return { d = 0, vd = 0, ultimo = nil, iniciado = false }
end

-- Registra un estado del servidor: d, velocidad y aceleración con el signo del sentido.
function Reconstruccion.recibir(r: Estado, d: number, vd: number, ad: number, t: number)
    local u = r.ultimo
    if u and t <= u.t then
        return -- paquete viejo o repetido (canal no confiable)
    end
    r.ultimo = { d = d, vd = vd, ad = ad, t = t }
end

-- Posición predicha del servidor en el tiempo t (sin pasar de la detención).
function Reconstruccion.prediccion(r: Estado, t: number): (number, number)
    local u = r.ultimo
    if not u then
        return r.d, 0
    end
    local tau = math.clamp(t - u.t, 0, 1)
    local v, a = u.vd, u.ad
    -- Si frena hasta detenerse antes de tau, se queda donde se detiene.
    if a ~= 0 and v ~= 0 and (v > 0) ~= (a > 0) then
        local tAlto = -v / a
        if tAlto < tau then
            return u.d + v * tAlto + 0.5 * a * tAlto * tAlto, 0
        end
    end
    return u.d + v * tau + 0.5 * a * tau * tau, v + a * tau
end

-- Avanza el dibujo al tiempo t (hora del servidor) tras dt segundos de cuadro. Devuelve d.
function Reconstruccion.avanzar(r: Estado, t: number, dt: number): number
    local objetivo, v = Reconstruccion.prediccion(r, t)
    if not r.iniciado or math.abs(objetivo - r.d) > Config.v.DistanciaSaltoDibujoStuds then
        r.d, r.vd, r.iniciado = objetivo, v, true
        return r.d
    end
    r.d += v * dt
    local error = objetivo - r.d
    local correccion = error * math.min(1, dt / Config.v.SuavizadoCorreccionSegundos)
    local maximo = Config.v.CorreccionMaximaPorCuadroStuds
    r.d += math.clamp(correccion, -maximo, maximo)
    r.vd = v
    return r.d
end

return Reconstruccion
