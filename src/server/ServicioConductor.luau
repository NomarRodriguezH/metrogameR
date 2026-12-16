--!strict
-- Conductor en el servidor (Fase 09): envuelve SesionConductor en Roblox.
-- - Intenciones de conducción validadas por Red (forma) y Turnos (permiso: solo el conductor del
--   tren); las de quien no tiene turno se rechazan y se cuentan.
-- - Antes de cada paso del motor: mando de las cabinas. Después: llegadas y fin de turno.
-- - Estado de cabina al conductor por EstadoConductor (FrecuenciaEstadoConductorHz) y mensajes
--   (radio, faltas, llegadas, turno) por EventoJuego {tipo = "conductor", ...}.
-- - Pago del turno en el guardado (pesos) y atributos del jugador: ConductorTren.
-- - Desconexión: relevo a PA sin salto (SesionConductor.terminar).
-- - Menú de pruebas: DBO al tren conducido y marcha de seguridad en la Línea A.
-- El registro de conducción es local a la sesión del servidor (privacidad, §10.4).

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local EstadoDelta = require(Compartido.EstadoDelta)
local Escenario = require(Compartido.Escenario)
local EvaluacionProcedimiento = require(Compartido.EvaluacionProcedimiento)
local Red = require(Compartido.Red)
local ReguladorPCC = require(Compartido.ReguladorPCC)
local SACEM = require(Compartido.SACEM)
local SesionConductor = require(Compartido.SesionConductor)

local ServicioConductor = {}

ServicioConductor.sesion = nil :: any
ServicioConductor.regulador = nil :: any
ServicioConductor.instructor = nil :: any -- se define en iniciar()

-- Acciones del panel de instructor (Fase 09B §3.7) → acción del escenario.
ServicioConductor.ACCIONES_INSTRUCTOR = {
    autorizarCMC = { tipo = "autorizar", modo = "CMC" },
    autorizarMAV = { tipo = "autorizar", modo = "MAV" },
    autorizarPA = { tipo = "autorizar", modo = "PA" },
    negarMAV = { tipo = "negar", modo = "MAV" },
    dbo = { tipo = "dbo" },
    marchaSeguridad = { tipo = "marchaSeguridad" },
    energia = { tipo = "tension" },
    pantografo = { tipo = "pantografo", arriba = false },
    ocupacion = { tipo = "restriccion", id = "instructorOcupacion", clase = "alto", adelanteM = 250 },
    liberarOcupacion = { tipo = "levantar", id = "instructorOcupacion" },
    objeto = { tipo = "objeto", id = "instructorObjeto", adelanteM = 250 },
    retirarObjeto = { tipo = "levantar", id = "instructorObjeto" },
    lluvia = { tipo = "lluvia" },
    pausa = { tipo = "pausa" },
    mensaje = { tipo = "mensaje" },
}

-- ¿Puede abrir el panel? En Studio, cualquiera; fuera, la lista de Config en un servidor privado.
local function esInstructor(jugador: Player): boolean
    if RunService:IsStudio() then
        return true
    end
    return game.PrivateServerId ~= "" and table.find(Config.v.InstructoresCapacitacion, jugador.UserId) ~= nil
end
ServicioConductor.esInstructor = esInstructor

local ACCIONES_PUERTAS = { lado = true, preparar = true, anuncio = true, cerrar = true, secuencia = true }

