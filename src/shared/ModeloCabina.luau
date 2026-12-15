--!strict
-- Cabina del FM-86 low poly (Fase 09 §3.4): pupitre con manipulador de 13 posiciones y arillo,
-- velocímetro de aguja, manómetros MF y ME, voltímetro, VISUCAB, llave C, botones T1/T2, OA, V, FD
-- y VG, lámpara LOP, cofre de fallas, conmutador de pantógrafo, bocina, radio, asiento, mampara y
-- parabrisas. Legible en celular: piezas grandes y colores planos.
-- Origen: piso de la cabina, centro de la cara interior del testero; −Z hacia adelante (por el
-- parabrisas), +X a la derecha del conductor. El conductor va a la izquierda.
-- La dibuja el cliente (y la exportación de escenas); el VISUCAB es un SurfaceGui en el cliente o,
-- con `ledsComoPartes`, 512 partes (para la evidencia). Crea instancias, pero no usa servicios.

local Config = require(script.Parent.Config)
local SACEM = require(script.Parent.SACEM)

export type Cabina = {
    modelo: Model,
    partes: { BasePart },
    offsets: { CFrame }, -- offset de cada parte respecto al origen (para BulkMoveTo)
    agujas: { [string]: { parte: BasePart, eje: CFrame, min: number, max: number, angulo: number } },
    palanca: { parte: BasePart, eje: CFrame },
    llave: { parte: BasePart, eje: CFrame },
    pantografo: { parte: BasePart, eje: CFrame },
    lamparas: { [string]: BasePart },
    visucab: BasePart,
    leds: { BasePart }?,
    ojo: CFrame, -- punto de vista del conductor
}

local ModeloCabina = {}

local COLORES = {
    pupitre = Color3.fromRGB(62, 72, 70),
    tablero = Color3.fromRGB(38, 44, 44),
    metal = Color3.fromRGB(150, 152, 156),
    negro = Color3.fromRGB(20, 20, 22),
    blanco = Color3.fromRGB(235, 235, 230),
    mampara = Color3.fromRGB(196, 190, 170),
    asiento = Color3.fromRGB(60, 60, 64),
    vidrio = Color3.fromRGB(160, 190, 200),
    verde = Color3.fromRGB(40, 190, 80),
    rojo = Color3.fromRGB(215, 40, 40),
    amarillo = Color3.fromRGB(240, 200, 40),
    azul = Color3.fromRGB(50, 110, 210),
    ambar = Color3.fromRGB(255, 160, 30),
    apagada = Color3.fromRGB(70, 60, 55),
}
ModeloCabina.COLORES = COLORES

-- Colores de la matriz LED del VISUCAB por código de SACEM.matriz.
ModeloCabina.COLORES_LED = {
    [0] = Color3.fromRGB(18, 14, 12),
    [1] = Color3.fromRGB(40, 230, 80),
    [2] = Color3.fromRGB(255, 130, 20),
    [3] = Color3.fromRGB(255, 220, 30),
    [4] = Color3.fromRGB(240, 30, 30),
    [5] = Color3.fromRGB(255, 190, 60),
}

-- Alarmas del cofre de fallas (6, como el VISUCAB de la ficha).
ModeloCabina.ALARMAS = { "dbo", "hombreMuerto", "patinaje", "puertas", "pantografo", "fu" }

local function m(x: number): number
    return x / Config.v.MetrosPorStud
end

