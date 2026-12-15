--!nocheck
-- Fase 07 §10: tiempos de las misiones de §10.2.1 contra su hora límite, con el servicio
-- automático de la Fase 05 (2 horas, F fijado, reloj desde las 7:00). Cada viaje empieza en el
-- andén de origen cada 20 s: espera del tren en la dirección correcta, viaje, transbordo a pie por
-- el pasillo si el destino es Pantitlán 9 y 20 s de margen para llegar al andén.
-- Salida: evidencia/fase-07/tiempos-misiones.{json,md}. Uso: lune run tools/escena/medir07
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Cargador = require("../../tests/arnes/Cargador")
local mundo = Cargador.nuevo(".")
local ws = mundo.juego:GetService("Workspace")
local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
local DatosRed = mundo.modulo("ReplicatedStorage.Compartido.DatosRed")
local GrafoVia = mundo.modulo("ReplicatedStorage.Compartido.GrafoVia")
local Horario = mundo.modulo("ReplicatedStorage.Compartido.Horario")
local MotorTrenes = mundo.modulo("ReplicatedStorage.Compartido.MotorTrenes")
local Mision = mundo.modulo("ReplicatedStorage.Compartido.Mision")
local Reloj = mundo.modulo("ReplicatedStorage.Compartido.Reloj")
local ServicioAutomatico = mundo.modulo("ReplicatedStorage.Compartido.ServicioAutomatico")
local Escena03 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena03")

local F = Config.v.EscalaCandidataActiva
local dt = 1 / Config.v.TasaSimulacionServidorHz
local grafo = GrafoVia.nuevo(F)
local perfiles = { A = Horario.perfil(grafo, "A"), ["9"] = Horario.perfil(grafo, "9") }
local motor = MotorTrenes.nuevo(grafo)
local function horaEn(x)
    return (Config.v.HoraInicioServidor + x * 24 / Config.v.DuracionDiaJuegoSegundos) % 24
end
local servicio = ServicioAutomatico.nuevo(motor, perfiles, horaEn)
servicio:poblar("A")
servicio:poblar("9")
local eventos = {}
for _ = 1, math.floor(2 * 3600 / dt) do
    for _, e in motor:paso(dt) do
        if e.tipo == "salida" or e.tipo == "llegada" then
            local tren = motor.trenes[e.tren]
            table.insert(eventos, {
                tipo = e.tipo,
                tren = e.tren,
                estacion = e.estacion,
                t = motor.t,
                arista = grafo.aristas[tren.est.arista].nombre,
            })
        end
    end
end
-- Transbordo a pie por el pasillo (escena real con F fijado).
local escena = Escena03.generar(ws, { escala = F, ciudad = false })
local pasillo = escena["Pasillo_LA-01_L9-01"]:GetAttribute("TiempoCaminataSegundos")

local orden = {}
for i, id in DatosRed.Lineas.A.estaciones do
    orden[id] = i
end
local function viaje(origen, destino, t0)
    local destinoA = if destino == "L9-01" then "LA-01" else destino
    local ida = orden[destinoA] > orden[origen]
    for i, e in eventos do
        if e.t >= t0 and e.tipo == "salida" and e.estacion == origen then
            local enIda = e.arista == "A-ida" or e.arista == "A-sale2"
            if enIda == ida then
                for j = i + 1, #eventos do
                    local f = eventos[j]
                    if f.tren == e.tren and f.tipo == "llegada" and f.estacion == destinoA then
                        return f.t - t0 + 20 + (if destino == "L9-01" then pasillo else 0)
                    end
                end
            end
        end
    end
    return nil
end
local resultado = { fecha = os.date("%Y-%m-%d"), F = F, pasilloSegundos = pasillo, misiones = {} }
local md = {
    "# Fase 07 · Tiempos por misión contra la hora límite",
    "",
    "Generado por `lune run tools/escena/medir07`: servicio automático de 2 horas (Fase 05), viajes cada",
    string.format(
        "20 s desde el andén de origen, transbordo a pie de %.1f s y 20 s de margen. F = %s.",
        pasillo,
        tostring(F)
    ),
    "",
    "| Misión | Hora límite (valle / pico) | Medio | Percentil 95 | Máximo | Dentro del límite |",
    "|---|---:|---:|---:|---:|---:|",
}
for _, par in Mision.FIJAS do
    local tiempos, dentro = {}, 0
    local t0 = 600
    while t0 < 2 * 3600 - 900 do
        local x = viaje(par[1], par[2], t0)
        if x then
            table.insert(tiempos, x)
            local franja = Reloj.franjaDeHora(horaEn(t0))
            local m = Mision.ruta(par[1], par[2], franja, false)
            if x <= m.limiteSegundos then
                dentro += 1
            end
        end
        t0 += 20
    end
    table.sort(tiempos)
    local suma = 0
    for _, x in tiempos do
        suma += x
    end
    local valle = Mision.ruta(par[1], par[2], "valle", false).limiteSegundos
    local pico = Mision.ruta(par[1], par[2], "pico_manana", false).limiteSegundos
    local fila = {
        origen = par[1],
        destino = par[2],
        limiteValle = valle,
        limitePico = pico,
        medio = suma / #tiempos,
        p95 = tiempos[math.ceil(#tiempos * 0.95)],
        maximo = tiempos[#tiempos],
        dentro = dentro / #tiempos,
        muestras = #tiempos,
    }
    table.insert(resultado.misiones, fila)
    table.insert(
        md,
        string.format(
            "| %s → %s | %.0f / %.0f s | %.0f s | %.0f s | %.0f s | %.0f %% |",
            DatosRed.Estaciones[par[1]].nombre,
            DatosRed.Estaciones[par[2]].nombre .. (if par[2] == "L9-01" then " (L9)" else ""),
            valle,
            pico,
            fila.medio,
            fila.p95,
            fila.maximo,
            fila.dentro * 100
        )
    )
end
fs.writeDir("evidencia/fase-07")
fs.writeFile("evidencia/fase-07/tiempos-misiones.json", serde.encode("json", resultado, true))
fs.writeFile("evidencia/fase-07/tiempos-misiones.md", table.concat(md, "\n") .. "\n")
print(table.concat(md, "\n"))
