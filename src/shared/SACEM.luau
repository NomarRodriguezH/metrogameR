--!strict
-- SACEM y su VISUCAB (Fase 09 §3.2 y §3.7; datos/control/sacem.json).
-- - Modos PA, CMC y MAV. En PA y CMC el objetivo es la curva de velocidad de la vía (límites,
--   punto de paro y fin de autoridad). El VISUCAB muestra la curva del piloto (0.8 × frenado de
--   servicio) y SACEM supervisa la de frenado de servicio completo, que queda por encima al frenar
--   (en crucero coinciden). En MAV solo se protege la sobrevelocidad: 35 km/h en recta
--   y 15 en curva (balizas SILEC). Con marcha de seguridad declarada, esos topes valen en todo modo.
-- - Sobrevelocidad: marco naranja y pitido de 1 s al rebasar el objetivo por más del margen de
--   pitido (2 km/h); si al terminar el pitido sigue por encima, o si lo rebasa por más del margen
--   de FU (6 km/h), FU irreversible con triángulo rojo.
-- - El FU (por sobrevelocidad, hombre muerto o cambio de modo sin autorización) solo se rearma con
--   el tren detenido y el manipulador en FU.
-- - Marcos: verde (bajo el objetivo), naranja (excedida), amarillo (el objetivo baja adelante),
--   «0» sin marco (detenerse), triángulo rojo (FU por sobrevelocidad).
-- Visucab.matriz da la matriz LED de 32 × 16 (512, como la ficha) que dibujan la cabina y la
-- evidencia. Pura: sin servicios de Roblox.

local DatosTrenes = require(script.Parent.DatosTrenes)

export type Estado = {
    modo: string, -- "PA" | "CMC" | "MAV"
    fu: boolean,
    fuCausa: string?, -- "sobrevelocidad" | "hombreMuerto" | "modo" | "autoridad"
    pitido: number, -- s restantes del pitido
    enExceso: boolean,
    marco: string, -- "verde" | "naranja" | "amarillo" | "cero" | "triangulo" | "fu"
    objetivo: number, -- km/h
    supervision: number, -- km/h
}

export type Entrada = {
    vKmh: number,
    objetivoKmh: number, -- curva de la vía (PA/CMC) que muestra el VISUCAB
    supervisionKmh: number?, -- curva de supervisión (frenado de servicio completo); nil = objetivo
    limiteKmh: number,
    reduccion: boolean, -- el objetivo baja adelante sin llegar a 0
    curva: boolean,
    marchaSeguridad: boolean,
    detenido: boolean,
    manipuladorFU: boolean,
}

export type Evento = { tipo: string, [string]: any }

local SACEM = {}

local datos = DatosTrenes.Control.sacem
local SOBRE = datos.sobrevelocidad.valor
local MAV = datos.mav.valor

SACEM.MODOS = { PA = true, CMC = true, MAV = true }
SACEM.PITIDO_S = SOBRE.pitido_s
SACEM.MARGEN_PITIDO_KMH = SOBRE.margen_pitido_kmh
SACEM.MARGEN_FU_KMH = SOBRE.margen_fu_kmh
SACEM.LIBERACION_KMH = SOBRE.liberacion_kmh
SACEM.MAV_RECTA_KMH = MAV.recta_kmh
SACEM.MAV_CURVA_KMH = MAV.curva_kmh
SACEM.RADIO_CURVA_M = MAV.radio_curva_m
SACEM.RECALCULO_S = datos.recalculo_ms / 1000

function SACEM.nuevo(modo: string): Estado
    assert(SACEM.MODOS[modo], "SACEM: modo desconocido " .. modo)
    return {
        modo = modo,
        fu = false,
        fuCausa = nil,
        pitido = 0,
        enExceso = false,
        marco = "cero",
        objetivo = 0,
        supervision = 0,
    }
end

-- Objetivo (km/h) del modo con la entrada dada: el que se muestra y el que se supervisa.
function SACEM.objetivo(st: Estado, e: Entrada): (number, number)
    local tope = if e.curva then SACEM.MAV_CURVA_KMH else SACEM.MAV_RECTA_KMH
    local supervision = e.supervisionKmh or e.objetivoKmh
    if st.modo == "MAV" then
        local o = math.min(e.limiteKmh, tope)
        return o, o
    end
    if e.marchaSeguridad then
        return math.min(e.objetivoKmh, tope), math.min(supervision, tope)
    end
    return e.objetivoKmh, math.max(supervision, e.objetivoKmh, SACEM.LIBERACION_KMH)
end

-- Dispara el FU (irreversible hasta detenerse). Devuelve el evento o nil si ya estaba.
function SACEM.disparar(st: Estado, causa: string): Evento?
    if st.fu then
        return nil
    end
    st.fu = true
    st.fuCausa = causa
    st.pitido = 0
    st.enExceso = false
    return { tipo = "fu", causa = causa }
