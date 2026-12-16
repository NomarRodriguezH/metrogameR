--!nocheck
-- Carga lógica del servidor (Fase 18 §3.3): servicio automático de A y 9, NPC, eventos (lluvia),
-- sesiones de conductor y pasajeros a bordo, con jugadores virtuales en roles mezclados. Mide el
-- tiempo de paso de la simulación (os.clock, CPU de Luau) y los bytes por jugador de cada canal,
-- con los mismos codificadores que usa el servidor. No usa servicios de Roblox.
-- Uso: local Carga = require("tests/arnes/CargaServidor"); Carga.correr(mundo, opciones)

local serde = require("@lune/serde")

local CargaServidor = {}

export type Opciones = {
    sinDelta: boolean?, -- mide el estado de cabina completo en cada envío (antes de la Fase 18)
    jugadores: number?, -- total (por omisión 30)
    conductores: number?, -- cuántos piden turno (el resto son pasajeros)
    segundos: number?, -- tiempo de juego simulado
    lluvia: boolean?,
    pico: boolean?, -- forzar hora pico (franja «pico»)
    semilla: number?,
}

local function percentil(lista: { number }, p: number): number
    if #lista == 0 then
        return 0
    end
    local c = table.clone(lista)
    table.sort(c)
    return c[math.clamp(math.ceil(#c * p), 1, #c)]
end

function CargaServidor.correr(mundo: any, o: Opciones?)
    local op = o or {}
    local m = function(n)
        return mundo.modulo("ReplicatedStorage.Compartido." .. n)
    end
    local Config = m("Config")
    local GrafoVia = m("GrafoVia")
    local Horario = m("Horario")
    local MotorTrenes = m("MotorTrenes")
    local ServicioAutomatico = m("ServicioAutomatico")
    local NPC = m("NPC")
    local Eventos = m("Eventos")
    local PaqueteTrenes = m("PaqueteTrenes")
    local ReguladorPCC = m("ReguladorPCC")
    local SesionConductor = m("SesionConductor")
    local Reloj = m("Reloj")
    local EstadoDelta = m("EstadoDelta")

    local total = op.jugadores or 30
    local nConductores = op.conductores or 6
    local segundos = op.segundos or 1800
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
    local perfiles = { A = Horario.perfil(grafo, "A"), ["9"] = Horario.perfil(grafo, "9") }
    local motor = MotorTrenes.nuevo(grafo)
    local horaBase = if op.pico then 8 else Config.v.HoraInicioServidor
    local function horaEn(x)
        return (horaBase + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
    end
    local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
    servicio:poblar("A")
    servicio:poblar("9")
    local regulador = ReguladorPCC.nuevo()
    local sesion = SesionConductor.nuevo(motor, servicio, regulador, perfiles)
    local npc = NPC.nuevo(motor, op.semilla or 7)
    local eventos = Eventos.nuevo(op.semilla or 7)
    eventos.mundo = { motor = motor, grafo = grafo, regulador = regulador, sesion = sesion }
    if op.lluvia then
        eventos:activar("lluvia", "A")
    end

    -- Jugadores virtuales: conductores con asistencias (el piloto conduce en PA; el bot da la
    -- secuencia de puertas y sostiene el arillo) y pasajeros que suben a trenes al azar.
    local conductores = {}
    for i = 1, nConductores do
        local j = { nombre = "conductor" .. i, UserId = 1000 + i }
        local cab = sesion:pedirTurno(j, {
            sentido = if i % 2 == 0 then "vuelta" else "ida",
            modelo = if i % 3 == 0 then "fe-07" else "fm-86",
            asistencias = { arillo = true, puertas = true, guiaParada = true },
        })
        table.insert(conductores, { j = j, cab = cab, espera = 0, emisor = EstadoDelta.emisor() })
    end
    local pasajeros = {}
    local azar = op.semilla or 7
    local function siguienteAzar()
        azar = (azar * 1103515245 + 12345) % 2147483648
        return azar / 2147483648
    end
    for i = 1, total - nConductores do
        table.insert(pasajeros, { id = i, tren = nil, cambio = siguienteAzar() * 120 })
    end

    local r = {
        jugadores = total,
        conductoresConTurno = 0,
        segundos = segundos,
        pasos = 0,
        tiemposMs = {},
        bytes = { trenes = 0, npc = 0, conductor = 0, reloj = 0, avisos = 0 },
        maxTrenes = 0,
        maxNPC = 0,
        lluvia = op.lluvia == true,
    }
    -- Los turnos empiezan cuando llega un tren a la terminal (los pedidos esperan en la sesión).
    local cabinaSegundos = 0

    local acumNPC, acumConductor, acumReloj = 0, 0, 0
    local pasos = math.floor(segundos / dt)
    for _ = 1, pasos do
        local t0 = os.clock()
        -- Mando de las cabinas (antes del paso del motor, como ServicioConductor).
        for _, c in conductores do
            if sesion.cabinas[c.j] then
                c.espera -= dt
                if c.espera <= 0 then
                    c.espera = 1
                    sesion:intencion(c.j, { tipo = "arillo", activo = true })
                    local st = sesion:estado(c.j)
                    if st and st.v < 0.5 then
                        sesion:intencion(c.j, { tipo = "puertas", accion = "secuencia" })
                    end
                end
            end
        end
        sesion:paso(dt)
        local ev = motor:paso(dt)
        sesion:eventos(ev)
        local franja = if op.pico then "pico" else Reloj.franjaDeHora(horaEn(motor.t))
        npc:eventos(ev, franja, motor.t)
        eventos:paso(dt, dt * 24 * 60 / Config.v.DuracionDiaJuegoSegundos)
        -- NPC a 4 Hz con los pasajeros a bordo contados por tren.
        acumNPC += dt
        if acumNPC >= 0.25 - 1e-9 then
            acumNPC = 0
            local aBordo = {}
            for _, p in pasajeros do
                p.cambio -= 0.25
                if p.cambio <= 0 then
                    p.cambio = 60 + siguienteAzar() * 120
                    local ids = {}
                    for id in motor.trenes do
                        table.insert(ids, id)
                    end
                    p.tren = if #ids > 0 and siguienteAzar() < 0.6
                        then ids[1 + math.floor(siguienteAzar() * #ids)]
                        else nil
                end
                if p.tren and motor.trenes[p.tren] then
                    aBordo[p.tren] = (aBordo[p.tren] or 0) + 1
                end
            end
            npc:paso(0.25, motor.t, franja, aBordo)
            local cambios, retirados = npc:tomarCambios()
            r.bytes.npc += NPC.BYTES_ENCABEZADO + (#cambios + #retirados) * NPC.BYTES_NPC
        end
        -- Paquete de trenes a cada jugador en cada paso (EstadoTrenes) más el factor de escala.
        local lista = {}
        local n = 0
        for _, tren in motor.trenes do
            table.insert(lista, PaqueteTrenes.desdeMotor(tren))
            n += 1
        end
        r.bytes.trenes += buffer.len(PaqueteTrenes.codificar(motor.t, lista)) + 8
        r.maxTrenes = math.max(r.maxTrenes, n)
        r.maxNPC = math.max(r.maxNPC, npc:cuantos())
        -- Estado de cabina a cada conductor (EstadoConductor, tabla: se estima con su JSON).
        acumConductor += dt
        if acumConductor >= 1 / Config.v.FrecuenciaEstadoConductorHz - 1e-9 then
            acumConductor = 0
            for _, c in conductores do
                local st = if sesion.cabinas[c.j] then sesion:estado(c.j) else nil
                if st then
                    local msg = if op.sinDelta
                        then st
                        else EstadoDelta.mensaje(
                            c.emisor,
                            st,
                            motor.t,
                            Config.v.PeriodoEstadoCompletoSegundos
                        )
                    r.bytes.conductor += #serde.encode("json", msg)
                end
                for _, msg in sesion:tomarMensajes(c.j) do
                    r.bytes.avisos += #serde.encode("json", msg)
                end
            end
        end
        -- Reloj y salidas (atributos de EstadoServicio, 1 Hz): unos 64 bytes.
        acumReloj += dt
        if acumReloj >= 1 then
            acumReloj = 0
            r.bytes.reloj += 64
            local activas = 0
            for _ in sesion.cabinas do
                activas += 1
            end
            r.conductoresConTurno = math.max(r.conductoresConTurno, activas)
            cabinaSegundos += activas
        end
        table.insert(r.tiemposMs, (os.clock() - t0) * 1000)
        r.pasos += 1
    end

    -- Resumen por jugador y segundo: los canales a todos se cuentan una vez por jugador; el de
    -- cabina, repartido entre los conductores (el peor caso es el de un conductor).
    local s = segundos
    local comun = (r.bytes.trenes + r.bytes.npc + r.bytes.reloj) / s
    local porConductor = if cabinaSegundos > 0
        then (r.bytes.conductor + r.bytes.avisos) / cabinaSegundos
        else 0
    r.resumen = {
        pasoPromedioMs = 0,
        pasoP99Ms = percentil(r.tiemposMs, 0.99),
        pasoMaxMs = percentil(r.tiemposMs, 1),
        presupuestoPasoMs = 1000 / Config.v.TasaSimulacionServidorHz,
        bytesPasajeroPorSegundo = comun,
        bytesConductorPorSegundo = comun + porConductor,
        canales = {
            trenes = r.bytes.trenes / s,
            npc = r.bytes.npc / s,
            reloj = r.bytes.reloj / s,
            cabina = porConductor,
        },
    }
    local suma = 0
    for _, x in r.tiemposMs do
        suma += x
    end
    r.resumen.pasoPromedioMs = suma / math.max(#r.tiemposMs, 1)
    r.tiemposMs = nil
    return r
end

return CargaServidor
