--!strict
-- Pasillo de transbordo Pantitlán A → 9 en caja (Fase 03 §3.3). Contrato:
-- generar(padre, { andenes = Model, escala? }) -> Model.
-- Usa los puntos que publica GeneradorAndenes (andén, escalera y vestíbulo) y RutaPasillo para
-- que el recorrido mida longitud_recorrido_m / F (DatosRed.Pasillos). Piso, muros y techo.
-- No toca servicios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local RutaPasillo = require(Compartido.RutaPasillo)

local Cajas = require(script.Parent.Cajas)
local G = Cajas.GRIS

local GeneradorPasillo = {}

export type Opciones = { andenes: Instance, escala: number?, desde: string?, hasta: string? }

local function puntos(bloque: Instance): { Vector3 }
    local function attr(nombre: string): Vector3
        local v = bloque:GetAttribute(nombre)
        assert(
            typeof(v) == "Vector3",
            "GeneradorPasillo: falta el atributo " .. nombre .. " en " .. bloque.Name
        )
        return v :: Vector3
    end
    -- El recorrido se mide de pie de escalera a pie de escalera: el pasajero camina por el andén
    -- según dónde bajó del tren, y eso no es parte del pasillo.
    return { attr("EscaleraAbajo"), attr("EscaleraAbajo"), attr("EscaleraArriba"), attr("Vestibulo") }
end

function GeneradorPasillo.ruta(
    andenes: Instance,
    F: number,
    desde: string?,
    hasta: string?
): (RutaPasillo.Ruta, any)
    local idA, idB = desde or "LA-01", hasta or "L9-01"
    local datos = nil
    for _, p in DatosRed.Pasillos do
        if p.desde_id == idA and p.hasta_id == idB then
            datos = p
        end
    end
    assert(datos, "GeneradorPasillo: no hay pasillo " .. idA .. " → " .. idB)
    local a = andenes:FindFirstChild("Estacion_" .. idA)
    local b = andenes:FindFirstChild("Estacion_" .. idB)
    assert(a and b, "GeneradorPasillo: faltan los andenes de " .. idA .. " o " .. idB)
    return RutaPasillo.calcular(puntos(a), puntos(b), datos.longitud_recorrido_m / F, 1), datos
end

function GeneradorPasillo.generar(padre: Instance, opciones: Opciones): Model
    local F = opciones.escala or Escala.factor()
    local mps = Config.v.MetrosPorStud
    local function m(x: number): number
        return x / mps
    end
    local ruta, datos = GeneradorPasillo.ruta(opciones.andenes, F, opciones.desde, opciones.hasta)
    local modelo = Instance.new("Model")
    modelo.Name = "Pasillo_" .. datos.desde_id .. "_" .. datos.hasta_id
    local ancho = m(Config.v.AnchoPasilloMetros)
    local alto = m(3)
    local estiloPiso: Cajas.Estilo = { color = G.anden, material = Enum.Material.Concrete }
    local estiloMuro: Cajas.Estilo = { color = G.concreto, material = Enum.Material.Concrete }
    local p = ruta.pasillo
    for i = 1, #p - 1 do
        local a, b = p[i], p[i + 1]
        local dir = (b - a)
        local largo = dir.Magnitude
        if largo > 0.05 then
            local u = dir / largo
            -- El piso se alarga medio ancho en cada extremo para cerrar las esquinas.
            local a2, b2 = a - u * (ancho / 2), b + u * (ancho / 2)
            Cajas.barra(
                modelo,
                "Piso",
                a2 - Vector3.new(0, m(0.25), 0),
                b2 - Vector3.new(0, m(0.25), 0),
                ancho,
                m(0.5),
                estiloPiso
            )
            Cajas.barra(
                modelo,
                "Techo",
                a2 + Vector3.new(0, alto, 0),
                b2 + Vector3.new(0, alto, 0),
                ancho + m(0.6),
                m(0.3),
                estiloMuro
            )
            -- Muros: se dejan libres los primeros y últimos 4 m (bocas hacia los vestíbulos).
            local inicio = if i == 1 then m(4) else 0
            local final = if i == #p - 1 then m(4) else 0
            if largo - inicio - final > m(1) then
                local n = Vector3.new(-u.Z, 0, u.X)
                for _, lado in { -1, 1 } do
                    local off = n * (lado * (ancho / 2 + m(0.15))) + Vector3.new(0, alto / 2, 0)
                    -- Esquinas: el muro interior se recorta y el exterior se prolonga.
                    local medio = ancho / 2 + m(0.3)
                    local ea, eb = inicio, final
                    if i > 1 then
                        local previo = (p[i] - p[i - 1]).Unit
                        ea = if (-previo):Dot(n) * lado > 0.1 then medio else -medio
                    end
                    if i < #p - 1 then
                        local siguiente = (p[i + 2] - p[i + 1]).Unit
                        eb = if siguiente:Dot(n) * lado > 0.1 then medio else -medio
                    end
                    Cajas.barra(modelo, "Muro", a + u * ea + off, b - u * eb + off, m(0.3), alto, estiloMuro)
                end
            end
        end
    end
    modelo:SetAttribute("LargoRecorridoStuds", ruta.largo3D)
    modelo:SetAttribute("LargoObjetivoStuds", ruta.objetivo)
    modelo:SetAttribute("TiempoCaminataSegundos", ruta.tiempoSegundos)
    modelo:SetAttribute("Escala", F)
    modelo.Parent = padre
    return modelo
end

return GeneradorPasillo
