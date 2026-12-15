--!strict
-- Cabina del conductor (Fase 09 §3.5–3.9): junta manipulador, arillo de hombre muerto, llave C,
-- pantógrafo, VG, SACEM y puertas, y da el mando que el motor aplica al tren.
-- - Manipulador de 13 posiciones (−7 FU … +5 T5). Al soltar el arillo en tracción vuelve al
--   frenado equivalente (T4 → F4, ficha del FM-86).
-- - Arillo: con el tren en marcha o pidiendo tracción, soltarlo da alarma y, a los
--   ficha.hombreMuerto s (3, A), FU. Se puede desactivar en Asistencias (modo juego).
-- - Llave C: solo con el tren detenido; sin autorización del PCC es falta y, en SACEM, FU.
-- - Sin tracción con puertas abiertas, con el pantógrafo abajo o con DBO («No salida»).
-- - En PA el piloto automático conduce (mando nil); el conductor cierra puertas y da la partida.
-- Las faltas salen como eventos {tipo = "falta", falta = ...} para la calificación y el registro.
-- Pura: sin servicios de Roblox.

local FichaTren = require(script.Parent.FichaTren)
local PuertasConductor = require(script.Parent.PuertasConductor)
local SACEM = require(script.Parent.SACEM)

export type Opciones = { arillo: boolean, puertasAsistidas: boolean, guiaParada: boolean }

export type Estado = {
    ficha: FichaTren.Ficha,
    opciones: Opciones,
    posicion: number,
    arillo: boolean,
    sinArillo: number,
    alarmaHM: boolean,
    pantografo: boolean,
    sacem: SACEM.Estado,
    puertas: PuertasConductor.Estado,
    vg: boolean,
    inhibicion: string?, -- motivo por el que se corta la tracción pedida
    bocina: number,
    estacionamiento: boolean, -- freno de estacionamiento (Fase 09B)
}

export type Contexto = {
    vKmh: number,
    objetivoKmh: number,
    supervisionKmh: number?,
    limiteKmh: number,
    reduccion: boolean,
    curva: boolean,
    marchaSeguridad: boolean,
    dbo: boolean,
    autorizado: (modo: string) -> boolean,
    puertas: PuertasConductor.Contexto,
}

export type Evento = { tipo: string, [string]: any }

local Conductor = {}

local DETENIDO_KMH = 0.5

function Conductor.nuevo(ficha: FichaTren.Ficha, modo: string, opciones: Opciones): Estado
    return {
        ficha = ficha,
        opciones = table.clone(opciones),
        posicion = -6, -- F6: el tren se toma frenado
        arillo = false,
        sinArillo = 0,
        alarmaHM = false,
        pantografo = true,
        sacem = SACEM.nuevo(modo),
        puertas = PuertasConductor.nuevo(),
        vg = false,
        inhibicion = nil,
        bocina = 0,
        estacionamiento = false,
    }
end

local function falta(ev: { Evento }, nombre: string, datos: { [string]: any }?)
    local e: Evento = { tipo = "falta", falta = nombre }
    if datos then
        for k, x in datos do
            e[k] = x
        end
    end
    table.insert(ev, e)
end

local function fu(c: Estado, ev: { Evento }, causa: string)
    local e = SACEM.disparar(c.sacem, causa)
    if e then
        table.insert(ev, e)
        falta(ev, "fuConductor", { causa = causa })
    end
end

-- Intención del conductor (ya validada en forma por Red y en permiso por Turnos).
-- Devuelve (eventos, comando de puertas o nil).
function Conductor.intencion(c: Estado, d: any, ctx: Contexto): ({ Evento }, PuertasConductor.Comando?)
    local ev: { Evento } = {}
    local detenido = ctx.vKmh < DETENIDO_KMH
    if d.tipo == "manipulador" then
        c.posicion = math.clamp(math.floor(d.posicion + 0.5), -7, 5)
        table.insert(ev, { tipo = "manipulador", posicion = c.posicion })
    elseif d.tipo == "arillo" then
        c.arillo = d.activo == true
        if not c.arillo and c.opciones.arillo and c.posicion > 0 then
            c.posicion = -math.min(c.posicion, 6) -- retorno al frenado equivalente
            table.insert(ev, { tipo = "manipulador", posicion = c.posicion })
        end
    elseif d.tipo == "llaveC" then
        if not detenido then
            table.insert(ev, { tipo = "rechazo", motivo = "modoEnMarcha" })
        elseif d.modo ~= c.sacem.modo then
            local anterior = c.sacem.modo
            c.sacem.modo = d.modo
            table.insert(ev, { tipo = "modo", modo = d.modo, anterior = anterior })
            if not ctx.autorizado(d.modo) then
                falta(ev, "modoSinAutorizacion", { modo = d.modo })
                fu(c, ev, "modo")
            end
        end
    elseif d.tipo == "pantografo" then
        if c.pantografo and not d.arriba and not detenido then
            falta(ev, "pantografoEnMarcha")
        end
        c.pantografo = d.arriba == true
        table.insert(ev, { tipo = "pantografo", arriba = c.pantografo })
    elseif d.tipo == "vg" then
        if c.sacem.modo ~= "CMC" then
            table.insert(ev, { tipo = "rechazo", motivo = "vgFueraDeCMC" })
        else
            c.vg = true
            table.insert(ev, { tipo = "vg" })
        end
    elseif d.tipo == "estacionamiento" then
        if d.activo and not detenido then
            table.insert(ev, { tipo = "rechazo", motivo = "estacionamientoEnMarcha" })
        else
            c.estacionamiento = d.activo == true
            table.insert(ev, { tipo = "estacionamiento", activo = c.estacionamiento })
        end
    elseif d.tipo == "bocina" then
        c.bocina = 1
        table.insert(ev, { tipo = "bocina" })
    elseif d.tipo == "puertas" then
        local accion = d.accion
        if accion == "secuencia" and not c.opciones.puertasAsistidas then
            table.insert(ev, { tipo = "rechazo", motivo = "sinAsistencia" })
            return ev, nil
        end
        if accion == "secuencia" then
            accion = "asistida"
        end
        if (accion == "cerrar" or accion == "anuncio") and ctx.dbo then
            falta(ev, "salidaSinAutorizacion", { accion = accion })
        end
        local e2, cmd = PuertasConductor.accion(c.puertas, accion, d.lado, ctx.puertas)
        for _, x in e2 do
            table.insert(ev, x)
        end
        return ev, cmd
    end
    return ev, nil
