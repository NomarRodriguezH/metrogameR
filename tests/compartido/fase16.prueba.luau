-- N1 (Fase 16 §3.3–§3.5) y cobertura de los datos de audio.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local MezclaAudio = mundo.modulo("ReplicatedStorage.Compartido.MezclaAudio")
    local Ids = mundo.modulo("ReplicatedStorage.Compartido.Audio.Ids")
    local fs = require("@lune/fs")
    local serde = require("@lune/serde")

    t.probar("ambiente por zona: túnel, subterránea, superficie, elevada e interior", function()
        t.esperar(MezclaAudio.ambiente({ aBordo = true })).igual("ambiente_interior_tren")
        t.esperar(MezclaAudio.ambiente({ profundidadMetros = 20, enTunel = true })).igual("ambiente_tunel")
        t.esperar(MezclaAudio.ambiente({ profundidadMetros = 20, enTunel = true, enEstacion = true }))
            .igual("ambiente_subterranea")
        t.esperar(MezclaAudio.ambiente({ profundidadMetros = 0 })).igual("ambiente_superficie")
        t.esperar(MezclaAudio.ambiente({ alturaMetros = 10 })).igual("ambiente_elevada")
    end)

    t.probar("rodadura: silencio parado y capas que cambian con la velocidad", function()
        local r0 = MezclaAudio.rodadura(0)
        t.esperar(r0.baja + r0.media + r0.alta).igual(0)
        local lenta, media, rapida =
            MezclaAudio.rodadura(12), MezclaAudio.rodadura(40), MezclaAudio.rodadura(75)
        t.esperar(lenta.baja > lenta.media and lenta.baja > lenta.alta).verdadero()
        t.esperar(media.media > media.baja and media.media > media.alta).verdadero()
        t.esperar(rapida.alta > rapida.media and rapida.alta > rapida.baja).verdadero()
        -- Sin huecos: a cualquier velocidad de marcha suena algo.
        local v = 2
        while v <= 80 do
            local r = MezclaAudio.rodadura(v)
            t.esperar(r.baja + r.media + r.alta > 0.1).verdadero()
            v += 1
        end
    end)

    t.probar("férrea en la Línea A, neumática en la 9, 4, 7 y B", function()
        t.esperar(MezclaAudio.sonidosTren("A").frenado).igual("frenado_ferreo")
        for _, l in { "9", "4", "7", "B" } do
            t.esperar(MezclaAudio.sonidosTren(l).frenado).igual("frenado_neumatico")
            t.esperar(MezclaAudio.sonidosTren(l).traccion).igual("traccion_neumatico")
        end
    end)

    t.probar("lluvia según fase y lugar; bajo tierra no se oye", function()
        t.esperar(MezclaAudio.lluvia(0, false, false, 0)).igual(nil)
        t.esperar(MezclaAudio.lluvia(0.8, false, false, 25)).igual(nil)
        t.esperar(MezclaAudio.lluvia(0.8, false, false, 0)).igual("lluvia_intemperie")
        t.esperar(MezclaAudio.lluvia(0.8, true, false, 0)).igual("lluvia_techo")
        t.esperar(MezclaAudio.lluvia(0.8, true, true, 0)).igual("lluvia_tren")
        local _, v = MezclaAudio.lluvia(0.4, false, false, 0)
        t.esperar(v).cerca(0.4, 1e-9)
    end)

    t.probar("ducking: baja el ambiente y el tren mientras habla la voz", function()
        t.esperar(MezclaAudio.ducking("ambiente", true)).igual(Config.v.DuckingAmbienteVoz)
        t.esperar(MezclaAudio.ducking("tren", true) < 1).verdadero()
        t.esperar(MezclaAudio.ducking("voz", true)).igual(1)
        t.esperar(MezclaAudio.ducking("ambiente", false)).igual(1)
    end)

    t.probar("tope de sonidos: corta lo de menor prioridad y nunca la voz por un ambiente", function()
        local tope = Config.v.MaxSonidosSimultaneos
        local activos = {}
        for i = 1, tope do
            table.insert(activos, { clave = "x", grupo = if i <= 4 then "voz" else "ambiente", inicio = i })
        end
        local ok, cortar = MezclaAudio.admitir(activos, "efectos")
        t.esperar(ok).verdadero()
        t.esperar(activos[cortar].grupo).igual("ambiente")
        t.esperar(cortar).igual(5) -- el ambiente más viejo
        local soloVoces = {}
        for i = 1, tope do
            table.insert(soloVoces, { clave = "x", grupo = "voz", inicio = i })
        end
        t.esperar((MezclaAudio.admitir(soloVoces, "ambiente"))).falso()
        t.esperar((MezclaAudio.admitir({}, "ambiente"))).verdadero()
    end)

    t.probar("sonido por modelo: FE-07 con VVVF y aviso digital; FM-86 y neumático con el suyo", function()
        local fe = MezclaAudio.sonidosTren("A", "FE-07")
        t.esperar(fe.traccion).igual("traccion_fe07")
        t.esperar(fe.arranque).igual("traccion_fe07_arranque")
        t.esperar(fe.avisoCierre).igual("aviso_cierre_fe07")
        t.esperar(MezclaAudio.sonidosTren("A").avisoCierre).igual("aviso_cierre_fm86")
        t.esperar(MezclaAudio.sonidosTren("A").arranque).igual(nil)
        t.esperar(MezclaAudio.sonidosTren("9").avisoCierre).igual("aviso_cierre_neumatico")
        -- El modelo de la cabina no cambia una línea neumática.
        t.esperar(MezclaAudio.sonidosTren("9", "FE-07").traccion).igual("traccion_neumatico")
    end)

    t.probar("datos: cada frase tiene su voz de respaldo y cada sonido que usa el juego existe", function()
        local frases = serde.decode("json", fs.readFile("assets/audio/frases.json"))
        for _, f in frases do
            t.esperar(Ids.Voz[f.texto] ~= nil).verdadero()
        end
        local usadas = {
            "murmullo",
            "torniquete",
            "escalera_electrica",
            "puertas_abrir",
            "puertas_cerrar",
            "sacem_fu",
            "sacem_pitido",
            "arillo_alarma",
            "claxon",
        }
        for _, par in { { "A", nil }, { "A", "FE-07" }, { "A", "FM-86" }, { "9", nil }, { "4", nil } } do
            local s = MezclaAudio.sonidosTren(par[1], par[2])
            table.insert(usadas, s.avisoCierre)
            if s.arranque then
                table.insert(usadas, s.arranque)
            end
            for _, nivel in { "baja", "media", "alta" } do
                table.insert(usadas, s.rodadura .. "_" .. nivel)
            end
            table.insert(usadas, s.traccion)
            table.insert(usadas, s.frenado)
            table.insert(usadas, s.emergencia)
        end
        for _, z in
            {
                { aBordo = true },
                { profundidadMetros = 20, enTunel = true },
                { profundidadMetros = 20 },
                {},
                { alturaMetros = 10 },
            }
        do
            table.insert(usadas, MezclaAudio.ambiente(z))
        end
        for _, c in { "lluvia_intemperie", "lluvia_techo", "lluvia_tren" } do
            table.insert(usadas, c)
        end
        for _, c in usadas do
            t.esperar(Ids.Sonidos[c] ~= nil).verdadero()
        end
    end)

    t.probar("cero tráfico de red nuevo: el audio no manda nada al servidor", function()
        for _, ruta in
            { "src/client/Audio.luau", "src/client/AudioCliente.client.luau", "src/shared/MezclaAudio.luau" }
        do
            local texto = fs.readFile(ruta)
            for _, prohibido in { "FireServer", "InvokeServer" } do
                t.esperar(string.find(texto, prohibido, 1, true)).igual(nil)
            end
        end
    end)
end
