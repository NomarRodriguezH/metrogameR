--!strict
-- Motor de trenes de la rebanada (Fase 04 §3.4–3.5, §3.7, §3.11–3.12): simulación 1D con autoridad
-- del servidor. Trenes sobre GrafoVia con Cinematica y Piloto, ciclo de puertas, cantones y
-- señales, portales de retorno (H-16) y maniobra en terminal con llegada alternada (H-19).
-- ServicioTrenes lo envuelve en Roblox; aquí no hay servicios, así que se prueba en Lune con
-- horas simuladas.

local Cinematica = require(script.Parent.Cinematica)
local Config = require(script.Parent.Config)
local FichaTren = require(script.Parent.FichaTren)
local Piloto = require(script.Parent.Piloto)

export type Puertas = {
    fase: string, -- "cerradas" | "abriendo" | "abiertas" | "aviso" | "cerrando"
    izquierda: boolean,
    derecha: boolean,
    apertura: number, -- 0 cerradas … 1 abiertas
    espera: number,
}

export type Tren = {
    id: number,
    linea: string,
    ficha: FichaTren.Ficha,
    est: Cinematica.Estado,
    fase: string, -- "marcha" | "parada" | "fuera"
    espera: number,
    parada: number, -- índice de la siguiente parada en la arista actual
    paradaActual: any?,
    puertas: Puertas,
    oculto: boolean,
    rama: string?,
    detenidoEnSenal: boolean,
    mandoExterno: { mando: number, emergencia: boolean }?,
    registro: Cinematica.Registro,
    distanciaLibre: number?,
}

export type Evento = { tipo: string, tren: number, [string]: any }

local MotorTrenes = {}
MotorTrenes.__index = MotorTrenes

local MUESTRA = 8 -- studs entre muestras al recorrer la ruta por delante

function MotorTrenes.nuevo(grafo: any, ficha: string?)
    return setmetatable({
        grafo = grafo,
        trenes = {} :: { Tren },
        modelo = ficha or "fm-86",
        t = 0,
        ultimaLlegada = {} :: { [string]: string },
        reservas = {} :: { [string]: number }, -- andén de terminal (arista de llegada) → tren
        controlador = nil :: any, -- Fase 05: ServicioAutomatico (esperaParada, esperaPortal)
        ocupacion = {} :: { [number]: number },
        lluvia = false,
    }, MotorTrenes)
end

-- Crea un tren detenido con su centro en s de la arista. Devuelve su id.
function MotorTrenes.crear(self: any, linea: string, aristaNombre: string, s: number): number
    local a = self.grafo:arista(aristaNombre)
    assert(a.linea == linea, "MotorTrenes: la arista " .. aristaNombre .. " no es de la línea " .. linea)
    local id = #self.trenes + 1
    assert(id <= 255, "MotorTrenes: demasiados trenes")
    local tren: Tren = {
        id = id,
        linea = linea,
        ficha = FichaTren.desde(self.modelo),
        est = Cinematica.nuevo(a.id, s),
        fase = "marcha",
        espera = 0,
        parada = 1,
        paradaActual = nil,
        puertas = { fase = "cerradas", izquierda = false, derecha = false, apertura = 0, espera = 0 },
        oculto = false,
        rama = nil,
        detenidoEnSenal = false,
        mandoExterno = nil,
        registro = { pasos = {} },
        distanciaLibre = nil,
    }
    -- Siguiente parada: la primera por delante del centro.
    tren.parada = self.grafo:paradaDesde(a, s)
    -- Si nace sobre una parada, empieza en ella con las puertas cerradas listas para abrir.
    local p = a.paradas[tren.parada]
    if p and math.abs(p.s - s) < 1 then
        tren.fase = "parada"
        tren.paradaActual = p
        tren.puertas.fase = "cerradas"
        tren.puertas.espera = 0
        tren.espera = 0
        tren.puertas.izquierda, tren.puertas.derecha = p.izquierda, p.derecha
        self:_abrir(tren, p)
    end
    table.insert(self.trenes, tren)
    return id
end

