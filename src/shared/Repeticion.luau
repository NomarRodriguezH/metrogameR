--!strict
-- Repetición determinista (Fase 09B §3.5): un escenario se reconstruye corriendo de nuevo la
-- simulación con las mismas intenciones en los mismos pasos. Como el motor, la dinámica y el
-- escenario son deterministas con paso fijo, la pista resultante es idéntica bit a bit a la
-- original. El cliente reproduce la pista (cuadros de posición, velocidad, manipulador y VISUCAB).
-- Pura: sin servicios de Roblox.

local Repeticion = {}

export type Intencion = { paso: number, d: any }

-- crear(): (motor, sesion) en el mismo estado inicial que la corrida original.
-- pedido: el del turno; pasoPedido: paso en que se pidió; intenciones: las de la cabina.
-- Devuelve el resultado del turno (con su informe y pista) o nil si no terminó en `maxPasos`.
function Repeticion.reproducir(
    crear: () -> (any, any),
    jugador: any,
    pedido: any,
    pasoPedido: number,
    intenciones: { Intencion },
    dt: number,
    maxPasos: number
): any?
    local motor, sesion = crear()
    local i = 1
    if pasoPedido == 0 then
        sesion:pedirTurno(jugador, table.clone(pedido))
    end
    for paso = 0, maxPasos do
        if paso > 0 and paso == pasoPedido then
            sesion:pedirTurno(jugador, table.clone(pedido))
        end
        while intenciones[i] and intenciones[i].paso == paso do
            sesion:intencion(jugador, intenciones[i].d)
            i += 1
        end
        sesion:paso(dt)
        local fin = nil
        for _, x in sesion:eventos(motor:paso(dt)) do
            if x.jugador == jugador then
                fin = x.resultado
            end
        end
        if fin then
            return fin
        end
    end
    return nil
end

return Repeticion
