--!strict
-- Eventos de servicio en el servidor (Fase 10): corre Eventos (lluvia e inundación en la Línea A,
-- objeto en vías) con el reloj del juego y aplica sus efectos al motor, a la vía, al PCC y a los
-- conductores.
-- - EstadoServicio.EventoActivo: JSON { tipo, linea, fase, t, duracion, nivel, objeto, inicio }
--   (inicio = hora del servidor del comienzo de la fase; el cliente anima el agua y el trabajador
--   con eso). Cadena vacía sin evento.
-- - EventoJuego{tipo = "evento", evento, fase} para el HUD y anuncios en texto para pantallas y
--   el letrero del tren.
-- - Menú de pruebas: «Activar lluvia» y «Activar objeto en vías».

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage.Compartido
local Eventos = require(Compartido.Eventos)
local Textos = require(Compartido.Textos)

local ServicioEventos = {}
ServicioEventos.eventos = nil :: any

function ServicioEventos.iniciar(red: Instance, servicioTrenes: any, servicioConductor: any)
    local estado = red:WaitForChild("EstadoServicio")
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local motorActual = nil
    local inicioFase = 0

    local function publicar()
        local e = ServicioEventos.eventos:activo("A")
        local s = Eventos.serializar(e)
        if s then
            s.inicio = inicioFase
            estado:SetAttribute("EventoActivo", HttpService:JSONEncode(s))
        else
            estado:SetAttribute("EventoActivo", "")
        end
    end

    local function anunciar(cambios: { any })
        for _, c in cambios do
            inicioFase = workspace:GetServerTimeNow()
            local tipo, fase = c.evento.tipo, c.fase
            eventoJuego:FireAllClients({ tipo = "evento", evento = tipo, fase = fase, linea = c.evento.linea })
            local texto: string? = nil
            if tipo == "lluvia" and fase == "anunciado" then
                texto = Textos.anden.lluvia
            elseif tipo == "objeto" and fase == "activo" then
                texto = Textos.anden.objetoEnVias
            elseif fase == "inactivo" then
                texto = Textos.anden.restablecimiento
            end
            if texto then
                eventoJuego:FireAllClients({ tipo = "aviso", texto = texto })
            end
            print(string.format("[EVENTOS] %s en Línea %s: %s", tipo, c.evento.linea, fase))
        end
        if #cambios > 0 then
            publicar()
        end
    end

    local function asegurar()
        if servicioTrenes.motor ~= motorActual then
            motorActual = servicioTrenes.motor
            local ev = Eventos.nuevo(os.time() % 100000)
            ev.mundo = {
                motor = motorActual,
                grafo = motorActual.grafo,
                regulador = servicioConductor and servicioConductor.regulador,
                sesion = servicioConductor and servicioConductor.sesion,
            }
            ServicioEventos.eventos = ev
            publicar()
        end
        local m = ServicioEventos.eventos.mundo
        -- El regulador y la sesión del conductor se recrean con el motor: se siguen.
        if servicioConductor then
            m.regulador = servicioConductor.regulador
            m.sesion = servicioConductor.sesion
        end
        return ServicioEventos.eventos
    end
    asegurar()

    -- Un paso por segundo con los minutos de juego transcurridos (H-32).
    local acumulado = 0
    local ultimoReloj = servicioTrenes.reloj.minutos
    RunService.Heartbeat:Connect(function(dt: number)
        acumulado += dt
        if acumulado < 1 then
            return
        end
        local paso = acumulado
        acumulado = 0
        local ev = asegurar()
        local minutos = servicioTrenes.reloj.minutos
        local dMin = (minutos - ultimoReloj) % 1440
        ultimoReloj = minutos
        anunciar(ev:paso(paso, dMin))
        if ev:activo("A") then
            publicar() -- nivel del agua y tiempos
        end
    end)

    function ServicioEventos.activar(tipo: string)
        local ev = asegurar()
        local cambios = ev:activar(tipo, "A")
        if cambios then
            anunciar(cambios)
        end
    end
end

return ServicioEventos
