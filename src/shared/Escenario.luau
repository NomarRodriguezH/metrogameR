--!strict
-- Escenarios de capacitación (Fase 09B §3.1–3.2, §3.6): corre el guion de un escenario sobre el
-- tren de un aprendiz y vigila el procedimiento.
-- - Guion (datos/escenarios/<id>.json): cada entrada se dispara una vez «cuando» se cumple su
--   condición (inicio, tiempo tras otra, llegada o salida de una estación, distancia recorrida
--   tras un suceso, rampa, tren detenido, mensaje de radio del aprendiz) y ejecuta sus acciones
--   (radio del PCC, autorizar, DBO, lluvia, marcha de seguridad, restricción, zona, objeto,
--   tensión, pantógrafo, orden incorrecta, levantar). El instructor usa las mismas acciones.
-- - Vigilancia: hitos para el procedimiento (anuncio en cada estación, parada precisa, detenido
--   antes de una restricción, detenido en rampa) y faltas propias del modo capacitación (parada
--   imprecisa, señal rebasada, impacto con objeto, retroceso, velocidad de zona, orden incorrecta
--   acatada). Todo va al RegistroConduccion del aprendiz.
-- - Reglas: rebasar una señal al alto, FU por causa del conductor o cambiar de modo sin
--   autorización terminan el escenario (faltas graves de datos/faltas.json).
-- - Muestras para el informe (velocidad, objetivo, límite) y pista para la repetición.
-- Pura: sin servicios de Roblox. Determinista.

local Config = require(script.Parent.Config)
local DatosEscenarios = require(script.Parent.DatosEscenarios)

local Escenario = {}

local MUESTRA_S = 0.5 -- muestras del informe
local PISTA_S = 0.2 -- cuadros de la repetición
local VISTA_OBJETO_M = 200 -- a esta distancia el aprendiz ve el objeto

export type Estado = {
    def: any,
    cabina: any,
    motor: any,
    t: number,
    disparados: { [string]: number }, -- id del guion → t en que se disparó
    sucesos: { [string]: { t: number, odometro: number } }, -- «salida:LA-01», «llegada:LA-02»…
    odometro: number, -- m recorridos por el tren
    leidos: number, -- eventos del registro ya revisados
    restricciones: { [string]: any }, -- id → restricción del motor u objeto
    orden: { hasta: string, acatada: boolean }?,
    detenidoAntes: { [string]: boolean },
    zonaExcedida: { [string]: boolean },
    rampaDetenido: boolean,
    retroceso: boolean,
    fin: string?, -- "exito" | "grave" | "tiempo"
    muestras: { { number } }, -- { t, v, objetivo, límite } en km/h
    pista: { { number } }, -- { t, arista, s, v, posición, marco, puertas }
    proximaMuestra: number,
    proximoCuadro: number,
    graves: { [string]: boolean }, -- códigos de falta grave ocurridos
    pasadas: { [string]: boolean }, -- restricciones rebasadas
}

local MARCOS = { verde = 1, amarillo = 2, naranja = 3, cero = 4, triangulo = 5, fu = 6 }
Escenario.MARCOS = MARCOS

-- Códigos de falta: nombre en el registro → código de datos/faltas.json.
local porOrigen: { [string]: any } = {}
for _, c in DatosEscenarios.Faltas.codigos do
    for _, o in c.origen do
        porOrigen[o] = c
    end
end
Escenario.CODIGOS = porOrigen

function Escenario.ids(): { string }
    local l = {}
    for id in DatosEscenarios.Escenarios do
        table.insert(l, id)
    end
    table.sort(l)
    return l
end

function Escenario.cargar(id: string): any
    local d = DatosEscenarios.Escenarios[id]
    assert(d, "Escenario: no existe " .. tostring(id))
    return d
end

function Escenario.nuevo(def: any, cabina: any, motor: any): Estado
    return {
        def = def,
        cabina = cabina,
        motor = motor,
        t = 0,
        disparados = {},
        sucesos = {},
        odometro = 0,
        leidos = 0,
        restricciones = {},
        orden = nil,
        detenidoAntes = {},
        zonaExcedida = {},
        rampaDetenido = false,
        retroceso = false,
        fin = nil,
        muestras = {},
        pista = {},
        proximaMuestra = 0,
        proximoCuadro = 0,
        graves = {},
        pasadas = {},
    }
