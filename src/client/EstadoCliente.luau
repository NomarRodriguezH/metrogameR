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
}

return EstadoCliente
