--!strict
-- Familia «L7 profunda» (Fase 14 §3.1): Auditorio, túnel profundo de la Línea 7, estado de la
-- remodelación reabierta en 2026 (ADN). Lo contrario de la Línea A: nave cerrada a −25 m, andenes
-- laterales separados por un muro central con ventanas entre sentidos, granito negro y gris, techo
-- de vigas de apariencia de madera con luz cálida, vestíbulo profundo con torniquetes automáticos
-- y un acceso largo hasta Reforma con vitrales, escaleras fijas y eléctricas. La profundidad no se
-- comprime (fase-14 §3.3): los desniveles y los tramos de escalera son los reales.
-- Arte como paneles de motivo y paleta, sin copiar las obras (H-03). Luz: sombras solo en el
-- andén; el resto con tiras emisivas (§3.6).
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }. Atributos del bloque:
-- «Vestibulo», «Calle» (boca del acceso), «BocaA»/«BocaB» (hueco del suelo de la calle).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local DatosRed = require(ReplicatedStorage.Compartido.DatosRed)
local Textos = require(ReplicatedStorage.Compartido.Textos)

local Cajas = require(script.Parent.Parent.Cajas)
local Modulos = require(script.Parent.Modulos)

local SieteProfunda = {}

-- Alturas sobre el riel (m).
SieteProfunda.TECHO = 7.0 -- plafón negro de la nave
SieteProfunda.VIGAS = 5.7 -- vigas de madera bajo el plafón
SieteProfunda.VESTIBULO = 8.5 -- piso del vestíbulo profundo, sobre la nave
SieteProfunda.ALTO_PASILLO = 3.4
SieteProfunda.LARGO_VESTIBULO = 20
SieteProfunda.LARGO_VITRALES = 30
SieteProfunda.DESCANSO = 8
SieteProfunda.ANCHO_ACCESO = 6
SieteProfunda.VITRALES = { -- motivo y color (vitrales 2026 del acceso de Reforma, simplificados)
    { motivo = "colibri", color = Color3.fromRGB(40, 150, 120) },
    { motivo = "mazorca", color = Color3.fromRGB(230, 170, 40) },
    { motivo = "nopal", color = Color3.fromRGB(70, 140, 60) },
    { motivo = "ajolote", color = Color3.fromRGB(220, 110, 150) },
}

local function tiraEmisiva(ctx: Modulos.Ctx, a: number, lat: number, alto: number, largo: number)
    ctx.caja("TiraLuz", a, lat, alto, Vector3.new(ctx.m(0.25), ctx.m(0.05), ctx.m(largo)), {
        color = Color3.fromRGB(255, 226, 180),
        material = Enum.Material.Neon,
        colision = false,
    })
end

-- Pasillo cerrado (piso, muros y techo) a lo largo de t entre a0 y a1 (a0 > a1), al nivel `nivel`.
local function pasillo(ctx: Modulos.Ctx, nombre: string, a0: number, a1: number, nivel: number, ancho: number)
    local m = ctx.m
    local largo = a0 - a1
    local medio = (a0 + a1) / 2
    local granito = Modulos.color(ctx, "granito_gris", "#6F7276")
    local negro = Modulos.color(ctx, "muro", "#1C1C1E")
    local mat = Modulos.material(ctx, "muro", Enum.Material.Granite)
    ctx.caja(nombre .. "Piso", medio, 0, nivel - 0.25, Vector3.new(m(ancho), m(0.5), m(largo)), {
        color = granito,
        material = mat,
    })
    for _, lado in { -1, 1 } do
        ctx.caja(
            nombre .. "Muro",
            medio,
            lado * (ancho / 2 + 0.2),
            nivel + SieteProfunda.ALTO_PASILLO / 2,
            Vector3.new(m(0.4), m(SieteProfunda.ALTO_PASILLO), m(largo)),
            { color = negro, material = mat }
        )
    end
    ctx.caja(
        nombre .. "Techo",
        medio,
        0,
        nivel + SieteProfunda.ALTO_PASILLO + 0.2,
        Vector3.new(m(ancho + 0.8), m(0.4), m(largo)),
        {
            color = Modulos.color(ctx, "cubierta", "#141416"),
            material = Modulos.material(ctx, "cubierta", Enum.Material.Marble),
        }
    )
    tiraEmisiva(ctx, medio, 0, nivel + SieteProfunda.ALTO_PASILLO - 0.05, largo - 1)
end

