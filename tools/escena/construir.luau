--!nocheck
-- N3: construye la escena fuera del motor con @lune/roblox y la guarda como .rbxl.
-- También exporta la geometría a JSON para las capturas N4 (tools/evidencia/capturar.js).
-- Uso: lune run tools/escena/construir [NN]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Cargador = require("../../tests/arnes/Cargador")

local nn = process.args[1] or "00"
local mundo = Cargador.nuevo(".")
local ws = mundo.juego:GetService("Workspace")
-- Cada fase construye su escena con su generador (sin servicios de juego).
local GENERADORES = {
    ["00"] = "ServerScriptService.Servidor.Generacion.GeneradorPrueba",
    ["02"] = "ServerScriptService.Servidor.Generacion.Marcadores",
    ["03"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["04"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["05"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["06"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["08"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["09"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["10"] = "ServerScriptService.Servidor.Generacion.Escena03",
    ["13"] = "ServerScriptService.Servidor.Generacion.Escena13",
    ["14"] = "ServerScriptService.Servidor.Generacion.Escena14",
    ["15"] = "ServerScriptService.Servidor.Generacion.Escena15",
}
local ruta = GENERADORES[nn]
if not ruta then
    error("construir: no hay generador para la fase " .. nn)
end
local sufijo = nn
local camaras = nil
if nn == "03" then
    -- Variante: escala F e hipótesis de ciudad. Uso: lune run tools/escena/construir 03 2 A
    local F = tonumber(process.args[2] or "2")
    local hip = process.args[3] or "A"
    sufijo = string.format("03-F%s-%s", tostring(F), hip)
    local escena = mundo.modulo(ruta).generar(ws, { escala = F, hipotesis = hip })
    camaras = require("./camaras03")(mundo, escena, F, hip)
elseif nn == "05" then
    -- Ciclo de luz: escena completa con una cámara por franja (criterio 5).
    local escena = mundo.modulo(ruta).generar(ws)
    camaras = require("./camaras05")(mundo, escena)
elseif nn == "06" then
    -- Estaciones con ADN (criterio 2) y conos de vista para la Fase 12.
    local escena = mundo.modulo(ruta).generar(ws)
    camaras = require("./camaras06")(mundo, escena)
    local Andenes = mundo.modulo("ServerScriptService.Servidor.Generacion.GeneradorAndenes")
    local conos = {}
    for id, r in Andenes.resultados do
        conos[id] = r.conosVista
    end
    fs.writeDir("evidencia/fase-06")
    fs.writeFile("evidencia/fase-06/conos-vista.json", serde.encode("json", conos, true))
elseif nn == "08" then
    -- Andenes en hora pico con NPC (sin ciudad).
    local escena = mundo.modulo(ruta).generar(ws, { ciudad = false })
    camaras = require("./camaras08")(mundo, escena)
elseif nn == "09" then
    -- Cabina del FM-86 y VISUCAB en sus estados (sin ciudad).
    local escena = mundo.modulo(ruta).generar(ws, { ciudad = false })
    camaras = require("./camaras09")(mundo, escena)
elseif nn == "10" then
    -- Agua al máximo y objeto en la vía (con ciudad, para ver la superficie).
    local escena = mundo.modulo(ruta).generar(ws, { ciudad = false })
    camaras = require("./camaras10")(mundo, escena)
elseif nn == "13" then
    -- Jamaica L4: estación desde el ADN y el tren de paso detenido con puertas abiertas.
    local escena = mundo.modulo(ruta).generar(ws, { escala = 2, hipotesis = "A" })
    camaras = require("./camaras13")(mundo, escena)
elseif nn == "14" then
    -- Auditorio L7: estación profunda desde el ADN, acceso largo y tren de paso detenido.
    local escena = mundo.modulo(ruta).generar(ws, { escala = 2 })
    camaras = require("./camaras14")(mundo, escena)
elseif nn == "15" then
    -- Corredor B en Ecatepec: vía, estaciones en volumen simple y avenida (sin mallas importadas).
    local escena = mundo.modulo(ruta).generar(ws, { escala = 2, hipotesis = "A" })
    camaras = require("./camaras15")(mundo, escena)
elseif nn == "04" then
    -- Escena en gris con un tren en cada estación y las puertas abiertas (criterio 2).
    local escena = mundo.modulo(ruta).generar(ws, { ciudad = false })
    camaras = require("./camaras04")(mundo, escena)
else
    mundo.modulo(ruta).generar(ws)
end
nn = sufijo

fs.writeDir("build")
fs.writeFile("build/escena-" .. nn .. ".rbxl", roblox.serializePlace(mundo.juego))

-- Exportación de piezas para el visor three.js.
local piezas = {}
local conteo = { instancias = 0, partes = 0 }
for _, inst in mundo.juego:GetService("Workspace"):GetDescendants() do
    conteo.instancias += 1
    if inst:IsA("BasePart") then
        conteo.partes += 1
        local forma = "Block"
        if inst:IsA("Part") then
            forma = inst.Shape.Name
        end
        local c = { inst.CFrame:GetComponents() }
        table.insert(piezas, {
            nombre = inst:GetFullName(),
            forma = forma,
            tamano = { inst.Size.X, inst.Size.Y, inst.Size.Z },
            cframe = c,
            color = { inst.Color.R, inst.Color.G, inst.Color.B },
            material = inst.Material.Name,
            transparencia = inst.Transparency,
        })
    end
end
fs.writeDir("evidencia/escena")
if camaras then
    fs.writeFile("evidencia/escena/camaras-" .. nn .. ".json", serde.encode("json", camaras, true))
end
fs.writeFile(
    "evidencia/escena/escena-" .. nn .. ".json",
    serde.encode("json", { piezas = piezas, conteo = conteo })
)
print(
    string.format(
        "Escena %s: %d instancias, %d partes → build/escena-%s.rbxl",
        nn,
        conteo.instancias,
        conteo.partes,
        nn
    )
)
