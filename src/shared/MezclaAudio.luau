--!strict
-- Mezcla de audio de la Fase 16 (§3.3–§3.5). Lógica pura: qué ambiente suena según dónde está el
-- jugador, cómo se mezclan las capas de rodadura con la velocidad, qué lluvia se oye, qué sonido se
-- corta al llegar al tope de simultáneos y cuánto baja el ambiente cuando habla la voz.
-- La usa Audio (cliente); se prueba con Lune. Puro: sin servicios de Roblox.

local Config = require(script.Parent.Config)

local MezclaAudio = {}

-- Prioridad por grupo: al llegar al tope se corta primero lo de menor prioridad (y lo más viejo).
MezclaAudio.PRIORIDAD = { voz = 4, efectos = 3, tren = 2, ambiente = 1 } :: { [string]: number }

-- Línea → rodadura y tracción (A férrea con FM-86; 9, 4, 7 y B neumáticas).
MezclaAudio.FERREAS = { A = true } :: { [string]: boolean }

export type Activo = { clave: string, grupo: string, inicio: number }

-- Ambiente de la zona. contexto: { aBordo, profundidadMetros (m bajo la calle, + = abajo),
-- alturaMetros (m sobre la calle), enEstacion, enTunel }.
function MezclaAudio.ambiente(contexto: {
    aBordo: boolean?,
    profundidadMetros: number?,
    alturaMetros: number?,
    enEstacion: boolean?,
    enTunel: boolean?,
}): string
    if contexto.aBordo then
        return "ambiente_interior_tren"
    end
    local prof = contexto.profundidadMetros or 0
    if prof > 3 then
        return if contexto.enTunel and not contexto.enEstacion
            then "ambiente_tunel"
            else "ambiente_subterranea"
    end
    if (contexto.alturaMetros or 0) > 4 then
        return "ambiente_elevada"
    end
    return "ambiente_superficie"
end

-- Volúmenes de las tres capas de rodadura (baja, media, alta) para v km/h: transiciones suaves
-- centradas en 15, 40 y 65 km/h; en reposo, silencio.
function MezclaAudio.rodadura(vKmh: number): { baja: number, media: number, alta: number }
    local function campana(v: number, centro: number, ancho: number): number
        return math.max(0, 1 - math.abs(v - centro) / ancho)
    end
    if vKmh < 1 then
        return { baja = 0, media = 0, alta = 0 }
    end
    local baja = if vKmh < 15 then vKmh / 15 else campana(vKmh, 15, 25)
    local media = campana(vKmh, 40, 25)
    local alta = if vKmh > 65 then 1 else campana(vKmh, 65, 25)
    return { baja = baja, media = media, alta = alta }
end

-- Claves de rodadura, tracción y frenado de una línea.
-- Sonidos de un tren por línea y, si se conoce, por modelo (ficha en datos/trenes). Los trenes de
-- servicio de la Línea A no dicen su modelo al cliente: suenan a FM-86; el tren que conduce el
-- jugador usa el modelo de su cabina (FM-86 o FE-07).
function MezclaAudio.sonidosTren(
    linea: string,
    modelo: string?
): {
    rodadura: string,
    traccion: string,
    arranque: string?,
    frenado: string,
    emergencia: string,
    avisoCierre: string,
}
    local ferrea = MezclaAudio.FERREAS[linea] == true
    local m = if modelo then string.lower(modelo) else nil
    local fe07 = ferrea and m == "fe-07"
    return {
        rodadura = if ferrea then "rodadura_ferrea" else "rodadura_neumatica",
        traccion = if fe07 then "traccion_fe07" elseif ferrea then "traccion_fm86" else "traccion_neumatico",
        arranque = if fe07 then "traccion_fe07_arranque" else nil,
        frenado = if ferrea then "frenado_ferreo" else "frenado_neumatico",
        emergencia = if ferrea then "frenado_emergencia_ferreo" else "frenado_emergencia_neumatico",
        avisoCierre = if fe07
            then "aviso_cierre_fe07"
            elseif ferrea then "aviso_cierre_fm86"
            else "aviso_cierre_neumatico",
    }
end

-- Lluvia según la intensidad (0–1, fase del evento) y dónde está el jugador.
function MezclaAudio.lluvia(
    intensidad: number,
    bajoTecho: boolean,
    aBordo: boolean,
    profundidadMetros: number
): (string?, number)
    if intensidad <= 0.01 or profundidadMetros > 3 then
        return nil, 0 -- bajo tierra no se oye
    end
    local clave = if aBordo then "lluvia_tren" elseif bajoTecho then "lluvia_techo" else "lluvia_intemperie"
    return clave, math.clamp(intensidad, 0, 1)
end

-- Factor de volumen de un grupo mientras habla la voz (ducking).
function MezclaAudio.ducking(grupo: string, hablando: boolean): number
    if not hablando then
        return 1
    end
    if grupo == "ambiente" then
        return Config.v.DuckingAmbienteVoz
    elseif grupo == "tren" then
        return Config.v.DuckingTrenVoz
    end
    return 1
end

-- ¿Se puede reproducir un sonido nuevo? Si ya hay MaxSonidosSimultaneos, devuelve el índice del
-- activo a cortar (el de menor prioridad, el más viejo) si es de prioridad menor o igual que el
-- nuevo; si todos valen más, el nuevo no suena (devuelve false).
function MezclaAudio.admitir(activos: { Activo }, grupoNuevo: string): (boolean, number?)
    local tope = Config.v.MaxSonidosSimultaneos
    if #activos < tope then
        return true, nil
    end
    local pNuevo = MezclaAudio.PRIORIDAD[grupoNuevo] or 0
    local peor, iPeor = math.huge, nil
    for i, a in activos do
        local p = MezclaAudio.PRIORIDAD[a.grupo] or 0
        local clave = p * 1e9 + a.inicio
        if clave < peor then
            peor, iPeor = clave, i
        end
    end
    if iPeor and (MezclaAudio.PRIORIDAD[activos[iPeor].grupo] or 0) <= pNuevo then
        return true, iPeor
    end
    return false, nil
end

-- Volumen del murmullo según cuánta gente hay en el andén (NPC cerca).
function MezclaAudio.murmullo(personas: number): number
    return math.clamp(personas / 40, 0, 1)
end

return MezclaAudio
