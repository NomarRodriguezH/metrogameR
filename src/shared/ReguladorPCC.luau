--!strict
-- Regulador del PCC simulado (Fase 09 §3.7; conduccion-y-capacitacion.md §5). Lo lleva el
-- servidor:
-- - autoriza modos por tren (al tomar el turno del modo juego, CMC hasta la terminal de destino);
-- - impone y levanta el Despacho Bajo Orden (DBO, «No salida» en el VISUCAB);
-- - declara la marcha de seguridad por línea y tramo (gancho de la Fase 10): autoriza MAV;
-- - autoriza el VG para franquear una restricción;
-- - responde por radio a los mensajes predefinidos del conductor.
-- Los mensajes son claves de Textos.radio (fraseología del juego, no oficial) con sus datos.
-- Pura: sin servicios de Roblox.

export type Autorizacion = { modo: string, hasta: string? }
export type Mensaje = { clave: string, datos: { [string]: any } }

local ReguladorPCC = {}
ReguladorPCC.__index = ReguladorPCC

-- Mensajes del conductor al PCC (menú de radio).
ReguladorPCC.MENSAJES_CONDUCTOR = {
    enterado = true,
    solicitarSalida = true,
    solicitarCMC = true,
    solicitarPA = true,
    solicitarMAV = true,
    informe = true,
    rechazarOrden = true, -- Fase 09B: rechazar una orden que viola el procedimiento
}

function ReguladorPCC.nuevo()
    return setmetatable({
        autorizaciones = {} :: { [number]: { [string]: Autorizacion } },
        dbos = {} :: { [number]: boolean },
        vg = {} :: { [number]: boolean },
        marchas = {} :: { [string]: { [string]: boolean } }, -- línea → tramo → activa
        bandeja = {} :: { [number]: { Mensaje } },
        lineaDe = {} :: { [number]: string },
    }, ReguladorPCC)
end

function ReguladorPCC._enviar(self: any, tren: number, clave: string, datos: { [string]: any }?)
    local b = self.bandeja[tren]
    if not b then
        b = {}
        self.bandeja[tren] = b
    end
    local d: { [string]: any } = datos or {}
    d.tren = d.tren or string.format("%02d", tren)
    table.insert(b, { clave = clave, datos = d })
end

-- Alta del tren en la línea (para la marcha de seguridad) al empezar un turno.
function ReguladorPCC.registrar(self: any, tren: number, linea: string)
    self.lineaDe[tren] = linea
    self.autorizaciones[tren] = { PA = { modo = "PA" } }
end

function ReguladorPCC.baja(self: any, tren: number)
    self.lineaDe[tren] = nil
    self.autorizaciones[tren] = nil
    self.dbos[tren] = nil
    self.vg[tren] = nil
    self.bandeja[tren] = nil
end

function ReguladorPCC.autorizar(self: any, tren: number, modo: string, hasta: string?)
    local a = self.autorizaciones[tren] or {}
    a[modo] = { modo = modo, hasta = hasta }
    self.autorizaciones[tren] = a
    self:_enviar(tren, "autorizacion", { modo = modo, estacion = hasta or "" })
end

function ReguladorPCC.autorizado(self: any, tren: number, modo: string): boolean
    local a = self.autorizaciones[tren]
    if a and a[modo] then
        return true
    end
    if modo == "MAV" then
        return self:enMarchaSeguridad(self.lineaDe[tren] or "")
    end
    return false
end

function ReguladorPCC.dbo(self: any, tren: number, activo: boolean)
    if (self.dbos[tren] == true) == activo then
        return
    end
    self.dbos[tren] = if activo then true else nil
    self:_enviar(tren, if activo then "noSalida" else "salidaAutorizada")
end

function ReguladorPCC.enDBO(self: any, tren: number): boolean
    return self.dbos[tren] == true
end

function ReguladorPCC.autorizarVG(self: any, tren: number)
    self.vg[tren] = true
    self:_enviar(tren, "autorizacionVG")
end

-- Consume la autorización de VG; devuelve si la había.
function ReguladorPCC.usarVG(self: any, tren: number): boolean
    local habia = self.vg[tren] == true
    self.vg[tren] = nil
    return habia
end

function ReguladorPCC.marchaSeguridad(self: any, linea: string, tramo: string, activa: boolean)
    local m = self.marchas[linea] or {}
    m[tramo] = if activa then true else nil
    self.marchas[linea] = m
    for tren, l in self.lineaDe do
        if l == linea then
            self:_enviar(tren, if activa then "marchaSeguridad" else "finMarchaSeguridad")
        end
    end
end

function ReguladorPCC.enMarchaSeguridad(self: any, linea: string): boolean
    local m = self.marchas[linea]
    return m ~= nil and next(m) ~= nil
end

-- Mensaje del conductor: el PCC simulado responde.
function ReguladorPCC.radio(self: any, tren: number, mensaje: string, destino: string?)
    if mensaje == "solicitarSalida" then
        self:_enviar(tren, if self:enDBO(tren) then "esperarSalida" else "salidaAutorizada")
    elseif mensaje == "solicitarCMC" or mensaje == "solicitarPA" then
        self:autorizar(tren, if mensaje == "solicitarCMC" then "CMC" else "PA", destino)
    elseif mensaje == "solicitarMAV" then
        if self:enMarchaSeguridad(self.lineaDe[tren] or "") then
            self:autorizar(tren, "MAV", destino)
        else
            self:_enviar(tren, "modoNegado", { modo = "MAV" })
        end
    elseif mensaje == "informe" then
        self:_enviar(tren, "enterado")
    end
end

-- Mensajes pendientes del tren (los vacía).
function ReguladorPCC.tomarMensajes(self: any, tren: number): { Mensaje }
    local b = self.bandeja[tren] or {}
    self.bandeja[tren] = nil
    return b
end

return ReguladorPCC
