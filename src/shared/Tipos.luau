--!strict
-- Tipos compartidos entre servidor, cliente y pruebas (Fase 02 §3.10).

export type IdEstacion = string
export type IdLinea = string
export type Sentido = number -- 1 = orden creciente (vía 1), 2 = decreciente (vía 2)
export type TipoSegmento = "tunel" | "superficie" | "trinchera" | "cubierta" | "elevado"
export type VistaAnden = "abierta" | "hibrida" | "cubierta" | "trinchera" | "cerrada" | "por_confirmar"

export type Intencion = {
    tipo: string,
    [string]: any,
}

export type EstadoTren = {
    id: number,
    arista: number,
    s: number,
    v: number,
    a: number,
    puertas: number,
    estado: number,
}

return {}
