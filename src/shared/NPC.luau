--!strict
-- Simulación lógica de NPC pasajeros (Fase 08 §3.2, §3.4–3.6). Cada NPC es un dato, sin modelo:
-- { id, estacion, destino, estado, sentido, tren, coche, puerta, lugar, t }.
-- Estados: entrando → esperando → abordando → aBordo → bajando → saliendo.
-- - Densidad por estación y franja (DensidadNPCPorEstacion) con TopeNPCPorEstacion y TopeGlobalNPC.
-- - Abordaje con las puertas abiertas: primero bajan todos los que llegan, luego suben los que
--   esperan en esa dirección, una persona por puerta cada TiempoAbordajePorNPCSegundos, en paralelo
--   entre puertas. Con ocupación ≥ CapacidadTrenNPC nadie sube; quien está en la puerta espera como
--   máximo TiempoMaxBloqueoPuertaSegundos y vuelve al andén.
-- - Los trenes que salen del portal traen gente que baja en la rebanada; quien va «fuera» sale
--   por el portal. En Pantitlán, quien transborda camina el pasillo (cuenta para la saturación).
-- Determinista (generador propio con semilla). Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Npc = {
    id: number,
    estacion: string,
    destino: string, -- estación de la rebanada, "fuera" o "pasillo"
    estado: string,
    sentido: string, -- "ida" | "vuelta"
    linea: string,
    tren: number,
    coche: number,
    puerta: number,
    lugar: number,
    t: number,
    puertaDesde: number?, -- t en que llegó a la puerta (para el bloqueo)
}

local NPC = {}
NPC.__index = NPC

NPC.ESTADOS = { "entrando", "esperando", "abordando", "aBordo", "bajando", "saliendo" }
NPC.ESTACIONES = { "LA-01", "LA-02", "LA-03", "L9-01" }

local ORDEN_A = { ["LA-01"] = 1, ["LA-02"] = 2, ["LA-03"] = 3 }
local DURACION = { entrando = 10, bajando = 2, saliendo = 12, pasillo = 40 }

-- Sentido de salida de un tren detenido: en las terminales sale de ida.
local function sentidoTren(grafo: any, tren: any): string
    local p = tren.paradaActual
    if p and p.terminal then
        return "ida"
    end
    local nombre = grafo.aristas[tren.est.arista].nombre
    if nombre == "A-ida" or nombre == "A-sale2" or nombre == "9-ida" then
        return "ida"
    end
    return "vuelta"
end

function NPC.nuevo(motor: any, semilla: number?)
    return setmetatable({
        motor = motor,
        npc = {} :: { [number]: Npc },
        siguienteId = 1,
        semilla = semilla or 12345,
        cambios = {} :: { [number]: boolean },
        retirados = {} :: { [number]: boolean },
        puertas = {} :: { [number]: { [number]: number } }, -- tren → puerta → libre desde t
        bloqueoMax = 0,
        trenLleno = {} :: { [number]: boolean },
        abordajesDetenidos = 0,
        subieron = 0,
        creados = 0,
        salieron = 0,
    }, NPC)
end

function NPC._azar(self: any): number
    self.semilla = (self.semilla * 1103515245 + 12345) % 2147483648
    return self.semilla / 2147483648
end

function NPC.cuantos(self: any, filtro: ((Npc) -> boolean)?): number
    local n = 0
    for _, x in self.npc do
        if not filtro or filtro(x) then
            n += 1
        end
    end
    return n
end

local function franjaDensidad(franja: string): string
    if franja == "pico_manana" or franja == "pico_tarde" then
        return "pico"
    elseif franja == "noche" or franja == "cierre" then
        return "noche"
    end
    return "valle"
end

function NPC.densidad(franja: string): number
    return Config.v.DensidadNPCPorEstacion[franjaDensidad(franja)] or 0
end

function NPC._cambiar(self: any, n: Npc, estado: string, t: number)
    n.estado = estado
    n.t = t
    self.cambios[n.id] = true
end

function NPC._crear(
    self: any,
    estacion: string,
    destino: string,
    sentido: string,
    linea: string,
    t: number
): Npc
    local n: Npc = {
        id = self.siguienteId,
        estacion = estacion,
        destino = destino,
        estado = "entrando",
        sentido = sentido,
        linea = linea,
        tren = 0,
        coche = 0,
        puerta = 0,
        lugar = math.floor(self:_azar() * 200),
        t = t,
        puertaDesde = nil,
    }
    self.siguienteId = (self.siguienteId % 65000) + 1
    self.npc[n.id] = n
    self.cambios[n.id] = true
    self.creados += 1
    return n
