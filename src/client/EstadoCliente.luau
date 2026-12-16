--!strict
-- Estado de los trenes que el cliente comparte entre sus scripts (Fase 05): RenderTrenes lo llena
-- y Pantallas lo lee para estimar llegadas sin pedir nada más al servidor.

export type Tren = { arista: number, s: number, v: number, puertas: number, estado: number }

local EstadoCliente = {
    grafo = nil :: any,
    F = nil :: number?,
    trenes = {} :: { [number]: Tren },
    marcos = {} :: { [number]: { CFrame } }, -- marcos dibujados de cada tren (Fase 08)
    ocultos = {} :: { [number]: boolean },
    posDibujo = {} :: { (dt: number) -> () }, -- tras mover los trenes en el cuadro (Fase 09: cabina)
    lluvia = 0, -- Fase 10: intensidad de la lluvia (0–1), la mezcla Luz.client
    factorTrafico = 1, -- Fase 10: velocidad del tráfico de la calle
    tiempoTrafico = 0, -- Fase 10: tiempo del tráfico (avanza más lento con lluvia)
    aBordo = nil :: number?, -- Fase 16: id del tren en el que va el jugador (audio del interior)
    cabina = nil :: any, -- Fase 16: último estado de la cabina del conductor (Conductor.client)
    cieloAbierto = false, -- Fase 17: sin techo sobre el jugador (AudioCliente lo calcula)
    modoVista = false, -- Fase 17: el jugador pidió el modo vista (V o botón Vista)
}

return EstadoCliente
