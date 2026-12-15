--!strict
-- Servicio automático (Fase 05 §3.2): despacha los trenes según el horario y mantiene la
-- regularidad. Es el «controlador» de MotorTrenes:
-- - esperaPortal: el portal es la cochera de la rebanada. Al entrar, el tren recibe la siguiente
--   salida libre de la terminal (cada intervalo de la franja) y se queda fuera hasta la hora en que
--   debe reaparecer para llegar a tiempo (vuelta + maniobra), nunca menos que
--   TiempoRecorridoFueraRebanadaSegundos.
-- - esperaParada en la terminal: puertas abiertas hasta su salida programada.
-- - esperaParada intermedia: parada nominal menos el retraso (mínimo
--   TiempoPuertasAbiertasMinSegundos) o más el adelanto (máximo RetencionMaximaParadaSegundos).
-- - Registra los desvíos de cada llegada y las salidas.
-- tomarTren / devolverTren: el conductor de la Fase 09 saca un tren del servicio y lo devuelve.
-- Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)
local Horario = require(script.Parent.Horario)

export type Plan = { salida: number, portal: number? }

local ServicioAutomatico = {}
ServicioAutomatico.__index = ServicioAutomatico

local TERMINAL = { A = "LA-01", ["9"] = "L9-01" }
local PORTAL = { A = "A-ida", ["9"] = "9-ida" }

-- horaEn(t): hora del juego (0–24) en el tiempo t del motor.
function ServicioAutomatico.nuevo(
    motor: any,
    perfiles: { [string]: Horario.Perfil },
    horaEn: (number) -> number
)
    local self = setmetatable({
        motor = motor,
        perfiles = perfiles,
        horaEn = horaEn,
        proxima = {} :: { [string]: number },
        plan = {} :: { [number]: Plan },
        tomados = {} :: { [number]: boolean },
        desvios = {} :: { { tren: number, estacion: string, retraso: number, t: number } },
        salidas = {} :: { { linea: string, t: number, programada: number, tren: number } },
        saltadas = {} :: { { linea: string, t: number } },
    }, ServicioAutomatico)
    motor.controlador = self
    for linea in perfiles do
        self.proxima[linea] = motor.t + 1
    end
    return self
end

-- Puertas: apertura + abiertas + aviso + cierre. Lo que no es «abiertas».
local function tiempoPuertasFijo(): number
    return Config.v.TiempoAperturaPuertasSegundos
        + Config.v.TiempoAvisoCierreSegundos
        + Config.v.TiempoCierrePuertasSegundos
end

-- Siguiente salida libre de la terminal no antes de `minimo`. Las salidas que ya no se pueden
-- cubrir se saltan y se registran.
function ServicioAutomatico._salida(self: any, linea: string, minimo: number): number
    local t = self.proxima[linea]
    while t < minimo do
        table.insert(self.saltadas, { linea = linea, t = t })
        t = Horario.siguiente(t, self.horaEn)
    end
    self.proxima[linea] = Horario.siguiente(t, self.horaEn)
    return t
end

function ServicioAutomatico.esperaPortal(self: any, tren: any, ahora: number): number
    local fuera = Config.v.TiempoRecorridoFueraRebanadaSegundos
    local perfil = self.perfiles[tren.linea]
    if self.tomados[tren.id] or not perfil then
        return fuera
    end
    local maniobraMin = Config.v.TiempoPuertasAbiertasMinSegundos + tiempoPuertasFijo()
    local salida = self:_salida(tren.linea, ahora + fuera + perfil.vuelta + maniobraMin)
    local reaparece = math.max(ahora + fuera, salida - perfil.vuelta - perfil.maniobra)
    self.plan[tren.id] = { salida = salida, portal = reaparece }
    return reaparece - ahora
end

function ServicioAutomatico.esperaParada(self: any, tren: any, p: any, ahora: number): number
    local nominal = Config.v.TiempoPuertasAbiertasSegundos
    local minimo = Config.v.TiempoPuertasAbiertasMinSegundos
    local plan = self.plan[tren.id]
    if self.tomados[tren.id] then
        return if p.terminal then Config.v.TiempoManiobraTerminalSegundos else nominal
    end
    if p.terminal then
        if not plan then
            -- Tren sin plan (recién creado en la terminal): siguiente salida libre.
            local salida = self:_salida(tren.linea, ahora + minimo + tiempoPuertasFijo())
            plan = { salida = salida, portal = nil }
            self.plan[tren.id] = plan
        end
        local p2 = plan :: Plan
        local programada = p2.portal and (p2.portal + self.perfiles[tren.linea].vuelta)
        if programada then
            table.insert(
                self.desvios,
                { tren = tren.id, estacion = p.estacion, retraso = ahora - programada, t = ahora }
            )
        end
        local espera = math.max(minimo, p2.salida - ahora - tiempoPuertasFijo())
        table.insert(self.salidas, {
            linea = tren.linea,
            t = ahora + espera + tiempoPuertasFijo(),
            programada = p2.salida,
            tren = tren.id,
        })
        -- Lo que sigue (ida) se programa desde esta salida.
        self.plan[tren.id] = { salida = p2.salida, portal = nil, ida = p2.salida } :: any
        return espera
    end
    -- Parada intermedia: regularidad contra el horario ideal.
    local perfil = self.perfiles[tren.linea]
    if not plan or not perfil then
        return nominal
    end
    local p2 = plan :: any
    local programada
    if p2.ida and perfil.desfaseIda[p.estacion] and not p2.portal then
        programada = p2.ida + perfil.desfaseIda[p.estacion]
    elseif p2.portal and perfil.desfaseVuelta[p.estacion] then
        programada = p2.portal + perfil.desfaseVuelta[p.estacion]
    end
    if not programada then
        return nominal
    end
    local retraso = ahora - programada
    table.insert(self.desvios, { tren = tren.id, estacion = p.estacion, retraso = retraso, t = ahora })
    return math.clamp(nominal - retraso, minimo, nominal + Config.v.RetencionMaximaParadaSegundos)
end

-- El conductor (Fase 09) toma un tren: el servicio deja de decidir sus paradas y su despacho.
function ServicioAutomatico.tomarTren(self: any, id: number)
    self.tomados[id] = true
    self.plan[id] = nil
end

function ServicioAutomatico.devolverTren(self: any, id: number)
    self.tomados[id] = nil
end

-- Crea los trenes de una línea en la cochera (portal) según el perfil y el intervalo más corto.
function ServicioAutomatico.poblar(self: any, linea: string): number
    local n = Horario.trenesNecesarios(self.perfiles[linea])
    for _ = 1, n do
        self.motor:crearOculto(linea, PORTAL[linea])
    end
    return n
end

ServicioAutomatico.TERMINAL = TERMINAL

return ServicioAutomatico