end

local function tren(st: Estado): any
    return st.motor.trenes[st.cabina.tren]
end

local function registrar(st: Estado, tipo: string, datos: { [string]: any }?)
    st.cabina.registro:evento(st.motor.t, tipo, datos)
end

local function falta(st: Estado, nombre: string, datos: { [string]: any }?)
    local d: { [string]: any } = datos or {}
    d.tipo = "falta"
    d.falta = nombre
    registrar(st, "falta", d)
    table.insert(st.cabina.mensajes, { tipo = "falta", falta = nombre })
end

-- Pendiente media bajo el tren (de la cola a la cabeza): en la escala del juego las rampas son
-- cortas y el tren las cubre en parte.
local function pendienteMedia(st: Estado): number
    local tr = tren(st)
    local g = st.motor.grafo
    local suma = 0
    for k = 0, 8 do
        suma += g:pendiente(tr.est.arista, tr.est.s + (k / 8 - 0.5) * g.largoTren)
    end
    return suma / 9
end

-- Cabeza del tren (arista, s en studs).
local function cabeza(st: Estado): (number, number)
    local tr = tren(st)
    return tr.est.arista, tr.est.s + st.motor.grafo.largoTren / 2
end

-- Ejecuta una acción del guion o del instructor.
function Escenario.accion(st: Estado, a: any)
    local motor = st.motor
    local tr = tren(st)
    local id = st.cabina.tren
    local pcc = st.cabina.regulador
    local mps = Config.v.MetrosPorStud
    registrar(st, "accion", { accion = a.tipo, id = a.id })
    if a.tipo == "radio" then
        pcc:_enviar(id, a.clave, if a.datos then table.clone(a.datos) else nil)
    elseif a.tipo == "autorizar" then
        pcc:autorizar(id, a.modo, a.hasta or st.def.destino)
    elseif a.tipo == "negar" then
        pcc:_enviar(id, "modoNegado", { modo = a.modo })
    elseif a.tipo == "dbo" then
        pcc:dbo(id, a.activo == true)
    elseif a.tipo == "lluvia" then
        tr.lluvia = a.activa == true
    elseif a.tipo == "marchaSeguridad" then
        pcc:marchaSeguridad(tr.linea, "escenario", a.activa == true)
    elseif a.tipo == "restriccion" or a.tipo == "objeto" then
        local arista, s = cabeza(st)
        local s0 = s + (a.adelanteM or 250) / mps
        local r = {
            id = a.id,
            clase = if a.tipo == "objeto" then "objeto" else (a.clase or "alto"),
            arista = arista,
            s0 = s0,
            s1 = s0,
            v = 0,
        }
        st.restricciones[a.id] = r
        if r.clase ~= "objeto" then
            table.insert(tr.restricciones, r) -- el objeto no lo ve SACEM
        end
    elseif a.tipo == "zona" then
        -- Convierte el alto en una zona de velocidad desde el mismo punto (más el largo del tren).
        local r = st.restricciones[a.id]
        if r then
            r.clase = "velocidad"
            r.v = (a.v or 15) / 3.6 / mps
            r.s1 = r.s0 + (a.largoM or 150) / mps + motor.grafo.largoTren
        end
    elseif a.tipo == "levantar" then
        local r = st.restricciones[a.id]
        st.restricciones[a.id] = nil
        local i = r and table.find(tr.restricciones, r)
        if i then
            table.remove(tr.restricciones, i)
        end
    elseif a.tipo == "tension" then
        tr.sinTension = a.activa == false
    elseif a.tipo == "pantografo" then
        st.cabina.conductor.pantografo = a.arriba == true
        registrar(st, "falla", { falla = "pantografo" })
    elseif a.tipo == "ordenIncorrecta" then
        pcc:_enviar(id, a.clave or "continuarMarcha")
        st.orden = { hasta = a.hasta or "", acatada = false }
    elseif a.tipo == "pausa" then
        tr.pausado = a.activa == true
    end
