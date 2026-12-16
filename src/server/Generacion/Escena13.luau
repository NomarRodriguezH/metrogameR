--!strict
-- Escena de la Fase 13: arquetipo Jamaica Línea 4. Tramo corto de paso de la Línea 4 (viaducto
-- con un portal en cada sentido), la estación L4-02 desde su ADN (familia «cuatro_elevada»), el
-- suelo, la Av. Congreso de la Unión en gris bajo el viaducto y la ciudad de mallas del corredor
-- JAM cuando ya está importada (IntegracionCiudad). Queda en su lugar real del mapa (lejos de la
-- rebanada); se llega con el menú de pruebas («Ir a Jamaica · Línea 4»).
-- Contrato: generar(padre, { escala?, hipotesis?, mallas? }) -> Model con atributos
-- «Aparicion» (vestíbulo) y «Linea» = "4". No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)
local TrenPaso = require(Compartido.TrenPaso)

local Cajas = require(script.Parent.Cajas)
local GeneradorAndenes = require(script.Parent.GeneradorAndenes)
local GeneradorVia = require(script.Parent.GeneradorVia)
local IntegracionCiudad = require(script.Parent.IntegracionCiudad)

local Escena13 = {}

Escena13.LINEA = TrenPaso.ESCENA.linea
Escena13.ESTACION = TrenPaso.ESCENA.estacion
Escena13.MITAD_METROS = TrenPaso.ESCENA.mitadMetros -- m reales de viaducto a cada lado del andén
Escena13.CARROS = TrenPaso.ESCENA.carros -- trenes de la Línea 4 (NM-73AR / NM-73BR)
Escena13.ANCHO_AVENIDA_METROS = 34 -- Av. Congreso de la Unión, ambos sentidos

export type Opciones = { escala: number?, hipotesis: string?, mallas: Instance? }

function Escena13.geometria(F: number)
    return GeometriaRebanada.tramoCorto(
        F,
        Escena13.LINEA,
        Escena13.ESTACION,
        Escena13.MITAD_METROS,
        Escena13.CARROS
    )
end

function Escena13.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local hip = (opciones and opciones.hipotesis) or Escala.hipotesis()
    local mps = Config.v.MetrosPorStud
    local geo = Escena13.geometria(F)
    local modelo = Instance.new("Model")
    modelo.Name = "Escena13"

    GeneradorVia.generar(modelo, { linea = Escena13.LINEA, escala = F, geometria = geo })
    local andenes = GeneradorAndenes.generar(modelo, { escala = F, geometria = geo })
    andenes.Name = "Andenes13"

    -- Suelo y avenida bajo el viaducto (respaldo gris; con mallas encima quedan las calles reales).
    local tr = geo.trazas[Escena13.LINEA]
    local rango = geo.rangos[Escena13.LINEA]
    local suelo = Cajas.bloque(modelo, "Suelo13")
    local a, b = tr:posicion(rango.d0, 0), tr:posicion(rango.d1, 0)
    local centro = (a + b) / 2
    local lado = math.max((b - a).Magnitude + 400, 1200)
    Cajas.caja(suelo, "Suelo", CFrame.new(centro.X, -1, centro.Z), Vector3.new(lado, 2, lado), {
        color = Cajas.GRIS.suelo,
        material = Enum.Material.Concrete,
    })
    local eje = {}
    local d = rango.d0
    while d <= rango.d1 do
        local p = tr:posicion(d, 0)
        table.insert(eje, Vector3.new(p.X, 0.03, p.Z))
        d += 20
    end
    Cajas.cinta(suelo, "Calzada", eje, Escena13.ANCHO_AVENIDA_METROS / mps, 0.1, {
        color = Cajas.GRIS.calle,
        material = Enum.Material.Asphalt,
        colision = false,
    }, 0.5)

    -- Ciudad de mallas del corredor JAM (Fase 11): mercado, flores, escultura y calles.
    local r = IntegracionCiudad.aplicar(modelo, F, hip, opciones and opciones.mallas, { "JAM" })
    local jam = r.corredores.JAM
    if jam and jam.estado == "completo" then
        for _, x in suelo:GetChildren() do
            if x.Name == "Calzada" then
                x:Destroy() -- las calles reales vienen en las mallas
            end
        end
    end

    local est = andenes:FindFirstChild("Estacion_" .. Escena13.ESTACION)
    local vest = est and est:GetAttribute("Vestibulo")
    if typeof(vest) == "Vector3" then
        modelo:SetAttribute("Aparicion", vest + Vector3.new(0, 3, 0))
    end
    modelo:SetAttribute("Linea", Escena13.LINEA)
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return Escena13
