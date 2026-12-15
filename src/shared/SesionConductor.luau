--!strict
-- Turnos de conducción sobre el motor (Fase 09 §3.10–3.12): el núcleo puro de ServicioConductor,
-- para probarlo en Lune con horas simuladas.
-- - pedirTurno: el jugador pide un turno de ida (Pantitlán → Canal de San Juan) o de regreso, con
--   el FM-86 o el FE-07 (PROVISIONAL). Toma el siguiente tren que esté detenido con las puertas
--   abiertas en la estación de origen.
-- - Al tomarlo: el servicio automático lo suelta, el PCC lo registra y autoriza CMC hasta el
--   destino (modo juego), la llave C está en PA y el pantógrafo arriba.
-- - Cada paso: cabina (Conductor) → mando al motor; faltas a la calificación y al registro;
--   frenazos y patinajes; mensajes del PCC; estado de cabina para el cliente.
-- - Al abrir puertas en el destino termina el turno: el tren vuelve al automático sin salto
--   (MotorTrenes.conducir conserva posición y velocidad) y el jugador recibe su calificación.
-- - Desconexión: el tren pasa a PA con autorización automática del PCC, sin pago.
-- Pura: sin servicios de Roblox (el jugador es cualquier clave).

local Calificacion = require(script.Parent.Calificacion)
local Conductor = require(script.Parent.Conductor)
local Config = require(script.Parent.Config)
local DinamicaTren = require(script.Parent.DinamicaTren)
local FichaTren = require(script.Parent.FichaTren)
local PuertasConductor = require(script.Parent.PuertasConductor)
local RegistroConduccion = require(script.Parent.RegistroConduccion)
local SACEM = require(script.Parent.SACEM)
local Turnos = require(script.Parent.Turnos)

export type Pedido = {
    sentido: string, -- "ida" | "vuelta"
    modelo: string, -- "fm-86" | "fe-07"
    asistencias: { puertas: boolean, arillo: boolean, guiaParada: boolean }?,
}

export type Cabina = {
    jugador: any,
    tren: number,
    pedido: Pedido,
    origen: string,
    destino: string,
    conductor: Conductor.Estado,
    calificacion: any,
    registro: any,
    fichaOriginal: FichaTren.Ficha,
    tSalida: number?,
    ultimoFrenazo: number,
    patina: boolean,
    desliza: boolean,
    conArillo: boolean,
    mensajes: { { [string]: any } }, -- para el cliente (eventos fiables)
}

local SesionConductor = {}
SesionConductor.__index = SesionConductor

local RUTAS = {
    ida = { origen = "LA-01", destino = "LA-03" },
    vuelta = { origen = "LA-03", destino = "LA-01" },
}
SesionConductor.RUTAS = RUTAS
SesionConductor.MODELOS = { ["fm-86"] = true, ["fe-07"] = true }

function SesionConductor.nuevo(motor: any, servicio: any?, regulador: any, perfiles: { [string]: any }?)
    return setmetatable({
        motor = motor,
        servicio = servicio,
        regulador = regulador,
        perfiles = perfiles or {},
        turnos = Turnos.nuevo(),
        cabinas = {} :: { [any]: Cabina },
        pedidos = {} :: { [any]: Pedido },
        terminados = {} :: { { jugador: any, resultado: any, motivo: string } },
    }, SesionConductor)
end

-- ¿Qué tren puede tomar un pedido ahora? Detenido en el origen, puertas abriendo o abiertas, sin
-- conductor y en la arista del sentido pedido.
function SesionConductor._trenDisponible(self: any, pedido: Pedido): number?
    local ruta = RUTAS[pedido.sentido]
    local g = self.motor.grafo
    for _, tren in self.motor.trenes do
        if
            tren.linea == "A"
            and not tren.conducido
            and tren.fase == "parada"
            and tren.paradaActual
            and tren.paradaActual.estacion == ruta.origen
            and (tren.puertas.fase == "abriendo" or tren.puertas.fase == "abiertas")
            and not self.turnos:deTren(tren.id)
        then
            local nombre = g.aristas[tren.est.arista].nombre
            local ida = nombre == "A-ida" or nombre == "A-llega1" or nombre == "A-llega2"
            if (pedido.sentido == "ida") == ida then
                return tren.id
            end
        end
    end
    return nil
