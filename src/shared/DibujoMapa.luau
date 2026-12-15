--!strict
-- Mapa de la rebanada dibujado con Frame (Fase 06 §3.9 y Fase 07, tecla Tab): las 12 líneas desde
-- DatosRed, atenuadas, y las estaciones de la rebanada resaltadas con su nombre. Sirve en una
-- SurfaceGui (vestíbulo) o en una ScreenGui (cliente). proporcion = ancho / alto del lienzo.

local DatosRed = require(script.Parent.DatosRed)

local DibujoMapa = {}

function DibujoMapa.dibujar(lienzo: Instance, proporcion: number, fuente: Font?)
    local xmin, xmax, ymin, ymax = math.huge, -math.huge, math.huge, -math.huge
    for _, plano in DatosRed.Trazas do
        for i = 1, #plano, 2 do
            xmin, xmax = math.min(xmin, plano[i]), math.max(xmax, plano[i])
            ymin, ymax = math.min(ymin, plano[i + 1]), math.max(ymax, plano[i + 1])
        end
    end
    local margen = 0.05
    local function aUI(x: number, y: number): (number, number)
        return margen + (1 - 2 * margen) * (x - xmin) / (xmax - xmin),
            margen + (1 - 2 * margen) * (1 - (y - ymin) / (ymax - ymin))
    end
    local rebanada = {}
    for _, id in DatosRed.Rebanada do
        rebanada[DatosRed.Estaciones[id].linea] = true
    end
    for linea, plano in DatosRed.Trazas do
        local color = Color3.fromHex(DatosRed.Lineas[linea].color_hex)
        local activa = rebanada[linea] ~= nil
        local i = 1
        while i + 12 <= #plano do
            local x0, y0 = aUI(plano[i], plano[i + 1])
            local j = math.min(i + 12, #plano - 1)
            local x1, y1 = aUI(plano[j], plano[j + 1])
            local dx, dy = (x1 - x0) * proporcion, y1 - y0
            local f = Instance.new("Frame")
            f.Name = "Tramo"
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.fromScale((x0 + x1) / 2, (y0 + y1) / 2)
            f.Size = UDim2.new(math.sqrt(dx * dx + dy * dy) / proporcion, 0, 0, if activa then 6 else 3)
            f.Rotation = math.deg(math.atan2(dy, dx))
            f.BorderSizePixel = 0
            f.BackgroundColor3 = color
            f.BackgroundTransparency = if activa then 0 else 0.6
            f.Parent = lienzo
            i = j
        end
    end
    for _, id in DatosRed.Rebanada do
        local e = DatosRed.Estaciones[id]
        local u, v = aUI(e.x_m, e.y_m)
        local punto = Instance.new("Frame")
        punto.Name = "Estacion"
        punto.AnchorPoint = Vector2.new(0.5, 0.5)
        punto.Position = UDim2.fromScale(u, v)
        punto.Size = UDim2.fromOffset(12, 12)
        punto.BackgroundColor3 = Color3.new(1, 1, 1)
        punto.BorderSizePixel = 2
        punto.Parent = lienzo
        local nombre = Instance.new("TextLabel")
        nombre.Position = UDim2.new(u, 8, v, -8)
        nombre.Size = UDim2.fromOffset(180, 18)
        nombre.BackgroundTransparency = 1
        nombre.TextXAlignment = Enum.TextXAlignment.Left
        nombre.TextScaled = true
        if fuente then
            nombre.FontFace = fuente
        end
        nombre.TextColor3 = Color3.fromRGB(20, 20, 20)
        nombre.Text = e.nombre
        nombre.Parent = lienzo
    end
end

return DibujoMapa
