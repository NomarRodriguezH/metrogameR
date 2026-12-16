--!strict
-- Escena en gris de la Fase 03: vía de A y 9, andenes, pasillo A–9, ciudad de cajas y punto de
-- aparición en el vestíbulo de Pantitlán A. Contrato: generar(padre, { escala?, hipotesis? }).
-- No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)

local GeneradorAndenes = require(script.Parent.GeneradorAndenes)
local GeneradorCiudad = require(script.Parent.GeneradorCiudad)
local GeneradorPasillo = require(script.Parent.GeneradorPasillo)
local GeneradorVia = require(script.Parent.GeneradorVia)
local IntegracionCiudad = require(script.Parent.IntegracionCiudad)

local Escena03 = {}

-- mallas: fuente de las MeshParts importadas (por defecto ServerStorage.CiudadImportada).
export type Opciones = { escala: number?, hipotesis: string?, ciudad: boolean?, mallas: Instance? }

function Escena03.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local hip = (opciones and opciones.hipotesis) or Escala.hipotesis()
    local geo = GeometriaRebanada.nuevo(F)
    local modelo = Instance.new("Model")
    modelo.Name = "Escena03"

    local aberturas = {}
    for _, linea in { "A", "9" } do
        local via = GeneradorVia.generar(modelo, { linea = linea, escala = F, geometria = geo })
        for _, a in GeneradorVia.aberturas(via) do
            table.insert(aberturas, a)
        end
    end
    local andenes = GeneradorAndenes.generar(modelo, { escala = F, geometria = geo })
    for _, a in GeneradorVia.aberturas(andenes) do
        table.insert(aberturas, a)
    end
    local pasillo = GeneradorPasillo.generar(modelo, { andenes = andenes, escala = F })
    if not opciones or opciones.ciudad ~= false then
        GeneradorCiudad.generar(
            modelo,
            { escala = F, hipotesis = hip, geometria = geo, aberturas = aberturas }
        )
        -- Fase 12: la ciudad de mallas reemplaza a las cajas donde ya se importó.
        IntegracionCiudad.aplicar(modelo, F, hip, opciones and opciones.mallas)
    end

    -- Aparición en el vestíbulo de Pantitlán A.
    local vest = andenes:FindFirstChild("Estacion_LA-01")
    local punto = vest and vest:GetAttribute("Vestibulo")
    if typeof(punto) == "Vector3" then
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "Aparicion_LA-01"
        spawn.Anchored = true
        spawn.Neutral = true
        spawn.Duration = 0
        spawn.Size = Vector3.new(6, 1, 6)
        spawn.Transparency = 1
        spawn.CanCollide = false
        spawn.CFrame = CFrame.new(punto + Vector3.new(0, 0.5, 0))
        spawn.Parent = modelo
    end

    modelo:SetAttribute("Escala", F)
    modelo:SetAttribute("Hipotesis", hip)
    modelo:SetAttribute("TiempoTransbordoSimuladoSegundos", pasillo:GetAttribute("TiempoCaminataSegundos"))
    modelo:SetAttribute("MetrosPorStud", Config.v.MetrosPorStud)
    modelo.Parent = padre
    return modelo
end

return Escena03