end

-- Pide un turno. Devuelve la cabina si ya hay tren o nil si queda en espera.
function SesionConductor.pedirTurno(self: any, jugador: any, pedido: Pedido): Cabina?
    assert(RUTAS[pedido.sentido], "SesionConductor: sentido inválido")
    assert(SesionConductor.MODELOS[pedido.modelo], "SesionConductor: modelo inválido")
    if self.cabinas[jugador] then
        return self.cabinas[jugador]
    end
    local id = self:_trenDisponible(pedido)
    if id then
        return self:_iniciar(jugador, id, pedido)
    end
    self.pedidos[jugador] = pedido
    return nil
end

function SesionConductor._iniciar(self: any, jugador: any, id: number, pedido: Pedido): Cabina
    local motor = self.motor
    local tren = motor.trenes[id]
    local ruta = RUTAS[pedido.sentido]
    local turno = self.turnos:asignar(jugador, id, "A", ruta.destino, motor.t, pedido.modelo)
    assert(turno, "SesionConductor: tren o jugador ocupado")
    self.pedidos[jugador] = nil
    if self.servicio then
        self.servicio:tomarTren(id)
    end
    local original = tren.ficha
    if tren.ficha.modelo:lower() ~= pedido.modelo then
        tren.ficha = FichaTren.desde(pedido.modelo)
    end
    motor:conducir(id, true)
    motor:mandar(id, nil) -- llave C en PA hasta que el conductor la gire
    local asist = pedido.asistencias or Config.v.AsistenciasPorDefecto
    local opciones =
        { arillo = asist.arillo, puertasAsistidas = asist.puertas, guiaParada = asist.guiaParada }
    local cabina: Cabina = {
        jugador = jugador,
        tren = id,
        pedido = pedido,
        origen = ruta.origen,
        destino = ruta.destino,
        conductor = Conductor.nuevo(tren.ficha, "PA", opciones),
        calificacion = Calificacion.nuevo(opciones.arillo),
        registro = RegistroConduccion.nuevo(),
        fichaOriginal = original,
        tSalida = nil,
        ultimoFrenazo = -math.huge,
        patina = false,
        desliza = false,
        conArillo = opciones.arillo,
        mensajes = {},
    }
    self.cabinas[jugador] = cabina
    self.regulador:registrar(id, "A")
    self.regulador:autorizar(id, "CMC", ruta.destino)
    cabina.registro:evento(motor.t, "turno", {
        tren = id,
        modelo = pedido.modelo,
        origen = ruta.origen,
        destino = ruta.destino,
    })
    table.insert(cabina.mensajes, {
        tipo = "turno",
        estado = "inicio",
        tren = id,
        modelo = pedido.modelo,
        destino = ruta.destino,
        provisional = tren.ficha.provisional,
    })
    return cabina
end

-- Contexto de la cabina a partir del estado del tren.
function SesionConductor._contexto(self: any, cabina: Cabina): Conductor.Contexto
    local motor = self.motor
    local tren = motor.trenes[cabina.tren]
    local mps = Config.v.MetrosPorStud
    local vKmh = tren.est.v * mps * 3.6
    local p, err = motor:paradaCercana(cabina.tren)
    local enAnden = p ~= nil and math.abs(err :: number) * mps <= Config.v.ToleranciaAperturaPuertasM
    local regulador = self.regulador
    local id = cabina.tren
    local fichaPuertas = tren.ficha
    return {
        vKmh = vKmh,
        objetivoKmh = tren.objetivo * mps * 3.6,
        supervisionKmh = tren.supervision * mps * 3.6,
        limiteKmh = tren.limiteActual * mps * 3.6,
        reduccion = tren.reduccion,
        curva = (tren.radio or math.huge) < SACEM.RADIO_CURVA_M,
        marchaSeguridad = regulador:enMarchaSeguridad(tren.linea),
        dbo = regulador:enDBO(id),
        autorizado = function(modo: string): boolean
            return regulador:autorizado(id, modo)
        end,
        puertas = {
            vKmh = vKmh,
            detenido = tren.est.v * mps < 0.05,
            enAnden = enAnden,
            andenIzquierda = p ~= nil and p.izquierda == true,
            andenDerecha = p ~= nil and p.derecha == true,
            fase = if tren.fase == "parada" then tren.puertas.fase else "cerradas",
            preparacionKmh = fichaPuertas.puertasPreparacionKmh,
            aperturaKmh = fichaPuertas.puertasAperturaKmh,
        },
    }
