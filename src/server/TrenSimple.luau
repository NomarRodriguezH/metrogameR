--!strict
-- Tren simple del servidor (Fase 03 §3.4; prototipo desechable, la Fase 04 lo reemplaza).
-- Simula en 1D con CinematicaSimple a TasaSimulacionServidorHz y replica el estado compacto
-- por EstadoTrenes (UnreliableRemoteEvent, < 900 bytes). El cliente dibuja el tren.
-- Mide el tiempo de cada tramo (simulado y de reloj del servidor) para la tabla de la fase.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage.Compartido
local CinematicaSimple = require(Compartido.CinematicaSimple)
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local Textos = require(Compartido.Textos)
local Traza = require(Compartido.Traza)

local TrenSimple = {}

type Medicion = { desde: string, hasta: string, simulado: number, reloj: number }

local ruta: CinematicaSimple.Ruta
local estado: CinematicaSimple.Estado
local relojSalida = os.clock()
local medido: { Medicion }? = nil
local avisar: ((string) -> ())? = nil

local function reiniciar()
    ruta = CinematicaSimple.ruta(Traza.nuevo("A", Escala.factor()))
    estado = CinematicaSimple.nuevoEstado("A1", ruta)
    relojSalida = os.clock()
end

-- Empieza un recorrido medido: el tren vuelve a Pantitlán y se registra un ciclo completo.
function TrenSimple.iniciarRecorridoMedido(aviso: (string) -> ())
    reiniciar()
    medido = {}
    avisar = aviso
end

function TrenSimple.estado(): CinematicaSimple.Estado
    return estado
end

function TrenSimple.iniciar(red: Instance)
    local canal = red:WaitForChild("EstadoTrenes") :: UnreliableRemoteEvent
    reiniciar()
    Escala.cambio(function()
        reiniciar()
    end)
    local dt = 1 / Config.v.TasaSimulacionServidorHz
    local acumulado = 0
    RunService.Heartbeat:Connect(function(paso: number)
        acumulado += paso
        local avanzo = false
        while acumulado >= dt do
            acumulado -= dt
            avanzo = true
            local faseAntes = estado.fase
            if CinematicaSimple.paso(estado, ruta, dt) then
                local r = estado.registro[#estado.registro]
                local reloj = os.clock() - relojSalida
                local linea = string.format(
                    "[MEDICION] F = %s tramo %s → %s: simulado %.1f s, reloj del servidor %.1f s",
                    tostring(Escala.factor()),
                    r.desde,
                    r.hasta,
                    r.llegada - r.salida,
                    reloj
                )
                print(linea)
                if medido then
                    table.insert(
                        medido,
                        { desde = r.desde, hasta = r.hasta, simulado = r.llegada - r.salida, reloj = reloj }
                    )
                    if #medido >= #ruta.paradas then
                        if avisar then
                            avisar(Textos.f(Textos.pruebas.recorridoCompleto, { factor = Escala.factor() }))
                        end
                        medido = nil
                    end
                end
            end
            if faseAntes ~= "marcha" and estado.fase == "marcha" then
                relojSalida = os.clock()
            end
        end
        if not avanzo then
            return
        end
        -- Réplica compacta (H-14) a la tasa de simulación: id, d, v, t más vía, sentido, cruce
        -- y oculto.
        canal:FireAllClients({
            F = Escala.factor(),
            t = workspace:GetServerTimeNow(),
            trenes = {
                {
                    id = estado.id,
                    d = estado.d,
                    v = estado.v,
                    s = estado.sentido,
                    via = estado.via,
                    cruce = estado.cruce,
                    oculto = estado.oculto,
                    marcha = estado.fase == "marcha",
                },
            },
        })
    end)
end

return TrenSimple
