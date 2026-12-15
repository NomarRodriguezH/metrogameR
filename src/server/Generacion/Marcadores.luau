--!strict
-- Escena de marcadores de la Fase 02: traza 3D por línea (coloreada por tipo de segmento),
-- estaciones como cajas de andén con su información, y portales de retorno de la rebanada.
-- Contrato de generador (Fase 00): generar(padre, opciones) -> Model. No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local Traza = require(Compartido.Traza)

local Marcadores = {}

export type Opciones = { lineas: { string }?, F: number?, paso: number? }

local COLOR_TIPO = {
    tunel = Color3.fromRGB(70, 70, 75),
    trinchera = Color3.fromRGB(120, 110, 95),
    elevado = Color3.fromRGB(20, 20, 20),
}

local function colorLinea(linea: string): Color3
    local hex = DatosRed.Lineas[linea].color_hex
    return Color3.fromHex(hex)
end

local function tipoEn(linea: string, sBase: number): string
    for _, g in DatosRed.Segmentos[linea] do
        if sBase >= g.desde_m and sBase < g.hasta_m then
            return g.tipo
        end
    end
    return "superficie"
end

local function barra(
    padre: Instance,
    nombre: string,
    a: Vector3,
    b: Vector3,
    grosor: number,
    color: Color3
): Part
    local p = Instance.new("Part")
    p.Name = nombre
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Color = color
    local largo = (b - a).Magnitude
    p.Size = Vector3.new(grosor, grosor, math.max(largo, 0.05))
    p.CFrame = CFrame.lookAt((a + b) / 2, b)
    p.Parent = padre
    return p
end

local function etiqueta(padre: Instance, texto: string)
    local bb = Instance.new("BillboardGui")
    bb.Name = "Etiqueta"
    bb.Size = UDim2.fromOffset(260, 90)
    bb.StudsOffset = Vector3.new(0, 30, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 6000
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 0.25
    t.BackgroundColor3 = Color3.new(1, 1, 1)
    t.TextColor3 = Color3.new(0, 0, 0)
    t.TextScaled = true
    t.Text = texto
    t.Parent = bb
    bb.Parent = padre
end

function Marcadores.generar(padre: Instance, opciones: Opciones?): Model
    local lineas = (opciones and opciones.lineas) or { "A", "9", "4", "7", "B" }
    local F = (opciones and opciones.F) or Escala.factor()
    local paso = (opciones and opciones.paso) or 60
    local mps = Config.v.MetrosPorStud

    local modelo = Instance.new("Model")
    modelo.Name = "Marcadores_Fase02"
    for _, ln in lineas do
        local tr = Traza.nuevo(ln, F)
        local carpeta = Instance.new("Folder")
        carpeta.Name = "Linea_" .. ln
        carpeta.Parent = modelo
        local largo = tr:longitud()
        local k = 0
        local d = 0
        while d < largo do
            local d2 = math.min(d + paso, largo)
            local tipo = tipoEn(ln, tr:sBase(tr:sReal((d + d2) / 2)))
            k += 1
            barra(
                carpeta,
                string.format("Via_%s_%04d", ln, k),
                tr:posicion(d),
                tr:posicion(d2),
                4,
                COLOR_TIPO[tipo] or colorLinea(ln)
            )
            d = d2
        end
        -- Estaciones: caja del andén a escala de avatar, orientada al rumbo.
        local idsLinea = DatosRed.Lineas[ln].estaciones
        for i, id in idsLinea do
            local info = tr:estacion(id)
            local e = DatosRed.Estaciones[id]
            local marco = tr:marco(info.d, 1)
            local caja = Instance.new("Part")
            caja.Name = "Estacion_" .. id
            caja.Anchored = true
            caja.CanCollide = false
            caja.Material = Enum.Material.SmoothPlastic
            caja.Color = colorLinea(ln)
            caja.Transparency = 0.3
            caja.Size = Vector3.new(
                Config.v.AnchoAndenMetros / mps * 2,
                1.1 / mps,
                Escala.moduloAStuds(Config.v.LongitudAndenMetros)
            )
            caja.CFrame = CFrame.new(tr:posicion(info.d)) * (marco - marco.Position)
            caja:SetAttribute("Estacion", id)
            caja:SetAttribute("DistanciaStuds", info.d)
            caja.Parent = carpeta
            local anterior = idsLinea[i - 1]
            local dPrev = if anterior then info.d - tr:estacion(anterior).d else 0
            etiqueta(
                caja,
                string.format(
                    "%s (%s)\n%s · %.0f m · andén %s\n%.0f studs desde la anterior",
                    e.nombre,
                    id,
                    e.tipo_estacion,
                    e.nivel_riel_m,
                    info.ladoAnden,
                    dPrev
                )
            )
        end
    end
    -- Portales de retorno de la rebanada (H-16).
    local portales = { { "A", "LA-03", 1 }, { "9", "L9-01", 1 } }
    for _, p in portales do
        local ln, id, sentido = p[1], p[2], p[3]
        if table.find(lineas, ln) then
            local tr = Traza.nuevo(ln, F)
            local d = tr:estacion(id).d
                + sentido
                    * Escala.metrosAStuds(Config.v.DistanciaPortalLimiteMetros)
                    * Escala.factor()
                    / F
            local portal = Instance.new("Part")
            portal.Name = "Portal_" .. ln
            portal.Anchored = true
            portal.CanCollide = false
            portal.Color = Color3.fromRGB(255, 150, 0)
            portal.Transparency = 0.4
            portal.Size = Vector3.new(60, 40, 4)
            portal.CFrame = tr:marco(d, 1) + Vector3.new(0, 20, 0)
            portal.Parent = modelo
            etiqueta(portal, "Portal de retorno · Línea " .. ln)
        end
    end
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return Marcadores
