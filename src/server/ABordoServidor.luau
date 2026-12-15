--!strict
-- Jugadores a bordo, lado del servidor (Fase 04 §3.9–3.10; H-14 punto 5).
-- - El cliente publica por ABordo a 10 Hz { tren, coche, offsetLocal } (o tren = 0 si no va a
--   bordo).
-- - Abordaje nuevo: ValidacionAbordo con los marcos del carro en el servidor, la posición previa
--   y la actual del personaje y las puertas abiertas. Si no es válido: de vuelta al andén y aviso
--   en el registro. Cruzar una puerta cerrada no cuenta como abordaje.
-- - Bajada: sin carro durante TiempoValidacionBajadaSegundos.
-- - Réplica a los demás clientes: atributos ABordoTren, ABordoCoche y ABordoOffset del personaje.
-- - Fase 09: el conductor (atributo ConductorTren del jugador, lo pone ServicioConductor) entra a
--   la cabina de su tren sin validación de puerta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local ValidacionAbordo = require(Compartido.ValidacionAbordo)

local ABordoServidor = {}

type Registro = {
    tren: number,
    coche: number,
    sinCoche: number,
    posicion: Vector3?,
    t: number,
}

local registros: { [Player]: Registro } = {}
ABordoServidor.rechazos = 0
ABordoServidor.abordajes = 0

local function devolverAlAnden(jugador: Player)
    local personaje = jugador.Character
    if not personaje then
        return
    end
    local mejor, dist = nil, math.huge
    local pos = personaje:GetPivot().Position
    for _, b in workspace:GetDescendants() do
        local centro = b:GetAttribute("Centro")
        if typeof(centro) == "Vector3" and string.sub(b.Name, 1, 9) == "Estacion_" then
            local d = (centro - pos).Magnitude
            if d < dist then
                mejor, dist = centro, d
            end
        end
    end
    if mejor then
        personaje:PivotTo(CFrame.new(mejor + Vector3.new(0, 4, 0)))
    end
end

local function limpiar(jugador: Player)
    local personaje = jugador.Character
    if personaje then
        personaje:SetAttribute("ABordoTren", nil)
        personaje:SetAttribute("ABordoCoche", nil)
        personaje:SetAttribute("ABordoOffset", nil)
    end
end

function ABordoServidor.iniciar(red: Instance, servicio: any)
    local canal = red:WaitForChild("ABordo") :: UnreliableRemoteEvent
    -- Marcos de cada tren en el paso anterior (para validar en el marco del carro).
    local marcosAntes: { [number]: { CFrame } } = {}
    local marcosAhora: { [number]: { CFrame } } = {}
    servicio.alEvento(function()
        marcosAntes = marcosAhora
        marcosAhora = {}
        for _, tren in servicio.motor.trenes do
            if not tren.oculto then
                marcosAhora[tren.id] = servicio.grafo:marcos(tren.est.arista, tren.est.s)
            end
        end
    end)

    canal.OnServerEvent:Connect(function(jugador: Player, tren: any, coche: any, offset: any)
        local personaje = jugador.Character
        if not personaje or type(tren) ~= "number" then
            return
        end
        local r = registros[jugador]
        if not r then
            r = { tren = 0, coche = 0, sinCoche = 0, posicion = nil, t = os.clock() }
            registros[jugador] = r
        end
        local ahora = personaje:GetPivot().Position
        local antes = r.posicion or ahora
        local dt = os.clock() - r.t
        r.posicion, r.t = ahora, os.clock()
        if tren == 0 then
            if r.tren ~= 0 then
                r.sinCoche += dt
                if r.sinCoche >= Config.v.TiempoValidacionBajadaSegundos then
                    print(string.format("[ABORDO] %s baja del tren %d", jugador.Name, r.tren))
                    r.tren, r.coche, r.sinCoche = 0, 0, 0
                    limpiar(jugador)
                end
            end
            return
        end
        if type(coche) ~= "number" or typeof(offset) ~= "CFrame" then
            return
        end
        local t = servicio.motor.trenes[tren]
        local mAhora, mAntes = marcosAhora[tren], marcosAntes[tren] or marcosAhora[tren]
        if not t or not mAhora or not mAhora[coche] then
            return
        end
        r.sinCoche = 0
        if r.tren ~= tren and jugador:GetAttribute("ConductorTren") == tren then
            -- Fase 09: el conductor entra a la cabina de su tren al tomar el turno (el servidor
            -- le asignó el tren; no cruza una puerta).
            ABordoServidor.abordajes += 1
            print(string.format("[ABORDO] %s entra a la cabina del tren %d", jugador.Name, tren))
        elseif r.tren ~= tren then
            -- Abordaje nuevo: se valida.
            local pu = t.puertas
            local abiertas = pu.apertura > 0.5
            local res = ValidacionAbordo.validar(
                mAntes[coche],
                mAhora[coche],
                antes,
                ahora,
                abiertas and pu.izquierda,
                abiertas and pu.derecha,
                math.max(dt, 0.05)
            )
            if not res.valido then
                ABordoServidor.rechazos += 1
                warn(
                    string.format(
                        "[ABORDO] rechazado %s en el tren %d coche %d: %s",
                        jugador.Name,
                        tren,
                        coche,
                        tostring(res.motivo)
                    )
                )
                devolverAlAnden(jugador)
                return
            end
            ABordoServidor.abordajes += 1
            print(string.format("[ABORDO] %s sube al tren %d coche %d", jugador.Name, tren, coche))
        end
        r.tren, r.coche = tren, coche
        personaje:SetAttribute("ABordoTren", tren)
        personaje:SetAttribute("ABordoCoche", coche)
        personaje:SetAttribute("ABordoOffset", offset)
    end)

    Players.PlayerRemoving:Connect(function(jugador)
        registros[jugador] = nil
    end)
    RunService.Heartbeat:Connect(function()
        for jugador in registros do
            if not jugador.Parent then
                registros[jugador] = nil
            end
        end
    end)
end

return ABordoServidor
