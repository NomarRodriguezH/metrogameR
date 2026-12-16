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
    -- Fase 09: conductor jugador.
    conducido: boolean, -- las puertas y la partida las decide el conductor
    objetivo: number, -- studs/s: curva de velocidad de la vía (la del VISUCAB)
    mandoPiloto: number, -- lo que haría el piloto (guía de conducción)
    supervision: number, -- studs/s: curva de supervisión de SACEM (frenado de servicio completo)
    limiteActual: number, -- studs/s
    reduccion: boolean, -- el objetivo está por debajo del límite actual (baja adelante)
    radio: number?, -- m reales de la curva en la cabeza
    ocupacion: number?, -- NPC y jugadores a bordo (Fase 08)
    -- Fase 09B: estado del tren en un escenario de capacitación.
    restricciones: { Restriccion }, -- alto (fin de autoridad) o zona de velocidad, solo para este tren
    lluvia: boolean, -- lluvia sobre este tren (además de la global)
    sinTension: boolean, -- catenaria sin tensión: sin tracción ni freno eléctrico
    pausado: boolean, -- el instructor pausó el escenario
    zonaObjeto: string?, -- Fase 10: objeto en cuya zona entró (una vez por objeto)
}

-- Restricción temporal de un tren (Fase 09B): «alto» corta la autoridad en s0 (la ve SACEM);
-- «velocidad» limita a v entre s0 y s1. Posiciones de la cabeza, en studs de la arista.
export type Restriccion = { id: string, clase: string, arista: number, s0: number, s1: number, v: number }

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
        objetos = nil :: { [string]: Restriccion }?, -- Fase 10: objetos en la vía (eventos)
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
        conducido = false,
        objetivo = 0,
        mandoPiloto = 0,
        supervision = 0,
        limiteActual = 0,
        reduccion = false,
        radio = nil,
        ocupacion = nil,
        restricciones = {},
        lluvia = false,
        sinTension = false,
        pausado = false,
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

-- Fase 09: el tren pasa a manos de un conductor (puertas y partida) o vuelve al servicio. El
-- estado cinemático no se toca: el relevo conserva posición y velocidad en el mismo paso.
function MotorTrenes.conducir(self: any, id: number, activo: boolean)
    local tren = self.trenes[id]
    tren.conducido = activo
    if not activo then
        tren.mandoExterno = nil
        if tren.fase == "parada" and tren.puertas.fase == "abiertas" and tren.espera <= 0 then
            tren.espera = Config.v.TiempoPuertasAbiertasMinSegundos
        end
    end
end

-- Parada de la arista a la que apunta el tren y distancia con signo (studs, + pasada) del centro
-- al punto normal de paro. nil si no hay parada en la arista actual.
function MotorTrenes.paradaCercana(self: any, id: number): (any?, number?)
    local tren = self.trenes[id]
    if tren.fase == "parada" then
        local p = tren.paradaActual
        return p, p and (tren.est.s - p.s)
    end
    local a = self.grafo.aristas[tren.est.arista]
    local p = a.paradas[tren.parada]
    if not p then
        return nil, nil
    end
    return p, tren.est.s - p.s
end

-- El conductor abre las puertas del lado dado. Exige el tren detenido y alineado con la parada
-- dentro de ToleranciaAperturaPuertasM. Devuelve (abrió, parada, error en studs).
function MotorTrenes.abrirConductor(
    self: any,
    id: number,
    izquierda: boolean,
    derecha: boolean
): (boolean, any?, number?)
    local tren = self.trenes[id]
    if tren.fase ~= "marcha" or tren.est.v > 0.05 then
        return false, nil, nil
    end
    local p, err = self:paradaCercana(id)
    local tol = Config.v.ToleranciaAperturaPuertasM / Config.v.MetrosPorStud
    if not p or math.abs(err :: number) > tol then
        return false, p, err
    end
    if (izquierda and not p.izquierda) or (derecha and not p.derecha) then
        return false, p, err -- lado contrario al andén: no abre (H-18)
    end
    tren.est.v = 0
    tren.fase = "parada"
    tren.paradaActual = p
    tren.puertas.izquierda, tren.puertas.derecha = izquierda, derecha
    tren.puertas.fase = "abriendo"
    tren.puertas.espera = Config.v.TiempoAperturaPuertasSegundos
    tren.espera = if p.terminal
        then Config.v.TiempoManiobraTerminalSegundos
        else Config.v.TiempoPuertasAbiertasSegundos
    self.eventosPendientes = self.eventosPendientes or {}
    table.insert(
        self.eventosPendientes,
        { tipo = "llegada", tren = tren.id, estacion = p.estacion, error = err, conductor = true }
    )
    return true, p, err
