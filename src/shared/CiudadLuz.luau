--!strict
-- Luz de la ciudad por hora y por zona (fase-12 §3.2 y §3.6). Puro: sin servicios de Roblox.
-- - Familia de cielo por hora: día, atardecer (también el amanecer) o noche.
-- - Variante de cielo de respaldo por zona: la de la estación de referencia más cercana
--   (DatosCielos, elegidas en la Fase 11 por diferencia de píxeles).
-- - Aire limpio tras la lluvia: menos densidad y bruma, que regresan poco a poco.
-- - Ventanas encendidas: intensidad emisiva por hora, con transición al anochecer y al amanecer.

local Config = require(script.Parent.Config)
local DatosCielos = require(script.Parent.DatosCielos)

local CiudadLuz = {}

CiudadLuz.ATARDECER = { 17.5, 19.8 }
CiudadLuz.AMANECER = { 5.6, 7.0 }

function CiudadLuz.familia(hora: number): string
    if hora >= CiudadLuz.AMANECER[2] and hora < CiudadLuz.ATARDECER[1] then
        return "dia"
    end
    if
        (hora >= CiudadLuz.ATARDECER[1] and hora < CiudadLuz.ATARDECER[2])
        or (hora >= CiudadLuz.AMANECER[1] and hora < CiudadLuz.AMANECER[2])
    then
        return "atardecer"
    end
    return "noche"
end

-- Variante (estación base) de la familia para un punto del mundo (studs).
function CiudadLuz.variante(familia: string, x: number, z: number): string?
    local lista = (DatosCielos :: any)[familia]
    if not lista then
        return nil
    end
    local mejor, base = math.huge, nil
    for _, v in lista do
        for _, p in v.posiciones do
            local d = (p.x - x) ^ 2 + (p.z - z) ^ 2
            if d < mejor then
                mejor, base = d, v.base
            end
        end
    end
    return base
end

-- Las seis imágenes de la variante, si la sesión de Studio ya las subió (Config.CielosRespaldo).
export type Caras = { Ft: string, Bk: string, Lf: string, Rt: string, Up: string, Dn: string }

function CiudadLuz.caras(familia: string, base: string?): Caras?
    if not base then
        return nil
    end
    local porFamilia = Config.v.CielosRespaldo[familia]
    local texto = porFamilia and porFamilia[base]
    if type(texto) ~= "string" or texto == "" then
        return nil
    end
    local ids = string.split(texto, ",")
    if #ids ~= 6 then
        return nil
    end
    local function id(s: string): string
        local limpio = string.gsub(s, "%s", "")
        return if string.match(limpio, "^%d+$") then "rbxassetid://" .. limpio else limpio
    end
    return {
        Ft = id(ids[1]),
        Bk = id(ids[2]),
        Lf = id(ids[3]),
        Rt = id(ids[4]),
        Up = id(ids[5]),
        Dn = id(ids[6]),
    }
end

-- Multiplicador de densidad y bruma: 1 − R·e^(−t/τ) a t segundos del fin de la lluvia; 1 si no
-- ha llovido.
function CiudadLuz.aireLimpio(segundosDesdeFin: number?): number
    if not segundosDesdeFin or segundosDesdeFin < 0 then
        return 1
    end
    local tau = Config.v.DuracionAireLimpioSegundos
    if tau <= 0 then
        return 1
    end
    return 1 - Config.v.ReduccionBrumaAireLimpio * math.exp(-segundosDesdeFin / tau)
end

-- Intensidad emisiva de las ventanas por hora: apagadas de día, rampa de una hora.
function CiudadLuz.ventanas(hora: number): number
    local maximo = Config.v.IntensidadVentanasNoche
    local enciende, apaga = 18.5, 6.5
    local k: number
    if hora >= enciende then
        k = math.clamp(hora - enciende, 0, 1)
    elseif hora < apaga - 1 then
        k = 1
    elseif hora < apaga then
        k = apaga - hora
    else
        k = 0
    end
    return maximo * k
end

return CiudadLuz