end

-- ¿Se cumple la condición «cuando» de una entrada del guion?
local function cumple(st: Estado, c: any, nuevos: { any }): boolean
    local tr = tren(st)
    local mps = Config.v.MetrosPorStud
    local function tras(): boolean
        if not c.tras then
            return true
        end
        return st.disparados[c.tras] ~= nil or st.sucesos[c.tras] ~= nil
    end
    if c.tipo == "inicio" then
        return true
    elseif c.tipo == "despuesDe" then
        local t0 = st.disparados[c.id]
        return t0 ~= nil and st.t - t0 >= (c.s or 0)
    elseif c.tipo == "llegada" or c.tipo == "salida" then
        return st.sucesos[c.tipo .. ":" .. c.estacion] ~= nil
    elseif c.tipo == "distancia" then
        local s = st.sucesos[c.tras]
        return s ~= nil and st.odometro - s.odometro >= c.m
    elseif c.tipo == "rampa" then
        if not tras() or tr.fase ~= "marcha" then
            return false
        end
        return pendienteMedia(st) >= (c.pendienteMin or 0.01) and tr.est.v * mps * 3.6 >= (c.vMinKmh or 0)
    elseif c.tipo == "detenido" then
        return tras() and tr.fase == "marcha" and tr.est.v * mps < 0.05
    elseif c.tipo == "radio" then
        if not tras() then
            return false
        end
        if c.detenido and tr.est.v * mps >= 0.05 then
            return false
        end
        for _, e in nuevos do
            if e.tipo == "radio" and e.datos and e.datos.mensaje == c.mensaje then
                return true
            end
        end
        -- Si el aprendiz ya informó antes de detenerse, basta con que ya lo haya hecho tras `tras`.
        if c.detenido and c.tras and st.disparados[c.tras] then
            for _, e in st.cabina.registro.eventos do
                if
                    e.tipo == "radio"
                    and e.datos
                    and e.datos.mensaje == c.mensaje
                    and e.t >= st.disparados[c.tras]
                then
                    return true
                end
            end
        end
    end
    return false
end

-- Revisa los eventos nuevos del registro: sucesos e hitos.
local function revisar(st: Estado): { any }
    local reg = st.cabina.registro.eventos
    local nuevos = {}
    for i = st.leidos + 1, #reg do
        local e = reg[i]
        table.insert(nuevos, e)
        local d = e.datos or {}
        if (e.tipo == "salida" or e.tipo == "llegada") and d.estacion then
            st.sucesos[e.tipo .. ":" .. d.estacion] = { t = e.t, odometro = st.odometro }
        end
        if e.tipo == "llegada" then
            local err = math.abs((d.error or 0) * Config.v.MetrosPorStud)
            if err <= Config.v.ToleranciaParadaCapacitacionM then
                table.insert(nuevos, { tipo = "paradaPrecisa" })
                registrar(st, "paradaPrecisa", { estacion = d.estacion, errorM = err })
            else
                falta(st, "paradaImprecisa", { estacion = d.estacion, errorM = err })
            end
        elseif e.tipo == "puertas" and d.accion == "aviso" then
            local p = tren(st).paradaActual
            registrar(st, "anuncio", { estacion = p and p.estacion })
        elseif e.tipo == "falta" and d.falta then
            local c = porOrigen[d.falta]
            if c and c.grave then
                st.graves[c.codigo] = true
            end
        end
    end
    st.leidos = #reg
    return nuevos
end

