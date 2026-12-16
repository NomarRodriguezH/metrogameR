--!strict
-- Eventos de servicio de la rebanada (Fase 10 §3): lluvia con inundación en la Línea A y objeto en
-- vías. Máquina de estados por evento: inactivo → anunciado → activo → terminando → inactivo.
-- - Activación aleatoria con probabilidad por minuto de reloj de juego y por línea (H-32), o manual
--   (menú de pruebas). Un evento a la vez por línea.
-- - Lluvia: adherencia mojada en tramos descubiertos (MotorTrenes.lluvia), zona de velocidad en el
--   segmento inundable (GrafoVia, × FactorVelocidadInundacion), marcha de seguridad del PCC y
--   registro para el conductor. El agua sube en SubidaAguaSegundos y baja al terminar.
-- - Objeto en vías: en un punto del tramo a más de una distancia de frenado de cualquier tren que
--   se acerque; zona de LongitudZonaObjetoStuds. Los trenes automáticos lo ven como fin de su
--   autoridad (frenan antes y esperan); el conductor lo ve a VistaObjetoMetros y, si entra a la
--   zona, la emergencia automática lo detiene. Un trabajador lo retira en
--   TiempoRetiroObjetoSegundos y la señal queda en verde.
-- Pura y determinista (generador propio con semilla): sin servicios de Roblox.

local Cinematica = require(script.Parent.Cinematica)
local Config = require(script.Parent.Config)

export type Evento = {
    tipo: string, -- "lluvia" | "objeto"
    linea: string,
    fase: string, -- "anunciado" | "activo" | "terminando"
    t: number, -- s en la fase
    duracion: number, -- s de la fase actual
    objeto: { arista: number, s0: number, s1: number, estacion: string? }?,
}

export type Cambio = { evento: Evento, fase: string } -- fase nueva ("inactivo" al terminar)

local Eventos = {}
Eventos.__index = Eventos

Eventos.LINEAS = { "A" } -- la rebanada: eventos de la Línea A (los de otras líneas, después)

function Eventos.nuevo(semilla: number?)
    return setmetatable({
        activos = {} :: { [string]: Evento },
        x = (semilla or 2026) % 2147483647,
        mundo = nil :: any, -- { motor, grafo, regulador, sesion }
    }, Eventos)
end

function Eventos._azar(self: any): number
    self.x = (self.x * 1103515245 + 12345) % 2147483648
    return self.x / 2147483648
end

local function duracion(tipo: string, fase: string): number
    if fase == "anunciado" then
        return if tipo == "lluvia" then Config.v.DuracionAnuncioEventoSegundos else 0
    elseif fase == "activo" then
        return if tipo == "lluvia"
            then Config.v.DuracionEventoLluviaSegundos
            else Config.v.TiempoRetiroObjetoSegundos
    end
    return Config.v.DuracionTerminandoEventoSegundos
end

local SIGUIENTE = { anunciado = "activo", activo = "terminando", terminando = "inactivo" }

-- Activa un evento en una línea. Devuelve los cambios o nil si ya hay uno (o no se pudo colocar
-- el objeto).
function Eventos.activar(self: any, tipo: string, linea: string): { Cambio }?
    if self.activos[linea] then
        return nil
    end
    local e: Evento =
        { tipo = tipo, linea = linea, fase = "anunciado", t = 0, duracion = duracion(tipo, "anunciado") }
    if tipo == "objeto" then
        local o = self.mundo
            and Eventos.colocarObjeto(self.mundo.motor, linea, function()
                return self:_azar()
            end)
        if not o then
            return nil
        end
        e.objeto = o
    end
    self.activos[linea] = e
    local cambios = { { evento = e, fase = "anunciado" } }
    self:_aplicar(e, "anunciado")
    -- Fases de duración cero pasan en el acto.
    while e.duracion <= 0 and self.activos[linea] == e do
        table.insert(cambios, self:_avanzar(e))
    end
    return cambios
end

