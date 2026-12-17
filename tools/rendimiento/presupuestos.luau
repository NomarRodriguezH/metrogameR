--!nocheck
-- Fase 18 §3.2 · Reporte automático de presupuestos por bloque (N3): genera las escenas de la
-- rebanada en Lune (con la ciudad de mallas simulada, como las pruebas N3) y cuenta por bloque
-- instancias, partes, triángulos, texturas, materiales y luces (con sombra). Compara con
-- Config.Presupuesto*PorBloque y marca el bloque más denso.
-- Escribe evidencia/fase-18/presupuestos.json y presupuestos.md.
-- Uso: lune run tools/rendimiento/presupuestos
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Cargador = require("../../tests/arnes/Cargador")

-- Triángulos aproximados por forma de Part (Roblox no los expone; valores de la malla base).
local TRIS_FORMA = { Block = 12, Wedge = 8, CornerWedge = 6, Cylinder = 76, Ball = 224 }

local function importacion(mundo, corredores)
    local roblox = mundo.roblox
    local CiudadMallas = mundo.modulo("ReplicatedStorage.Compartido.CiudadMallas")
    local carpeta = roblox.Instance.new("Folder")
    carpeta.Name = "CiudadImportada"
    for _, corredor in corredores do
        local modelo = roblox.Instance.new("Model")
        modelo.Name = corredor
        modelo.Parent = carpeta
        for _, m in CiudadMallas.mallas(corredor) do
            local p = roblox.Instance.new("MeshPart")
            p.Name = m.nombre
            p:SetAttribute("Triangulos", m.triangulos)
            p.Parent = modelo
        end
    end
    return carpeta
end

local function triangulosDe(mallas, nombre)
    return mallas[nombre] or 0
end

local function contar(mundo, escena, mallas)
    local Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    -- Celda de 500 m reales en studs (F = 2): la vía y lo que no es estación ni ciudad se agrupa así.
    local celda = 500 / Config.v.MetrosPorStud / 2
    local bloques = {}
    local function enCelda(nombre, x)
        local base = x
        while base and not base:IsA("BasePart") do
            base = base.Parent
        end
        if base and base:IsA("BasePart") then
            local pos = base.CFrame.Position
            return string.format(
                "%s · celda %d,%d",
                nombre,
                math.floor(pos.X / celda),
                math.floor(pos.Z / celda)
            )
        end
        return nombre
    end
    local function bloqueDe(x)
        local nombreMalla = string.match(x.Name, "^(.-)__")
        if x:IsA("MeshPart") and nombreMalla then
            return "ciudad " .. nombreMalla
        end
        local a = x
        while a and a ~= escena do
            local id = string.match(a.Name, "^Estacion_(.+)$")
            if id then
                return "estación " .. id
            end
            if a.Parent == escena then
                return if string.match(a.Name, "^Via") then enCelda(a.Name, x) else a.Name
            end
            a = a.Parent
        end
        return escena.Name
    end
    for _, x in escena:GetDescendants() do
        local b = bloqueDe(x)
        local r = bloques[b]
        if not r then
            r = {
                bloque = b,
                instancias = 0,
                partes = 0,
                mallas = 0,
                triangulos = 0,
                texturas = 0,
                materiales = {},
                luces = 0,
                sombras = 0,
            }
            bloques[b] = r
        end
        r.instancias += 1
        if x:IsA("BasePart") then
            r.partes += 1
            r.materiales[x.Material.Name] = true
            if x:IsA("MeshPart") then
                r.mallas += 1
                r.triangulos += x:GetAttribute("Triangulos") or triangulosDe(mallas, x.Name)
            elseif x:IsA("Part") then
                r.triangulos += TRIS_FORMA[x.Shape.Name] or 12
            else
                r.triangulos += 12
            end
        elseif x:IsA("Decal") or x:IsA("Texture") or x:IsA("SurfaceAppearance") then
            r.texturas += 1
        elseif x:IsA("PointLight") or x:IsA("SpotLight") or x:IsA("SurfaceLight") then
            r.luces += 1
            if x.Shadows then
                r.sombras += 1
            end
        end
    end
    local lista = {}
    for _, r in bloques do
        local n = 0
        for _ in r.materiales do
            n += 1
        end
        r.materiales = n
        table.insert(lista, r)
    end
    table.sort(lista, function(a, b)
        return a.instancias > b.instancias
    end)
    return lista
end

local ESCENAS = {
    {
        nombre = "Escena03 · Pantitlán A y 9, Agrícola Oriental, Canal de San Juan (con ciudad LA y L9)",
        modulo = "Escena03",
        corredores = { "LA", "L9", "horizonte" },
    },
    {
        nombre = "Escena13 · Jamaica L4 (con ciudad JAM)",
        modulo = "Escena13",
        corredores = { "JAM", "horizonte" },
    },
    { nombre = "Escena14 · Auditorio L7", modulo = "Escena14", corredores = {} },
    {
        nombre = "Escena15 · Corredor B (con ciudad LB)",
        modulo = "Escena15",
        corredores = { "LB", "horizonte" },
    },
}