-- Tramo de escalera fija con eléctrica al lado, subiendo hacia −t de `nivel0` a `nivel1` desde a0.
-- Devuelve la a del final (arriba).
local function tramo(ctx: Modulos.Ctx, a0: number, nivel0: number, nivel1: number, lat: number): number
    local pend = Config.v.PendienteEscalera
    local largo = (nivel1 - nivel0) / pend
    local a1 = a0 - largo
    local abajo = ctx.punto(a0, lat - 1.0, nivel0)
    local arriba = ctx.punto(a1, lat - 1.0, nivel1)
    Cajas.escalera(ctx.bloque, "Escalera", abajo, arriba, ctx.m(2.2), {
        color = Modulos.color(ctx, "granito_gris", "#6F7276"),
        material = Enum.Material.Granite,
    })
    Modulos.escaleraElectrica(ctx, ctx.punto(a0, lat, nivel0), ctx.punto(a1, lat, nivel1), 0.9, true)
    -- Muros y techo inclinado del tramo: cajas por escalón grueso de 2 m de altura.
    local pasos = math.ceil(largo / 4)
    for i = 0, pasos - 1 do
        local u = (i + 0.5) / pasos
        local a = a0 - largo * u
        local h = nivel0 + (nivel1 - nivel0) * u
        for _, lado in { -1, 1 } do
            ctx.caja(
                "MuroTramo",
                a,
                lat + lado * (SieteProfunda.ANCHO_ACCESO / 2 + 0.2),
                h + 1.4,
                Vector3.new(ctx.m(0.4), ctx.m(SieteProfunda.ALTO_PASILLO + 2.4), ctx.m(largo / pasos + 0.1)),
                { color = Modulos.color(ctx, "muro", "#1C1C1E"), material = Enum.Material.Granite }
            )
        end
        ctx.caja(
            "TechoTramo",
            a,
            lat,
            h + SieteProfunda.ALTO_PASILLO + 1.2,
            Vector3.new(ctx.m(SieteProfunda.ANCHO_ACCESO + 0.8), ctx.m(0.4), ctx.m(largo / pasos + 0.1)),
            { color = Modulos.color(ctx, "cubierta", "#141416"), material = Enum.Material.Marble }
        )
        tiraEmisiva(ctx, a, lat, h + SieteProfunda.ALTO_PASILLO + 0.95, largo / pasos - 0.5)
    end
    return a1
end

-- Panel de motivo (arte simplificado: bandas de color, sin texto ni copia de la obra).
local function motivo(
    ctx: Modulos.Ctx,
    nombre: string,
    cf: CFrame,
    ancho: number,
    alto: number,
    colores: { Color3 }
)
    local m = ctx.m
    local base = Cajas.caja(ctx.bloque, nombre, cf, Vector3.new(m(ancho), m(alto), m(0.08)), {
        color = Color3.fromRGB(28, 28, 30),
        colision = false,
    })
    Modulos.rotuloProvisional(ctx, base, "arte")
    local n = #colores
    for i, c in colores do
        local x = (i - (n + 1) / 2) * ancho / n
        local alturaBanda = alto * (0.35 + 0.5 * ((i * 37) % 10) / 10)
        Cajas.caja(
            ctx.bloque,
            nombre .. "Banda",
            cf * CFrame.new(m(x), m((alturaBanda - alto) / 2), -m(0.06)),
            Vector3.new(m(ancho / n * 0.8), m(alturaBanda), m(0.03)),
            { color = c, colision = false }
        )
    end
    return base
end