end

function SesionConductor._faltas(self: any, cabina: Cabina, eventos: { any })
    local t = self.motor.t
    for _, e in eventos do
        cabina.registro:evento(t, e.tipo, e)
        if e.tipo == "falta" then
            cabina.calificacion:falta(e.falta)
            table.insert(cabina.mensajes, { tipo = "falta", falta = e.falta, causa = e.causa })
        elseif
            e.tipo == "fu"
            or e.tipo == "rearme"
            or e.tipo == "rechazo"
            or e.tipo == "inhibicion"
            or e.tipo == "modo"
            or e.tipo == "vg"
        then
            table.insert(cabina.mensajes, e)
        end
    end
end

-- Aplica un comando de puertas al motor.
function SesionConductor._puertas(self: any, cabina: Cabina, cmd: PuertasConductor.Comando?)
    if not cmd then
        return
    end
    local motor = self.motor
    local id = cabina.tren
    if cmd.accion == "abrir" then
        local ok = motor:abrirConductor(id, cmd.izquierda == true, cmd.derecha == true)
        if not ok then
            cabina.conductor.puertas.abrio = false
            table.insert(cabina.mensajes, { tipo = "rechazo", motivo = "noAlineado" })
        end
    elseif cmd.accion == "aviso" then
        motor:avisoConductor(id)
    elseif cmd.accion == "cerrar" then
        motor:cerrarConductor(id)
    end
    cabina.registro:evento(motor.t, "puertas", { accion = cmd.accion })
end

-- Intención de un jugador. Devuelve (aceptada, motivo).
function SesionConductor.intencion(self: any, jugador: any, d: any): (boolean, string?)
    local ok, motivo = self.turnos:validar(jugador, d)
    if not ok then
        return false, motivo
    end
    local cabina = self.cabinas[jugador]
    if not cabina then
        return true, nil -- no es de conducción
    end
    if d.tipo == "radio" then
        self.regulador:radio(cabina.tren, d.mensaje, cabina.destino)
        cabina.registro:evento(self.motor.t, "radio", { mensaje = d.mensaje })
        return true, nil
    elseif d.tipo == "asistencias" then
        local o = cabina.conductor.opciones
        if d.arillo ~= nil then
            o.arillo = d.arillo == true
            if not o.arillo then
                cabina.conArillo = false
                cabina.calificacion.conArillo = false
            end
        end
        if d.puertas ~= nil then
            o.puertasAsistidas = d.puertas == true
        end
        if d.guiaParada ~= nil then
            o.guiaParada = d.guiaParada == true
        end
        cabina.registro:evento(self.motor.t, "asistencias", table.clone(o))
        return true, nil
    end
    local ev, cmd = Conductor.intencion(cabina.conductor, d, self:_contexto(cabina))
    self:_faltas(cabina, ev)
    self:_puertas(cabina, cmd)
    return true, nil
end

