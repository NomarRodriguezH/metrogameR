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
}
local ruta = GENERADORES[nn]
if not ruta then
    error("construir: no hay generador para la fase " .. nn)
end
mundo.modulo(ruta).generar(ws)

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
