--!strict
-- Servicio de trenes (Fase 04 §3.5 y Fase 05): envuelve MotorTrenes en el servidor.
-- - Simula a TasaSimulacionServidorHz con paso fijo y emite el estado en un paquete binario por
--   EstadoTrenes (UnreliableRemoteEvent); los eventos van por EventoJuego.
-- - Fase 05: servicio automático con horario (ServicioAutomatico), reloj del día replicado en
--   EstadoServicio (Reloj, RelojRitmo, Franja), salidas próximas para las pantallas (Salidas),
--   anuncios en texto y estado completo en un solo paquete para quien entra.
-- - Mide los bytes enviados por jugador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local GrafoVia = require(Compartido.GrafoVia)
local Horario = require(Compartido.Horario)
local MotorTrenes = require(Compartido.MotorTrenes)
local PaqueteTrenes = require(Compartido.PaqueteTrenes)
local Reloj = require(Compartido.Reloj)
local ServicioAutomatico = require(Compartido.ServicioAutomatico)
local Textos = require(Compartido.Textos)

local ServicioTrenes = {}

ServicioTrenes.motor = nil :: any
ServicioTrenes.grafo = nil :: any
ServicioTrenes.servicio = nil :: any
ServicioTrenes.perfiles = nil :: any
ServicioTrenes.reloj = Reloj.nuevo()
local oyentes: { (eventos: { any }) -> () } = {}
local previos: { (dt: number) -> () } = {}
local bytesEnviados = 0
local inicioMedicion = os.clock()

-- Crea un tren detenido con su centro en s de la arista. Devuelve su id.
function ServicioTrenes:crear(linea: string, aristaInicial: string, s: number): number
    return ServicioTrenes.motor:crear(linea, aristaInicial, s)
end

-- Mando del conductor (Fase 09) o nil para volver al piloto automático.
function ServicioTrenes:mandar(idTren: number, mando: number?, emergencia: boolean?)
    ServicioTrenes.motor:mandar(idTren, mando, emergencia)
end

-- Suscripción a los eventos de cada paso (llegada, salida, puertas, portal).
function ServicioTrenes.alEvento(fn: (eventos: { any }) -> ())
    table.insert(oyentes, fn)
end

-- Suscripción antes de cada paso del motor (Fase 09: el mando de los conductores).
function ServicioTrenes.antesDelPaso(fn: (dt: number) -> ())
    table.insert(previos, fn)
end

-- Bytes por segundo por jugador desde el último reinicio de la medición.
function ServicioTrenes.bytesPorSegundo(): number
    return bytesEnviados / math.max(os.clock() - inicioMedicion, 1e-3)
end

-- Acelera el reloj del día (menú de pruebas).
function ServicioTrenes.acelerarReloj(factor: number)
    ServicioTrenes.reloj.aceleracion = factor
end

-- Hora del juego en el tiempo t del motor (para el horario), con la aceleración del reloj.
local function horaEn(t: number): number
    local motor = ServicioTrenes.motor
    local r = ServicioTrenes.reloj
    local dtJuego = (t - motor.t) * Reloj.ritmo() * r.aceleracion / 60
    return (Reloj.hora(r) + dtJuego) % 24
end

local function poblar()
    local g = ServicioTrenes.grafo
    local motor = MotorTrenes.nuevo(g)
    ServicioTrenes.motor = motor
    -- El perfil ideal sale de simular el piloto sin tráfico (H-20).
    local perfiles = { A = Horario.perfil(g, "A"), ["9"] = Horario.perfil(g, "9") }
    ServicioTrenes.perfiles = perfiles
    local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
    ServicioTrenes.servicio = servicio
    for linea in perfiles do
        local n = servicio:poblar(linea)
        print(
            string.format("[SERVICIO] Línea %s: %d trenes, ciclo de %.0f s", linea, n, perfiles[linea].ciclo)
        )
    end
    -- Calentamiento: el servicio corre en vacío para que el primer jugador vea trenes en marcha.
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local calentamiento = Config.v.TiempoCalentamientoServicioSegundos
    local relojInicial = ServicioTrenes.reloj.minutos
    ServicioTrenes.reloj.minutos = (relojInicial - calentamiento * Reloj.ritmo()) % (24 * 60)
    for _ = 1, math.floor(calentamiento / dt) do
        motor:paso(dt)
        Reloj.avanzar(ServicioTrenes.reloj, dt)
    end
    ServicioTrenes.reloj.minutos = relojInicial
end