end

-- Un paso de supervisión. Devuelve los eventos (pitido, fu, rearme).
function SACEM.paso(st: Estado, dt: number, e: Entrada): { Evento }
    local eventos: { Evento } = {}
    st.objetivo, st.supervision = SACEM.objetivo(st, e)
    st.pitido = math.max(0, st.pitido - dt)
    if st.modo == "PA" then
        -- En PA conduce el automático bajo la protección de SACEM: no hay sobrevelocidad que
        -- sancionar al conductor (sí el FU por hombre muerto o por modo).
        st.enExceso = false
    end
    if st.fu then
        if e.detenido and e.manipuladorFU then
            st.fu = false
            st.fuCausa = nil
            table.insert(eventos, { tipo = "rearme" })
        end
    elseif st.modo ~= "PA" then
        local exceso = e.vKmh - st.supervision
        if exceso > SACEM.MARGEN_FU_KMH then
            table.insert(eventos, SACEM.disparar(st, "sobrevelocidad") :: Evento)
        elseif st.enExceso then
            -- Ya avisado: sigue en exceso hasta bajar de la supervisión; si el pitido terminó y sigue
            -- por encima, FU.
            if exceso <= 0 then
                st.enExceso = false
            elseif st.pitido <= 1e-6 then
                table.insert(eventos, SACEM.disparar(st, "sobrevelocidad") :: Evento)
            end
        elseif exceso > SACEM.MARGEN_PITIDO_KMH then
            st.enExceso = true
            st.pitido = SACEM.PITIDO_S
            table.insert(eventos, { tipo = "pitido", exceso = exceso })
        end
    end
    if st.fu then
        st.marco = if st.fuCausa == "sobrevelocidad" then "triangulo" else "fu"
    elseif st.enExceso then
        st.marco = "naranja"
    elseif st.objetivo < 1 then
        st.marco = "cero"
    elseif e.reduccion then
        st.marco = "amarillo"
    else
        st.marco = "verde"
    end
    return eventos
end

-- Matriz LED del VISUCAB: 32 columnas × 16 filas. Códigos: 0 apagado, 1 verde, 2 naranja,
-- 3 amarillo, 4 rojo, 5 ámbar del número.
SACEM.ANCHO, SACEM.ALTO = 32, 16

local DIGITOS = {
    ["0"] = { "111", "101", "101", "101", "111" },
    ["1"] = { "010", "110", "010", "010", "111" },
    ["2"] = { "111", "001", "111", "100", "111" },
    ["3"] = { "111", "001", "111", "001", "111" },
    ["4"] = { "101", "101", "111", "001", "001" },
    ["5"] = { "111", "100", "111", "001", "111" },
    ["6"] = { "111", "100", "111", "101", "111" },
    ["7"] = { "111", "001", "010", "010", "010" },
    ["8"] = { "111", "101", "111", "101", "111" },
    ["9"] = { "111", "101", "111", "001", "111" },
}
local COLOR_MARCO = { verde = 1, naranja = 2, amarillo = 3 }

function SACEM.matriz(st: Estado): { { number } }
    local W, H = SACEM.ANCHO, SACEM.ALTO
    local m = table.create(H)
    for y = 1, H do
        m[y] = table.create(W, 0)
    end
    if st.marco == "triangulo" then
        -- Triángulo rojo relleno, con la punta arriba.
        for y = 2, H - 1 do
            local medio = (y - 2) * 0.95
            for x = 1, W do
                if math.abs(x - 16.5) <= medio then
                    m[y][x] = 4
                end
            end
        end
        return m
    end
    local color = COLOR_MARCO[st.marco]
    if color then
        for x = 1, W do
            m[1][x], m[2][x], m[H - 1][x], m[H][x] = color, color, color, color
        end
        for y = 1, H do
            m[y][1], m[y][2], m[y][W - 1], m[y][W] = color, color, color, color
        end
    end
    -- Número: el objetivo en km/h (FU: «0»), dígitos de 3 × 5 al doble.
    local texto = if st.fu then "0" else tostring(math.clamp(math.floor(st.objetivo + 0.5), 0, 199))
    local ancho = #texto * 7 - 1
    local x0 = math.floor((W - ancho) / 2) + 1
    local tinta = if st.fu then 4 else 5
    for i = 1, #texto do
        local patron = DIGITOS[string.sub(texto, i, i)]
        for fy = 1, 5 do
            for fx = 1, 3 do
                if string.sub(patron[fy], fx, fx) == "1" then
                    for dy = 0, 1 do
                        for dx = 0, 1 do
                            m[3 + (fy - 1) * 2 + dy][x0 + (i - 1) * 7 + (fx - 1) * 2 + dx] = tinta
                        end
                    end
                end
            end
        end
    end
    return m
end

return SACEM
