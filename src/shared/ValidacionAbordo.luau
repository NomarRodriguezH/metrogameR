--!strict
-- Validación del abordaje en el servidor (Fase 04 §3.9; H-14 punto 5). Pura y en el marco local
-- del carro (mirando a d creciente): así no importa que el tren se mueva.
-- Abordaje válido si:
-- 1. antes estaba en la zona de una puerta (franja de andén de ZonaPuertaMetros frente a ella,
--    o en el umbral) de un lado con las puertas abiertas;
-- 2. ahora está dentro de la caja del carro;
-- 3. entre las dos posiciones no hay un salto imposible (teletransporte).
-- Cruzar una puerta cerrada no cuenta como abordaje (H-14, Fase 04 §3.7).

local Config = require(script.Parent.Config)

export type Resultado = { valido: boolean, motivo: string? }

local ValidacionAbordo = {}

-- Posiciones z (studs, marco del carro) del centro de cada puerta.
function ValidacionAbordo.puertasZ(): { number }
    local Lc = Config.v.LongitudCarroMetros / Config.v.MetrosPorStud
    return { -0.375 * Lc, -0.125 * Lc, 0.125 * Lc, 0.375 * Lc }
end

-- carroAntes / carroAhora: marcos del carro en las dos muestras; antes / ahora: posición del
-- jugador (raíz) en el mundo. izquierda / derecha: lados con puertas abiertas en `antes`.
-- dt: segundos entre las muestras.
function ValidacionAbordo.validar(
    carroAntes: CFrame,
    carroAhora: CFrame,
    antes: Vector3,
    ahora: Vector3,
    izquierda: boolean,
    derecha: boolean,
    dt: number
): Resultado
    local mps = Config.v.MetrosPorStud
    local W = Config.v.AnchoCarroMetros / mps
    local Lc = Config.v.LongitudCarroMetros / mps
    local anchoPuerta = 1.3 / mps
    local zona = Config.v.ZonaPuertaMetros / mps
    local a = carroAntes:PointToObjectSpace(antes)
    local b = carroAhora:PointToObjectSpace(ahora)

    -- 3. Salto imposible (en el marco del carro, a velocidad de avatar con holgura).
    local salto = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
    local maximo = Config.v.VelocidadCaminataAvatar * 2 * math.max(dt, 0.05) + 4
    if salto > maximo then
        return { valido = false, motivo = "teletransporte" }
    end
    -- 2. Dentro del carro.
    if math.abs(b.X) > W / 2 or math.abs(b.Z) > Lc / 2 then
        return { valido = false, motivo = "fuera del carro" }
    end
    -- 1. Venía de la zona de una puerta abierta.
    local lado = if a.X < 0 then "izquierda" else "derecha"
    local abierta = (lado == "izquierda" and izquierda) or (lado == "derecha" and derecha)
    local enPuerta = false
    for _, z in ValidacionAbordo.puertasZ() do
        if math.abs(a.Z - z) <= anchoPuerta / 2 + 0.6 / mps then
            enPuerta = true
        end
    end
    local enFranja = math.abs(a.X) >= W / 2 - 1 and math.abs(a.X) <= W / 2 + zona
    if not (enPuerta and enFranja) then
        -- Ya estaba dentro (se movía de un carro a otro o ya iba a bordo): no es abordaje nuevo.
        if math.abs(a.X) < W / 2 - 1 and math.abs(a.Z) <= Lc / 2 + 1 then
            return { valido = true, motivo = "ya a bordo" }
        end
        return { valido = false, motivo = "fuera de la zona de puerta" }
    end
    if not abierta then
        return { valido = false, motivo = "puerta cerrada" }
    end
    return { valido = true, motivo = nil }
end

return ValidacionAbordo