-- Anuncios en texto (Fase 05 §3.6) para el letrero interior del tren.
local function anuncio(e: any): string?
    local motor = ServicioTrenes.motor
    if e.tipo == "salida" then
        local siguiente = motor:siguienteParada(e.tren)
        if siguiente then
            return Textos.f(
                Textos.resoluciones.anuncioSiguiente,
                { estacion = DatosRed.Estaciones[siguiente].nombre }
            )
        end
    elseif e.tipo == "llegada" then
        local est = DatosRed.Estaciones[e.estacion]
        local otras = {}
        for _, l in est.lineas_correspondencia or {} do
            if tostring(l) ~= tostring(est.linea) then
                table.insert(otras, tostring(l))
            end
        end
        if #otras > 0 then
            local lista = if #otras == 1
                then otras[1]
                else table.concat(otras, ", ", 1, #otras - 1) .. " y " .. otras[#otras]
            return Textos.f(
                Textos.resoluciones.anuncioCorrespondencia,
                { estacion = est.nombre, linea = lista }
            )
        end
        return Textos.f(Textos.resoluciones.anuncioEstacion, { estacion = est.nombre })
    end
    return nil
end

-- Salidas próximas (hora del servidor) de los trenes detenidos o en el portal: «id:t;…».
local function salidas(): string
    local partes = {}
    local ahora = workspace:GetServerTimeNow()
    for _, tren in ServicioTrenes.motor.trenes do
        local r = ServicioTrenes.motor:restante(tren.id)
        if r then
            table.insert(partes, string.format("%d:%.2f", tren.id, ahora + r))
        end
    end
    return table.concat(partes, ";")
end

local function paqueteActual(): buffer
    local lista = {}
    for _, tren in ServicioTrenes.motor.trenes do
        table.insert(lista, PaqueteTrenes.desdeMotor(tren))
    end
    return PaqueteTrenes.codificar(workspace:GetServerTimeNow(), lista)
end

-- Estado completo en un solo paquete para quien entra (Fase 05 §3.7).
local function estadoCompleto(estado: Instance): any
    return {
        tipo = "estadoInicial",
        F = Escala.factor(),
        hipotesis = Escala.hipotesis(),
        paquete = paqueteActual(),
        reloj = ServicioTrenes.reloj.minutos,
        relojRitmo = Reloj.ritmo() * ServicioTrenes.reloj.aceleracion,
        evento = estado:GetAttribute("EventoActivo"),
        salidas = salidas(),
    }
end

function ServicioTrenes.iniciar(red: Instance)
    local canal = red:WaitForChild("EstadoTrenes") :: UnreliableRemoteEvent
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local estado = red:WaitForChild("EstadoServicio")
    local function reiniciar()
        local t0 = os.clock()
        ServicioTrenes.grafo = GrafoVia.nuevo(Escala.factor())
        poblar()
        estado:SetAttribute("Salidas", salidas())
        print(string.format("[SERVICIO] listo en %.1f s", os.clock() - t0))
    end
    reiniciar()
    Escala.cambio(reiniciar)

    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local acumulado = 0
    local esperaSenales = 0
    RunService.Heartbeat:Connect(function(paso: number)
        acumulado = math.min(acumulado + paso, 1) -- sin espiral si el servidor se atrasa
        local avanzo = false
        while acumulado >= dt do
            acumulado -= dt
            avanzo = true
            for _, fn in previos do
                fn(dt)
            end
            local eventos = ServicioTrenes.motor:paso(dt)
            Reloj.avanzar(ServicioTrenes.reloj, dt)
            local cambiaronSalidas = false
            for _, e in eventos do
                if e.tipo == "llegada" then
                    print(
                        string.format(
                            "[TRENES] tren %d llega a %s (error %.2f studs)",
                            e.tren,
                            e.estacion,
                            e.error
                        )
                    )
                end
                eventoJuego:FireAllClients({
                    tipo = e.tipo,
                    tren = e.tren,
                    estacion = e.estacion,
                    fase = e.fase,
                    estado = e.estado,
                })
                local texto = anuncio(e)
                if texto then
                    eventoJuego:FireAllClients({ tipo = "anuncio", tren = e.tren, texto = texto })
                end
                if e.tipo == "llegada" or e.tipo == "portal" or e.tipo == "salida" then
                    cambiaronSalidas = true
                end
            end
            if cambiaronSalidas then
                estado:SetAttribute("Salidas", salidas())
            end
            for _, fn in oyentes do
                fn(eventos)
            end
        end
        if not avanzo then
            return
        end
        -- Señales para la pantalla de pruebas (2 Hz): «canton:V|A|R;…».
        esperaSenales -= paso
        if esperaSenales <= 0 then
            esperaSenales = 0.5
            local partes = {}
            for _, s in ServicioTrenes.motor:senales() do
                local e = if s.estado == "rojo" then "R" elseif s.estado == "amarillo" then "A" else "V"
                table.insert(partes, s.canton .. ":" .. e)
            end
            estado:SetAttribute("Senales", table.concat(partes, ";"))
        end
        local paquete = paqueteActual()
        canal:FireAllClients(Escala.factor(), paquete)
        bytesEnviados += buffer.len(paquete) + 8
    end)
    Players.PlayerAdded:Connect(function(jugador)
        bytesEnviados, inicioMedicion = 0, os.clock()
        eventoJuego:FireClient(jugador, estadoCompleto(estado))
    end)
    -- Reloj replicado (1 Hz; el cliente interpola con RelojRitmo, en minutos por segundo).
    task.spawn(function()
        while true do
            local r = ServicioTrenes.reloj
            estado:SetAttribute("Reloj", r.minutos)
            estado:SetAttribute("RelojRitmo", Reloj.ritmo() * r.aceleracion)
            estado:SetAttribute("Franja", Reloj.franja(r))
            task.wait(1)
        end
    end)
end

return ServicioTrenes