-- Mando del conductor (Fase 09): sustituye al piloto. nil devuelve el control al piloto.
function MotorTrenes.mandar(self: any, id: number, mando: number?, emergencia: boolean?)
    local tren = self.trenes[id]
    if mando == nil then
        tren.mandoExterno = nil
    else
        tren.mandoExterno = { mando = mando, emergencia = emergencia == true }
    end
end

function MotorTrenes._abrir(self: any, tren: Tren, p: any)
    tren.puertas.izquierda, tren.puertas.derecha = p.izquierda, p.derecha
    tren.puertas.fase = "abriendo"
    tren.puertas.espera = Config.v.TiempoAperturaPuertasSegundos
    local control = self.controlador
    if control and not tren.mandoExterno then
        -- Fase 05: el servicio automático decide la parada (horario y regularidad).
        tren.espera = control:esperaParada(tren, p, self.t)
    else
        tren.espera = if p.terminal
            then Config.v.TiempoManiobraTerminalSegundos
            else Config.v.TiempoPuertasAbiertasSegundos
    end
end

-- Crea un tren fuera de escena, en el portal de la arista (cochera del servicio, Fase 05).
function MotorTrenes.crearOculto(self: any, linea: string, aristaPortal: string): number
    local a = self.grafo:arista(aristaPortal)
    assert(a.fin == "portal", "MotorTrenes: " .. aristaPortal .. " no termina en portal")
    local id = self:crear(linea, aristaPortal, a.largo)
    local tren = self.trenes[id]
    tren.fase = "fuera"
    tren.oculto = true
    tren.parada = #a.paradas + 1
    tren.espera = if self.controlador
        then self.controlador:esperaPortal(tren, self.t)
        else Config.v.TiempoRecorridoFueraRebanadaSegundos
    return id
end

-- Siguiente arista al terminar la actual (o nil si es portal o terminal).
function MotorTrenes._siguiente(self: any, tren: Tren, a: any): any?
    local g = self.grafo
    if a.fin == "portal" or a.fin == "terminal" then
        return nil
    end
    if a.fin == "rama" then
        if not tren.rama then
            tren.rama = self:_elegirRama(tren, a)
        end
        if not tren.rama then
            return nil
        end
        return g:arista(tren.rama :: string)
    end
    return g:arista(a.fin)
end

-- Llegada alternada a la terminal: la vía contraria a la última llegada si su andén está libre
-- (sin reserva ni ocupante). El andén elegido queda reservado hasta que el tren sale. nil si no
-- hay andén libre: el tren espera antes del cruce.
function MotorTrenes._elegirRama(self: any, tren: Tren, a: any): string?
    local g = self.grafo
    local opciones = g.rama[a.nombre]
    local ultima = self.ultimaLlegada[a.linea]
    local orden = { opciones[1], opciones[2] }
    if ultima == opciones[1] then
        orden = { opciones[2], opciones[1] }
    end
    for _, nombre in orden do
        local reservado = self.reservas[nombre]
        local llegada = g:arista(nombre)
        local canton = g:cantonEn(llegada.id, llegada.largo)
        local ocupante = canton and self.ocupacion[canton]
        if (not reservado or reservado == tren.id) and (not ocupante or ocupante == tren.id) then
            self.reservas[nombre] = tren.id
            return nombre
        end
    end
    return nil
end