-- Vigilancia del tren: restricciones, objeto, rampa, zonas, orden incorrecta.
local function vigilar(st: Estado, dt: number)
    local tr = tren(st)
    local mps = Config.v.MetrosPorStud
    local v = tr.est.v * mps
    st.odometro += v * dt
    local arista, s = cabeza(st)
    local detenido = v < 0.05 and tr.fase == "marcha"
    for id, r in st.restricciones do
        if r.arista == arista then
            local dist = (r.s0 - s) * mps
            if r.clase == "alto" or r.clase == "objeto" then
                if dist < -2 and not st.pasadas[id] then
                    st.pasadas[id] = true
                    falta(st, if r.clase == "objeto" then "colisionObjeto" else "senalRebasada", { id = id })
                elseif detenido and dist >= -2 and dist <= 150 and not st.detenidoAntes[id] then
                    st.detenidoAntes[id] = true
                    registrar(st, "detenidoAntes", { id = id, distanciaM = dist })
                end
            elseif r.clase == "velocidad" and s >= r.s0 and s <= r.s1 then
                if v * 3.6 > r.v * mps * 3.6 + 2 and not st.zonaExcedida[id] then
                    st.zonaExcedida[id] = true
                    falta(st, "velocidadZona", { id = id, kmh = v * 3.6 })
                end
            end
        end
    end
    -- Sin tensión: detenerse con freno; sin freno, en rampa el tren retrocedería.
    if tr.sinTension and detenido then
        local c = st.cabina.conductor
        local frenado = c.posicion < 0 or c.estacionamiento or c.sacem.fu
        if frenado and not st.rampaDetenido then
            st.rampaDetenido = true
            registrar(st, "detenidoEnRampa")
        elseif not frenado and not st.retroceso and pendienteMedia(st) > 0.002 then
            st.retroceso = true
            falta(st, "retroceso")
        end
    end
    -- Orden incorrecta: acatarla es pedir tracción o soltar el estacionamiento antes de que vuelva
    -- la energía.
    local o = st.orden
    if o and not st.disparados[o.hasta] and not o.acatada then
        local c = st.cabina.conductor
        if c.posicion > 0 or (st.rampaDetenido and not c.estacionamiento and c.posicion >= 0) then
            o.acatada = true
            falta(st, "ordenIncorrectaAceptada")
        end
    end
end

-- Revisa los últimos eventos del registro (al terminar, para la llegada al destino).
function Escenario.cerrar(st: Estado)
    revisar(st)
end

-- Distancia (m) al objeto por delante, si está a la vista (para el HUD), o nil.
function Escenario.objetoVisible(st: Estado): number?
    local arista, s = cabeza(st)
    for _, r in st.restricciones do
        if r.clase == "objeto" and r.arista == arista then
            local d = (r.s0 - s) * Config.v.MetrosPorStud
            if d >= -2 and d <= VISTA_OBJETO_M then
                return d
            end
        end
    end
    return nil
end

-- Un paso del escenario (después del paso del motor). Devuelve el motivo de fin o nil.
function Escenario.paso(st: Estado, dt: number): string?
    if st.fin then
        return st.fin
    end
    local tr = tren(st)
    if tr.pausado then
        return nil
    end
    st.t += dt
    local nuevos = revisar(st)
    for _, g in st.def.guion do
        if not st.disparados[g.id] and cumple(st, g.cuando, nuevos) then
            st.disparados[g.id] = st.t
            registrar(st, "guion", { id = g.id })
            for _, a in g.acciones do
                Escenario.accion(st, a)
            end
        end
    end
    vigilar(st, dt)
    revisar(st)
    -- Muestras y pista.
    local mps = Config.v.MetrosPorStud
    if st.t >= st.proximaMuestra then
        st.proximaMuestra += MUESTRA_S
        table.insert(st.muestras, {
            math.floor(st.t * 10 + 0.5) / 10,
            math.floor(tr.est.v * mps * 36 + 0.5) / 10,
            math.floor(st.cabina.conductor.sacem.objetivo * 10 + 0.5) / 10, -- el del VISUCAB
            math.floor(tr.limiteActual * mps * 36 + 0.5) / 10,
        })
    end
    if st.t >= st.proximoCuadro then
        st.proximoCuadro += PISTA_S
        local c = st.cabina.conductor
        table.insert(st.pista, {
            st.t,
            tr.est.arista,
            tr.est.s,
            tr.est.v,
            c.posicion,
            MARCOS[c.sacem.marco] or 0,
            if tr.fase == "parada" then tr.puertas.apertura else 0,
            c.sacem.objetivo,
        })
    end
    -- Fin.
    if next(st.graves) ~= nil then
        st.fin = "grave"
    elseif st.t >= (st.def.fin.tiempoMaxS or 1500) then
        st.fin = "tiempo"
    end
    return st.fin
end

return Escenario
