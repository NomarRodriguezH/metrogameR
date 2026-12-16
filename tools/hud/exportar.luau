--!nocheck
-- Fase 17 · Vuelca a JSON el árbol de cada pantalla del HUD (tests/arnes/PantallasHUD) para que
-- tools/hud/render.py las acomode y dibuje en las cuatro resoluciones de prueba.
-- Uso: lune run tools/hud/exportar [salida.json]   (por omisión build/hud/pantallas.json)

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Cargador = require("../../tests/arnes/Cargador")
local PantallasHUD = require("../../tests/arnes/PantallasHUD")

local mundo = Cargador.nuevo(".")
local salida = process.args[1] or "build/hud/pantallas.json"

local function color(c)
    return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end
local function udim2(u)
    return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset }
end

local function nodo(x)
    local n = { clase = x.ClassName, nombre = x.Name, hijos = {} }
    if x:IsA("GuiObject") then
        n.visible = x.Visible
        n.tam = udim2(x.Size)
        n.pos = udim2(x.Position)
        n.ancla = { x.AnchorPoint.X, x.AnchorPoint.Y }
        n.fondo = color(x.BackgroundColor3)
        n.transp = x.BackgroundTransparency
        n.z = x.ZIndex
        n.orden = x.LayoutOrder
        n.auto = x.AutomaticSize.Name
        n.recorta = x.ClipsDescendants or x:IsA("ScrollingFrame")
        n.rotacion = x.Rotation
        if x:IsA("TextLabel") or x:IsA("TextButton") or x:IsA("TextBox") then
            n.texto = x.Text
            if x:IsA("TextBox") and x.Text == "" then
                n.texto = x.PlaceholderText
                n.colorTexto = color(x.PlaceholderColor3)
            else
                n.colorTexto = color(x.TextColor3)
            end
            n.tamTexto = x.TextSize
            n.peso = x.FontFace.Weight.Name
            n.alineaX = x.TextXAlignment.Name
            n.alineaY = x.TextYAlignment.Name
            n.envuelve = x.TextWrapped
            n.boton = x:IsA("GuiButton") or x:IsA("TextBox")
        end
    elseif x:IsA("UIListLayout") then
        n.direccion = x.FillDirection.Name
        n.espacio = x.Padding.Offset
        n.alineaH = x.HorizontalAlignment.Name
        n.alineaV = x.VerticalAlignment.Name
    elseif x:IsA("UIGridLayout") then
        n.celda = { x.CellSize.X.Offset, x.CellSize.Y.Offset }
        n.espacioCelda = { x.CellPadding.X.Offset, x.CellPadding.Y.Offset }
    elseif x:IsA("UIPadding") then
        n.relleno = { x.PaddingTop.Offset, x.PaddingBottom.Offset, x.PaddingLeft.Offset, x.PaddingRight.Offset }
    elseif x:IsA("UICorner") then
        n.radio = { x.CornerRadius.Scale, x.CornerRadius.Offset }
    elseif x:IsA("UIStroke") then
        n.color = color(x.Color)
        n.grosor = x.Thickness
    elseif x:IsA("UIScale") then
        n.escala = x.Scale
    elseif x:IsA("UISizeConstraint") then
        local function f(v)
            return if v == math.huge or v ~= v or v > 1e30 then nil else v
        end
        n.max = { f(x.MaxSize.X), f(x.MaxSize.Y) }
    end
    for _, h in x:GetChildren() do
        table.insert(n.hijos, nodo(h))
    end
    return n
end

local lista = {}
for _, d in PantallasHUD.DISPOSITIVOS do
    for _, p in PantallasHUD.armar(mundo, d) do
        table.insert(lista, { nombre = p.nombre, dispositivo = d.clave, arbol = nodo(p.gui) })
    end
end
local carpeta = salida:match("^(.*)/[^/]+$")
if carpeta and not fs.isDir(carpeta) then
    fs.writeDir(carpeta)
end
fs.writeFile(salida, serde.encode("json", { dispositivos = PantallasHUD.DISPOSITIVOS, pantallas = lista }))
print(string.format("[hud] %d pantallas → %s", #lista, salida))
