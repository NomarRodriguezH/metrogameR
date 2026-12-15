-- N1: modo capacitación de la Fase 09B (§3.11): cada escenario C1–C10 de punta a punta con un
-- conductor virtual que sigue el procedimiento y aprueba; conductores con faltas típicas que no
-- aprueban, con el código correcto; repetición bit a bit; registro no persistente; textos.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Escenario = mundo.modulo("ReplicatedStorage.Compartido.Escenario")
    local Repeticion = mundo.modulo("ReplicatedStorage.Compartido.Repeticion")
    local Evaluacion = mundo.modulo("ReplicatedStorage.Compartido.EvaluacionProcedimiento")
    local Guardado = mundo.modulo("ReplicatedStorage.Compartido.Guardado")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local Bot = t.BotCapacitacion(mundo)
    local crear, correr, resumen, dt = Bot.crear, Bot.correr, Bot.resumen, Bot.dt

    local aprobados = {}
    t.probar("C1–C10: el conductor virtual que sigue el procedimiento aprueba cada escenario", function()
        local fallas = {}
        for _, id in Escenario.ids() do
            local fin = correr(id)
            local inf = fin and fin.resultado.informe
            if not (inf and inf.aprobado) then
                table.insert(fallas, id .. ": " .. resumen(fin))
            else
                aprobados[id] = fin
            end
        end
        if #fallas > 0 then
            error(table.concat(fallas, "\n"))
        end
        t.esperar(#Escenario.ids()).igual(10)
    end)

    t.probar("faltas típicas: no aprueba y sale el código correcto", function()
        local casos = {
            { "c01", { sinAnuncio = true }, "secuencia_puertas" },
            { "c01", { traccionDBO = true }, "salida_sin_autorizacion" },
            { "c02", { sueltaArillo = true }, "fu_conductor" },
            { "c02", { modoSinAutorizacion = true }, "conmutacion_sin_autorizacion" },
            { "c02", { ladoContrario = true }, "lado_incorrecto" },
            { "c03", { sinMAV = true }, nil },
            { "c07", { sinFrenoRampa = true }, "retroceso" },
            { "c08", { ignoraObjeto = true }, "colision_objeto" },
            { "c10", { acataOrden = true }, "orden_incorrecta_aceptada" },
            { "c06", { noInforma = true }, nil },
        }
        local fallas = {}
        for _, c in casos do
            local fin = correr(c[1], c[2], 1500)
            local inf = fin and fin.resultado.informe
            local ok = inf ~= nil and not inf.aprobado
            if ok and c[3] then
                local hay = false
                for _, f in inf.faltas do
                    hay = hay or f.codigo == c[3]
                end
                ok = hay
            end
            if not ok then
                table.insert(fallas, c[1] .. " " .. (c[3] or "pasos") .. ": " .. resumen(fin))
            end
        end
        if #fallas > 0 then
            error(table.concat(fallas, "\n"))
        end
    end)

    t.probar("repetición: correr de nuevo las intenciones reproduce la pista bit a bit", function()
        local fin = aprobados.c02 or correr("c02")
        local r = fin.resultado
        local otra = Repeticion.reproducir(
            crear,
            "ana",
            { sentido = "ida", modelo = "fm-86", escenario = "c02" },
            0,
            r.intenciones,
            dt,
            math.floor(1800 / dt)
        )
        t.esperar(otra ~= nil).verdadero()
        local a, b2 = r.informe.pista, otra.informe.pista
        t.esperar(#a).igual(#b2)
        t.esperar(#a > 100).verdadero()
        for i = 1, #a do
            for k = 1, #a[i] do
                if a[i][k] ~= b2[i][k] then
                    error(
                        string.format(
                            "cuadro %d, campo %d: %s ≠ %s",
                            i,
                            k,
                            tostring(a[i][k]),
                            tostring(b2[i][k])
                        )
                    )
                end
            end
        end
        t.esperar(otra.informe.puntuacion).igual(r.informe.puntuacion)
    end)

    t.probar("privacidad: el guardado solo lleva agregados, nunca el registro", function()
        local fin = aprobados.c01 or correr("c01")
        local datos = Guardado.plantilla()
        Evaluacion.guardarAgregado(datos, "c01", fin.resultado.informe.evaluacion)
        t.esperar(datos.capacitacion.completados.c01).verdadero()
        t.esperar(datos.capacitacion.mejor.c01 >= 85).verdadero()
        -- Nada del registro detallado en el guardado: solo campos conocidos y números/booleanos.
        local function revisar(x, ruta)
            for k, v in x do
                if type(v) == "table" then
                    revisar(v, ruta .. "." .. tostring(k))
                else
                    t.esperar(type(v) == "number" or type(v) == "boolean" or type(v) == "string").verdadero()
                    t.esperar(string.find(tostring(k), "evento") == nil).verdadero()
                end
            end
        end
        revisar(datos, "datos")
        local n = 0
        for _ in datos.capacitacion.mejor do
            n += 1
        end
        t.esperar(n).igual(1)
        -- El guardado de un jugador viejo gana el campo por reconciliación.
        local viejo = Guardado.plantilla()
        viejo.capacitacion = nil
        local migrado = Guardado.migrar(viejo)
        t.esperar(type(migrado.capacitacion)).igual("table")
    end)

    t.probar("textos: aviso del INCADE presente y ningún «certificado»", function()
        t.esperar(Textos.capacitacion.aviso)
            .igual("Este simulador no sustituye la formación del INCADE ni autoriza a operar trenes del STC")
        for _, texto in Textos.todos() do
            t.esperar(string.find(string.lower(texto), "certific") == nil).verdadero()
        end
        for _, id in Escenario.ids() do
            t.esperar(Textos.escenarios[id] ~= nil and Textos.escenarios[id .. "d"] ~= nil).verdadero()
            for _, p in Escenario.cargar(id).procedimiento do
                t.esperar(Textos.procedimiento[p.id] ~= nil).verdadero()
            end
        end
        for _, c in mundo.modulo("ReplicatedStorage.Compartido.DatosEscenarios").Faltas.codigos do
            t.esperar(Textos.faltas[c.codigo] ~= nil).verdadero()
        end
    end)
end