function ModeloCabina.nuevo(opciones: { ledsComoPartes: boolean? }?): Cabina
    local modelo = Instance.new("Model")
    modelo.Name = "CabinaFM86"
    local cab = {
        modelo = modelo,
        partes = {},
        offsets = {},
        agujas = {},
        lamparas = {},
    } :: any

    local function parte(nombre: string, tam: Vector3, off: CFrame, color: Color3, forma: string?): BasePart
        local p = Instance.new("Part")
        p.Name = nombre
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = Enum.Material.SmoothPlastic
        p.Color = color
        p.Size = tam
        if forma == "cilindro" then
            p.Shape = Enum.PartType.Cylinder
        elseif forma == "bola" then
            p.Shape = Enum.PartType.Ball
        end
        p.CFrame = off
        p.Parent = modelo
        table.insert(cab.partes, p)
        table.insert(cab.offsets, off)
        return p
    end

    local W = m(Config.v.AnchoCarroMetros)
    local alto = m(Config.v.AltoCarroMetros) - m(Config.v.AlturaPisoCarroMetros)
    local xc = m(-0.45) -- eje del puesto del conductor

    -- Envolvente: mampara trasera con puerta, paredes laterales y techo de la cabina.
    local fondo = m(2.1)
    parte(
        "Mampara",
        Vector3.new(W / 2 - m(0.4), alto, m(0.06)),
        CFrame.new(-W / 4 - m(0.2), alto / 2, fondo),
        COLORES.mampara
    )
    parte(
        "Mampara",
        Vector3.new(W / 2 - m(0.4), alto, m(0.06)),
        CFrame.new(W / 4 + m(0.2), alto / 2, fondo),
        COLORES.mampara
    )
    parte(
        "PuertaCabina",
        Vector3.new(m(0.78), alto - m(0.1), m(0.05)),
        CFrame.new(0, alto / 2 - m(0.05), fondo + m(0.02)),
        COLORES.metal
    )
    parte(
        "Vidrio",
        Vector3.new(W - m(0.3), m(0.95), m(0.02)),
        CFrame.new(0, m(1.45), -m(0.02)),
        COLORES.vidrio
    ).Transparency =
        0.75

    -- Pupitre: base, tablero inclinado e instrumentos.
    local zP = m(0.55)
    parte(
        "Pupitre",
        Vector3.new(m(1.5), m(0.85), m(0.55)),
        CFrame.new(xc + m(0.1), m(0.425), zP),
        COLORES.pupitre
    )
    local tablero = CFrame.new(xc + m(0.1), m(0.98), zP - m(0.05)) * CFrame.Angles(math.rad(35), 0, 0)
    parte("Tablero", Vector3.new(m(1.5), m(0.05), m(0.5)), tablero, COLORES.tablero)
    -- Plano del tablero: X a la derecha, −Z hacia el parabrisas, Y normal.
    local function enTablero(x: number, z: number, alzado: number?): CFrame
        return tablero * CFrame.new(m(x), m(0.03 + (alzado or 0)), m(z))
    end

    -- Instrumentos de aguja: carátula (cilindro con su eje normal al tablero) y aguja.
    local function instrumento(
        nombre: string,
        x: number,
        z: number,
        radio: number,
        minimo: number,
        maximo: number
    )
        local centro = enTablero(x, z)
        local caratula = parte(
            "Caratula" .. nombre,
            Vector3.new(m(0.02), m(radio * 2), m(radio * 2)),
            centro * CFrame.Angles(0, 0, math.rad(90)),
            COLORES.blanco,
            "cilindro"
        )
        caratula:SetAttribute("Instrumento", nombre)
        local eje = centro * CFrame.new(0, m(0.015), 0)
        local aguja =
            parte("Aguja" .. nombre, Vector3.new(m(0.012), m(0.01), m(radio * 0.9)), eje, COLORES.rojo)
        cab.agujas[nombre] =
            { parte = aguja, eje = eje, min = minimo, max = maximo, angulo = 270, radio = radio }
    end
    instrumento("Velocimetro", -0.05, -0.02, 0.11, 0, 100)
    instrumento("MF", -0.38, 0.05, 0.06, 0, 10)
    instrumento("ME", -0.38, -0.12, 0.06, 0, 10)
    instrumento("Voltimetro", 0.27, -0.12, 0.06, 0, 1000)

    -- VISUCAB sobre el velocímetro: pantalla de 32 × 16 LED.
    -- Casi vertical, mirando al conductor (+Z) e inclinada 15° hacia atrás.
    local pantalla = tablero * CFrame.new(m(-0.05), m(0.16), m(-0.2)) * CFrame.Angles(math.rad(-50), 0, 0)
    local marcoVisucab = parte("MarcoVISUCAB", Vector3.new(m(0.36), m(0.2), m(0.06)), pantalla, COLORES.negro)
    marcoVisucab:SetAttribute("Instrumento", "VISUCAB")
    cab.visucab = parte(
        "VISUCAB",
        Vector3.new(m(0.32), m(0.16), m(0.01)),
        pantalla * CFrame.new(0, 0, m(0.035)),
        ModeloCabina.COLORES_LED[0]
    )
    if opciones and opciones.ledsComoPartes then
        local leds = {}
        local W2, H2 = SACEM.ANCHO, SACEM.ALTO
        local paso = 0.32 / W2
        for y = 1, H2 do
            for x = 1, W2 do
                local off = pantalla
                    * CFrame.new(m(-0.16 + (x - 0.5) * paso), m(0.08 - (y - 0.5) * paso), m(0.042))
                local led = parte(
                    "LED",
                    Vector3.new(m(paso * 0.8), m(paso * 0.8), m(0.004)),
                    off,
                    ModeloCabina.COLORES_LED[0]
                )
                led.Material = Enum.Material.Neon
                table.insert(leds, led)
            end
        end
        cab.leds = leds
    end

    -- Manipulador rotativo a la derecha del conductor, con su arillo de hombre muerto.
    local baseManip = CFrame.new(xc + m(0.5), m(0.9), zP + m(0.05))
    -- Eje del manipulador transversal (X): tracción hacia adelante (−Z), frenado hacia el conductor.
    parte("BaseManipulador", Vector3.new(m(0.12), m(0.22), m(0.22)), baseManip, COLORES.metal, "cilindro")
    for i = -7, 5 do
        -- Muescas: una marca por posición alrededor del eje (X).
        local a = math.rad(-i * 12)
        local marca = baseManip * CFrame.Angles(a, 0, 0) * CFrame.new(m(-0.065), m(0.12), 0)
        local color = if i == -7
            then COLORES.rojo
            elseif i == 0 then COLORES.blanco
            elseif i > 0 then COLORES.verde
            else COLORES.amarillo
        parte("Muesca", Vector3.new(m(0.01), m(0.025), m(0.012)), marca, color)
    end
    local ejePalanca = baseManip * CFrame.new(m(0.07), 0, 0)
    local palanca = parte(
        "Palanca",
        Vector3.new(m(0.04), m(0.32), m(0.04)),
        ejePalanca * CFrame.new(0, m(0.16), 0),
        COLORES.negro
    )
    parte(
        "Arillo",
        Vector3.new(m(0.03), m(0.1), m(0.1)),
        ejePalanca * CFrame.new(0, m(0.3), 0) * CFrame.Angles(0, 0, math.rad(90)),
        COLORES.azul,
        "cilindro"
    )
    cab.palanca = { parte = palanca, eje = ejePalanca }

    -- Botonera de puertas y modo, a la izquierda del tablero.
    local function boton(nombre: string, x: number, z: number, color: Color3): BasePart
        local b = parte(
            nombre,
            Vector3.new(m(0.03), m(0.05), m(0.05)),
            enTablero(x, z, 0.01) * CFrame.Angles(0, 0, math.rad(90)),
            color,
            "cilindro"
        )
        b:SetAttribute("Boton", nombre)
        return b
    end
    boton("T1", -0.62, 0.15, COLORES.blanco)
    boton("T2", -0.52, 0.15, COLORES.blanco)
    boton("OA", -0.62, 0.05, COLORES.verde)
    boton("V", -0.52, 0.05, COLORES.amarillo)
    boton("FD", -0.62, -0.05, COLORES.rojo)
    boton("VG", 0.22, 0.12, COLORES.amarillo)
    boton("Bocina", 0.32, 0.12, COLORES.negro)
    cab.lamparas.LOP = parte(
        "LOP",
        Vector3.new(m(0.035), m(0.035), m(0.035)),
        enTablero(-0.52, -0.05, 0.02),
        COLORES.apagada,
        "bola"
    )

    -- Llave C (PA, CMC, MAV) y conmutador de pantógrafo.
    local ejeLlave = enTablero(0.27, 0.05, 0.02)
    parte(
        "BaseLlaveC",
        Vector3.new(m(0.02), m(0.08), m(0.08)),
        ejeLlave * CFrame.Angles(0, 0, math.rad(90)),
        COLORES.metal,
        "cilindro"
    )
    local llave = parte(
        "LlaveC",
        Vector3.new(m(0.015), m(0.03), m(0.07)),
        ejeLlave * CFrame.new(0, m(0.02), 0),
        COLORES.amarillo
    )
    cab.llave = { parte = llave, eje = ejeLlave * CFrame.new(0, m(0.02), 0) }
    local ejePanto = enTablero(0.45, 0.05, 0.01)
    local panto = parte(
        "Pantografo",
        Vector3.new(m(0.02), m(0.07), m(0.02)),
        ejePanto * CFrame.new(0, m(0.035), 0),
        COLORES.negro
    )
    cab.pantografo = { parte = panto, eje = ejePanto }

    -- Cofre de fallas: seis lámparas sobre el parabrisas, a la izquierda.
    for i, nombre in ModeloCabina.ALARMAS do
        local l = parte(
            "Alarma_" .. nombre,
            Vector3.new(m(0.06), m(0.06), m(0.03)),
            CFrame.new(xc - m(0.35) + (i - 1) * m(0.11), m(2.05), m(0.05)),
            COLORES.apagada
        )
        cab.lamparas[nombre] = l
    end
    parte(
        "CofreFallas",
        Vector3.new(m(0.75), m(0.12), m(0.05)),
        CFrame.new(xc - m(0.075), m(2.05), m(0.08)),
        COLORES.negro
    )

    -- Radio: consola a la derecha con auricular.
    parte("Radio", Vector3.new(m(0.3), m(0.18), m(0.22)), CFrame.new(xc + m(1.0), m(1.0), zP), COLORES.negro)
    parte(
        "Auricular",
        Vector3.new(m(0.05), m(0.05), m(0.2)),
        CFrame.new(xc + m(1.0), m(1.12), zP),
        COLORES.asiento
    )

    -- Asiento del conductor.
    parte("Asiento", Vector3.new(m(0.5), m(0.12), m(0.5)), CFrame.new(xc, m(0.55), m(1.25)), COLORES.asiento)
    parte("Respaldo", Vector3.new(m(0.5), m(0.6), m(0.1)), CFrame.new(xc, m(0.9), m(1.5)), COLORES.asiento)
    parte(
        "PieAsiento",
        Vector3.new(m(0.12), m(0.5), m(0.12)),
        CFrame.new(xc, m(0.25), m(1.25)),
        COLORES.metal
    )

    cab.ojo = CFrame.new(xc - m(0.22), m(1.66), m(1.2)) * CFrame.Angles(math.rad(-6), 0, 0)
    return cab :: Cabina
