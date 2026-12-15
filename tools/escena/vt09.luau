--!nocheck
-- Fase 09 (criterio 8): datos de velocidad–tiempo del FM-86 y del FE-07.
-- A: arranque en T5 durante 40 s y frenado en F6 hasta detenerse, vía plana a la carga de
--    referencia: simulación (DinamicaTren) y curva de la ficha (esfuerzo constante hasta vBase,
--    potencia constante después, frenado constante; sin jerk ni resistencias).
-- B: turno de ida Pantitlán → Canal de San Juan con un conductor automático que mueve el
--    manipulador hacia lo que haría el piloto.
-- Salida: evidencia/fase-09/vt.json. Uso: lune run tools/escena/vt09
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Cargador = require("../../tests/arnes/Cargador")
local mundo = Cargador.nuevo(".")
local function M(n)
    return mundo.modulo("ReplicatedStorage.Compartido." .. n)
end
local Config, FichaTren, DinamicaTren, Cinematica =
    M("Config"), M("FichaTren"), M("DinamicaTren"), M("Cinematica")
local GrafoVia, Horario, MotorTrenes, ServicioAutomatico =
    M("GrafoVia"), M("Horario"), M("MotorTrenes"), M("ServicioAutomatico")
local ReguladorPCC, SesionConductor = M("ReguladorPCC"), M("SesionConductor")
local mps = Config.v.MetrosPorStud
local dt = 1 / Config.v.TasaSimulacionServidorHz

local salida = { arranque = {}, turno = {} }
for _, modelo in { "fm-86", "fe-07" } do
    local f = FichaTren.desde(modelo)
    local e = Cinematica.nuevo(1, 0)
    local sim, ficha = {}, {}
    local t, vf = 0, 0
    local mT5 = FichaTren.mandoDesdePosicion(f, 5)
    local mF6 = FichaTren.mandoDesdePosicion(f, -6)
    local l = { ficha = f, vmaxArista = 200 / mps }
    while t < 120 do
        local m = if t < 40 then mT5 else mF6
        e = DinamicaTren.paso(e, m, dt, l, false)
        t += dt
        -- Ficha.
        if t <= 40 then
            local a = f.aceleracion * math.min(1, f.vBase / math.max(vf, 0.01))
            vf = math.min(vf + a * dt, f.vmax)
        else
            vf = math.max(0, vf - f.frenoGrado.F6 * dt)
        end
        if math.floor(t / dt + 0.5) % 5 == 0 then
            table.insert(sim, { t, e.v * mps * 3.6 })
            table.insert(ficha, { t, vf * 3.6 })
        end
        if t > 40 and e.v == 0 and vf == 0 then
            break
        end
    end
    salida.arranque[modelo] = { sim = sim, ficha = ficha, provisional = f.provisional }
end

local grafo = GrafoVia.nuevo(Config.v.EscalaCandidataActiva)
local perfiles = { A = Horario.perfil(grafo, "A") }
local function posicionBot(m)
    if m > 0.02 then
        return math.clamp(math.ceil(m * 5 - 0.3), 1, 5)
    elseif m < -0.02 then
        return -math.clamp(math.ceil(-m * 6 - 0.3), 1, 6)
    end
    return 0
end
for _, modelo in { "fm-86", "fe-07" } do
    local motor = MotorTrenes.nuevo(grafo)
    local servicio = ServicioAutomatico.nuevo(motor, perfiles, function(x)
        return (12 + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
    end)
    servicio:poblar("A")
    local sesion = SesionConductor.nuevo(motor, servicio, ReguladorPCC.nuevo(), perfiles)
    sesion:pedirTurno("bot", { sentido = "ida", modelo = modelo })
    local puntos, t0, abiertas, fin = {}, nil, 0, nil
    for _ = 1, 30000 do
        local cab = sesion.cabinas.bot
        if cab then
            local tren = motor.trenes[cab.tren]
            local st = sesion:estado("bot")
            sesion:intencion("bot", { tipo = "arillo", activo = true })
            if st.modo == "PA" and st.v < 0.3 then
                sesion:intencion("bot", { tipo = "llaveC", modo = "CMC" })
            end
            if st.puertas == "abiertas" then
                abiertas += dt
                if abiertas > 8 then
                    sesion:intencion("bot", { tipo = "puertas", accion = "secuencia" })
                    abiertas = 0
                end
            end
            if
                st.puertas == "cerradas"
                and st.distancia
                and math.abs(st.distancia) < 4
                and st.v < 20
                and not st.lop
            then
                sesion:intencion("bot", { tipo = "puertas", accion = "secuencia" })
            end
            local pos = -6
            if tren.fase == "marcha" then
                pos = posicionBot(tren.mandoPiloto)
                if pos > 0 and st.v > st.objetivo - 1.5 then
                    pos = 0
                end
                if st.v > st.objetivo + 0.5 then
                    pos = -6
                end
            end
            if pos ~= st.pos then
                sesion:intencion("bot", { tipo = "manipulador", posicion = pos })
            end
            if not t0 and tren.fase == "marcha" then
                t0 = motor.t
            end
            if t0 then
                table.insert(puntos, { motor.t - t0, st.v })
            end
        end
        sesion:paso(dt)
        sesion:tomarMensajes("bot")
        for _, x in sesion:eventos(motor:paso(dt)) do
            fin = x
        end
        if fin then
            break
        end
    end
    salida.turno[modelo] = { puntos = puntos, total = fin and fin.resultado.total }
    print(
        string.format(
            "%s: turno de ida en %.0f s, calificación %s",
            modelo,
            puntos[#puntos][1],
            tostring(fin and fin.resultado.total)
        )
    )
end
fs.writeDir("evidencia/fase-09")
fs.writeFile("evidencia/fase-09/vt.json", serde.encode("json", salida))
