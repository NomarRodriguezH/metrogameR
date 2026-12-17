--!nocheck
-- Fase 19 · Anexos del reporte de cierre: Config v1 completo (evidencia/fase-19/config-v1.md) a
-- partir de Config.definiciones. Uso: lune run tools/evidencia/anexos19
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Cargador = require("../../tests/arnes/Cargador")

local mundo = Cargador.nuevo(".")
local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")

local function texto(v)
    if type(v) == "table" then
        return (serde.encode("json", v):gsub("|", "/"))
    end
    return tostring(v)
end

local grupos, orden = {}, {}
for _, d in Config.definiciones do
    local g = d.grupo or "General"
    if not grupos[g] then
        grupos[g] = {}
        table.insert(orden, g)
    end
    table.insert(grupos[g], d)
end
local L = {
    "# Config v1 de la rebanada (Fase 19, generado)",
    "",
    "Generado por `tools/evidencia/anexos19.luau` desde `src/shared/Config.luau`. Es el `Config`",
    "congelado como v1 de la rebanada: cada valor con su propósito y la nota que explica de dónde",
    "salió o por qué cambió (ver también `docs/decisiones.md`).",
    "",
    string.format("Total: %d variables en %d grupos.", #Config.definiciones, #orden),
    "",
}
for _, g in orden do
    table.insert(L, "## " .. g)
    table.insert(L, "")
    table.insert(L, "| Variable | Valor | Unidad | Propósito | Nota |")
    table.insert(L, "|---|---|---|---|---|")
    for _, d in grupos[g] do
        local function limpio(s)
            return (tostring(s or ""):gsub("|", "/"):gsub("\n", " "))
        end
        table.insert(L, string.format("| `%s` | %s | %s | %s | %s |", d.nombre, limpio(texto(d.valor)), limpio(d.unidad), limpio(d.proposito), limpio(d.nota)))
    end
    table.insert(L, "")
end
fs.writeFile("evidencia/fase-19/config-v1.md", table.concat(L, "\n"))
print(string.format("[anexos] config-v1.md: %d variables", #Config.definiciones))
