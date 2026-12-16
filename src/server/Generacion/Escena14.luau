--!strict
-- Escena de la Fase 14: arquetipo Auditorio Línea 7 (túnel profundo). Tramo corto en túnel de la
-- Línea 7 con un portal en cada sentido, la estación L7-08 desde su ADN (familia
-- «siete_profunda», con su acceso largo hasta Reforma) y el suelo de la calle con el hueco de la
-- boca del acceso. Sin ciudad exterior (fase-14 §2): desde la boca cerrada se ve el horizonte
-- global, que pone la Escena03. Queda en su lugar real del mapa; se llega con el menú de pruebas.
-- Contrato: generar(padre, { escala? }) -> Model con atributos «Aparicion» (arriba, en la boca
-- del acceso de Reforma) y «Linea» = "7". No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Escala = require(Compartido.Escala)
local GeometriaRebanada = require(Compartido.GeometriaRebanada)
local TrenPaso = require(Compartido.TrenPaso)

local Cajas = require(script.Parent.Cajas)
local GeneradorAndenes = require(script.Parent.GeneradorAndenes)
local GeneradorVia = require(script.Parent.GeneradorVia)

local Escena14 = {}

Escena14.ESCENA = TrenPaso.ESCENAS.L7
Escena14.LADO_SUELO = 1600 -- studs del suelo de la calle alrededor de la estación

export type Opciones = { escala: number? }

function Escena14.geometria(F: number)
    local e = Escena14.ESCENA
    return GeometriaRebanada.tramoCorto(F, e.linea, e.estacion, e.mitadMetros, e.carros)
end

-- Suelo cuadrado orientado con la vía, con un hueco rectangular (esquinas a y b en el mundo).
local function sueloConHueco(padre: Instance, centro: Vector3, t: Vector3, a: Vector3, b: Vector3)
    local derecha = Vector3.new(-t.Z, 0, t.X)
    local marco = CFrame.fromMatrix(Vector3.new(centro.X, -1, centro.Z), derecha, Vector3.yAxis, -t)
    local function local2(p: Vector3): (number, number)
        local r = p - Vector3.new(centro.X, 0, centro.Z)
        return r:Dot(derecha), r:Dot(t)
    end
    local ax, at = local2(a)
    local bx, bt = local2(b)
    local x0, x1 = math.min(ax, bx), math.max(ax, bx)
    local t0, t1 = math.min(at, bt), math.max(at, bt)
    local H = Escena14.LADO_SUELO / 2
    local piezas = {
        { -H, H, -H, t0 }, -- antes del hueco
        { -H, H, t1, H }, -- después
        { -H, x0, t0, t1 }, -- a un lado
        { x1, H, t0, t1 }, -- al otro
    }
    for _, q in piezas do
        local w, l = q[2] - q[1], q[4] - q[3]
        if w > 0.01 and l > 0.01 then
            local cx, ct = (q[1] + q[2]) / 2, (q[3] + q[4]) / 2
            -- En el marco, X = derecha y −Z = t.
            Cajas.caja(padre, "Suelo", marco * CFrame.new(cx, 0, -ct), Vector3.new(w, 2, l), {
                color = Cajas.GRIS.suelo,
                material = Enum.Material.Concrete,
            })
        end
    end
end

function Escena14.generar(padre: Instance, opciones: Opciones?): Model
    local F = (opciones and opciones.escala) or Escala.factor()
    local e = Escena14.ESCENA
    local geo = Escena14.geometria(F)
    local modelo = Instance.new("Model")
    modelo.Name = "Escena14"

    GeneradorVia.generar(modelo, { linea = e.linea, escala = F, geometria = geo })
    local andenes = GeneradorAndenes.generar(modelo, { escala = F, geometria = geo })
    andenes.Name = "Andenes14"

    local est = andenes:FindFirstChild("Estacion_" .. e.estacion)
    local tr = geo.trazas[e.linea]
    local info = tr:estacion(e.estacion)
    local centro = tr:posicion(info.d, 0)
    local suelo = Cajas.bloque(modelo, "Suelo14")
    local a = est and est:GetAttribute("BocaA")
    local b = est and est:GetAttribute("BocaB")
    if typeof(a) == "Vector3" and typeof(b) == "Vector3" then
        sueloConHueco(suelo, centro, tr:tangente(info.d), a, b)
    end
    local calle = est and est:GetAttribute("Calle")
    if typeof(calle) == "Vector3" then
        modelo:SetAttribute("Aparicion", calle + Vector3.new(0, 3, 0))
    end
    modelo:SetAttribute("Linea", e.linea)
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return Escena14