end

-- V: anuncio de partida (aviso sonoro). Solo con las puertas abiertas.
function MotorTrenes.avisoConductor(self: any, id: number): boolean
    local tren = self.trenes[id]
    local pu = tren.puertas
    if tren.fase ~= "parada" or pu.fase ~= "abiertas" then
        return false
    end
    pu.fase = "aviso"
    pu.espera = Config.v.TiempoAvisoCierreSegundos
    self.eventosPendientes = self.eventosPendientes or {}
    table.insert(self.eventosPendientes, { tipo = "puertas", tren = tren.id, estado = "aviso" })
    return true
end

-- FD: cierre de puertas.
function MotorTrenes.cerrarConductor(self: any, id: number): boolean
    local tren = self.trenes[id]
    local pu = tren.puertas
    if tren.fase ~= "parada" or (pu.fase ~= "abiertas" and pu.fase ~= "aviso") then
        return false
    end
    pu.fase = "cerrando"
    return true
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
        -- Fase 10: un objeto en la vía es fin de autoridad para el automático (frena antes y
        -- espera); el conductor tiene que verlo.
        if self.objetos and not tren.conducido then
            for _, r in self.objetos do
                if r.arista == a.id and s >= r.s0 and (recorrido == 0 or s - MUESTRA < r.s0) then
                    local margen = Config.v.DistanciaSeguridadTrenesMetros / g.F / Config.v.MetrosPorStud
                    return math.max(recorrido - (s - r.s0) - margen, 0), limites, paradaObj, paradaDist
                end
            end
        end
        for _, r in tren.restricciones do
            if r.arista == a.id then
                if r.clase == "alto" and s >= r.s0 and (recorrido == 0 or s - MUESTRA < r.s0) then
                    return math.max(recorrido - (s - r.s0), 0), limites, paradaObj, paradaDist
                elseif r.clase == "velocidad" and s >= r.s0 and s <= r.s1 then
                    lim = math.min(lim, r.v)
                end
            end
        end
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
    -- Con conductor, las puertas abiertas esperan su V y el aviso espera su FD.
    local espera = tren.conducido
    local pu = tren.puertas
    if pu.fase == "abriendo" then
        pu.apertura = math.min(1, pu.apertura + dt / Config.v.TiempoAperturaPuertasSegundos)
        if pu.apertura >= 1 then
            pu.fase = "abiertas"
            table.insert(eventos, { tipo = "puertas", tren = tren.id, estado = "abiertas" })
        end
    elseif pu.fase == "abiertas" then
        tren.espera -= dt
        if tren.espera <= 0 and not espera then
            pu.fase = "aviso"
            pu.espera = Config.v.TiempoAvisoCierreSegundos
            table.insert(eventos, { tipo = "puertas", tren = tren.id, estado = "aviso" })
        end
    elseif pu.fase == "aviso" then
        pu.espera -= dt
        if pu.espera <= 0 and not espera then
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
            tren.objetivo = 0
            tren.supervision = 0
            tren.reduccion = false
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
    local limiteActual = self:_limiteEn(tren, tren.est.arista, tren.est.s)
    local entrada = {
        v = tren.est.v,
        aMando = tren.est.aMando,
        ficha = tren.ficha,
        limiteActual = limiteActual,
        limitesAdelante = limites,
        distanciaParada = paradaDist,
        distanciaLibre = libre,
    }
    local mando, objetivo = Piloto.mando(entrada)
    tren.objetivo = objetivo
    tren.supervision = if tren.conducido then Piloto.objetivo(entrada, tren.ficha.frenoServicio) else objetivo
    tren.mandoPiloto = mando
    tren.limiteActual = limiteActual
    tren.reduccion = objetivo < limiteActual - 0.5
    local emergencia = false
    if tren.mandoExterno then
        mando, emergencia = tren.mandoExterno.mando, tren.mandoExterno.emergencia
        -- Fase 10: entrar a la zona del objeto dispara la emergencia automática.
        if self.objetos and tren.est.v > 0 then
            local cabeza = tren.est.s + g.largoTren / 2
            for id, r in self.objetos do
                if r.arista == tren.est.arista and cabeza >= r.s0 and cabeza <= r.s1 + g.largoTren then
                    emergencia = true
                    if tren.zonaObjeto ~= id then
                        tren.zonaObjeto = id
                        table.insert(eventos, { tipo = "zonaObjeto", tren = tren.id, objeto = id })
                    end
                end
            end
        end
        -- Respaldo del motor: sin autoridad por delante (otro tren), frenado de urgencia.
        if libre and libre < 1 and tren.est.v > 0 then
            emergencia = true
        end
    end
    tren.detenidoEnSenal = libre ~= nil and libre < 1 and tren.est.v < 0.05
    local arista = tren.est.arista
    tren.radio = g:radio(arista, tren.est.s + g.largoTren / 2)
    tren.est = Cinematica.paso(tren.est, mando, dt, {
        ficha = tren.ficha,
        vmaxArista = limiteActual,
        pendiente = g:pendiente(arista, tren.est.s),
        lluvia = self.lluvia or tren.lluvia,
        descubierto = (self.lluvia or tren.lluvia) and g:descubierto(arista, tren.est.s),
        sinTraccion = tren.sinTension,
        sinTension = tren.sinTension,
        -- La carga solo cambia la masa del tren con conductor: el servicio automático sigue el
        -- perfil de Horario calculado a la carga de referencia (pantallas de la Fase 05).
        pasajeros = if tren.conducido and tren.ocupacion
            then tren.ocupacion / Config.v.CapacidadTrenNPC * tren.ficha.capacidad
            else nil,
        radio = tren.radio,
    }, emergencia)
    Cinematica.grabar(tren.registro, mando, emergencia)

    -- Llegada a la parada.
    local a = g.aristas[tren.est.arista]
    local tol = Config.v.ToleranciaParadaJuegoM / mps / 2
    if paradaObj and paradaDist and tren.est.v < 0.05 and not (tren.conducido and tren.mandoExterno) then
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
    -- Con conductor: una parada rebasada más allá de la tolerancia de apertura queda atrás.
    if tren.conducido then
        local p = a.paradas[tren.parada]
        if p and not p.terminal and tren.est.s - p.s > Config.v.ToleranciaAperturaPuertasM / mps then
            tren.parada += 1
            table.insert(eventos, { tipo = "rebasada", tren = tren.id, estacion = p.estacion })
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
            if tren.est.v > 0 then
                tren.est.v = 0 -- topera
                table.insert(eventos, { tipo = "topera", tren = tren.id })
            end
        end
    end
end

-- Un paso de simulación de todos los trenes. Devuelve los eventos del paso.
function MotorTrenes.paso(self: any, dt: number): { Evento }
    self.t += dt
    self:_ocupar()
    local eventos: { Evento } = self.eventosPendientes or {}
    self.eventosPendientes = nil
    for _, tren in self.trenes do
        if not tren.pausado then
            self:_pasoTren(tren, dt, eventos)
        end
    end
    return eventos
end

-- Límite (studs/s) en s de la arista para el tren: el de la vía y sus zonas de velocidad, medidas
-- desde la cabeza (Fase 09B).
function MotorTrenes._limiteEn(self: any, tren: Tren, arista: number, s: number): number
    local lim = self.grafo:limite(arista, s)
    local cabeza = s + self.grafo.largoTren / 2
    for _, r in tren.restricciones do
        if r.clase == "velocidad" and r.arista == arista and cabeza >= r.s0 and cabeza <= r.s1 then
            lim = math.min(lim, r.v)
        end
    end
    return lim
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
