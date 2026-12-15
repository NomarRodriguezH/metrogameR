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
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Red = require(Compartido.Red)
local ReguladorPCC = require(Compartido.ReguladorPCC)
local SACEM = require(Compartido.SACEM)
local SesionConductor = require(Compartido.SesionConductor)

local ServicioConductor = {}

ServicioConductor.sesion = nil :: any
ServicioConductor.regulador = nil :: any

local ACCIONES_PUERTAS = { lado = true, preparar = true, anuncio = true, cerrar = true, secuencia = true }

local function registrarEsquemas()
    Red.registrar("turno", function(d)
        if d.accion == "terminar" then
            return true, nil
        end
        if d.accion ~= "pedir" then
            return false, "acción de turno inválida"
        end
        if not SesionConductor.RUTAS[d.sentido] or not SesionConductor.MODELOS[d.modelo] then
            return false, "turno inválido"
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
                    sentido = d.sentido,
                    modelo = d.modelo,
                    asistencias = Config.v.AsistenciasPorDefecto,
                })
                if cabina then
                    jugador:SetAttribute("ConductorTren", cabina.tren)
                else
                    local ruta = SesionConductor.RUTAS[d.sentido]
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

    -- Estado de cabina y mensajes.
    local espera = 0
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
        for jugador in sesion.cabinas do
            local st = sesion:estado(jugador)
            if st then
                canal:FireClient(jugador, st)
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