local salida = { fecha = os.date("%Y-%m-%d"), nivel = "N3 (Lune)", escenas = {} }
local Config
for _, e in ESCENAS do
    local mundo = Cargador.nuevo(".")
    Config = mundo.modulo("ReplicatedStorage.Compartido.Config")
    local ws = mundo.juego:GetService("Workspace")
    local Escena = mundo.modulo("ServerScriptService.Servidor.Generacion." .. e.modulo)
    local inicio = os.clock()
    local ok, escena =
        pcall(Escena.generar, ws, { escala = 2, hipotesis = "A", mallas = importacion(mundo, e.corredores) })
    if not ok then
        error(e.modulo .. ": " .. tostring(escena))
    end
    local generacion = os.clock() - inicio
    local bloques = contar(mundo, escena, {})
    local total = { instancias = 0, partes = 0, triangulos = 0, luces = 0, sombras = 0 }
    for _, b in bloques do
        for k in total do
            total[k] += b[k]
        end
    end
    table.insert(
        salida.escenas,
        { nombre = e.nombre, generacionSegundos = generacion, total = total, bloques = bloques }
    )
    print(
        string.format(
            "[presupuestos] %s: %d instancias, %d triángulos, %d luces (%d con sombra), %.1f s",
            e.modulo,
            total.instancias,
            total.triangulos,
            total.luces,
            total.sombras,
            generacion
        )
    )
end

local P = {
    instancias = Config.v.PresupuestoInstanciasPorBloque,
    triangulos = Config.v.PresupuestoTriangulosPorBloque,
    texturas = Config.v.PresupuestoTexturasPorBloque,
}
salida.presupuestos = P
local masDenso = nil
local excedidos = {}
for _, esc in salida.escenas do
    for _, b in esc.bloques do
        b.excede = {}
        for k, lim in P do
            if b[k] > lim then
                table.insert(b.excede, k)
            end
        end
        if #b.excede > 0 then
            table.insert(
                excedidos,
                {
                    escena = esc.nombre,
                    bloque = b.bloque,
                    excede = table.concat(b.excede, ", "),
                    instancias = b.instancias,
                    triangulos = b.triangulos,
                }
            )
        end
        if not masDenso or b.triangulos > masDenso.triangulos then
            masDenso = {
                escena = esc.nombre,
                bloque = b.bloque,
                triangulos = b.triangulos,
                instancias = b.instancias,
            }
        end
    end
end
salida.masDenso = masDenso
-- Estaciones generadas en el juego (las lee el plano de la red, tools/evidencia/mapa_red.py).
local generadas = {}
for _, esc in salida.escenas do
    for _, b in esc.bloques do
        local id = string.match(b.bloque, "^estación (.+)$")
        if id and not table.find(generadas, id) then
            table.insert(generadas, id)
        end
    end
end
table.sort(generadas)
if not fs.isDir("evidencia/generacion") then
    fs.writeDir("evidencia/generacion")
end
fs.writeFile("evidencia/generacion/estaciones_generadas.json", serde.encode("json", generadas))
salida.excedidos = excedidos
fs.writeFile("evidencia/fase-18/presupuestos.json", serde.encode("json", salida, true))

local L = {
    "# Presupuestos por bloque (Fase 18 §3.2, N3)",
    "",
    "Generado por `tools/rendimiento/presupuestos.luau`: escenas generadas en Lune con la ciudad de",
    "mallas simulada (triángulos del manifiesto). Triángulos de Part aproximados por forma (bloque 12,",
    "cuña 8, cilindro 76, esfera 224). Presupuestos de `Config`: " .. string.format(
        "%d instancias, %d triángulos y %d texturas por bloque.",
        P.instancias,
        P.triangulos,
        P.texturas
    ),
    "",
    string.format(
        "**Bloque más denso (triángulos):** %s · %s · %d triángulos, %d instancias.",
        masDenso.escena,
        masDenso.bloque,
        masDenso.triangulos,
        masDenso.instancias
    ),
    "",
}
for _, esc in salida.escenas do
    table.insert(L, "## " .. esc.nombre)
    table.insert(L, "")
    table.insert(
        L,
        string.format(
            "Total: %d instancias, %d partes, %d triángulos, %d luces (%d con sombra). Generación en Lune: %.1f s.",
            esc.total.instancias,
            esc.total.partes,
            esc.total.triangulos,
            esc.total.luces,
            esc.total.sombras,
            esc.generacionSegundos
        )
    )
    table.insert(L, "")
    table.insert(
        L,
        "| Bloque | Instancias | Partes | Mallas | Triángulos | Texturas | Materiales | Luces (sombra) | Excede |"
    )
    table.insert(L, "|---|---:|---:|---:|---:|---:|---:|---:|---|")
    for i, b in esc.bloques do
        if i > 25 then
            table.insert(
                L,
                string.format("| … %d bloques más, todos dentro | | | | | | | | |", #esc.bloques - 25)
            )
            break
        end
        table.insert(
            L,
            string.format(
                "| %s | %d | %d | %d | %d | %d | %d | %d (%d) | %s |",
                b.bloque,
                b.instancias,
                b.partes,
                b.mallas,
                b.triangulos,
                b.texturas,
                b.materiales,
                b.luces,
                b.sombras,
                if #b.excede > 0 then table.concat(b.excede, ", ") else "—"
            )
        )
    end
    table.insert(L, "")
end
table.insert(L, "## Bloques fuera de presupuesto")
table.insert(L, "")
if #excedidos == 0 then
    table.insert(L, "Ninguno.")
else
    for _, x in excedidos do
        table.insert(
            L,
            string.format(
                "- %s · %s: excede %s (%d instancias, %d triángulos).",
                x.escena,
                x.bloque,
                x.excede,
                x.instancias,
                x.triangulos
            )
        )
    end
end
fs.writeFile("evidencia/fase-18/presupuestos.md", table.concat(L, "\n") .. "\n")
print("[presupuestos] evidencia/fase-18/presupuestos.md")