function Eventos._avanzar(self: any, e: Evento): Cambio
    local nueva = SIGUIENTE[e.fase]
    if nueva == "inactivo" then
        self.activos[e.linea] = nil
    else
        e.fase = nueva
        e.t = 0
        e.duracion = duracion(e.tipo, nueva)
    end
    self:_aplicar(e, nueva)
    return { evento = e, fase = nueva }
end

-- Paso: dt reales y dMin minutos de juego. Devuelve los cambios de fase.
function Eventos.paso(self: any, dt: number, dMin: number): { Cambio }
    local cambios: { Cambio } = {}
    for _, e in self.activos do
        e.t += dt
        while e.t >= e.duracion and self.activos[e.linea] == e do
            local sobra = e.t - e.duracion
            table.insert(cambios, self:_avanzar(e))
            e.t = sobra
        end
    end
    -- Activación aleatoria (H-32): P(al menos uno en dMin) = 1 − (1 − p)^dMin.
    if dMin > 0 then
        for _, linea in Eventos.LINEAS do
            if not self.activos[linea] then
                local probabilidades: { [string]: number } = {
                    lluvia = Config.v.ProbabilidadEventoLluvia,
                    objeto = Config.v.ProbabilidadObjetoEnVias,
                }
                for _, tipo in { "lluvia", "objeto" } do
                    local p = 1 - (1 - probabilidades[tipo]) ^ dMin
                    if not self.activos[linea] and self:_azar() < p then
                        for _, c in self:activar(tipo, linea) or {} do
                            table.insert(cambios, c)
                        end
                    end
                end
            end
        end
    end
    return cambios
end

function Eventos.activo(self: any, linea: string): Evento?
    return self.activos[linea]
end

-- Nivel del agua (0–1) de la lluvia de una línea.
function Eventos.nivelAgua(e: Evento?): number
    if not e or e.tipo ~= "lluvia" then
        return 0
    end
    if e.fase == "activo" then
        return math.clamp(e.t / Config.v.SubidaAguaSegundos, 0, 1)
    elseif e.fase == "terminando" then
        return math.clamp(1 - e.t / e.duracion, 0, 1)
    end
    return 0
end

-- Segmento inundable de la Línea A en d (studs de la traza).
function Eventos.segmentoInundable(grafo: any): (number, number)
    local seg = Config.v.SegmentoInundableLA
    local mps = Config.v.MetrosPorStud
    local d0 = grafo.geo.trazas.A:estacion("LA-01").d
    return d0 + seg.desdeM / mps, d0 + seg.hastaM / mps
end

