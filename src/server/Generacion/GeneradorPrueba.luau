--!strict
-- Generador de prueba de la Fase 00: un andén de 150 m y 3 carros en cajas grises.
-- Contrato de generador: generar(padre, opciones) -> Model. No toca servicios.
-- Sirve para probar la cadena N3 (escena fuera del motor) y N4 (captura de evidencia).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)

local GeneradorPrueba = {}

export type Opciones = {
    carros: number?,
}

local function caja(padre: Instance, nombre: string, tamano: Vector3, cframe: CFrame, color: Color3): Part
    local p = Instance.new("Part")
    p.Name = nombre
    p.Anchored = true
    p.Size = tamano
    p.CFrame = cframe
    p.Color = color
    p.Material = Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = padre
    return p
end

function GeneradorPrueba.generar(padre: Instance, opciones: Opciones?): Model
    local mps = Config.v.MetrosPorStud
    local largoAnden = Config.v.LongitudAndenMetros / mps
    local largoCarro = Config.v.LongitudCarroMetros / mps
    local carros = (opciones and opciones.carros) or 3

    local modelo = Instance.new("Model")
    modelo.Name = "EscenaPrueba_Fase00"

    -- Andén: 150 m de largo, 4 m de ancho y 1.1 m de alto, a escala de avatar.
    caja(
        modelo,
        "Anden",
        Vector3.new(largoAnden, 1.1 / mps, 4 / mps),
        CFrame.new(0, (1.1 / mps) / 2, 0),
        Color3.fromRGB(150, 150, 145)
    )
    -- Línea amarilla de seguridad.
    caja(
        modelo,
        "LineaAmarilla",
        Vector3.new(largoAnden, 0.05, 0.3 / mps),
        CFrame.new(0, 1.1 / mps + 0.025, -(4 / mps) / 2 + 0.6 / mps),
        Color3.fromRGB(240, 200, 0)
    )
    -- Vía: dos rieles junto al andén.
    local zVia = -(4 / mps) / 2 - (1.5 / mps)
    for i, dz in { -0.7175 / mps, 0.7175 / mps } do
        caja(
            modelo,
            "Riel" .. i,
            Vector3.new(largoAnden * 1.4, 0.15 / mps, 0.07 / mps),
            CFrame.new(0, 0.1, zVia + dz),
            Color3.fromRGB(90, 90, 95)
        )
    end
    -- Carros: cajas de 2.5 m de ancho y 3.6 m de alto con separación de 0.5 m.
    local anchoCarro, altoCarro = 2.5 / mps, 3.6 / mps
    local inicio = -largoAnden / 2 + largoCarro / 2 + 2
    for i = 1, carros do
        local x = inicio + (i - 1) * (largoCarro + 0.5 / mps)
        caja(
            modelo,
            "Carro" .. i,
            Vector3.new(largoCarro, altoCarro, anchoCarro),
            CFrame.new(x, 0.4 / mps + altoCarro / 2, zVia),
            Color3.fromRGB(152, 29, 151)
        )
    end

    modelo.Parent = padre
    return modelo
end

return GeneradorPrueba
