--!nocheck
-- Fase 09B (evidencia): informes de dos escenarios corridos con el conductor virtual.
-- C3 (lluvia) siguiendo el procedimiento y C8 (objeto en la vía) sin ver el objeto.
-- Salida: evidencia/fase-09b/informes.json. Uso: lune run tools/escena/informe09b
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Cargador = require("../../tests/arnes/Cargador")
local mundo = Cargador.nuevo(".")
local Bot = require("../../tests/arnes/BotCapacitacion")(mundo)
local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
local salida = {}
for _, caso in { { "c03", {} }, { "c08", { ignoraObjeto = true } }, { "c07", {} } } do
    local fin = Bot.correr(caso[1], caso[2], 1800)
    local inf = fin.resultado.informe
    inf.pista = nil
    inf.evaluacion = nil
    -- Textos visibles del informe (los mismos que usa el cliente).
    inf.textos = {
        titulo = Textos.escenarios[caso[1]],
        aviso = Textos.capacitacion.aviso,
        veredicto = Textos.f(
            if inf.aprobado then Textos.capacitacionUI.aprobado else Textos.capacitacionUI.noAprobado,
            { puntos = math.floor(inf.puntuacion * 100 + 0.5) }
        ),
        pasos = {},
        faltas = {},
        motivo = Textos.f(Textos.capacitacionUI.terminado, {
            motivo = Textos.capacitacionUI[if inf.motivo == "exito"
                then "motivoExito"
                elseif inf.motivo == "grave" then "motivoGrave"
                else "motivoTiempo"],
        }),
    }
    for _, p in inf.pasos do
        inf.textos.pasos[p.id] = Textos.procedimiento[p.id]
    end
    for _, f in inf.faltas do
        inf.textos.faltas[f.codigo] = Textos.faltas[f.codigo]
    end
    salida[caso[1]] = inf
    print(caso[1], Bot.resumen(fin))
end
fs.writeDir("evidencia/fase-09b")
fs.writeFile("evidencia/fase-09b/informes.json", serde.encode("json", salida))