end

-- Un paso de la cabina. Devuelve (mando en [−1, 1] o nil en PA, emergencia, eventos, comando de
-- puertas o nil).
function Conductor.paso(
    c: Estado,
    dt: number,
    ctx: Contexto
): (number?, boolean, { Evento }, PuertasConductor.Comando?)
    local ev: { Evento } = {}
    local detenido = ctx.vKmh < DETENIDO_KMH
    c.bocina = math.max(0, c.bocina - dt)

    -- Hombre muerto.
    local requiere = c.opciones.arillo and (not detenido or c.posicion > 0)
    if requiere and not c.arillo then
        if not c.alarmaHM then
            c.alarmaHM = true
            if c.sacem.modo == "PA" then
                falta(ev, "ausenciaHMenPA")
            end
            table.insert(ev, { tipo = "alarmaHombreMuerto", activa = true })
        end
        c.sinArillo += dt
        if c.sinArillo >= c.ficha.hombreMuerto - 1e-9 then
            fu(c, ev, "hombreMuerto")
        end
    else
        if c.alarmaHM then
            c.alarmaHM = false
            table.insert(ev, { tipo = "alarmaHombreMuerto", activa = false })
        end
        c.sinArillo = 0
    end

    -- SACEM.
    local nombre = FichaTren.nombrePosicion(c.posicion)
    local eventosSacem = SACEM.paso(c.sacem, dt, {
        vKmh = ctx.vKmh,
        objetivoKmh = ctx.objetivoKmh,
        supervisionKmh = ctx.supervisionKmh,
        limiteKmh = ctx.limiteKmh,
        reduccion = ctx.reduccion,
        curva = ctx.curva,
        marchaSeguridad = ctx.marchaSeguridad,
        detenido = detenido,
        manipuladorFU = nombre == "FU",
    })
    for _, e in eventosSacem do
        table.insert(ev, e)
        if e.tipo == "pitido" then
            falta(ev, "pitido")
        elseif e.tipo == "fu" then
            falta(ev, "fuConductor", { causa = e.causa })
        elseif e.tipo == "rearme" then
            c.sinArillo = 0
        end
    end

    -- Puertas.
    local e2, cmd = PuertasConductor.paso(c.puertas, dt, ctx.puertas)
    for _, x in e2 do
        table.insert(ev, x)
    end

    -- Mando.
    if c.sacem.fu then
        c.inhibicion = nil
        return -1, true, ev, cmd
    end
    local mando, emergencia = FichaTren.mandoDesdePosicion(c.ficha, c.posicion)
    local inhibicion: string? = nil
    if ctx.puertas.fase ~= "cerradas" then
        inhibicion = "puertas"
    elseif c.estacionamiento then
        inhibicion = "estacionamiento"
    elseif not c.pantografo then
        inhibicion = "pantografo"
    elseif ctx.dbo and detenido and not c.vg then
        inhibicion = "dbo"
    end
    if mando > 0 and inhibicion then
        if c.inhibicion ~= inhibicion then
            table.insert(ev, { tipo = "inhibicion", motivo = inhibicion })
            if inhibicion == "puertas" then
                falta(ev, "traccionConPuertas")
            elseif inhibicion == "dbo" then
                falta(ev, "salidaSinAutorizacion", { accion = "traccion" })
            end
        end
        mando = 0
        c.inhibicion = inhibicion
    else
        c.inhibicion = nil
    end
    if c.estacionamiento and not emergencia then
        return -1, false, ev, cmd -- el estacionamiento sostiene el tren
    end
    if c.sacem.modo == "PA" and not emergencia then
        if inhibicion == "puertas" or (inhibicion == "dbo") then
            return -1, false, ev, cmd
        end
        return nil, false, ev, cmd
    end
    return mando, emergencia, ev, cmd
end

return Conductor
