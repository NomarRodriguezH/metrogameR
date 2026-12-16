--!nocheck
-- Fase 18 §3.3 · Carga lógica: 30 jugadores virtuales (6 conductores y 24 pasajeros), lluvia y
-- hora pico, 30 minutos de juego. Escribe evidencia/fase-18/carga.json y carga.md.
-- Uso: lune run tools/rendimiento/carga [segundos]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Cargador = require("../../tests/arnes/Cargador")
local CargaServidor = require("../../tests/arnes/CargaServidor")

local mundo = Cargador.nuevo(".")
local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
local segundos = tonumber(process.args[1]) or 1800

local corridas = {
    {
        nombre = "30 jugadores · lluvia · hora pico",
        jugadores = 30,
        conductores = 6,
        lluvia = true,
        pico = true,
    },
    {
        nombre = "30 jugadores · sin lluvia · hora valle",
        jugadores = 30,
        conductores = 6,
        lluvia = false,
        pico = false,
    },
    { nombre = "1 jugador (referencia)", jugadores = 1, conductores = 0, lluvia = false, pico = false },
    {
        nombre = "30 jugadores · lluvia · pico · cabina sin diferencias (antes)",
        jugadores = 30,
        conductores = 6,
        lluvia = true,
        pico = true,
        sinDelta = true,
    },
}
local salida = {
    fecha = os.date("%Y-%m-%d"),
    nivel = "N1 (Lune, CPU de Luau; el servidor real se mide en N5/N6)",
    segundos = segundos,
    corridas = {},
}
for _, c in corridas do
    local inicio = os.clock()
    local r = CargaServidor.correr(mundo, {
        jugadores = c.jugadores,
        conductores = c.conductores,
        segundos = segundos,
        lluvia = c.lluvia,
        pico = c.pico,
        sinDelta = c.sinDelta,
    })
    r.nombre = c.nombre
    r.duracionRealSegundos = os.clock() - inicio
    table.insert(salida.corridas, r)
    print(
        string.format(
            "[carga] %s: paso %.2f ms (p99 %.2f), %.0f B/s pasajero, %.0f B/s conductor",
            c.nombre,
            r.resumen.pasoPromedioMs,
            r.resumen.pasoP99Ms,
            r.resumen.bytesPasajeroPorSegundo,
            r.resumen.bytesConductorPorSegundo
        )
    )
end
fs.writeFile("evidencia/fase-18/carga.json", serde.encode("json", salida, true))

local L = {
    "# Carga lógica del servidor (Fase 18 §3.3, N1)",
    "",
    "Generado por `tools/rendimiento/carga.luau` con `tests/arnes/CargaServidor.luau`. CPU de Luau en",
    "Lune (no el servidor de Roblox): sirve para comparar antes y después y para ver el reparto por",
    "canal; el servidor real se mide en Studio (guion de `ENTREGA-23.md`).",
    "",
    string.format(
        "Tiempo de juego por corrida: %d s. Presupuesto del paso: %.0f ms (%d Hz). Objetivo de red: ≤ 4096 B/s por jugador.",
        segundos,
        1000 / Config.v.TasaSimulacionServidorHz,
        Config.v.TasaSimulacionServidorHz
    ),
    "",
    "| Corrida | Conductores con turno | Trenes (máx.) | NPC (máx.) | Paso promedio | Paso p99 | Paso máx. | B/s pasajero | B/s conductor | Trenes | NPC | Cabina |",
    "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|",
}
for _, r in salida.corridas do
    local s = r.resumen
    table.insert(
        L,
        string.format(
            "| %s | %d | %d | %d | %.2f ms | %.2f ms | %.2f ms | %.0f | %.0f | %.0f | %.0f | %.0f |",
            r.nombre,
            r.conductoresConTurno,
            r.maxTrenes,
            r.maxNPC,
            s.pasoPromedioMs,
            s.pasoP99Ms,
            s.pasoMaxMs,
            s.bytesPasajeroPorSegundo,
            s.bytesConductorPorSegundo,
            s.canales.trenes,
            s.canales.npc,
            s.canales.cabina
        )
    )
end
fs.writeFile("evidencia/fase-18/carga.md", table.concat(L, "\n") .. "\n")
print("[carga] evidencia/fase-18/carga.md")
