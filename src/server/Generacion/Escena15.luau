--!strict
-- Escena de la Fase 15: corredor B en Ecatepec, sin juego (fase-15 §2). Traza y vía de superficie
-- de LB-17 a LB-19 con un portal en cada extremo, las tres estaciones como volumen simple (familia
-- «b_simple»), el suelo, la Av. Central en gris de respaldo y la ciudad de mallas del corredor LB
-- cuando ya está importada. Se recorre con cámara libre desde el menú de pruebas.
-- Contrato: generar(padre, { escala?, hipotesis?, mallas? }) -> Model con «Aparicion» y «Linea».
-- No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)

local Cajas = require(script.Parent.Cajas)
local GeneradorAndenes = require(script.Parent.GeneradorAndenes)
local GeneradorVia = require(script.Parent.GeneradorVia)
local IntegracionCiudad = require(script.Parent.IntegracionCiudad)

local Escena15 = {}

Escena15.LINEA = "B"
Escena15.ESTACIONES = { "LB-17", "LB-18", "LB-19" }
Escena15.MITAD_METROS = 300
Escena15.ANCHO_AVENIDA_METROS = 46 -- Av. Central Carlos Hank González con camellón

export type Opciones = { escala: number?, hipotesis: string?, mallas: Instance? }

function Escena15.geometria(F: number)
    return GeometriaRebanada.tramoCorto(F, Escena15.LINEA, Escena15.ESTACIONES, Escena15.MITAD_METROS)
end

function Escena15.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local hip = (opciones and opciones.hipotesis) or Escala.hipotesis()
    local mps = Config.v.MetrosPorStud
    local geo = Escena15.geometria(F)
    local modelo = Instance.new("Model")
    modelo.Name = "Escena15"
    GeneradorVia.generar(modelo, { linea = Escena15.LINEA, escala = F, geometria = geo })
    local andenes = GeneradorAndenes.generar(modelo, { escala = F, geometria = geo })
    andenes.Name = "Andenes15"

    local tr = geo.trazas[Escena15.LINEA]
    local rango = geo.rangos[Escena15.LINEA]
    local suelo = Cajas.bloque(modelo, "Suelo15")
    -- Suelo en losas de 2048 studs a lo largo de la traza.
    local hechas: { [string]: boolean } = {}
    local d = rango.d0
    while d <= rango.d1 do
        local p = tr:posicion(d, 0)
        for dx = -1, 1 do
            for dz = -1, 1 do
                local ix, iz = math.floor(p.X / 2048) + dx, math.floor(p.Z / 2048) + dz
                local clave = ix .. ":" .. iz
                if not hechas[clave] then
                    hechas[clave] = true
                    Cajas.caja(
                        suelo,
                        "Suelo",
                        CFrame.new((ix + 0.5) * 2048, -1, (iz + 0.5) * 2048),
                        Vector3.new(2048, 2, 2048),
                        {
                            color = Cajas.GRIS.suelo,
                            material = Enum.Material.Concrete,
                        }
                    )
                end
            end
        end
        d += 500
    end
    local eje = {}
    d = rango.d0
    while d <= rango.d1 do
        local p = tr:posicion(d, 0)
        table.insert(eje, Vector3.new(p.X, 0.03, p.Z))
        d += 20
    end
    Cajas.cinta(suelo, "Calzada", eje, Escena15.ANCHO_AVENIDA_METROS / mps, 0.1, {
        color = Cajas.GRIS.calle,
        material = Enum.Material.Asphalt,
        colision = false,
    }, 0.5)

    local r = IntegracionCiudad.aplicar(modelo, F, hip, opciones and opciones.mallas, { "LB" })
    local lb = r.corredores.LB
    if lb and lb.estado == "completo" then
        for _, x in suelo:GetChildren() do
            if x.Name == "Calzada" then
                x:Destroy()
            end
        end
    end
    -- Aparición junto a Ecatepec, a nivel de calle al costado de la vía (cámara libre en Studio).
    local info = tr:estacion("LB-18")
    local p = tr:posicionLateral(info.d, 20)
    modelo:SetAttribute("Aparicion", Vector3.new(p.X, 3, p.Z))
    modelo:SetAttribute("Linea", Escena15.LINEA)
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return Escena15
