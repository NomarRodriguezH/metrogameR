--!strict
-- Turnos de conducción (Fase 09 §3.11): quién conduce qué tren. Un jugador, un tren; un tren, un
-- conductor. Las intenciones de conducción de quien no tiene turno se rechazan y se cuentan.
-- Pura: sin servicios de Roblox (el jugador es cualquier clave).

export type Turno = {
    jugador: any,
    tren: number,
    linea: string,
    destino: string, -- estación donde termina el turno
    inicio: number,
    modelo: string,
}

local Turnos = {}
Turnos.__index = Turnos

-- Intenciones que solo puede mandar el conductor del tren.
Turnos.INTENCIONES = {
    manipulador = true,
    arillo = true,
    llaveC = true,
    puertas = true,
    vg = true,
    pantografo = true,
    radio = true,
    bocina = true,
    asistencias = true,
    estacionamiento = true, -- Fase 09B
}

function Turnos.nuevo()
    return setmetatable({
        porJugador = {} :: { [any]: Turno },
        porTren = {} :: { [number]: Turno },
        rechazos = 0,
    }, Turnos)
end

function Turnos.asignar(
    self: any,
    jugador: any,
    tren: number,
    linea: string,
    destino: string,
    inicio: number,
    modelo: string
): Turno?
    if self.porJugador[jugador] or self.porTren[tren] then
        return nil
    end
    local t: Turno = {
        jugador = jugador,
        tren = tren,
        linea = linea,
        destino = destino,
        inicio = inicio,
        modelo = modelo,
    }
    self.porJugador[jugador] = t
    self.porTren[tren] = t
    return t
end

function Turnos.liberar(self: any, jugador: any): Turno?
    local t = self.porJugador[jugador]
    if t then
        self.porJugador[jugador] = nil
        self.porTren[t.tren] = nil
    end
    return t
end

function Turnos.deJugador(self: any, jugador: any): Turno?
    return self.porJugador[jugador]
end

function Turnos.deTren(self: any, tren: number): Turno?
    return self.porTren[tren]
end

-- ¿Puede este jugador mandar esta intención? Las de conducción exigen turno.
function Turnos.validar(self: any, jugador: any, d: any): (boolean, string?)
    if type(d) ~= "table" or not Turnos.INTENCIONES[d.tipo] then
        return true, nil
    end
    if not self.porJugador[jugador] then
        self.rechazos += 1
        return false, "sin turno de conducción"
    end
    return true, nil
end

return Turnos
