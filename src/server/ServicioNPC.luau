--!strict
-- NPC pasajeros en el servidor (Fase 08): corre la simulación lógica (NPC.luau) a 4 Hz junto al
-- motor de trenes y replica solo los cambios por EstadoNPC (UnreliableRemoteEvent). Cada 5 s
-- reenvía a todos una parte del estado completo, para corregir paquetes perdidos; a quien entra
-- le manda el estado completo por EventoJuego. También:
-- - ocupación por tren (atributo lógico del tren: motor.trenes[i].ocupacion);
-- - aviso «Tren lleno» a quien espera en el andén de un tren lleno;
-- - densidad del pasillo de transbordo en EstadoServicio.DensidadPasillo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local NPC = require(Compartido.NPC)
local Reloj = require(Compartido.Reloj)
local Textos = require(Compartido.Textos)

local ServicioNPC = {}

ServicioNPC.sim = nil :: any
local bytes = 0
local inicio = os.clock()

function ServicioNPC.bytesPorSegundo(): number
    return bytes / math.max(os.clock() - inicio, 1e-3)
end

function ServicioNPC.iniciar(red: Instance, servicioTrenes: any)
    local canal = red:WaitForChild("EstadoNPC") :: UnreliableRemoteEvent
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local estado = red:WaitForChild("EstadoServicio")
    local motorActual = nil
    local function asegurar()
        if servicioTrenes.motor ~= motorActual then
            motorActual = servicioTrenes.motor
            ServicioNPC.sim = NPC.nuevo(motorActual, 2026)
        end
    end
    asegurar()
    servicioTrenes.alEvento(function(eventos)
        asegurar()
        ServicioNPC.sim:eventos(eventos, Reloj.franja(servicioTrenes.reloj), servicioTrenes.motor.t)
    end)

    local function completo(): buffer
        local lista = {}
        for _, n in ServicioNPC.sim.npc do
            table.insert(lista, n)
        end
        return NPC.codificar(workspace:GetServerTimeNow(), lista)
    end
    Players.PlayerAdded:Connect(function(jugador)
        eventoJuego:FireClient(jugador, { tipo = "npcCompleto", paquete = completo() })
    end)

    local avisados: { [string]: boolean } = {}
    local espera, ronda = 0, 0
    RunService.Heartbeat:Connect(function(dt)
        espera -= dt
        if espera > 0 then
            return
        end
        espera = 0.25
        asegurar()
        local sim = ServicioNPC.sim
        local motor = servicioTrenes.motor
        local franja = Reloj.franja(servicioTrenes.reloj)
        -- Jugadores a bordo por tren (atributo validado por ABordoServidor).
        local jugadores: { [number]: number } = {}
        for _, j in Players:GetPlayers() do
            local tren = j.Character and j.Character:GetAttribute("ABordoTren")
            if type(tren) == "number" then
                jugadores[tren] = (jugadores[tren] or 0) + 1
            end
        end
        sim:paso(0.25, motor.t, franja, jugadores)
        local cambios, retirados = sim:tomarCambios()
        -- Corrección periódica: 1/20 del estado completo en cada paso (todo cada 5 s).
        ronda = (ronda % 20) + 1
        local vistos = {}
        for _, n in cambios do
            vistos[n.id] = true
        end
        for id, n in sim.npc do
            if id % 20 == ronda - 1 and not vistos[id] then
                table.insert(cambios, n)
            end
        end
        if #cambios + #retirados > 0 then
            local paquete = NPC.codificar(workspace:GetServerTimeNow(), cambios, retirados)
            canal:FireAllClients(paquete)
            bytes += buffer.len(paquete)
        end
        estado:SetAttribute("DensidadPasillo", sim:densidadPasillo())
        -- Aviso de tren lleno a quien espera en ese andén (una vez por parada).
        for id in sim.trenLleno do
            local tren = motor.trenes[id]
            local p = tren and tren.paradaActual
            if p then
                local clave = id .. ":" .. p.estacion .. ":" .. math.floor(tren.est.s)
                if not avisados[clave] then
                    avisados[clave] = true
                    for _, j in Players:GetPlayers() do
                        local c = j.Character
                        if c and c:GetAttribute("ABordoTren") == nil then
                            for _, b in workspace:GetDescendants() do
                                if b.Name == "Estacion_" .. p.estacion and b:IsA("Model") then
                                    local cf, tam = b:GetBoundingBox()
                                    local l = cf:PointToObjectSpace(c:GetPivot().Position)
                                    if
                                        math.abs(l.X) <= tam.X / 2
                                        and math.abs(l.Z) <= tam.Z / 2
                                        and math.abs(l.Y) <= tam.Y / 2 + 10
                                    then
                                        eventoJuego:FireClient(
                                            j,
                                            { tipo = "aviso", texto = Textos.pasajero.trenLleno }
                                        )
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
    Players.PlayerAdded:Connect(function()
        bytes, inicio = 0, os.clock()
    end)
end

return ServicioNPC
