--!strict
-- Servicio de trenes (Fase 04 §3.5): envuelve MotorTrenes en el servidor. Simula a
-- TasaSimulacionServidorHz con paso fijo, emite el estado en un paquete binario por
-- EstadoTrenes (UnreliableRemoteEvent) y los eventos por EventoJuego. Mide los bytes enviados
-- por jugador. Reemplaza al TrenSimple de la Fase 03.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local GrafoVia = require(Compartido.GrafoVia)
local MotorTrenes = require(Compartido.MotorTrenes)
local PaqueteTrenes = require(Compartido.PaqueteTrenes)

local ServicioTrenes = {}

ServicioTrenes.motor = nil :: any
ServicioTrenes.grafo = nil :: any
local oyentes: { (eventos: { any }) -> () } = {}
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

-- Suscripción a los eventos de cada paso (llegada, puertas, portal).
function ServicioTrenes.alEvento(fn: (eventos: { any }) -> ())
    table.insert(oyentes, fn)
end

-- Bytes por segundo por jugador desde el último reinicio de la medición.
function ServicioTrenes.bytesPorSegundo(): number
    return bytesEnviados / math.max(os.clock() - inicioMedicion, 1e-3)
end

local function poblar()
    local g = ServicioTrenes.grafo
    local motor = MotorTrenes.nuevo(g)
    ServicioTrenes.motor = motor
    local iniciales = Config.v.TrenesIniciales
    -- Trenes repartidos en paradas de la ruta para que no compartan cantón.
    local lugares = {
        A = {
            { "A-ida", 0 },
            { "A-ida", g:arista("A-ida").paradas[2].s },
            { "A-vuelta", g:arista("A-vuelta").paradas[2].s },
            { "A-ida", g:arista("A-ida").paradas[1].s },
            { "A-vuelta", g:arista("A-vuelta").paradas[1].s },
        },
        ["9"] = { { "9-ida", 0 } },
    }
    for linea, cantidad in iniciales do
        for i = 1, math.min(cantidad, #lugares[linea]) do
            local l = lugares[linea][i]
            motor:crear(linea, l[1], l[2])
        end
    end
end

function ServicioTrenes.iniciar(red: Instance)
    local canal = red:WaitForChild("EstadoTrenes") :: UnreliableRemoteEvent
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local function reiniciar()
        ServicioTrenes.grafo = GrafoVia.nuevo(Escala.factor())
        poblar()
    end
    reiniciar()
    Escala.cambio(reiniciar)

    local estado = red:WaitForChild("EstadoServicio")
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local acumulado = 0
    local esperaSenales = 0
    RunService.Heartbeat:Connect(function(paso: number)
        acumulado = math.min(acumulado + paso, 1) -- sin espiral si el servidor se atrasa
        local avanzo = false
        while acumulado >= dt do
            acumulado -= dt
            avanzo = true
            local eventos = ServicioTrenes.motor:paso(dt)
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
        local lista = {}
        for _, tren in ServicioTrenes.motor.trenes do
            table.insert(lista, PaqueteTrenes.desdeMotor(tren))
        end
        local paquete = PaqueteTrenes.codificar(workspace:GetServerTimeNow(), lista)
        canal:FireAllClients(Escala.factor(), paquete)
        bytesEnviados += buffer.len(paquete) + 8
    end)
    Players.PlayerAdded:Connect(function()
        bytesEnviados, inicioMedicion = 0, os.clock()
    end)
end

return ServicioTrenes