-- Recorre la ruta por delante desde la cabeza hasta `alcance` studs. Devuelve la distancia
-- libre hasta el primer cantón ocupado por otro tren (o nil) y los límites por delante.
function MotorTrenes._adelante(
    self: any,
    tren: Tren,
    alcance: number
): (number?, { { number } }, any?, number?)
    local g = self.grafo
    local medio = g.largoTren / 2
    local a = g.aristas[tren.est.arista]
    local s = tren.est.s + medio -- cabeza
    local recorrido = 0
    local limites = {}
    local ultimoLimite = nil
    local paradaDist, paradaObj = nil, nil
    -- Parada objetivo en la arista actual (distancia desde el centro).
    local p = a.paradas[tren.parada]
    if p then
        paradaDist, paradaObj = p.s - tren.est.s, p
    elseif a.fin == "terminal" then
        paradaDist = a.largo - tren.est.s
    end
    while recorrido <= alcance do
        while s > a.largo do
            local sig = self:_siguiente(tren, a)
            if not sig then
                if a.fin == "rama" then
                    -- Sin andén libre: autoridad hasta antes del cruce (la cabeza recorrió de
                    -- más el tramo final de la arista, que ya es la zona del cruce).
                    local margen = Config.v.DistanciaSeguridadTrenesMetros / g.F / Config.v.MetrosPorStud
                    return math.max(recorrido - (s - a.largo) - medio - margen, 0),
                        limites,
                        paradaObj,
                        paradaDist
                end
                return nil, limites, paradaObj, paradaDist
            end
            s = s - a.largo + g:entrada(a, sig)
            a = sig
            local ip = g:paradaDesde(a, s - medio)
            if not paradaDist and a.paradas[ip] then
                -- La cabeza recorrió `recorrido` y está en s; el centro llega a la parada cuando
                -- la cabeza esté en paradas[ip].s + medio.
                paradaDist = recorrido + a.paradas[ip].s + medio - s
                paradaObj = a.paradas[ip]
            end
        end
        local lim = g:limite(a.id, s)
        if lim ~= ultimoLimite then
            table.insert(limites, { recorrido, lim })
            ultimoLimite = lim
        end
        for _, id in g:cantonesEn(a.id, s) do
            local ocupante = self.ocupacion[id]
            if ocupante and ocupante ~= tren.id then
                local margen = Config.v.DistanciaSeguridadTrenesMetros / g.F / Config.v.MetrosPorStud
                return math.max(recorrido - MUESTRA - margen, 0), limites, paradaObj, paradaDist
            end
        end
        s += MUESTRA
        recorrido += MUESTRA
    end
    return nil, limites, paradaObj, paradaDist
end

function MotorTrenes._ocupar(self: any)
    local ocupacion = {}
    for _, tren in self.trenes do
        if not tren.oculto then
            for canton in self.grafo:ocupacion(tren.est.arista, tren.est.s) do
                ocupacion[canton] = ocupacion[canton] or tren.id
            end
        end
    end
    self.ocupacion = ocupacion
end

-- ¿Los cantones que ocuparía un tren en (arista, s) están libres de otros?
function MotorTrenes._libre(self: any, tren: Tren, arista: number, s: number): boolean
    for canton in self.grafo:ocupacion(arista, s) do
        local o = self.ocupacion[canton]
        if o and o ~= tren.id then
            return false
        end
    end
    return true
end

-- Puertas: abriendo → abiertas → aviso → cerrando → cerradas. Devuelve true al cerrar.
function MotorTrenes._puertas(_self: any, tren: Tren, dt: number, eventos: { Evento }): boolean
    local pu = tren.puertas
    if pu.fase == "abriendo" then
        pu.apertura = math.min(1, pu.apertura + dt / Config.v.TiempoAperturaPuertasSegundos)
        if pu.apertura >= 1 then
            pu.fase = "abiertas"
            table.insert(eventos, { tipo = "puertas", tren = tren.id, estado = "abiertas" })
        end
    elseif pu.fase == "abiertas" then
        tren.espera -= dt
        if tren.espera <= 0 then
            pu.fase = "aviso"
            pu.espera = Config.v.TiempoAvisoCierreSegundos
            table.insert(eventos, { tipo = "puertas", tren = tren.id, estado = "aviso" })
        end
    elseif pu.fase == "aviso" then
        pu.espera -= dt
        if pu.espera <= 0 then
            pu.fase = "cerrando"
        end
    elseif pu.fase == "cerrando" then
        pu.apertura = math.max(0, pu.apertura - dt / Config.v.TiempoCierrePuertasSegundos)
        if pu.apertura <= 0 then
            pu.fase = "cerradas"
            pu.izquierda, pu.derecha = false, false
            table.insert(eventos, { tipo = "puertas", tren = tren.id, estado = "cerradas" })
            return true
        end
    elseif pu.fase == "cerradas" then
        return true
    end
    return false
