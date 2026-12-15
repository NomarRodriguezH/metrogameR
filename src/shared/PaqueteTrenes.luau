--!strict
-- Paquete binario del estado de los trenes (Fase 04 §3.5) por EstadoTrenes:
-- encabezado tServidor (f64) y número de trenes (u8); por tren: id (u8), arista (u16), s (f32),
-- v (f32), a (f32), bitsPuertas (u8), bitsEstado (u8) = 17 bytes.
-- Pura: solo la biblioteca buffer de Luau.

local PaqueteTrenes = {}

PaqueteTrenes.BYTES_ENCABEZADO = 9
PaqueteTrenes.BYTES_TREN = 17

-- bitsPuertas
PaqueteTrenes.IZQUIERDA = 1
PaqueteTrenes.DERECHA = 2
PaqueteTrenes.ABRIENDO = 4
PaqueteTrenes.CERRANDO = 8
PaqueteTrenes.ABIERTAS = 16
PaqueteTrenes.AVISO = 32
-- bitsEstado
PaqueteTrenes.OCULTO = 1
PaqueteTrenes.EMERGENCIA = 2
PaqueteTrenes.EN_SENAL = 4
PaqueteTrenes.EN_PARADA = 8

export type Tren = {
    id: number,
    arista: number,
    s: number,
    v: number,
    a: number,
    puertas: number,
    estado: number,
}

function PaqueteTrenes.codificar(t: number, trenes: { Tren }): buffer
    local n = #trenes
    local b = buffer.create(PaqueteTrenes.BYTES_ENCABEZADO + n * PaqueteTrenes.BYTES_TREN)
    buffer.writef64(b, 0, t)
    buffer.writeu8(b, 8, n)
    local o = PaqueteTrenes.BYTES_ENCABEZADO
    for _, tr in trenes do
        buffer.writeu8(b, o, tr.id)
        buffer.writeu16(b, o + 1, tr.arista)
        buffer.writef32(b, o + 3, tr.s)
        buffer.writef32(b, o + 7, tr.v)
        buffer.writef32(b, o + 11, tr.a)
        buffer.writeu8(b, o + 15, tr.puertas)
        buffer.writeu8(b, o + 16, tr.estado)
        o += PaqueteTrenes.BYTES_TREN
    end
    return b
end

function PaqueteTrenes.decodificar(b: buffer): (number, { Tren })
    local t = buffer.readf64(b, 0)
    local n = buffer.readu8(b, 8)
    local lista = table.create(n)
    local o = PaqueteTrenes.BYTES_ENCABEZADO
    for i = 1, n do
        lista[i] = {
            id = buffer.readu8(b, o),
            arista = buffer.readu16(b, o + 1),
            s = buffer.readf32(b, o + 3),
            v = buffer.readf32(b, o + 7),
            a = buffer.readf32(b, o + 11),
            puertas = buffer.readu8(b, o + 15),
            estado = buffer.readu8(b, o + 16),
        }
        o += PaqueteTrenes.BYTES_TREN
    end
    return t, lista
end

-- Estado de un tren del motor → registro del paquete.
function PaqueteTrenes.desdeMotor(tren: any): Tren
    local pu = tren.puertas
    local bp = 0
    if pu.izquierda then
        bp += PaqueteTrenes.IZQUIERDA
    end
    if pu.derecha then
        bp += PaqueteTrenes.DERECHA
    end
    if pu.fase == "abriendo" then
        bp += PaqueteTrenes.ABRIENDO
    elseif pu.fase == "cerrando" then
        bp += PaqueteTrenes.CERRANDO
    elseif pu.fase == "abiertas" then
        bp += PaqueteTrenes.ABIERTAS
    elseif pu.fase == "aviso" then
        bp += PaqueteTrenes.ABIERTAS + PaqueteTrenes.AVISO
    end
    local be = 0
    if tren.oculto then
        be += PaqueteTrenes.OCULTO
    end
    if tren.est.frenoEmergencia then
        be += PaqueteTrenes.EMERGENCIA
    end
    if tren.detenidoEnSenal then
        be += PaqueteTrenes.EN_SENAL
    end
    if tren.fase == "parada" then
        be += PaqueteTrenes.EN_PARADA
    end
    return {
        id = tren.id,
        arista = tren.est.arista,
        s = tren.est.s,
        v = tren.est.v,
        a = tren.est.a,
        puertas = bp,
        estado = be,
    }
end

-- ¿Tiene el bit?
function PaqueteTrenes.bit(valor: number, b: number): boolean
    return bit32.band(valor, b) ~= 0
end

return PaqueteTrenes