-- Elige el punto del objeto: una arista de la línea con paradas, fuera de los andenes y a más de
-- una distancia de frenado (con margen) de cada tren que se le acerque. nil si no hay lugar.
function Eventos.colocarObjeto(
    motor: any,
    linea: string,
    azar: () -> number
): { arista: number, s0: number, s1: number, estacion: string? }?
    local g = motor.grafo
    local mps = Config.v.MetrosPorStud
    local zona = Config.v.LongitudZonaObjetoStuds
    local anden = Config.v.LongitudAndenMetros / mps
    local candidatas = {}
    for _, a in g.aristas do
        if a.linea == linea and #a.paradas > 0 and a.fin ~= "terminal" then
            table.insert(candidatas, a)
        end
    end
    if #candidatas == 0 then
        return nil
    end
    -- Preferencia: delante de un tren en marcha («aparece en la vía adelante»), más allá de su
    -- distancia de frenado y de la vista del conductor; si no hay, un punto al azar del tramo.
    local enMarcha = {}
    for _, tren in motor.trenes do
        if not tren.oculto and tren.fase == "marcha" and tren.est.v > 0 then
            local a = g.aristas[tren.est.arista]
            if table.find(candidatas, a) then
                table.insert(enMarcha, tren)
            end
        end
    end
    for intento = 1, 60 do
        local a = candidatas[math.floor(azar() * #candidatas) + 1]
        local s0 = a.largo * (0.1 + 0.8 * azar())
        if intento <= 30 and #enMarcha > 0 then
            local tren = enMarcha[math.floor(azar() * #enMarcha) + 1]
            a = g.aristas[tren.est.arista]
            local frenado =
                Cinematica.distanciaFrenado(tren.est.v, tren.ficha.frenoServicio * 0.8, tren.ficha.jerk)
            local lejos = math.max(frenado * 1.5 + 30 / mps, (Config.v.VistaObjetoMetros + 20) / mps)
            s0 = tren.est.s + g.largoTren / 2 + lejos + azar() * 80 / mps
            if s0 + zona > a.largo then
                continue
            end
        end
        local valido = true
        local estacion, distEst = nil, math.huge
        for _, p in a.paradas do
            local d = math.abs(p.s - s0)
            if d < anden / 2 + zona + g.largoTren / 2 then
                valido = false
            end
            if d < distEst then
                estacion, distEst = p.estacion, d
            end
        end
        for _, tren in motor.trenes do
            if valido and not tren.oculto and tren.est.arista == a.id and tren.fase ~= "fuera" then
                local cabeza = tren.est.s + g.largoTren / 2
                local cola = tren.est.s - g.largoTren / 2
                if s0 + zona >= cola and s0 <= cabeza then
                    valido = false -- encima del tren
                elseif s0 > cabeza then
                    local frenado = Cinematica.distanciaFrenado(
                        tren.est.v,
                        tren.ficha.frenoServicio * 0.8,
                        tren.ficha.jerk
                    )
                    if s0 - cabeza < frenado * 1.5 + 30 / mps then
                        valido = false
                    end
                end
            end
        end
        if valido then
            return { arista = a.id, s0 = s0, s1 = s0 + zona, estacion = estacion }
        end
    end
    return nil
end

-- Efectos en el mundo (si está conectado): motor, vía, PCC y conductores.
function Eventos._aplicar(self: any, e: Evento, fase: string)
    local m = self.mundo
    if not m then
        return
    end
    local motor = m.motor
    if e.tipo == "lluvia" then
        if fase == "activo" then
            motor.lluvia = true
            local d0, d1 = Eventos.segmentoInundable(motor.grafo)
            motor.grafo:fijarZona("inundacion", e.linea, d0, d1, Config.v.FactorVelocidadInundacion)
            if m.regulador then
                m.regulador:marchaSeguridad(e.linea, "lluvia", true)
            end
        elseif fase == "inactivo" then
            motor.lluvia = false
            motor.grafo:quitarZona("inundacion")
            if m.regulador then
                m.regulador:marchaSeguridad(e.linea, "lluvia", false)
            end
        end
    elseif e.tipo == "objeto" then
        local o = e.objeto :: any
        if fase == "anunciado" or fase == "activo" then
            motor.objetos = motor.objetos or {}
            motor.objetos.evento =
                { id = "evento", clase = "objeto", arista = o.arista, s0 = o.s0, s1 = o.s1, v = 0 }
        elseif fase == "terminando" then
            -- Retirado: la señal queda en verde; el trabajador regresa.
            if motor.objetos then
                motor.objetos.evento = nil
            end
            for _, tren in motor.trenes do
                tren.zonaObjeto = nil
            end
        end
    end
    if m.sesion then
        m.sesion:eventoServicio(e.tipo, fase, e)
    end
end

-- Serializa el estado de una línea para EstadoServicio.EventoActivo (contrato §4):
-- { tipo, linea, fase, t, duracion, nivel, objeto = { arista, s0, s1, estacion } }.
function Eventos.serializar(e: Evento?): { [string]: any }?
    if not e then
        return nil
    end
    return {
        tipo = e.tipo,
        linea = e.linea,
        fase = e.fase,
        t = e.t,
        duracion = e.duracion,
        nivel = Eventos.nivelAgua(e),
        objeto = e.objeto,
    }
end

return Eventos
