--!nocheck
-- Fase 16 §3.1 (H-37): lista de frases de voz, con el mismo texto que emite el juego.
-- - §11.4: anuncios de andén y de evento sin variables, y «Próximo tren dirección {terminal}» por
--   terminal de las líneas jugables (el tiempo solo va en la pantalla).
-- - «Correspondencia con Línea {linea}» por línea de correspondencia de la rebanada.
-- - Llegadas como ServicioTrenes.anuncio: «Siguiente estación: {estacion}», «Estación {estacion}»
--   y «Estación {estacion}. Correspondencia con Línea {lista}» por estación de la rebanada.
-- Escribe assets/audio/frases.json: [{ clave, texto, tipo }]; la clave es estable (tipo y estación).
-- Uso: lune run tools/audio/frases
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Cargador = require("../../tests/arnes/Cargador")

local mundo = Cargador.nuevo(".")
local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")

local frases = {}
local vistos = {}
local function agregar(clave, texto, tipo)
    if vistos[texto] then
        return
    end
    vistos[texto] = true
    table.insert(frases, { clave = clave, texto = texto, tipo = tipo })
end

for _, k in { "trenLlegando", "accesoCerrado", "salidaCerrada", "lluvia", "restablecimiento", "objetoEnVias", "avisoBarrera", "sinServicio" } do
    agregar("anden_" .. k, Textos.anden[k], "anden")
end
local jugables = { "A", "9" }
for _, l in jugables do
    local linea = DatosRed.Lineas[l]
    for _, t in { linea.terminal_a, linea.terminal_b } do
        local texto = string.gsub(Textos.f(Textos.anden.proximoTren, { terminal = t, tiempo = "" }), ":%s*$", "")
        agregar("proximo_" .. l .. "_" .. string.lower(string.gsub(t, "%W", "")), texto, "anden")
    end
end
local lineasCorr = {}
for _, id in DatosRed.Rebanada do
    local est = DatosRed.Estaciones[id]
    agregar("siguiente_" .. id, Textos.f(Textos.resoluciones.anuncioSiguiente, { estacion = est.nombre }), "llegada")
    local otras = {}
    for _, l in est.lineas_correspondencia or {} do
        if tostring(l) ~= tostring(est.linea) then
            table.insert(otras, tostring(l))
            lineasCorr[tostring(l)] = true
        end
    end
    if #otras > 0 then
        local lista = if #otras == 1 then otras[1] else table.concat(otras, ", ", 1, #otras - 1) .. " y " .. otras[#otras]
        agregar("estacion_" .. id, Textos.f(Textos.resoluciones.anuncioCorrespondencia, { estacion = est.nombre, linea = lista }), "llegada")
    else
        agregar("estacion_" .. id, Textos.f(Textos.resoluciones.anuncioEstacion, { estacion = est.nombre }), "llegada")
    end
end
local orden = {}
for l in lineasCorr do
    table.insert(orden, l)
end
table.sort(orden)
for _, l in orden do
    agregar("correspondencia_" .. l, Textos.f(Textos.anden.correspondencia, { linea = l }), "anden")
end
fs.writeDir("assets/audio")
fs.writeFile("assets/audio/frases.json", serde.encode("json", frases, true))
print(string.format("[frases] %d frases → assets/audio/frases.json", #frases))