-- Un paso: antes de MotorTrenes.paso. Calcula el mando de cada cabina.
function SesionConductor.paso(self: any, dt: number)
    local motor = self.motor
    local mps = Config.v.MetrosPorStud
    -- Pedidos en espera.
    for jugador, pedido in self.pedidos do
        local id = self:_trenDisponible(pedido)
        if id then
            self:_iniciar(jugador, id, pedido)
        end
    end
    for _, cabina in self.cabinas do
        local tren = motor.trenes[cabina.tren]
        local c = cabina.conductor
        local mando, emergencia, ev, cmd = Conductor.paso(c, dt, self:_contexto(cabina))
        self:_faltas(cabina, ev)
        self:_puertas(cabina, cmd)
        if mando == nil then
            motor:mandar(cabina.tren, nil)
        else
            motor:mandar(cabina.tren, mando, emergencia)
        end
        -- Frenazo (H-31): la desaceleración que sienten los pasajeros a lo largo del piso (la
        -- aceleración del tren más la componente de la gravedad en la pendiente). Y adherencia.
        local a = tren.est.a * mps + 9.81 * motor.grafo:pendiente(tren.est.arista, tren.est.s)
        if
            a < -Config.v.UmbralFrenazo
            and motor.t - cabina.ultimoFrenazo >= Config.v.EnfriamientoFrenazoSegundos
        then
            cabina.ultimoFrenazo = motor.t
            self:_faltas(cabina, { { tipo = "falta", falta = "frenazo", a = a } })
        end
        if tren.est.patina and not cabina.patina then
            self:_faltas(cabina, { { tipo = "falta", falta = "patinaje" } })
        end
        if tren.est.desliza and not cabina.desliza then
            self:_faltas(cabina, { { tipo = "falta", falta = "deslizamiento" } })
        end
        cabina.patina = tren.est.patina == true
        cabina.desliza = tren.est.desliza == true
        -- Radio del PCC.
        for _, m in self.regulador:tomarMensajes(cabina.tren) do
            cabina.registro:evento(motor.t, "pcc", m)
            table.insert(cabina.mensajes, { tipo = "radio", clave = m.clave, datos = m.datos })
        end
    end
end

-- Eventos del motor tras su paso: llegadas, salidas y paradas rebasadas de los trenes conducidos.
-- Devuelve las cabinas que terminaron el turno en este paso.
function SesionConductor.eventos(
    self: any,
    eventos: { any }
): { { jugador: any, resultado: any, motivo: string } }
    local terminados = {}
    local mps = Config.v.MetrosPorStud
    for _, e in eventos do
        local turno = self.turnos:deTren(e.tren)
        local cabina = turno and self.cabinas[turno.jugador]
        if cabina then
            cabina.registro:evento(self.motor.t, e.tipo, e)
            if e.tipo == "salida" and e.estacion == cabina.origen and not cabina.tSalida then
                cabina.tSalida = self.motor.t
            elseif e.tipo == "llegada" and e.conductor then
                local errorM = (e.error or 0) * mps
                cabina.calificacion:parada(errorM)
                cabina.calificacion:puertasAbiertas()
                local retraso = self:_retraso(cabina, e.estacion)
                if retraso then
                    cabina.calificacion:puntualidad(retraso)
                end
                table.insert(cabina.mensajes, {
                    tipo = "llegada",
                    estacion = e.estacion,
                    errorM = errorM,
                    precisa = math.abs(errorM) <= Config.v.ToleranciaParadaJuegoM,
                    retraso = retraso,
                })
                if e.estacion == cabina.destino then
                    table.insert(terminados, {
                        jugador = cabina.jugador,
                        resultado = self:terminar(cabina.jugador, "destino"),
                        motivo = "destino",
                    })
                end
            elseif e.tipo == "rebasada" then
                table.insert(cabina.mensajes, { tipo = "rebasada", estacion = e.estacion })
            end
        end
    end
    return terminados
end

-- Retraso (s) contra el horario ideal desde la salida del origen, o nil sin referencia.
function SesionConductor._retraso(self: any, cabina: Cabina, estacion: string): number?
    local perfil = self.perfiles.A
    if not perfil or not cabina.tSalida then
        return nil
    end
    local programada
    if cabina.pedido.sentido == "ida" then
        local d = perfil.desfaseIda[estacion]
        programada = d and cabina.tSalida + d
    else
        local d, d0 = perfil.desfaseVuelta[estacion], perfil.desfaseVuelta[cabina.origen]
        programada = d and d0 and cabina.tSalida + d - d0 - perfil.parada
    end
    if not programada then
        return nil
    end
    return self.motor.t - programada