end

function MotorTrenes._pasoTren(self: any, tren: Tren, dt: number, eventos: { Evento })
    local g = self.grafo
    local mps = Config.v.MetrosPorStud
    if tren.fase == "fuera" then
        tren.espera -= dt
        if tren.espera <= 0 then
            local destino = g:arista(g.portales[g.aristas[tren.est.arista].nombre])
            if self:_libre(tren, destino.id, 0) then
                local e = Cinematica.nuevo(destino.id, 0)
                e.v = 0
                tren.est = e
                tren.oculto = false
                tren.fase = "marcha"
                tren.parada = 1
                tren.rama = nil
                table.insert(eventos, { tipo = "portal", tren = tren.id, fase = "sale" })
            end
        end
        return
    end
    if tren.fase == "parada" then
        if self:_puertas(tren, dt, eventos) then
            local p = tren.paradaActual
            local a = g.aristas[tren.est.arista]
            if p and p.terminal then
                -- Maniobra (H-19): sale en sentido contrario por la arista de salida.
                local salida = g:arista(g.terminales[a.nombre])
                self.ultimaLlegada[a.linea] = a.nombre
                if self.reservas[a.nombre] == tren.id then
                    self.reservas[a.nombre] = nil
                end
                tren.est = Cinematica.nuevo(salida.id, 0)
                tren.parada = 1
                tren.rama = nil
            else
                tren.parada += 1
            end
            if p then
                table.insert(eventos, { tipo = "salida", tren = tren.id, estacion = p.estacion })
            end
            tren.paradaActual = nil
            tren.fase = "marcha"
        end
        if tren.fase == "parada" then
            -- Detenido: el estado cinemático se mantiene (frenos aplicados).
            tren.est = Cinematica.paso(tren.est, -1, dt, {
                ficha = tren.ficha,
                vmaxArista = g:limite(tren.est.arista, tren.est.s),
            })
            Cinematica.grabar(tren.registro, -1, false)
            return
        end
    end

    -- Marcha.
    local alcance = Cinematica.distanciaFrenado(
        tren.ficha.vmax / mps,
        tren.ficha.frenoServicio * 0.8,
        tren.ficha.jerk
    ) + Config.v.LongitudCantonMetros / g.F / mps
    local libre, limites, paradaObj, paradaDist = self:_adelante(tren, alcance)
    tren.distanciaLibre = libre
    local mando, emergencia
    if tren.mandoExterno then
        mando, emergencia = tren.mandoExterno.mando, tren.mandoExterno.emergencia
    else
        mando = Piloto.mando({
            v = tren.est.v,
            aMando = tren.est.aMando,
            ficha = tren.ficha,
            limiteActual = g:limite(tren.est.arista, tren.est.s),
            limitesAdelante = limites,
            distanciaParada = paradaDist,
            distanciaLibre = libre,
        })
        emergencia = false
    end
    tren.detenidoEnSenal = libre ~= nil and libre < 1 and tren.est.v < 0.05
    local arista = tren.est.arista
    tren.est = Cinematica.paso(tren.est, mando, dt, {
        ficha = tren.ficha,
        vmaxArista = g:limite(arista, tren.est.s),
        pendiente = g:pendiente(arista, tren.est.s),
        lluvia = self.lluvia,
        descubierto = self.lluvia and g:descubierto(arista, tren.est.s),
    }, emergencia)
    Cinematica.grabar(tren.registro, mando, emergencia)

    -- Llegada a la parada.
    local a = g.aristas[tren.est.arista]
    local tol = Config.v.ToleranciaParadaJuegoM / mps / 2
    if paradaObj and paradaDist and tren.est.v < 0.05 then
        local p = a.paradas[tren.parada]
        if p and math.abs(p.s - tren.est.s) <= tol then
            tren.est.v = 0
            tren.fase = "parada"
            tren.paradaActual = p
            self:_abrir(tren, p)
            table.insert(
                eventos,
                { tipo = "llegada", tren = tren.id, estacion = p.estacion, error = tren.est.s - p.s }
            )
            return
        end
    end
    -- Fin de arista.
    if tren.est.s >= a.largo then
        if a.fin == "portal" then
            tren.fase = "fuera"
            tren.oculto = true
            tren.est.s = a.largo
            tren.est.v = 0
            tren.espera = if self.controlador and not tren.mandoExterno
                then self.controlador:esperaPortal(tren, self.t)
                else Config.v.TiempoRecorridoFueraRebanadaSegundos
            table.insert(eventos, { tipo = "portal", tren = tren.id, fase = "entra" })
        elseif a.fin ~= "terminal" then
            local sig = self:_siguiente(tren, a)
            if sig then
                local e = table.clone(tren.est)
                e.arista = sig.id
                e.s = tren.est.s - a.largo + g:entrada(a, sig)
                tren.est = e
                tren.parada = g:paradaDesde(sig, e.s)
                tren.rama = nil
            end
        else
            tren.est.s = a.largo
        end
    end