end

-- Ángulo de una aguja para un valor: barrido de 270° desde −135°.
local function giroAguja(a: any, valor: number): CFrame
    local f = math.clamp((valor - a.min) / (a.max - a.min), 0, 1)
    local ang = math.rad(-135 + f * a.angulo)
    return a.eje * CFrame.Angles(0, -ang, 0) * CFrame.new(0, 0, -(a.parte.Size.Z / 2))
end

-- Actualiza los offsets de las piezas móviles con el estado de cabina (SesionConductor.estado) y
-- los colores de lámparas. Devuelve nada; mover() aplica los offsets.
function ModeloCabina.actualizar(cab: Cabina, st: { [string]: any })
    local function fijar(p: BasePart, off: CFrame)
        local i = table.find(cab.partes, p)
        if i then
            cab.offsets[i] = off
        end
    end
    local valores: { [string]: number } =
        { Velocimetro = st.v or 0, MF = st.mf or 0, ME = st.me or 0, Voltimetro = st.volt or 0 }
    for nombre, valor in valores do
        local a = cab.agujas[nombre]
        fijar(a.parte, giroAguja(a, valor))
    end
    -- Palanca: 12° por posición (−7 FU … +5 T5).
    local pal = cab.palanca
    local giro = CFrame.Angles(math.rad(-(st.pos or 0) * 12), 0, 0)
    fijar(pal.parte, pal.eje * giro * CFrame.new(0, m(0.16), 0))
    local arillo = cab.modelo:FindFirstChild("Arillo") :: BasePart?
    if arillo then
        fijar(arillo, pal.eje * giro * CFrame.new(0, m(0.3), 0) * CFrame.Angles(0, 0, math.rad(90)))
        arillo.Color = if st.arillo then COLORES.verde else COLORES.azul
    end
    local giros = { PA = -40, CMC = 0, MAV = 40 }
    fijar(cab.llave.parte, cab.llave.eje * CFrame.Angles(0, math.rad(giros[st.modo or "PA"] or 0), 0))
    fijar(
        cab.pantografo.parte,
        cab.pantografo.eje
            * CFrame.Angles(math.rad(if st.panto == false then 30 else -30), 0, 0)
            * CFrame.new(0, m(0.035), 0)
    )
    cab.lamparas.LOP.Color = if st.lop then COLORES.blanco else COLORES.apagada
    local activas = {
        dbo = st.dbo == true,
        hombreMuerto = st.alarmaHM == true,
        patinaje = st.patina == true,
        puertas = st.puertas ~= nil and st.puertas ~= "cerradas",
        pantografo = st.panto == false,
        fu = st.fu == true,
    }
    for nombre, l in cab.lamparas do
        if nombre ~= "LOP" then
            l.Color = if activas[nombre]
                then (if nombre == "puertas" then COLORES.ambar else COLORES.rojo)
                else COLORES.apagada
            l.Material = if activas[nombre] then Enum.Material.Neon else Enum.Material.SmoothPlastic
        end
    end
    if cab.leds then
        local entrada: any = {
            modo = st.modo or "CMC",
            fu = st.fu == true,
            fuCausa = st.fuCausa,
            pitido = 0,
            enExceso = false,
            marco = st.marco or "cero",
            objetivo = st.objetivo or 0,
            supervision = 0,
        }
        local matriz = SACEM.matriz(entrada)
        local i = 0
        for y = 1, SACEM.ALTO do
            for x = 1, SACEM.ANCHO do
                i += 1
                cab.leds[i].Color = ModeloCabina.COLORES_LED[matriz[y][x]]
            end
        end
    end
end

-- Coloca la cabina con su origen en `origen` (mundo). Devuelve partes y CFrames para BulkMoveTo.
function ModeloCabina.cframes(cab: Cabina, origen: CFrame): ({ BasePart }, { CFrame })
    local cfs = table.create(#cab.partes)
    for i, off in cab.offsets do
        cfs[i] = origen * off
    end
    return cab.partes, cfs
end

-- Origen de la cabina en el tren: carro de cabeza según el sentido de marcha (frente = +1: el
-- último carro, hacia −Z local; −1: el primero, girado 180°).
function ModeloCabina.origen(marcos: { CFrame }, frente: number): CFrame
    local Lc = m(Config.v.LongitudCarroMetros)
    local piso = m(Config.v.AlturaPisoCarroMetros)
    local fondo = Lc / 2 - m(0.12)
    if frente >= 0 then
        return marcos[#marcos] * CFrame.new(0, piso, -fondo)
    end
    return marcos[1] * CFrame.new(0, piso, fondo) * CFrame.Angles(0, math.pi, 0)
end

return ModeloCabina