end

-- Termina el turno: relevo al automático sin salto. Devuelve el resultado de la calificación
-- (nil si no tenía turno). motivo: "destino" | "abandono" | "desconexion".
function SesionConductor.terminar(self: any, jugador: any, motivo: string): any?
    self.pedidos[jugador] = nil
    local cabina = self.cabinas[jugador]
    if not cabina then
        return nil
    end
    local motor = self.motor
    local id = cabina.tren
    local tren = motor.trenes[id]
    self.cabinas[jugador] = nil
    self.turnos:liberar(jugador)
    -- Relevo: el PCC autoriza PA y el piloto toma el tren en el mismo paso.
    if cabina.conductor.sacem.fu and tren.est.v > 0 then
        motor:mandar(id, -1, true) -- el FU sigue hasta detenerse
    end
    motor:conducir(id, false)
    tren.ficha = cabina.fichaOriginal
    if self.servicio then
        self.servicio:devolverTren(id)
    end
    self.regulador:baja(id)
    local resultado = cabina.calificacion:resultado()
    cabina.registro:evento(motor.t, "finTurno", { motivo = motivo, total = resultado.total })
    resultado.motivo = motivo
    resultado.resumen = cabina.registro:resumen()
    if motivo ~= "destino" then
        resultado.pesos = 0
    end
    table.insert(cabina.mensajes, { tipo = "turno", estado = "fin", motivo = motivo })
    resultado.mensajes = cabina.mensajes
    return resultado
end

-- Mensajes pendientes del jugador (los vacía).
function SesionConductor.tomarMensajes(self: any, jugador: any): { { [string]: any } }
    local cabina = self.cabinas[jugador]
    if not cabina then
        return {}
    end
    local m = cabina.mensajes
    cabina.mensajes = {}
    return m
end

-- Estado de cabina para el cliente (EstadoConductor).
function SesionConductor.estado(self: any, jugador: any): { [string]: any }?
    local cabina = self.cabinas[jugador]
    if not cabina then
        return nil
    end
    local motor = self.motor
    local tren = motor.trenes[cabina.tren]
    local c = cabina.conductor
    local mps = Config.v.MetrosPorStud
    local p, err = motor:paradaCercana(cabina.tren)
    local mf, me = DinamicaTren.manometros(tren.est, tren.ficha)
    local a = motor.grafo.aristas[tren.est.arista]
    return {
        tren = cabina.tren,
        modelo = tren.ficha.modelo,
        provisional = tren.ficha.provisional,
        v = tren.est.v * mps * 3.6,
        pos = c.posicion,
        modo = c.sacem.modo,
        objetivo = c.sacem.objetivo,
        marco = c.sacem.marco,
        pitido = c.sacem.pitido > 0,
        fu = c.sacem.fu,
        fuCausa = c.sacem.fuCausa,
        arillo = c.arillo,
        alarmaHM = c.alarmaHM,
        sinArillo = c.sinArillo,
        panto = c.pantografo,
        lop = c.puertas.preparada,
        lado = c.puertas.lado,
        puertas = if tren.fase == "parada" then tren.puertas.fase else "cerradas",
        dbo = self.regulador:enDBO(cabina.tren),
        inhibicion = c.inhibicion,
        patina = tren.est.patina == true or tren.est.desliza == true,
        mf = mf,
        me = me,
        volt = if c.pantografo then 750 else 0,
        siguiente = p and p.estacion or motor:siguienteParada(cabina.tren),
        distancia = if err then -err * mps else nil, -- m al punto de paro (+ falta, − pasado)
        andenIzquierda = p and p.izquierda or false,
        andenDerecha = p and p.derecha or false,
        destino = cabina.destino,
        frente = a.sentido,
        asistencias = c.opciones,
        bocina = c.bocina > 0,
        marchaSeguridad = self.regulador:enMarchaSeguridad(tren.linea),
    }
end

return SesionConductor