end

-- Un paso de simulación de todos los trenes. Devuelve los eventos del paso.
function MotorTrenes.paso(self: any, dt: number): { Evento }
    self.t += dt
    self:_ocupar()
    local eventos: { Evento } = {}
    for _, tren in self.trenes do
        self:_pasoTren(tren, dt, eventos)
    end
    return eventos
end

-- Segundos hasta que el tren sale de su parada (puertas incluidas) o reaparece del portal.
-- nil si va en marcha.
function MotorTrenes.restante(_self: any, id: number): number?
    local tren = _self.trenes[id]
    if tren.fase == "fuera" then
        return math.max(tren.espera, 0)
    end
    if tren.fase ~= "parada" then
        return nil
    end
    local pu = tren.puertas
    local cierre = Config.v.TiempoCierrePuertasSegundos
    if pu.fase == "abriendo" then
        return (1 - pu.apertura) * Config.v.TiempoAperturaPuertasSegundos
            + math.max(tren.espera, 0)
            + Config.v.TiempoAvisoCierreSegundos
            + cierre
    elseif pu.fase == "abiertas" then
        return math.max(tren.espera, 0) + Config.v.TiempoAvisoCierreSegundos + cierre
    elseif pu.fase == "aviso" then
        return math.max(pu.espera, 0) + cierre
    elseif pu.fase == "cerrando" then
        return pu.apertura * cierre
    end
    return 0
end

-- Siguiente estación del tren en su ruta (nil si lo siguiente es el portal).
function MotorTrenes.siguienteParada(self: any, id: number): string?
    local tren = self.trenes[id]
    local g = self.grafo
    local a = g.aristas[tren.est.arista]
    local p = a.paradas[tren.parada]
    if p then
        return p.estacion
    end
    for _ = 1, 3 do
        if a.fin == "portal" or a.fin == "terminal" then
            return nil
        end
        local nombre = if a.fin == "rama" then (tren.rama or g.rama[a.nombre][1]) else a.fin
        a = g:arista(nombre)
        if a.paradas[1] then
            return a.paradas[1].estacion
        end
    end
    return nil
end

-- d (studs sobre la Traza) del centro de un tren.
function MotorTrenes.d(self: any, id: number): number
    local tren = self.trenes[id]
    return self.grafo:d(tren.est.arista, tren.est.s)
end

-- Estado de las señales: una por cantón, en su entrada; rojo si está ocupado, amarillo si el
-- siguiente del mismo carril lo está, verde si no.
function MotorTrenes.senales(
    self: any
): { { canton: number, carril: string, d0: number, d1: number, estado: string } }
    local lista = {}
    local cantones = self.grafo.cantones
    for i, c in cantones do
        local estado = "verde"
        if self.ocupacion[c.id] then
            estado = "rojo"
        else
            local sig = cantones[i + 1]
            if sig and sig.carril == c.carril and self.ocupacion[sig.id] then
                estado = "amarillo"
            end
        end
        table.insert(lista, { canton = c.id, carril = c.carril, d0 = c.d0, d1 = c.d1, estado = estado })
    end
    return lista
end

return MotorTrenes
