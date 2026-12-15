--!nocheck
-- Fase 03 §3.8: mediciones por escala (N3) → evidencia/fase-03/mediciones.json y mediciones.md.
-- Uso: lune run tools/escena/medir
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Cargador = require("../../tests/arnes/Cargador")
local mundo = Cargador.nuevo(".")
local ws = mundo.juego:GetService("Workspace")
local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
local Cinematica = mundo.modulo("ReplicatedStorage.Compartido.CinematicaSimple")
local Geo = mundo.modulo("ReplicatedStorage.Compartido.GeometriaRebanada")
local Escena03 = mundo.modulo("ServerScriptService.Servidor.Generacion.Escena03")

local mps = Config.v.MetrosPorStud
local resultado = {
    fecha = os.date("%Y-%m-%d"),
    nivel = "N3 (fuera del motor, Lune); las columnas de Studio (N6) quedan en null hasta la vuelta",
    metrosPorStud = mps,
    presupuestoInstanciasPorBloque = Config.v.PresupuestoInstanciasPorBloque,
    escalas = {},
}

local function redondear(x, n)
    local f = 10 ^ (n or 1)
    return math.floor(x * f + 0.5) / f
end

-- Comparación de la Fase 03: se conservan las tres candidatas aunque el dueño ya fijó F = 2.
local ESCALAS_COMPARADAS = { 1.5, 2, 2.5 }
for _, F in ESCALAS_COMPARADAS do
    local geo = Geo.nuevo(F)
    local e = Cinematica.simular(geo.ruta, 1)
    local tramos = {}
    for _, r in e.registro do
        table.insert(tramos, {
            tramo = r.desde .. " → " .. r.hasta,
            via = r.via,
            simuladoSegundos = redondear(r.llegada - r.salida),
            servidorStudioSegundos = nil,
        })
    end
    local largoVia = {}
    for linea, r in geo.rangos do
        largoVia[linea] = redondear(math.abs(r.d1 - r.d0), 0)
    end
    local tr = geo.trazas.A
    local entre = {
        ["LA-01 → LA-02"] = redondear(math.abs(tr:estacion("LA-02").d - tr:estacion("LA-01").d), 0),
        ["LA-02 → LA-03"] = redondear(math.abs(tr:estacion("LA-03").d - tr:estacion("LA-02").d), 0),
    }
    local porHipotesis = {}
    local transbordo = nil
    for _, hip in { "A", "B" } do
        local escena = Escena03.generar(ws, { escala = F, hipotesis = hip })
        local bloques = {}
        local total = 0
        local maxOrigen = 0
        for _, hijo in escena:GetChildren() do
            local subbloques = hijo:GetChildren()
            local tieneBloques = false
            for _, b in subbloques do
                if b:IsA("Model") then
                    tieneBloques = true
                    local n = 0
                    for _, x in b:GetDescendants() do
                        if x:IsA("BasePart") then
                            n += 1
                        end
                    end
                    bloques[hijo.Name .. "/" .. b.Name] = n
                end
            end
            if not tieneBloques then
                local n = 0
                for _, x in hijo:GetDescendants() do
                    if x:IsA("BasePart") then
                        n += 1
                    end
                end
                if hijo:IsA("BasePart") then
                    n += 1
                end
                bloques[hijo.Name] = n
            end
        end
        for _, x in escena:GetDescendants() do
            if x:IsA("BasePart") then
                total += 1
                local p = x.CFrame.Position
                maxOrigen = math.max(maxOrigen, math.sqrt(p.X * p.X + p.Z * p.Z))
            end
        end
        local maxBloque, nombreMax = 0, ""
        for nombre, n in bloques do
            if n > maxBloque then
                maxBloque, nombreMax = n, nombre
            end
        end
        local pasillo = escena:FindFirstChild("Pasillo_LA-01_L9-01")
        transbordo = {
            largoRecorridoStuds = redondear(pasillo:GetAttribute("LargoRecorridoStuds"), 0),
            largoObjetivoStuds = redondear(pasillo:GetAttribute("LargoObjetivoStuds"), 0),
            caminataSimuladaSegundos = redondear(pasillo:GetAttribute("TiempoCaminataSegundos")),
            caminataStudioSegundos = nil,
        }
        porHipotesis[hip] = {
            partesTotales = total,
            edificios = escena.Ciudad:GetAttribute("Edificios"),
            bloqueMayor = { nombre = nombreMax, partes = maxBloque },
            bloquesSobrePresupuesto = (function()
                local lista = {}
                for nombre, n in bloques do
                    if n > Config.v.PresupuestoInstanciasPorBloque then
                        table.insert(lista, nombre .. " (" .. n .. ")")
                    end
                end
                table.sort(lista)
                return lista
            end)(),
            instanciasPorBloque = bloques,
            distanciaMaximaOrigenStuds = redondear(maxOrigen, 0),
        }
        escena:Destroy()
    end
    table.insert(resultado.escalas, {
        F = F,
        tramos = tramos,
        distanciaEntreEstacionesStuds = entre,
        longitudViaStuds = largoVia,
        transbordoPantitlanA9 = transbordo,
        hipotesis = porHipotesis,
        fpsStudio = nil,
    })