function SieteProfunda.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    local L, piso = ctx.L, ctx.piso
    local negro = Modulos.color(ctx, "muro", "#1C1C1E")
    local gris = Modulos.color(ctx, "granito_gris", "#6F7276")
    local madera = Modulos.color(ctx, "madera", "#8A5A33")
    local naranja = Modulos.color(ctx, "senal", "#E87722")
    local calle = -ctx.punto(0, 0, 0).Y * Config.v.MetrosPorStud -- m del riel a la calle
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
        Modulos.mobiliario(ctx, lat + (if lat > 0 then 1.0 else -1.0))
    end

    -- Muros de la nave: granito negro con banda gris y franja naranja de la línea.
    local W = ctx.anchoTotal
    for _, lado in { -1, 1 } do
        local muro = ctx.caja(
            "MuroNave",
            0,
            lado * (W - 0.35),
            SieteProfunda.TECHO / 2,
            Vector3.new(m(0.1), m(SieteProfunda.TECHO), m(L + 6)),
            {
                color = negro,
                material = Modulos.material(ctx, "muro", Enum.Material.Granite),
            }
        )
        -- Profundidad por tipo de construcción (la ficha dice 28-30 m): provisional de familia.
        Modulos.rotuloProvisional(ctx, muro, "nivel_riel")
        ctx.caja("BandaGranito", 0, lado * (W - 0.42), piso + 0.6, Vector3.new(m(0.05), m(1.2), m(L)), {
            color = gris,
            material = Enum.Material.Granite,
        })
        ctx.caja("Franja", 0, lado * (W - 0.45), piso + 2.2, Vector3.new(m(0.04), m(0.3), m(L)), {
            color = naranja,
            colision = false,
        })
    end
    -- Plafón negro marmoleado con hueco sobre las escaleras al vestíbulo (extremo −t).
    local hueco = 10 -- m del extremo de la nave sin plafón: altura libre sobre las escaleras
    ctx.caja(
        "Plafon",
        hueco / 2,
        0,
        SieteProfunda.TECHO + 0.2,
        Vector3.new(m(2 * W), m(0.4), m(L + 6 - hueco)),
        { color = Modulos.color(ctx, "cubierta", "#141416"), material = Enum.Material.Marble }
    )

    -- Muro central con ventanas entre sentidos (sección compuesta): base y dintel corridos y
    -- montantes; las ventanas quedan a la altura de los ojos desde el andén.
    local largoMuro = L + 6
    ctx.caja("MuroCentral", 0, 0, 0.9, Vector3.new(m(0.3), m(1.8), m(largoMuro)), {
        color = gris,
        material = Enum.Material.Granite,
    })
    ctx.caja(
        "MuroCentral",
        0,
        0,
        (3.4 + SieteProfunda.TECHO) / 2,
        Vector3.new(m(0.3), m(SieteProfunda.TECHO - 3.4), m(largoMuro)),
        {
            color = negro,
            material = Enum.Material.Granite,
        }
    )
    local a = -largoMuro / 2
    local ventanas = 0
    while a <= largoMuro / 2 do
        ctx.caja("Montante", a, 0, 2.6, Vector3.new(m(0.3), m(1.6), m(0.6)), {
            color = negro,
            material = Enum.Material.Granite,
        })
        a += 4
        ventanas += 1
    end
    ctx.bloque:SetAttribute("VentanasMuroCentral", ventanas - 1)

    -- Techo de vigas de apariencia de madera sobre cada andén y luminarias cálidas con sombras
    -- (la única luz con sombra de la estación).
    for _, lat in ctx.andenes do
        local x = -L / 2 + 0.75
        while x <= L / 2 do
            ctx.caja("Viga", x, lat, SieteProfunda.VIGAS, Vector3.new(m(ctx.Wa + 1.2), m(0.35), m(0.25)), {
                color = madera,
                material = Modulos.material(ctx, "madera", Enum.Material.Wood),
                colision = false,
            })
            x += 1.5
        end
        local luzA = -L / 2 + 6
        local k = 0
        while luzA <= L / 2 - 6 do
            k += 1
            local luz = ctx.caja(
                "Luminaria",
                luzA,
                lat,
                SieteProfunda.VIGAS - 0.3,
                Vector3.new(m(0.2), m(0.06), m(3)),
                {
                    color = Color3.fromRGB(255, 214, 160),
                    material = Enum.Material.Neon,
                    colision = false,
                }
            )
            local foco = Instance.new("PointLight")
            foco.Range = 16
            foco.Brightness = 1.2
            foco.Color = Color3.fromRGB(255, 205, 150)
            -- Fase 18: sombra solo en una de cada `LucesConSombraCadaN` (las sombras de luces
            -- puntuales son lo más caro del andén profundo en gama baja).
            foco.Shadows = (k - 1) % Config.v.LucesConSombraCadaN == 0
            foco.Parent = luz
            luzA += 12
        end
    end

    -- Letreros de nombre (mirando a la vía) y de dirección.
    local pares = {}
    for _, lat in ctx.andenes do
        local fuera = if lat > 0 then 1 else -1
        table.insert(pares, { fuera * (W - 0.5), -fuera })
    end
    Modulos.letrerosNombre(ctx, pares)
    local linea = DatosRed.Lineas["7"]
    for _, lat in ctx.andenes do
        local destino = if lat > 0 then linea.terminal_b else linea.terminal_a
        local frente = if lat > 0 then 1 else -1
        Modulos.letreroDireccion(
            ctx,
            frente * (L / 2 - 4),
            lat,
            Textos.f(Textos.senalizacion.direccion, { terminal = destino })
        )
    end

    -- Mural musical conservado (panel de motivo largo) y deidades junto a las escaleras.
    local muralLat = ctx.andenes[#ctx.andenes]
    local fueraMural = if muralLat > 0 then 1 else -1
    local baseMural = ctx.punto(L / 4, fueraMural * (W - 0.4), piso + 2.4)
    motivo(ctx, "MuralMusical", CFrame.lookAt(baseMural, baseMural - ctx.derecha * fueraMural), 18, 2.6, {
        Color3.fromRGB(200, 60, 40),
        Color3.fromRGB(240, 190, 60),
        Color3.fromRGB(40, 90, 170),
        Color3.fromRGB(230, 230, 220),
        Color3.fromRGB(150, 40, 120),
        Color3.fromRGB(60, 160, 120),
    })

    -- Escaleras de cada andén al vestíbulo profundo, en el extremo −t de la nave.
    local nivelV = SieteProfunda.VESTIBULO
    local largoEsc = (nivelV - piso) / Config.v.PendienteEscalera
    local aTope = -L / 2 + 1
    for k, lat in ctx.andenes do
        local dentro = if lat > 0 then -1 else 1
        local latEsc = lat + dentro * 0.4
        local abajo = ctx.punto(aTope + largoEsc, latEsc - 0.9, piso)
        local arriba = ctx.punto(aTope, latEsc - 0.9, nivelV)
        Cajas.escalera(ctx.bloque, "Escalera", abajo, arriba, m(1.6), {
            color = gris,
            material = Enum.Material.Granite,
        })
        Modulos.escaleraElectrica(
            ctx,
            ctx.punto(aTope + largoEsc, latEsc, piso),
            ctx.punto(aTope, latEsc, nivelV),
            0.9,
            true
        )
        if k == 1 then
            ctx.bloque:SetAttribute("EscaleraAbajo", abajo)
            ctx.bloque:SetAttribute("EscaleraArriba", arriba)
        end
        -- Deidades (paneles de motivo) en el muro junto al pie de la escalera.
        local fuera = if lat > 0 then 1 else -1
        local base = ctx.punto(aTope + largoEsc + 3, fuera * (W - 0.4), piso + 2.2)
        motivo(ctx, "MuralDeidades", CFrame.lookAt(base, base - ctx.derecha * fuera), 3, 2.2, {
            Color3.fromRGB(180, 70, 40),
            Color3.fromRGB(40, 120, 140),
            Color3.fromRGB(220, 180, 60),
        })
    end

    -- Vestíbulo profundo sobre el extremo de la nave: torniquetes automáticos.
    local aV0 = aTope
    local aV1 = aV0 - SieteProfunda.LARGO_VESTIBULO
    local anchoV = 2 * W
    local medioV = (aV0 + aV1) / 2
    ctx.caja(
        "Vestibulo",
        medioV,
        0,
        nivelV - 0.25,
        Vector3.new(m(anchoV), m(0.5), m(SieteProfunda.LARGO_VESTIBULO)),
        {
            color = gris,
            material = Enum.Material.Granite,
        }
    )
    for _, lado in { -1, 1 } do
        ctx.caja(
            "MuroVestibulo",
            medioV,
            lado * (anchoV / 2 + 0.2),
            nivelV + 2,
            Vector3.new(m(0.4), m(4), m(SieteProfunda.LARGO_VESTIBULO)),
            { color = negro, material = Enum.Material.Granite }
        )
    end
    ctx.caja(
        "TechoVestibulo",
        medioV,
        0,
        nivelV + 4.2,
        Vector3.new(m(anchoV + 0.8), m(0.4), m(SieteProfunda.LARGO_VESTIBULO)),
        {
            color = Modulos.color(ctx, "cubierta", "#141416"),
            material = Enum.Material.Marble,
        }
    )
    for _, lat in { -anchoV / 4, anchoV / 4 } do
        tiraEmisiva(ctx, medioV, lat, nivelV + 3.95, SieteProfunda.LARGO_VESTIBULO - 2)
    end
    local vest = ctx.punto(medioV, 0, nivelV + 0.05)
    ctx.bloque:SetAttribute("Vestibulo", vest)
    Modulos.torniquetes(ctx, ctx.punto(aV1 + 4, 0, nivelV), SieteProfunda.ANCHO_ACCESO, 6)
    -- Barandal sobre el hueco de la nave entre las escaleras, y muro de fondo con la boca del pasillo.
    ctx.caja("Barandal", aV0, 0, nivelV + 0.55, Vector3.new(m(5.8), m(1.1), m(0.15)), {
        color = gris,
        material = Enum.Material.Metal,
    })
    for _, lado in { -1, 1 } do
        local ancho = anchoV / 2 - SieteProfunda.ANCHO_ACCESO / 2
        ctx.caja(
            "MuroVestibulo",
            aV1,
            lado * (SieteProfunda.ANCHO_ACCESO / 2 + ancho / 2),
            nivelV + 2,
            Vector3.new(m(ancho), m(4), m(0.4)),
            { color = negro, material = Enum.Material.Granite }
        )
    end

    -- Acceso largo hasta Reforma: pasillo de vitrales, dos tramos con descanso y la boca.
    local aP0 = aV1
    local aP1 = aP0 - SieteProfunda.LARGO_VITRALES
    pasillo(ctx, "PasilloVitrales", aP0, aP1, nivelV, SieteProfunda.ANCHO_ACCESO)
    for i, v in SieteProfunda.VITRALES do
        local lado = if i % 2 == 0 then 1 else -1
        local aV = aP0 - SieteProfunda.LARGO_VITRALES * (i - 0.5) / #SieteProfunda.VITRALES
        local base = ctx.punto(aV, lado * (SieteProfunda.ANCHO_ACCESO / 2 - 0.05), nivelV + 1.9)
        local cf = CFrame.lookAt(base, base - ctx.derecha * lado)
        local vidrio = Cajas.caja(ctx.bloque, "Vitral", cf, Vector3.new(m(2.6), m(2.4), m(0.06)), {
            color = v.color,
            material = Enum.Material.Glass,
            transparencia = 0.2,
            colision = false,
        })
        vidrio:SetAttribute("Motivo", v.motivo)
        Modulos.rotuloProvisional(ctx, vidrio, "arte")
        Modulos.pictograma(ctx, cf * CFrame.new(0, 0, -m(0.05)), 1.6, v.motivo, Color3.fromRGB(30, 30, 30))
    end
    local nivelD = (nivelV + calle) / 2
    local aT1 = tramo(ctx, aP1, nivelV, nivelD, 0)
    local aD1 = aT1 - SieteProfunda.DESCANSO
    pasillo(ctx, "Descanso", aT1, aD1, nivelD, SieteProfunda.ANCHO_ACCESO)
    local aT2 = tramo(ctx, aD1, nivelD, calle, 0)
    -- Boca en la calle: losa de llegada, marquesina y la salida cerrada con letrero.
    local aBoca = aT2 - 4
    ctx.caja(
        "LlegadaCalle",
        (aT2 + aBoca) / 2,
        0,
        calle - 0.25,
        Vector3.new(m(SieteProfunda.ANCHO_ACCESO), m(0.5), m(4)),
        {
            color = gris,
            material = Enum.Material.Granite,
        }
    )
    ctx.caja(
        "Marquesina",
        (aD1 + aBoca) / 2 + 3,
        0,
        calle + 3.6,
        Vector3.new(m(SieteProfunda.ANCHO_ACCESO + 1.2), m(0.3), m(aD1 - aBoca)),
        {
            color = naranja,
            material = Enum.Material.Metal,
            colision = false,
        }
    )
    local puerta = ctx.punto(aBoca, 0, calle)
    local cfPuerta = CFrame.lookAt(puerta, puerta - ctx.t)
    Modulos.accesoCerrado(ctx, cfPuerta, SieteProfunda.ANCHO_ACCESO, Textos.anden.salidaCerrada)
    ctx.bloque:SetAttribute("Calle", ctx.punto(aBoca + 2, 0, calle + 0.1))
    -- Hueco del suelo de la calle sobre el último tramo (la escena lo recorta).
    ctx.bloque:SetAttribute("BocaA", ctx.punto(aD1 + 0.5, -(SieteProfunda.ANCHO_ACCESO / 2 + 0.6), calle))
    ctx.bloque:SetAttribute("BocaB", ctx.punto(aBoca, SieteProfunda.ANCHO_ACCESO / 2 + 0.6, calle))
    ctx.bloque:SetAttribute("ProfundidadMetros", calle)
    ctx.bloque:SetAttribute(
        "RecorridoMetros",
        largoEsc
            + SieteProfunda.LARGO_VESTIBULO
            + SieteProfunda.LARGO_VITRALES
            + 2 * (calle - nivelV) / 2 / Config.v.PendienteEscalera
            + SieteProfunda.DESCANSO
            + 4
    )

    -- Vista cerrada (túnel profundo): sin conos de ciudad.
    ctx.puntos.spawn = ctx.punto(aBoca + 2, 0, calle + 0.1)
    ctx.puntos.entrega = ctx.punto(0, ctx.andenes[1], piso + 0.1)
    ctx.puntos.zonasNPC = {}
    for _, lat in ctx.andenes do
        table.insert(
            ctx.puntos.zonasNPC,
            { centro = ctx.punto(0, lat, piso), largoMetros = L - 10, anchoMetros = ctx.Wa - 1.6 }
        )
    end
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return SieteProfunda
