--!strict
-- Escala: metros reales ↔ studs (resolucion-huecos H-06, H-07, H-10, H-12).
-- Se comprime la DISTANCIA (geografía, cadenamiento) con F; los OBJETOS y las alturas van a
-- escala de avatar (MetrosPorStud). Origen del mundo: Zócalo; +X al oriente, −Z al norte.

local Config = require(script.Parent.Config)

local Escala = {}

local F: number = Config.v.EscalaCandidataActiva
local oyentes: { (number) -> () } = {}

function Escala.factor(): number
    return F
end

-- Cambia la candidata activa (menú de pruebas) y avisa a los oyentes (regeneración).
function Escala.fijarCandidata(f: number)
    assert(table.find(Config.v.EscalasCandidatas, f), "Escala: " .. tostring(f) .. " no es candidata")
    F = f
    for _, fn in oyentes do
        fn(F)
    end
end

-- Hipótesis de ciudad activa (H-13): "A" (lateral real en la capa cercana) o "B" (uniforme).
local hipotesis: string = Config.v.HipotesisCiudad

function Escala.hipotesis(): string
    return hipotesis
end

-- Cambia la hipótesis de ciudad (menú de pruebas) y avisa a los oyentes como un cambio de escala.
function Escala.fijarHipotesis(h: string)
    assert(h == "A" or h == "B", "Escala: hipótesis desconocida " .. tostring(h))
    hipotesis = h
    for _, fn in oyentes do
        fn(F)
    end
end

-- Señal de cambio (escala o hipótesis): Escala.cambio(fn) devuelve una función para desconectar.
function Escala.cambio(fn: (number) -> ()): () -> ()
    table.insert(oyentes, fn)
    return function()
        local i = table.find(oyentes, fn)
        if i then
            table.remove(oyentes, i)
        end
    end
end

-- Distancias comprimibles (geografía): metros reales → studs.
function Escala.metrosAStuds(m: number): number
    return m / F / Config.v.MetrosPorStud
end

function Escala.studsAMetros(s: number): number
    return s * F * Config.v.MetrosPorStud
end

-- Objetos a escala de avatar: metros → studs, sin F.
function Escala.moduloAStuds(m: number): number
    return m / Config.v.MetrosPorStud
end

function Escala.studsAModulo(s: number): number
    return s * Config.v.MetrosPorStud
end

-- Plano local (x al oriente, y al norte, metros reales) y altura (m, sin comprimir) → mundo.
function Escala.planoAMundo(x: number, y: number, h: number?): Vector3
    local mps = Config.v.MetrosPorStud
    return Vector3.new(x / F / mps, (h or 0) / mps, -y / F / mps)
end

function Escala.mundoAPlano(v: Vector3): (number, number, number)
    local mps = Config.v.MetrosPorStud
    return v.X * F * mps, -v.Z * F * mps, v.Y * mps
end

-- Velocidad mostrada en el HUD: escala de avatar (H-10).
function Escala.kmhDesdeStudsPorSegundo(v: number): number
    return v * Config.v.MetrosPorStud * 3.6
end

function Escala.studsPorSegundoDesdeKmh(kmh: number): number
    return kmh / 3.6 / Config.v.MetrosPorStud
end

-- Tramos inviables con el factor f (H-07): hueco entre andenes menor al mínimo.
function Escala.tramosInviables(tramos: { [string]: any }, f: number?): { string }
    local factor = f or F
    local inviables = {}
    for id, t in tramos do
        if
            t.distancia_traza_m / factor - Config.v.LongitudAndenMetros
            < Config.v.HuecoMinimoEntreAndenesMetros
        then
            table.insert(inviables, id)
        end
    end
    table.sort(inviables)
    return inviables
end

return Escala