end

fs.writeDir("evidencia/fase-03")
fs.writeFile("evidencia/fase-03/mediciones.json", serde.encode("json", resultado, true))

-- Tabla en Markdown para el informe.
local md = {
    "# Fase 03 · Mediciones por escala (N3)",
    "",
    "Generado por `lune run tools/escena/medir` el " .. resultado.fecha .. ". Las columnas de Studio (N6)",
    "se llenan con la vuelta de la sesión de Windows.",
    "",
    "| Medición | F = 1.5 | F = 2 | F = 2.5 |",
    "|---|---:|---:|---:|",
}
local function fila(nombre, fn)
    local celdas = {}
    for _, e in resultado.escalas do
        table.insert(celdas, tostring(fn(e)))
    end
    table.insert(md, "| " .. nombre .. " | " .. table.concat(celdas, " | ") .. " |")
end
for i = 1, 6 do
    fila("Viaje " .. resultado.escalas[1].tramos[i].tramo .. " (s, simulado)", function(e)
        return e.tramos[i].simuladoSegundos
    end)
end
fila("Pantitlán A → 9 a pie (s, simulado)", function(e)
    return e.transbordoPantitlanA9.caminataSimuladaSegundos
end)
fila("Recorrido del transbordo (studs)", function(e)
    return e.transbordoPantitlanA9.largoRecorridoStuds
end)
fila("LA-01 → LA-02 (studs)", function(e)
    return e.distanciaEntreEstacionesStuds["LA-01 → LA-02"]
end)
fila("LA-02 → LA-03 (studs)", function(e)
    return e.distanciaEntreEstacionesStuds["LA-02 → LA-03"]
end)
fila("Vía generada A / 9 (studs)", function(e)
    return e.longitudViaStuds.A .. " / " .. e.longitudViaStuds["9"]
end)
for _, hip in { "A", "B" } do
    fila("Hipótesis " .. hip .. ": partes totales", function(e)
        return e.hipotesis[hip].partesTotales
    end)
    fila("Hipótesis " .. hip .. ": bloque mayor", function(e)
        local b = e.hipotesis[hip].bloqueMayor
        return b.partes .. " (" .. b.nombre .. ")"
    end)
    fila("Hipótesis " .. hip .. ": bloques sobre presupuesto", function(e)
        return #e.hipotesis[hip].bloquesSobrePresupuesto
    end)
    fila("Hipótesis " .. hip .. ": distancia máxima al origen (studs)", function(e)
        return e.hipotesis[hip].distanciaMaximaOrigenStuds
    end)
end
fila("Tiempo medido en Studio (N6)", function()
    return "pendiente"
end)
fila("Cuadros por segundo, celular de gama baja (N6)", function()
    return "pendiente"
end)
fs.writeFile("evidencia/fase-03/mediciones.md", table.concat(md, "\n") .. "\n")
print(table.concat(md, "\n"))
