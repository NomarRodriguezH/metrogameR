--!strict
-- Calificación del turno del modo juego (Fase 09 §3.10; requerimientos §6.4).
-- Componentes, cada uno con su máximo y sus deducciones (nunca bajo cero):
-- - paradas: PuntosParadaPrecisa por parada dentro de ToleranciaParadaJuegoM; entre esa
--   tolerancia y ToleranciaAperturaPuertasM, proporcional;
-- - puertas: PuntosPuertasLadoCorrecto por parada abierta del lado del andén; deducciones por lado
--   incorrecto, secuencia rota y tracción con puertas abiertas;
-- - puntualidad: PuntosPuntualidad por llegada dentro de VentanaPuntualidadSegundos (solo las
--   paradas con hora programada);
-- - velocidad: respeto al objetivo del VISUCAB (cada pitido descuenta);
-- - modos: llave C con autorización y uso del equipo (pantógrafo);
-- - seguridad: FU por causa del conductor;
-- - suavidad: frenazos, patinajes y deslizamientos (el jerk del manipulador ya está limitado);
-- - eventos (Fase 10): respuesta al objeto en la vía.
-- Total en 0–100; con el arillo desactivado, tope TopeCalificacionSinArillo.
-- Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Componente = { puntos: number, maximo: number }
export type Resultado = {
    total: number,
    componentes: { [string]: Componente },
    pesos: number,
    topado: boolean,
}

local Calificacion = {}
Calificacion.__index = Calificacion

Calificacion.ORDEN =
    { "paradas", "puertas", "puntualidad", "velocidad", "modos", "seguridad", "suavidad", "eventos" }

-- Falta → (componente, Config de la deducción).
local FALTAS: { [string]: { string } } = {
    pitido = { "velocidad", "PenalizacionSobrevelocidad" },
    fuConductor = { "seguridad", "PenalizacionFUConductor" },
    modoSinAutorizacion = { "modos", "PenalizacionModoSinAutorizacion" },
    pantografoEnMarcha = { "modos", "PenalizacionPantografoEnMarcha" },
    ladoIncorrecto = { "puertas", "PenalizacionPuertaLadoIncorrecto" },
    oaVelocidad = { "puertas", "PenalizacionSecuenciaPuertas" },
    cierreSinAnuncio = { "puertas", "PenalizacionSecuenciaPuertas" },
    traccionConPuertas = { "puertas", "PenalizacionSalidaConPuertasAbiertas" },
    frenazo = { "suavidad", "PenalizacionFrenazo" },
    patinaje = { "suavidad", "PenalizacionPatinaje" },
    deslizamiento = { "suavidad", "PenalizacionPatinaje" },
}
Calificacion.FALTAS = FALTAS

function Calificacion.nuevo(conArillo: boolean)
    local v = Config.v
    local c = {
        conArillo = conArillo,
        componentes = {
            paradas = { puntos = 0, maximo = 0 },
            puertas = { puntos = 0, maximo = 0 },
            puntualidad = { puntos = 0, maximo = 0 },
            velocidad = { puntos = v.PuntosVelocidadObjetivo, maximo = v.PuntosVelocidadObjetivo },
            modos = { puntos = v.PuntosModos, maximo = v.PuntosModos },
            seguridad = { puntos = v.PenalizacionFUConductor, maximo = v.PenalizacionFUConductor },
            suavidad = { puntos = v.PuntosSuavidad, maximo = v.PuntosSuavidad },
            eventos = { puntos = 0, maximo = 0 }, -- Fase 10: respuesta a eventos
        } :: { [string]: Componente },
        faltas = {} :: { [string]: number },
    }
    return setmetatable(c, Calificacion)
end

-- Parada con error (m, con signo) respecto al punto normal de paro.
function Calificacion.parada(self: any, errorM: number)
    local v = Config.v
    local comp = self.componentes.paradas
    comp.maximo += v.PuntosParadaPrecisa
    local e = math.abs(errorM)
    local tol, fuera = v.ToleranciaParadaJuegoM, v.ToleranciaAperturaPuertasM
    if e <= tol then
        comp.puntos += v.PuntosParadaPrecisa
    elseif e < fuera then
        comp.puntos += v.PuntosParadaPrecisa * (fuera - e) / (fuera - tol)
    end
end

-- Puertas abiertas en una parada (del lado del andén: el lado incorrecto no abre).
function Calificacion.puertasAbiertas(self: any)
    local comp = self.componentes.puertas
    comp.maximo += Config.v.PuntosPuertasLadoCorrecto
    comp.puntos += Config.v.PuntosPuertasLadoCorrecto
end

-- Llegada con retraso (s, + tarde) contra el horario del turno.
function Calificacion.puntualidad(self: any, retraso: number)
    local comp = self.componentes.puntualidad
    comp.maximo += Config.v.PuntosPuntualidad
    if math.abs(retraso) <= Config.v.VentanaPuntualidadSegundos then
        comp.puntos += Config.v.PuntosPuntualidad
    end
end

-- Respuesta a un evento (Fase 10 §3.5): parar antes de la zona del objeto sin frenazo suma
-- PuntosRespuestaEvento; entrar a la zona (emergencia automática) descuenta
-- PenalizacionEntradaZonaObjeto. Una respuesta por evento.
function Calificacion.respuestaEvento(self: any, correcta: boolean)
    local comp = self.componentes.eventos
    comp.maximo += Config.v.PuntosRespuestaEvento
    if correcta then
        comp.puntos += Config.v.PuntosRespuestaEvento
    else
        comp.puntos -= Config.v.PenalizacionEntradaZonaObjeto
    end
end

function Calificacion.falta(self: any, tipo: string)
    local f = FALTAS[tipo]
    if not f then
        return
    end
    self.faltas[tipo] = (self.faltas[tipo] or 0) + 1
    local comp = self.componentes[f[1]]
    comp.puntos -= Config.v[f[2]]
end

function Calificacion.resultado(self: any): Resultado
    local suma, maximo = 0, 0
    local componentes = {}
    for _, nombre in Calificacion.ORDEN do
        local c = self.componentes[nombre]
        local p = math.clamp(c.puntos, 0, c.maximo)
        componentes[nombre] = { puntos = p, maximo = c.maximo }
        suma += p
        maximo += c.maximo
    end
    local total = if maximo > 0 then 100 * suma / maximo else 0
    local topado = false
    if not self.conArillo then
        local tope = 100 * Config.v.TopeCalificacionSinArillo
        if total > tope then
            total = tope
            topado = true
        end
    end
    total = math.floor(total + 0.5)
    local pesos = math.floor(
        Config.v.RecompensaTurnoBasePesos + total * Config.v.RecompensaPorPuntoCalificacionPesos + 0.5
    )
    return { total = total, componentes = componentes, pesos = pesos, topado = topado }
end

return Calificacion
