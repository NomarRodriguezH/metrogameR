--!strict
-- Puertas con su secuencia real (Fase 09 §3.8; ficha del FM-86):
--   lado (T1 izquierda / T2 derecha) → OA, preparación, solo por debajo de 24 km/h (lámpara LOP)
--   → apertura automática: se habilita a 6 km/h o menos y abre al detenerse alineado con el andén
--   → abordaje → V, anuncio de partida con aviso sonoro → FD, cierre.
-- - Lado contrario al andén: no abre, se registra la falta y el HUD avisa (el servidor valida
--   contra el lado del andén de la parada, H-18).
-- - Asistencia (modo juego): una sola acción hace el paso correcto de la secuencia.
-- El estado físico (abriendo, abiertas, aviso, cerrando) lo lleva MotorTrenes; este módulo decide
-- y devuelve comandos para él. Pura: sin servicios de Roblox.

local Config = require(script.Parent.Config)

export type Estado = {
    lado: string?, -- "izquierda" | "derecha"
    preparada: boolean, -- OA dada (lámpara LOP)
    habilitada: boolean, -- velocidad de apertura alcanzada
    abrio: boolean,
    anuncio: boolean, -- V dada
    cierreAuto: number?, -- asistencia: s hasta el cierre automático tras el anuncio
    avisoLado: boolean, -- ya se registró el lado incorrecto en esta parada
    vioAbiertas: boolean, -- el motor ya movió las puertas tras la orden de abrir
}

export type Contexto = {
    vKmh: number,
    detenido: boolean,
    enAnden: boolean, -- alineado dentro de ToleranciaAperturaPuertasM con una parada
    andenIzquierda: boolean,
    andenDerecha: boolean,
    fase: string, -- fase física de MotorTrenes: cerradas, abriendo, abiertas, aviso, cerrando
    preparacionKmh: number,
    aperturaKmh: number,
}

export type Evento = { tipo: string, [string]: any }
export type Comando = { accion: string, izquierda: boolean?, derecha: boolean? }

local PuertasConductor = {}

function PuertasConductor.nuevo(): Estado
    return {
        lado = nil,
        preparada = false,
        habilitada = false,
        abrio = false,
        anuncio = false,
        cierreAuto = nil,
        avisoLado = false,
        vioAbiertas = false,
    }
end

local function ladoAnden(ctx: Contexto): string?
    if ctx.andenIzquierda and not ctx.andenDerecha then
        return "izquierda"
    elseif ctx.andenDerecha and not ctx.andenIzquierda then
        return "derecha"
    elseif ctx.andenIzquierda and ctx.andenDerecha then
        return "izquierda"
    end
    return nil
end

local function ladoCorrecto(lado: string?, ctx: Contexto): boolean
    return (lado == "izquierda" and ctx.andenIzquierda) or (lado == "derecha" and ctx.andenDerecha)
end

local function reiniciar(p: Estado)
    p.lado = nil
    p.preparada = false
    p.habilitada = false
    p.abrio = false
    p.anuncio = false
    p.cierreAuto = nil
    p.avisoLado = false
    p.vioAbiertas = false
end

