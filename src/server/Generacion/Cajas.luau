--!strict
-- Utilidades de construcción en gris para los generadores (Fase 03): cajas, barras entre dos
-- puntos y cintas que siguen una curva fusionando tramos casi rectos para ahorrar instancias.
-- No toca servicios.

local Cajas = {}

export type Estilo = {
    color: Color3,
    material: Enum.Material?,
    transparencia: number?,
    colision: boolean?,
    sombra: boolean?,
}

Cajas.GRIS = {
    concreto = Color3.fromRGB(150, 150, 146),
    concretoOscuro = Color3.fromRGB(105, 105, 102),
    balasto = Color3.fromRGB(88, 82, 76),
    riel = Color3.fromRGB(70, 72, 78),
    durmiente = Color3.fromRGB(120, 112, 100),
    malla = Color3.fromRGB(170, 178, 180),
    anden = Color3.fromRGB(196, 194, 188),
    borde = Color3.fromRGB(230, 200, 40),
    suelo = Color3.fromRGB(176, 172, 162),
    calle = Color3.fromRGB(78, 78, 82),
    edificio = Color3.fromRGB(205, 203, 198),
    edificioOsm = Color3.fromRGB(186, 190, 200),
    negro = Color3.fromRGB(10, 10, 10),
    tren = Color3.fromRGB(165, 168, 172),
}

function Cajas.caja(padre: Instance, nombre: string, cf: CFrame, tamano: Vector3, estilo: Estilo): Part
    local p = Instance.new("Part")
    p.Name = nombre
    p.Anchored = true
    p.CanCollide = if estilo.colision == nil then true else estilo.colision
    p.CanTouch = false
    p.CanQuery = p.CanCollide
    p.CastShadow = if estilo.sombra == nil then false else estilo.sombra
    p.Material = estilo.material or Enum.Material.SmoothPlastic
    p.Color = estilo.color
    p.Transparency = estilo.transparencia or 0
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Size = Vector3.new(math.max(tamano.X, 0.05), math.max(tamano.Y, 0.05), math.max(tamano.Z, 0.05))
    p.CFrame = cf
    p.Parent = padre
    return p
end

-- Barra de sección ancho × alto entre a y b, con "arriba" aproximado (para cintas inclinadas).
function Cajas.barra(
    padre: Instance,
    nombre: string,
    a: Vector3,
    b: Vector3,
    ancho: number,
    alto: number,
    estilo: Estilo,
    arriba: Vector3?
): Part
    local largo = (b - a).Magnitude
    local cf = CFrame.lookAt((a + b) / 2, b, arriba or Vector3.yAxis)
    return Cajas.caja(padre, nombre, cf, Vector3.new(ancho, alto, largo), estilo)
end

-- Cinta: una muestra por d, fusionando mientras los puntos intermedios queden a menos de
-- `tolerancia` studs de la cuerda. puntos[i] es la posición del eje de la cinta en la muestra i.
-- Devuelve el número de partes creadas.
function Cajas.cinta(
    padre: Instance,
    nombre: string,
    puntos: { Vector3 },
    ancho: number,
    alto: number,
    estilo: Estilo,
    tolerancia: number?
): number
    local tol = tolerancia or 0.15
    local n = #puntos
    if n < 2 then
        return 0
    end
    local creadas = 0
    local i = 1
    while i < n do
        local j = i + 1
        while j < n do
            local a, b = puntos[i], puntos[j + 1]
            local eje = b - a
            local largo = eje.Magnitude
            local ok = largo > 0
            if ok then
                local u = eje / largo
                for k = i + 1, j do
                    local v = puntos[k] - a
                    local perp = v - u * v:Dot(u)
                    if perp.Magnitude > tol then
                        ok = false
                        break
                    end
                end
            end
            if not ok then
                break
            end
            j += 1
        end
        if (puntos[j] - puntos[i]).Magnitude > 0.01 then
            creadas += 1
            Cajas.barra(padre, nombre, puntos[i], puntos[j], ancho, alto, estilo)
        end
        i = j
    end
    return creadas
end

-- Escalera en caja: losa inclinada cuya cara superior pasa por a (abajo) y b (arriba).
function Cajas.escalera(
    padre: Instance,
    nombre: string,
    a: Vector3,
    b: Vector3,
    ancho: number,
    estilo: Estilo
): Part
    local grosor = 1
    local cf = CFrame.lookAt((a + b) / 2, b, Vector3.yAxis)
    cf = cf - cf.UpVector * (grosor / 2)
    return Cajas.caja(padre, nombre, cf, Vector3.new(ancho, grosor, (b - a).Magnitude), estilo)
end

-- Carpeta o modelo hijo con nombre, creado si no existe.
function Cajas.bloque(padre: Instance, nombre: string): Model
    local m = padre:FindFirstChild(nombre)
    if m and m:IsA("Model") then
        return m
    end
    local nuevo = Instance.new("Model")
    nuevo.Name = nombre
    nuevo.Parent = padre
    return nuevo
end

return Cajas