local function registrarEsquemas()
    Red.registrar("turno", function(d)
        if d.accion == "terminar" then
            return true, nil
        end
        if d.accion ~= "pedir" then
            return false, "acción de turno inválida"
        end
        if d.escenario ~= nil then
            -- Fase 09B: capacitación. El escenario fija sentido y tren.
            local ok = type(d.escenario) == "string" and table.find(Escenario.ids(), d.escenario) ~= nil
            return ok, "escenario inválido"
        end
        if not SesionConductor.RUTAS[d.sentido] or not SesionConductor.MODELOS[d.modelo] then
            return false, "turno inválido"
        end
        return true, nil
    end)
    Red.registrar("estacionamiento", function(d)
        return type(d.activo) == "boolean", "estacionamiento inválido"
    end)
    Red.registrar("instructor", function(d)
        if not ServicioConductor.ACCIONES_INSTRUCTOR[d.accion] then
            return false, "acción de instructor inválida"
        end
        if d.datos ~= nil and type(d.datos) ~= "table" then
            return false, "datos inválidos"
        end
        if d.aprendiz ~= nil and type(d.aprendiz) ~= "number" then
            return false, "aprendiz inválido"
        end
        local texto = d.datos and d.datos.texto
        if texto ~= nil and (type(texto) ~= "string" or #texto > 200) then
            return false, "mensaje inválido"
        end
        return true, nil
    end)
    Red.registrar("manipulador", function(d)
        local p = d.posicion
        return type(p) == "number" and p == math.floor(p) and p >= -7 and p <= 5, "posición inválida"
    end)
    Red.registrar("arillo", function(d)
        return type(d.activo) == "boolean", "arillo inválido"
    end)
    Red.registrar("llaveC", function(d)
        return type(d.modo) == "string" and SACEM.MODOS[d.modo] == true, "modo inválido"
    end)
    Red.registrar("puertas", function(d)
        if not ACCIONES_PUERTAS[d.accion] then
            return false, "acción de puertas inválida"
        end
        if d.accion == "lado" and d.lado ~= "izquierda" and d.lado ~= "derecha" then
            return false, "lado inválido"
        end
        return true, nil
    end)
    Red.registrar("vg", function()
        return true, nil
    end)
    Red.registrar("bocina", function()
        return true, nil
    end)
    Red.registrar("pantografo", function(d)
        return type(d.arriba) == "boolean", "pantógrafo inválido"
    end)
    Red.registrar("radio", function(d)
        return type(d.mensaje) == "string" and ReguladorPCC.MENSAJES_CONDUCTOR[d.mensaje] == true,
            "mensaje inválido"
    end)
    Red.registrar("asistencias", function(d)
        for _, k in { "arillo", "puertas", "guiaParada" } do
            if d[k] ~= nil and type(d[k]) ~= "boolean" then
                return false, "asistencia inválida"
            end
        end
        return true, nil
    end)
end

function ServicioConductor.iniciar(red: Instance, servicioTrenes: any, guardado: any)
    registrarEsquemas()
    local intencion = red:WaitForChild("Intencion") :: RemoteEvent
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local canal = red:WaitForChild("EstadoConductor") :: UnreliableRemoteEvent

    local motorActual = nil
    local function asegurar()
        if servicioTrenes.motor ~= motorActual then
            -- Nuevo motor (cambio de escala): los turnos anteriores se pierden sin pago.
            if ServicioConductor.sesion then
                for jugador in ServicioConductor.sesion.cabinas do
                    if typeof(jugador) == "Instance" then
                        (jugador :: any):SetAttribute("ConductorTren", nil)
                        eventoJuego:FireClient(jugador :: any, {
                            tipo = "conductor",
                            m = { tipo = "turno", estado = "fin", motivo = "abandono" },
                        })
                    end
                end
            end
            motorActual = servicioTrenes.motor
            ServicioConductor.regulador = ReguladorPCC.nuevo()
            ServicioConductor.sesion = SesionConductor.nuevo(
                motorActual,
                servicioTrenes.servicio,
                ServicioConductor.regulador,
                servicioTrenes.perfiles
            )
        end
        return ServicioConductor.sesion
    end
    asegurar()

    local function enviar(jugador: Player, mensajes: { any })
        for _, m in mensajes do
            eventoJuego:FireClient(jugador, { tipo = "conductor", m = m })
        end
    end

    local function cerrarTurno(jugador: Player, resultado: any)
        jugador:SetAttribute("ConductorTren", nil)
        if not resultado then
            return
        end
        enviar(jugador, resultado.mensajes or {})
        local inf = resultado.informe
        if inf then
            -- Capacitación: informe solo al aprendiz; al guardado, solo el agregado anónimo.
            -- El registro detallado (resultado.registro) se descarta aquí (§3.8).
            local datos = guardado and guardado:datos(jugador)
            if datos then
                EvaluacionProcedimiento.guardarAgregado(datos, inf.escenario, inf.evaluacion)
            end
            local enviado = table.clone(inf)
            enviado.evaluacion = nil
            eventoJuego:FireClient(
                jugador,
                { tipo = "conductor", m = { tipo = "informe", informe = enviado } }
            )
            print(
                string.format(
                    "[CAPACITACION] %s termina %s (%s): %d %%, %s",
                    jugador.Name,
                    inf.escenario,
                    inf.motivo,
                    math.floor(inf.puntuacion * 100 + 0.5),
                    if inf.aprobado then "aprobado" else "no aprobado"
                )
            )
            return
        end
        if resultado.pesos > 0 then
            local datos = guardado and guardado:datos(jugador)
            if datos then
                datos.pesos += resultado.pesos
                jugador:SetAttribute("Pesos", datos.pesos)
            end
        end
        local componentes = {}
        for nombre, c in resultado.componentes do
            componentes[nombre] = { puntos = math.floor(c.puntos + 0.5), maximo = c.maximo }
        end
        eventoJuego:FireClient(jugador, {
            tipo = "conductor",
            m = {
                tipo = "resultado",
                total = resultado.total,
                pesos = resultado.pesos,
                topado = resultado.topado,
                motivo = resultado.motivo,
                componentes = componentes,
            },
        })
        print(
            string.format(
                "[CONDUCTOR] %s termina turno (%s): %d puntos, %d pesos",
                jugador.Name,
                resultado.motivo,
                resultado.total,
                resultado.pesos
            )
        )
    end

    intencion.OnServerEvent:Connect(function(jugador: Player, d: any)
        if type(d) ~= "table" then
            return
        end
        local sesion = asegurar()
        if d.tipo == "instructor" then
            ServicioConductor.instructor(jugador, d)
            return
        end
        local esConduccion = d.tipo == "turno" or sesion.turnos.INTENCIONES[d.tipo]
        if not esConduccion then
            return
        end
        local ok, motivo = Red.validar(d)
        if not ok then
            warn("[CONDUCTOR] intención inválida de " .. jugador.Name .. ": " .. tostring(motivo))
            return
        end
        if d.tipo == "turno" then
            if d.accion == "pedir" then
                if jugador:GetAttribute("Rol") ~= "conductor" then
                    return
                end
                local cabina = sesion:pedirTurno(jugador, {
                    sentido = d.sentido or "ida",
                    modelo = d.modelo or "fm-86",
                    asistencias = Config.v.AsistenciasPorDefecto,
                    escenario = d.escenario,
                })
                if cabina then
                    jugador:SetAttribute("ConductorTren", cabina.tren)
                else
                    local pedido = sesion.pedidos[jugador]
                    local ruta = SesionConductor.RUTAS[pedido and pedido.sentido or "ida"]
                    eventoJuego:FireClient(
                        jugador,
                        { tipo = "conductor", m = { tipo = "espera", estacion = ruta.origen } }
                    )
                end
            else
                cerrarTurno(jugador, sesion:terminar(jugador, "abandono"))
            end
            return
        end
        local aceptada, por = sesion:intencion(jugador, d)
        if not aceptada then
            warn(string.format("[CONDUCTOR] %s sin turno manda %s: %s", jugador.Name, d.tipo, tostring(por)))
        end
    end)

    servicioTrenes.antesDelPaso(function(dt: number)
        local sesion = asegurar()
        sesion:paso(dt)
        for jugador, cabina in sesion.cabinas do
            if typeof(jugador) == "Instance" and jugador:GetAttribute("ConductorTren") ~= cabina.tren then
                (jugador :: Player):SetAttribute("ConductorTren", cabina.tren)
            end
        end
    end)
    servicioTrenes.alEvento(function(eventos)
        local sesion = asegurar()
        for _, fin in sesion:eventos(eventos) do
            cerrarTurno(fin.jugador, fin.resultado)
        end
    end)

    -- Panel de instructor: acciones sobre el escenario de un aprendiz del mismo servidor.
    function ServicioConductor.instructor(jugador: Player, d: any)
        local ok, motivo = Red.validar(d)
        if not ok or not esInstructor(jugador) then
            warn("[INSTRUCTOR] rechazado " .. jugador.Name .. ": " .. tostring(motivo or "sin permiso"))
            return
        end
        local sesion = asegurar()
        local objetivo: Player? = nil
        local cabina = nil
        for j, c in sesion.cabinas do
            if
                c.escenario
                and (d.aprendiz == nil or (typeof(j) == "Instance" and (j :: any).UserId == d.aprendiz))
            then
                objetivo, cabina = j :: any, c
                break
            end
        end
        if not objetivo or not cabina then
            return
        end
        local base = ServicioConductor.ACCIONES_INSTRUCTOR[d.accion]
        local datos = d.datos or {}
        if base.tipo == "mensaje" then
            local texto = datos.texto
            if type(texto) ~= "string" or texto == "" then
                return
            end
            local okF, filtrado = pcall(function()
                local r = TextService:FilterStringAsync(texto, jugador.UserId)
                return r:GetNonChatStringForUserAsync((objetivo :: Player).UserId)
            end)
            if okF and type(filtrado) == "string" then
                cabina.registro:evento(sesion.motor.t, "instructor", { mensaje = true })
                eventoJuego:FireClient(objetivo, {
                    tipo = "conductor",
                    m = { tipo = "radio", clave = "instructor", datos = { texto = filtrado } },
                })
            end
            return
        end
        local accion = table.clone(base)
        local tren = sesion.motor.trenes[cabina.tren]
        -- Alternables: DBO, marcha de seguridad, energía, lluvia y pausa.
        if base.tipo == "dbo" then
            accion.activo = not cabina.regulador:enDBO(cabina.tren)
        elseif base.tipo == "marchaSeguridad" then
            accion.activa = not cabina.regulador:enMarchaSeguridad(tren.linea)
        elseif base.tipo == "tension" then
            accion.activa = tren.sinTension
        elseif base.tipo == "lluvia" then
            accion.activa = not tren.lluvia
        elseif base.tipo == "pausa" then
            accion.activa = not tren.pausado
        end
        Escenario.accion(cabina.escenario, accion)
        print(string.format("[INSTRUCTOR] %s: %s", jugador.Name, d.accion))
    end

    -- Estado para los instructores (1 Hz): aprendices y su tren.
    task.spawn(function()
        while true do
            task.wait(1)
            local sesion = ServicioConductor.sesion
            if sesion then
                local lista = {}
                for j, c in sesion.cabinas do
                    if c.escenario and typeof(j) == "Instance" then
                        local st = sesion:estado(j)
                        table.insert(lista, {
                            userId = (j :: any).UserId,
                            nombre = (j :: any).DisplayName,
                            escenario = c.escenario.def.id,
                            tren = c.tren,
                            v = st and st.v,
                            modo = st and st.modo,
                            siguiente = st and st.siguiente,
                            pausado = st and st.pausado,
                            sinTension = st and st.sinTension,
                            dbo = st and st.dbo,
                        })
                    end
                end
                for _, p in Players:GetPlayers() do
                    if esInstructor(p) then
                        eventoJuego:FireClient(p, { tipo = "instructorEstado", aprendices = lista })
                    end
                end
            end
        end
    end)

    -- Estado de cabina y mensajes.
    local espera = 0
    local emisores: { [Player]: EstadoDelta.Emisor } = {}
    RunService.Heartbeat:Connect(function(dt)
        local sesion = ServicioConductor.sesion
        if not sesion then
            return
        end
        for jugador, cabina in sesion.cabinas do
            local m = sesion:tomarMensajes(jugador)
            if #m > 0 then
                enviar(jugador, m)
                -- H-31: el frenazo hace caer a los pasajeros de pie (NPC en el cliente).
                for _, x in m do
                    if x.tipo == "falta" and x.falta == "frenazo" and Config.v.FrenazoAfectaJugadores then
                        eventoJuego:FireAllClients({ tipo = "frenazo", tren = cabina.tren })
                    end
                end
            end
        end
        espera -= dt
        if espera > 0 then
            return
        end
        espera = 1 / Config.v.FrecuenciaEstadoConductorHz
        -- Fase 18: completo cada PeriodoEstadoCompletoSegundos y diferencias entre medio.
        local ahora = os.clock()
        for jugador in sesion.cabinas do
            local st = sesion:estado(jugador)
            if st then
                local em = emisores[jugador]
                if not em then
                    em = EstadoDelta.emisor()
                    emisores[jugador] = em
                end
                canal:FireClient(
                    jugador,
                    EstadoDelta.mensaje(em, st, ahora, Config.v.PeriodoEstadoCompletoSegundos)
                )
            end
        end
        for jugador in emisores do
            if not sesion.cabinas[jugador] then
                emisores[jugador] = nil
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(jugador)
        local sesion = ServicioConductor.sesion
        if sesion and (sesion.cabinas[jugador] or sesion.pedidos[jugador]) then
            local r = sesion:terminar(jugador, "desconexion")
            if r then
                print(string.format("[CONDUCTOR] %s se desconecta: el tren pasa a PA", jugador.Name))
            end
        end
    end)
end

-- Menú de pruebas: DBO al primer tren conducido (alterna) y marcha de seguridad en la Línea A.
function ServicioConductor.alternarDBO()
    local sesion, pcc = ServicioConductor.sesion, ServicioConductor.regulador
    if not sesion then
        return
    end
    for _, cabina in sesion.cabinas do
        pcc:dbo(cabina.tren, not pcc:enDBO(cabina.tren))
    end
end

function ServicioConductor.alternarMarchaSeguridad()
    local pcc = ServicioConductor.regulador
    if pcc then
        pcc:marchaSeguridad("A", "rebanada", not pcc:enMarchaSeguridad("A"))
    end
end

return ServicioConductor
