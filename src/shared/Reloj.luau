--!strict
-- Reloj del día de juego (Fase 05 §3.3). Un día dura DuracionDiaJuegoSegundos reales; el menú
-- de pruebas puede acelerarlo. Da la hora (0–24), los minutos del día y la franja horaria de
-- FranjasHorarias. Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Reloj = { minutos: number, aceleracion: number }

local Reloj = {}

function Reloj.nuevo(hora: number?): Reloj
    return { minutos = (hora or Config.v.HoraInicioServidor) * 60, aceleracion = 1 }
end

-- Minutos de juego por segundo real (sin aceleración).
function Reloj.ritmo(): number
    return 24 * 60 / Config.v.DuracionDiaJuegoSegundos
end

function Reloj.avanzar(r: Reloj, dt: number)
    r.minutos = (r.minutos + dt * Reloj.ritmo() * r.aceleracion) % (24 * 60)
end

function Reloj.hora(r: Reloj): number
    return r.minutos / 60
end

-- Franja de una hora (0–24): la última cuyo «desde» ya pasó; antes de la primera, la de cierre.
function Reloj.franjaDeHora(hora: number): string
    local franjas = Config.v.FranjasHorarias
    local nombre = franjas[#franjas].nombre
    for _, f in franjas do
        if hora >= f.desde then
            nombre = f.nombre
        end
    end
    if hora < franjas[1].desde then
        nombre = franjas[#franjas].nombre
    end
    return nombre
end

function Reloj.franja(r: Reloj): string
    return Reloj.franjaDeHora(Reloj.hora(r))
end

-- «07:35»
function Reloj.texto(minutos: number): string
    local m = math.floor(minutos) % (24 * 60)
    return string.format("%02d:%02d", m // 60, m % 60)
end

return Reloj