end

function NPC._retirar(self: any, n: Npc)
    self.npc[n.id] = nil
    self.cambios[n.id] = nil
    self.retirados[n.id] = true
    self.salieron += 1
end

-- Destino de alguien que espera en una estación y sentido.
function NPC._destino(self: any, estacion: string, sentido: string): string
    if estacion == "L9-01" then
        return "fuera"
    end
    local opciones = {}
    for id, o in ORDEN_A do
        if
            (sentido == "ida" and o > ORDEN_A[estacion]) or (sentido == "vuelta" and o < ORDEN_A[estacion])
        then
            table.insert(opciones, id)
        end
    end
    if sentido == "ida" then
        table.insert(opciones, "fuera")
    end
    if #opciones == 0 then
        return "fuera"
    end
    return opciones[math.floor(self:_azar() * #opciones) + 1]
end

-- Generación por estación, sentido y franja.
function NPC._generar(self: any, t: number, franja: string)
    local objetivo = NPC.densidad(franja)
    local global = self:cuantos()
    for _, est in NPC.ESTACIONES do
        local sentidos = if est == "LA-01" or est == "L9-01" then { "ida" } else { "ida", "vuelta" }
        local enEstacion = self:cuantos(function(x)
            return x.estacion == est and x.tren == 0
        end)
        for _, sentido in sentidos do
            local espera = self:cuantos(function(x)
                return x.estacion == est
                    and x.sentido == sentido
                    and (x.estado == "entrando" or x.estado == "esperando")
            end)
            local meta = math.ceil(objetivo / #sentidos)
            if
                espera < meta
                and global < Config.v.TopeGlobalNPC
                and enEstacion < Config.v.TopeNPCPorEstacion
                and self:_azar() < 0.5
            then
                local linea = if est == "L9-01" then "9" else "A"
                self:_crear(est, self:_destino(est, sentido), sentido, linea, t)
                global += 1
                enEstacion += 1
            end
        end
    end
end

-- Puertas por lado abierto del tren (4 por carro).
local function puertasDe(tren: any): number
    local lados = (if tren.puertas.izquierda then 1 else 0) + (if tren.puertas.derecha then 1 else 0)
    return Config.v.CantidadCochesTren * 4 * math.max(lados, 1)
end

-- Ocupación de un tren: NPC a bordo más jugadores a bordo.
function NPC.ocupacion(self: any, idTren: number, jugadores: number?): number
    return self:cuantos(function(x)
        return x.tren == idTren and (x.estado == "aBordo" or x.estado == "abordando")
    end) + (jugadores or 0)
end

-- Paso de la simulación. jugadores: [idTren] = jugadores a bordo.
function NPC.paso(self: any, dt: number, t: number, franja: string, jugadores: { [number]: number }?)
    local g = self.motor.grafo
    local capacidad = Config.v.CapacidadTrenNPC
    local por = Config.v.TiempoAbordajePorNPCSegundos
    -- Transiciones por tiempo.
    for _, n in self.npc do
        if n.estado == "entrando" and t - n.t >= DURACION.entrando then
            self:_cambiar(n, "esperando", t)
        elseif n.estado == "bajando" and t - n.t >= DURACION.bajando then
            local pasillo = n.destino == "pasillo"
            self:_cambiar(n, "saliendo", t)
            n.lugar = if pasillo then 1 else 0
        elseif
            n.estado == "saliendo"
            and t - n.t >= (if n.lugar == 1 then DURACION.pasillo else DURACION.saliendo)
        then
            self:_retirar(n)
        end
    end
    self:_generar(t, franja)

    for _, tren in self.motor.trenes do
        local id = tren.id
        tren.ocupacion = self:ocupacion(id, jugadores and jugadores[id])
        -- Portal: salen los que iban «fuera»; al reaparecer el tren trae gente.
        if tren.oculto then
            for _, n in self.npc do
                if n.tren == id and n.destino == "fuera" then
                    self:_retirar(n)
                end
            end
            self.puertas[id] = nil
            continue
        end
        local p = tren.paradaActual
        local pu = tren.puertas
        local abiertas = tren.fase == "parada"
            and p ~= nil
            and (pu.fase == "abiertas" or (pu.fase == "abriendo" and pu.apertura > 0.5))
        if not abiertas then
            self.puertas[id] = nil
            self.trenLleno[id] = nil
            -- Quien estaba abordando cuando cerraron vuelve al andén.
            for _, n in self.npc do
                if n.tren == id and n.estado == "abordando" then
                    n.tren, n.coche, n.puerta, n.puertaDesde = 0, 0, 0, nil
                    self:_cambiar(n, "esperando", t)
                end
            end
            continue
        end
        local est = p.estacion
        local nPuertas = puertasDe(tren)
        local puertas = self.puertas[id]
        if not puertas then
            puertas = {}
            self.puertas[id] = puertas
        end
        local function puertaLibre(preferida: number): number?
            for k = 0, nPuertas - 1 do
                local d = ((preferida + k - 1) % nPuertas) + 1
                if (puertas[d] or 0) <= t then
                    return d
                end
            end
            return nil
        end
        -- 1. Bajan los que llegan (en terminales, todos).
        local bajan = false
        for _, n in self.npc do
            if
                n.tren == id
                and n.estado == "aBordo"
                and (n.destino == est or p.terminal or n.destino == "pasillo" and est == "LA-01")
            then
                bajan = true
                local d = puertaLibre(((n.coche - 1) * 4 + (n.lugar % 4)) + 1)
                if d then
                    puertas[d] = t + por
                    n.puerta = d
                    n.estacion = est
                    -- En Pantitlán, una parte transborda por el pasillo.
                    if (est == "LA-01" or est == "L9-01") and self:_azar() < 0.35 then
                        n.destino = "pasillo"
                    end
                    n.tren = 0
                    self:_cambiar(n, "bajando", t)
                end
            end
        end
        -- 2. Suben los que esperan en ese sentido, si hay lugar.
        if not bajan then
            local sentido = sentidoTren(g, tren)
            local linea = tren.linea
            for _, n in self.npc do
                if n.estacion == est and n.linea == linea and n.sentido == sentido then
                    if n.estado == "esperando" then
                        local d = puertaLibre((n.lugar % nPuertas) + 1)
                        if d then
                            puertas[d] = t + por
                            n.puerta = d
                            n.tren = id
                            n.coche = ((d - 1) // 4) % Config.v.CantidadCochesTren + 1
                            n.puertaDesde = t
                            self:_cambiar(n, "abordando", t)
                        end
                    elseif n.estado == "abordando" and n.tren == id then
                        local ocupados = self:ocupacion(id, jugadores and jugadores[id]) - 1
                        if ocupados < capacidad then
                            if t - n.t >= por then
                                n.puertaDesde = nil
                                self:_cambiar(n, "aBordo", t)
                                self.subieron += 1
                            end
                        else
                            -- Tren lleno: espera en la puerta hasta el máximo y vuelve al andén.
                            self.trenLleno[id] = true
                            local bloqueo = t - (n.puertaDesde :: number)
                            self.bloqueoMax = math.max(self.bloqueoMax, bloqueo)
                            if bloqueo >= Config.v.TiempoMaxBloqueoPuertaSegundos - 1e-6 then
                                self.abordajesDetenidos += 1
                                n.tren, n.coche, n.puerta, n.puertaDesde = 0, 0, 0, nil
                                self:_cambiar(n, "esperando", t)
                            end
                        end
                    end
                end
            end
        end
    end
    -- Ocupación al cierre del paso (la lee la Fase 07 y el aviso de tren lleno).
    for _, tren in self.motor.trenes do
        tren.ocupacion = self:ocupacion(tren.id, jugadores and jugadores[tren.id])
    end
    local _ = dt
end

-- Gente que trae un tren al salir del portal (con los destinos de su vuelta).
function NPC.alSalirDelPortal(self: any, idTren: number, franja: string, t: number)
    local tren = self.motor.trenes[idTren]
    local cantidad = math.floor(NPC.densidad(franja) * 1.5)
    local destinos = if tren.linea == "9" then { "L9-01" } else { "LA-03", "LA-02", "LA-01", "LA-01" }
    local hayLugar = Config.v.TopeGlobalNPC - self:cuantos()
    for i = 1, math.min(cantidad, hayLugar) do
        local destino = destinos[math.floor(self:_azar() * #destinos) + 1]
        local n = self:_crear("portal", destino, "vuelta", tren.linea, t)
        n.estado = "aBordo"
        n.tren = idTren
        n.coche = (i % Config.v.CantidadCochesTren) + 1
    end
end

-- Eventos del motor que afectan a los NPC (trenes que salen del portal con gente).
function NPC.eventos(self: any, eventos: { any }, franja: string, t: number)
    for _, e in eventos do
        if e.tipo == "portal" and e.fase == "sale" then
            self:alSalirDelPortal(e.tren, franja, t)
        end
    end
end

-- Densidad del pasillo de transbordo (0..1): quienes lo caminan sobre 20.
function NPC.densidadPasillo(self: any): number
    local n = self:cuantos(function(x)
        return x.estado == "saliendo" and x.lugar == 1
    end)
    return math.clamp(n / 20, 0, 1)
end

-- ===== Réplica compacta (§4) =====
-- Encabezado: t (f64), cantidad (u16). Por NPC 8 bytes: id (u16), estado (u8, 0 = retirado),
-- estación (u8), tren (u8), coche (u8), lugar o puerta (u8), banderas (u8: sentido, pasillo).

local INDICE_ESTADO = {}
for i, e in NPC.ESTADOS do
    INDICE_ESTADO[e] = i
end
local INDICE_ESTACION = { ["LA-01"] = 1, ["LA-02"] = 2, ["LA-03"] = 3, ["L9-01"] = 4, portal = 0 }

NPC.BYTES_ENCABEZADO = 10
NPC.BYTES_NPC = 8

function NPC.codificar(t: number, lista: { Npc }, retirados: { number }?): buffer
    local r = retirados or {}
    local b = buffer.create(NPC.BYTES_ENCABEZADO + (#lista + #r) * NPC.BYTES_NPC)
    buffer.writef64(b, 0, t)
    buffer.writeu16(b, 8, #lista + #r)
    local o = NPC.BYTES_ENCABEZADO
    for _, n in lista do
        buffer.writeu16(b, o, n.id)
        buffer.writeu8(b, o + 2, INDICE_ESTADO[n.estado])
        buffer.writeu8(b, o + 3, INDICE_ESTACION[n.estacion] or 0)
        buffer.writeu8(b, o + 4, n.tren)
        buffer.writeu8(b, o + 5, n.coche)
        buffer.writeu8(
            b,
            o + 6,
            if n.estado == "abordando" or n.estado == "bajando" then n.puerta else n.lugar % 256
        )
        buffer.writeu8(
            b,
            o + 7,
            (if n.sentido == "vuelta" then 1 else 0) + (if n.destino == "pasillo" then 2 else 0)
        )
        o += NPC.BYTES_NPC
    end
    for _, id in r do
        buffer.writeu16(b, o, id)
        buffer.writeu8(b, o + 2, 0)
        o += NPC.BYTES_NPC
    end
    return b
end

export type Registro = {
    id: number,
    estado: string?, -- nil si se retiró
    estacion: string?,
    tren: number,
    coche: number,
    lugar: number,
    vuelta: boolean,
    pasillo: boolean,
}

function NPC.decodificar(b: buffer): (number, { Registro })
    local t = buffer.readf64(b, 0)
    local n = buffer.readu16(b, 8)
    local estaciones = { "LA-01", "LA-02", "LA-03", "L9-01" }
    local lista = table.create(n)
    local o = NPC.BYTES_ENCABEZADO
    for i = 1, n do
        local e = buffer.readu8(b, o + 2)
        local banderas = buffer.readu8(b, o + 7)
        lista[i] = {
            id = buffer.readu16(b, o),
            estado = if e > 0 then NPC.ESTADOS[e] else nil,
            estacion = estaciones[buffer.readu8(b, o + 3)],
            tren = buffer.readu8(b, o + 4),
            coche = buffer.readu8(b, o + 5),
            lugar = buffer.readu8(b, o + 6),
            vuelta = bit32.band(banderas, 1) ~= 0,
            pasillo = bit32.band(banderas, 2) ~= 0,
        }
        o += NPC.BYTES_NPC
    end
    return t, lista
end

-- Cambios desde la última llamada (y retirados), y los limpia.
function NPC.tomarCambios(self: any): ({ Npc }, { number })
    local lista, retirados = {}, {}
    for id in self.cambios do
        local n = self.npc[id]
        if n then
            table.insert(lista, n)
        end
    end
    for id in self.retirados do
        table.insert(retirados, id)
    end
    self.cambios, self.retirados = {}, {}
    return lista, retirados
end

return NPC