-- Acción del conductor. Devuelve (eventos, comando para el motor o nil).
function PuertasConductor.accion(
    p: Estado,
    accion: string,
    lado: string?,
    ctx: Contexto
): ({ Evento }, Comando?)
    local ev: { Evento } = {}
    if accion == "lado" then
        if ctx.fase ~= "cerradas" or p.abrio then
            table.insert(ev, { tipo = "rechazo", motivo = "puertasNoCerradas" })
        elseif lado ~= "izquierda" and lado ~= "derecha" then
            table.insert(ev, { tipo = "rechazo", motivo = "ladoInvalido" })
        else
            p.lado = lado
            p.avisoLado = false
            table.insert(ev, { tipo = "lado", lado = lado })
        end
        return ev, nil
    elseif accion == "preparar" then
        if not p.lado then
            table.insert(ev, { tipo = "rechazo", motivo = "sinLado" })
        elseif ctx.vKmh >= ctx.preparacionKmh then
            table.insert(ev, { tipo = "falta", falta = "oaVelocidad", vKmh = ctx.vKmh })
        else
            p.preparada = true
            table.insert(ev, { tipo = "lop", encendida = true })
        end
        return ev, nil
    elseif accion == "anuncio" then
        if ctx.fase == "abiertas" then
            p.anuncio = true
            table.insert(ev, { tipo = "anuncio" })
            return ev, { accion = "aviso" }
        end
        table.insert(ev, { tipo = "rechazo", motivo = "puertasNoAbiertas" })
        return ev, nil
    elseif accion == "cerrar" then
        if ctx.fase == "abiertas" or ctx.fase == "aviso" then
            if not p.anuncio then
                table.insert(ev, { tipo = "falta", falta = "cierreSinAnuncio" })
            end
            p.cierreAuto = nil
            return ev, { accion = "cerrar" }
        end
        table.insert(ev, { tipo = "rechazo", motivo = "puertasNoAbiertas" })
        return ev, nil
    elseif accion == "asistida" then
        if ctx.fase == "cerradas" and not p.abrio then
            local correcto = ladoAnden(ctx)
            if not ctx.enAnden or not correcto then
                table.insert(ev, { tipo = "rechazo", motivo = "noAlineado" })
                return ev, nil
            end
            p.lado = correcto
            if ctx.vKmh < ctx.preparacionKmh then
                p.preparada = true
                table.insert(ev, { tipo = "lop", encendida = true })
            end
            return ev, nil
        elseif ctx.fase == "abiertas" then
            p.anuncio = true
            p.cierreAuto = Config.v.TiempoAvisoCierreSegundos
            table.insert(ev, { tipo = "anuncio" })
            return ev, { accion = "aviso" }
        elseif ctx.fase == "aviso" then
            p.cierreAuto = nil
            return ev, { accion = "cerrar" }
        end
        return ev, nil
    end
    table.insert(ev, { tipo = "rechazo", motivo = "accionDesconocida" })
    return ev, nil
end

-- Paso automático: habilitación a 6 km/h, apertura al detenerse alineado, cierre asistido y
-- reinicio al quedar cerradas. Devuelve (eventos, comando o nil).
function PuertasConductor.paso(p: Estado, dt: number, ctx: Contexto): ({ Evento }, Comando?)
    local ev: { Evento } = {}
    if p.preparada and not p.abrio and ctx.fase == "cerradas" then
        if ctx.vKmh <= ctx.aperturaKmh then
            p.habilitada = true
        end
        if p.habilitada and ctx.detenido and ctx.enAnden then
            if ladoCorrecto(p.lado, ctx) then
                p.abrio = true
                return ev,
                    {
                        accion = "abrir",
                        izquierda = p.lado == "izquierda",
                        derecha = p.lado == "derecha",
                    }
            elseif not p.avisoLado then
                p.avisoLado = true
                p.preparada = false
                table.insert(ev, { tipo = "falta", falta = "ladoIncorrecto", lado = p.lado })
                table.insert(ev, { tipo = "lop", encendida = false })
            end
        end
    end
    if p.cierreAuto then
        p.cierreAuto -= dt
        if p.cierreAuto <= 0 then
            p.cierreAuto = nil
            return ev, { accion = "cerrar" }
        end
    end
    if p.abrio and ctx.fase ~= "cerradas" then
        p.vioAbiertas = true
    end
    if p.abrio and p.vioAbiertas and ctx.fase == "cerradas" then
        reiniciar(p)
        table.insert(ev, { tipo = "lop", encendida = false })
        table.insert(ev, { tipo = "cerradas" })
    end
    return ev, nil
end

-- Lado correcto del andén (o nil si no hay andén), para la asistencia y el HUD.
PuertasConductor.ladoAnden = ladoAnden

return PuertasConductor
