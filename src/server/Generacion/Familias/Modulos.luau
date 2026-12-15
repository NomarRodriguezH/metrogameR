--!strict
-- Módulos reutilizables de las familias de estación (Fase 06 §3.1). Cada uno recibe el contexto
-- de la estación (posición, orientación, andenes) y los parámetros del ADN (paleta, materiales,
-- columnas, cubierta, ícono). No tocan servicios.
--
-- Tipografía de letreros: Enum.Font.BuilderSansBold (fuente propia de Roblox, legible y neutra;
-- no es la del STC, H-33). Pictogramas propios y simplificados desde la descripción del ADN.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)

local Cajas = require(script.Parent.Parent.Cajas)

local Modulos = {}

Modulos.FUENTE = Enum.Font.BuilderSansBold

-- FontFace de la tipografía elegida (la propiedad Font está obsoleta y no se serializa bien).
function Modulos.fuente(): Font
    return Font.fromEnum(Modulos.FUENTE)
end

export type Ctx = {
    id: string,
    bloque: Model,
    adn: any,
    punto: (a: number, lat: number, alto: number) -> Vector3,
    caja: (nombre: string, a: number, lat: number, alto: number, tam: Vector3, estilo: Cajas.Estilo) -> Part,
    orient: CFrame,
    t: Vector3,
    derecha: Vector3,
    andenes: { number },
    L: number,
    Wa: number,
    piso: number,
    anchoTotal: number,
    E: number,
    libre: number,
    haciaLinea: number,
    subterranea: boolean,
    elevada: boolean,
    m: (number) -> number,
    provisionales: { [string]: boolean },
    conos: { any },
    puntos: { [string]: any },
}

-- Color del ADN (hex) o el respaldo.
function Modulos.color(ctx: Ctx, clave: string, respaldo: string): Color3
    local hex = ctx.adn and ctx.adn.paleta and ctx.adn.paleta[clave]
    return Color3.fromHex(hex or respaldo)
end

-- Material del ADN (nombre de Enum.Material) o el respaldo.
function Modulos.material(ctx: Ctx, clave: string, respaldo: Enum.Material): Enum.Material
    local nombre = ctx.adn and ctx.adn.materiales and ctx.adn.materiales[clave]
    if type(nombre) == "string" then
        local ok, valor = pcall(function()
            return (Enum.Material :: any)[nombre]
        end)
        if ok and valor then
            return valor
        end
    end
    return respaldo
end

-- Rótulo «PROVISIONAL» (H-03) visible solo con la capa de depuración (atributo Depuracion).
function Modulos.rotuloProvisional(ctx: Ctx, parte: BasePart, campo: string)
    if not ctx.provisionales[campo] then
        return
    end
    parte:SetAttribute("Provisional", campo)
    local bb = Instance.new("BillboardGui")
    bb.Name = "RotuloProvisional"
    bb.Size = UDim2.fromOffset(180, 36)
    bb.StudsOffset = Vector3.new(0, 4, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false -- lo enciende la capa de depuración del menú de pruebas
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundColor3 = Color3.fromRGB(255, 120, 0)
    t.TextColor3 = Color3.new(0, 0, 0)
    t.TextScaled = true
    t.FontFace = Modulos.fuente()
    t.Text = "PROVISIONAL · " .. campo
    t.Parent = bb
    bb.Parent = parte
end

-- Texto en una cara de una parte.
function Modulos.texto(parte: BasePart, texto: string, fondo: Color3?, color: Color3?, cara: Enum.NormalId?)
    local g = Instance.new("SurfaceGui")
    g.Name = "Texto"
    g.Face = cara or Enum.NormalId.Front
    g.PixelsPerStud = 30
    g.LightInfluence = 0.3
    local etiqueta = Instance.new("TextLabel")
    etiqueta.Size = UDim2.fromScale(1, 1)
    etiqueta.BackgroundColor3 = fondo or Color3.new(1, 1, 1)
    etiqueta.BackgroundTransparency = if fondo then 0 else 1
    etiqueta.TextColor3 = color or Color3.new(1, 1, 1)
    etiqueta.TextScaled = true
    etiqueta.FontFace = Modulos.fuente()
    etiqueta.Text = texto
    etiqueta.Parent = g
    g.Parent = parte
end

-- ===== Andén =====

-- Piso del andén: liso o damero (losetas de 4 m en dos columnas), franja amarilla y guía táctil.
function Modulos.andenVestido(ctx: Ctx, lat: number)
    local m = ctx.m
    local L, Wa = ctx.L, ctx.Wa
    local piso = ctx.piso
    local colorA = Modulos.color(ctx, "piso_a", "#8C8A85")
    local colorB = Modulos.color(ctx, "piso_b", "#B5B3AD")
    local material = Modulos.material(ctx, "piso", Enum.Material.Marble)
    if ctx.adn and ctx.adn.piso == "damero" then
        local largo = 4
        local n = math.floor(L / largo)
        for i = 0, n - 1 do
            for j = 0, 1 do
                local a = -L / 2 + largo * (i + 0.5)
                local lj = lat + (j - 0.5) * (Wa - 1.2) / 2
                local p = ctx.caja(
                    "Loseta",
                    a,
                    lj,
                    piso + 0.005,
                    Vector3.new(m((Wa - 1.2) / 2), m(0.02), m(largo)),
                    {
                        color = if (i + j) % 2 == 0 then colorA else colorB,
                        material = material,
                        colision = false,
                    }
                )
                if i == 0 and j == 0 then
                    Modulos.rotuloProvisional(ctx, p, "paleta.piso")
                end
            end
        end
    else
        local p = ctx.caja("PisoAnden", 0, lat, piso + 0.005, Vector3.new(m(Wa - 1.2), m(0.02), m(L)), {
            color = colorA,
            material = material,
            colision = false,
        })
        Modulos.rotuloProvisional(ctx, p, "paleta.piso")
    end
    -- Guía podotáctil junto a cada borde con vía.
    local tactil = Modulos.color(ctx, "tactil", "#E8C832")
    for _, borde in { -1, 1 } do
        ctx.caja(
            "GuiaTactil",
            0,
            lat + borde * (Wa / 2 - 0.85),
            piso + 0.02,
            Vector3.new(m(0.3), m(0.03), m(L)),
            {
                color = tactil,
                material = Enum.Material.DiamondPlate,
                colision = false,
            }
        )
    end
end

-- Bancas y botes en el eje del andén.
function Modulos.mobiliario(ctx: Ctx, lat: number)
    local m = ctx.m
    local a = -ctx.L / 2 + 22
    local k = 0
    while a <= ctx.L / 2 - 22 do
        k += 1
        if k % 2 == 1 then
            ctx.caja("Banca", a, lat, ctx.piso + 0.22, Vector3.new(m(0.5), m(0.45), m(2.2)), {
                color = Modulos.color(ctx, "muro", "#8A857C"),
                material = Enum.Material.Concrete,
            })
        else
            local bote = ctx.caja("Bote", a, lat, ctx.piso + 0.4, Vector3.new(m(0.45), m(0.8), m(0.45)), {
                color = Color3.fromRGB(60, 62, 66),
                material = Enum.Material.Metal,
            })
            bote.Shape = Enum.PartType.Cylinder
            bote.Size = Vector3.new(m(0.8), m(0.45), m(0.45))
            bote.CFrame = CFrame.new(ctx.punto(a, lat, ctx.piso + 0.4)) * CFrame.Angles(0, 0, math.rad(90))
        end
        a += 15
    end
end

-- ===== Estructura =====

-- Columnas según el ADN: triada de tubos, porticada (pares), rectangular.
function Modulos.columnas(ctx: Ctx, lats: { number }, alto: number)
    local m = ctx.m
    local c = (ctx.adn and ctx.adn.columnas) or { tipo = "rectangular", separacion_m = 15, ancho_m = 0.6 }
    local color = Modulos.color(ctx, "columna", "#B8B8B4")
    local material = Modulos.material(ctx, "columna", Enum.Material.Concrete)
    local sep = c.separacion_m or 15
    local ancho = c.ancho_m or 0.6
    local primera = true
    for _, lat in lats do
        local a = -ctx.L / 2 + sep / 2
        while a <= ctx.L / 2 - sep / 2 + 0.01 do
            local piezas = {}
            if c.tipo == "triada_tubos" then
                for i = -1, 1 do
                    table.insert(piezas, { lat + i * (ancho + 0.15), true })
                end
            elseif c.tipo == "porticada" then
                table.insert(piezas, { lat - 1.2, false })
                table.insert(piezas, { lat + 1.2, false })
            else
                table.insert(piezas, { lat, false })
            end
            for _, pz in piezas do
                local p = ctx.caja(
                    "Columna",
                    a,
                    pz[1],
                    ctx.piso + alto / 2,
                    Vector3.new(m(ancho), m(alto), m(ancho)),
                    {
                        color = color,
                        material = material,
                    }
                )
                if pz[2] then
                    p.Shape = Enum.PartType.Cylinder
                    p.Size = Vector3.new(m(alto), m(ancho), m(ancho))
                    p.CFrame = CFrame.new(ctx.punto(a, pz[1], ctx.piso + alto / 2))
                        * CFrame.Angles(0, 0, math.rad(90))
                end
                if primera then
                    Modulos.rotuloProvisional(ctx, p, "columnas")
                    primera = false
                end
            end
            if c.tipo == "porticada" then
                -- Trabe del pórtico.
                ctx.caja("Trabe", a, lat, ctx.piso + alto + 0.3, Vector3.new(m(3.4), m(0.6), m(ancho)), {
                    color = color,
                    material = material,
                })
            end
            a += sep
        end
    end
end

-- Bóveda de cañón corrido en segmentos, abierta por los costados.
function Modulos.boveda(ctx: Ctx, arranque: number, radio: number, segmentos: number)
    local m = ctx.m
    local color = Modulos.color(ctx, "cubierta", "#2E2A26")
    local material = Modulos.material(ctx, "cubierta", Enum.Material.Metal)
    local abertura = math.rad(130)
    for i = 0, segmentos - 1 do
        local a0 = -abertura / 2 + abertura * i / segmentos
        local a1 = -abertura / 2 + abertura * (i + 1) / segmentos
        local medio = (a0 + a1) / 2
        local lat = math.sin(medio) * radio
        local alto = arranque + math.cos(medio) * radio - radio * math.cos(abertura / 2)
        local cuerda = 2 * radio * math.sin((a1 - a0) / 2)
        local cf = CFrame.new(ctx.punto(0, lat, ctx.piso + alto)) * ctx.orient * CFrame.Angles(0, 0, -medio)
        Cajas.caja(ctx.bloque, "Boveda", cf, Vector3.new(m(cuerda + 0.05), m(0.15), m(ctx.L + 8)), {
            color = color,
            material = material,
        })
    end
end

-- Plafón (losa plana) a una altura sobre el andén; perforado se marca con transparencia baja.
function Modulos.plafon(ctx: Ctx, alto: number, ancho: number, perforado: boolean)
    local m = ctx.m
    local p = ctx.caja("Plafon", 0, 0, ctx.piso + alto, Vector3.new(m(ancho), m(0.2), m(ctx.L + 6)), {
        color = Modulos.color(ctx, "cubierta", "#2B2D30"),
        material = Modulos.material(ctx, "cubierta", Enum.Material.DiamondPlate),
        transparencia = if perforado then 0.05 else 0,
    })
    p:SetAttribute("Perforado", perforado)
    -- Luminarias lineales del plafón.
    local x = -ctx.L / 2 + 8
    while x <= ctx.L / 2 - 8 do
        for _, lat in ctx.andenes do
            local luz =
                ctx.caja("Luminaria", x, lat, ctx.piso + alto - 0.15, Vector3.new(m(0.15), m(0.05), m(2.4)), {
                    color = Color3.fromRGB(120, 120, 118),
                    colision = false,
                })
            local foco = Instance.new("PointLight")
            foco.Range = 14
            foco.Brightness = 1
            foco.Enabled = false
            foco.Parent = luz
        end
        x += 12
    end
end

-- Muro bajo (de cerámica en la Línea A) a cada lado de las vías: deja ver la calle por encima.
function Modulos.murosBajos(ctx: Ctx, alto: number)
    local m = ctx.m
    for _, lado in { -1, 1 } do
        ctx.caja(
            "MuroBajo",
            0,
            lado * (ctx.anchoTotal + 0.3),
            alto / 2 - 0.6,
            Vector3.new(m(0.3), m(alto + 0.6), m(ctx.L + 6)),
            {
                color = Modulos.color(ctx, "ceramica", "#8A857C"),
                material = Modulos.material(ctx, "ceramica", Enum.Material.Concrete),
            }
        )
    end
end

-- Franja continua del color de la línea en los muros o bajo la cubierta.
function Modulos.franja(ctx: Ctx, alto: number, lats: { number })
    local m = ctx.m
    for _, lat in lats do
        ctx.caja("Franja", 0, lat, alto, Vector3.new(m(0.08), m(0.35), m(ctx.L)), {
            color = Modulos.color(ctx, "senal", "#981D97"),
            colision = false,
        })
    end
end

-- ===== Circulación =====

-- Escalera eléctrica junto a una escalera: el cliente mueve al jugador por ella
-- (EscaleraElectrica.client). Atributos: Direccion (unitario, de abajo hacia arriba) y Velocidad.
function Modulos.escaleraElectrica(ctx: Ctx, abajo: Vector3, arriba: Vector3, lado: number, sube: boolean)
    local m = ctx.m
    local desplazamiento = ctx.derecha * m(lado * 1.6)
    local a, b = abajo + desplazamiento, arriba + desplazamiento
    local p = Cajas.escalera(ctx.bloque, "EscaleraElectrica", a, b, m(1.2), {
        color = Color3.fromRGB(70, 72, 78),
        material = Enum.Material.DiamondPlate,
    })
    local dir = (b - a).Unit
    p:SetAttribute("Direccion", if sube then dir else -dir)
    p:SetAttribute("Velocidad", 0.75 / Config.v.MetrosPorStud)
    -- Pasamanos.
    for _, s in { -1, 1 } do
        local off = ctx.derecha * m(s * 0.7) + Vector3.new(0, m(1), 0)
        Cajas.barra(ctx.bloque, "PasamanosEscalera", a + off, b + off, m(0.12), m(0.12), {
            color = Color3.fromRGB(30, 30, 32),
            colision = false,
        })
    end
    return p
end

-- Torniquetes: postes con huecos de paso (los postes chocan, los huecos no).
function Modulos.torniquetes(ctx: Ctx, centro: Vector3, ancho: number, n: number)
    local m = ctx.m
    for i = 0, n do
        local off = ctx.derecha * m((i - n / 2) * ancho / n)
        local cf = CFrame.new(centro + off + Vector3.new(0, m(0.5), 0)) * ctx.orient
        Cajas.caja(ctx.bloque, "Torniquete", cf, Vector3.new(m(0.3), m(1), m(1.2)), {
            color = Color3.fromRGB(180, 182, 186),
            material = Enum.Material.Metal,
        })
    end
end

-- Taquilla: caja con ventanilla.
function Modulos.taquilla(ctx: Ctx, cf: CFrame)
    local m = ctx.m
    Cajas.caja(ctx.bloque, "Taquilla", cf + Vector3.new(0, m(1.25), 0), Vector3.new(m(3), m(2.5), m(2)), {
        color = Modulos.color(ctx, "muro", "#D8D2C4"),
        material = Enum.Material.Concrete,
    })
    local v = Cajas.caja(
        ctx.bloque,
        "Ventanilla",
        cf * CFrame.new(0, m(1.4), -m(1.02)),
        Vector3.new(m(1.2), m(0.6), m(0.05)),
        {
            color = Color3.fromRGB(150, 190, 210),
            material = Enum.Material.Glass,
            transparencia = 0.3,
            colision = false,
        }
    )
    Modulos.texto(v, "TAQUILLA", nil, Color3.fromRGB(20, 20, 20))
end

-- Anuncio genérico (panel publicitario sin marca).
function Modulos.anuncio(ctx: Ctx, cf: CFrame, ancho: number)
    local m = ctx.m
    local p = Cajas.caja(ctx.bloque, "Anuncio", cf, Vector3.new(m(ancho), m(1.6), m(0.08)), {
        color = Color3.fromRGB(230, 230, 225),
        colision = false,
    })
    Modulos.texto(p, "", Color3.fromRGB(70, 120, 160))
end

-- Panel de arte simplificado (placas conmemorativas, etc.).
function Modulos.panelArte(ctx: Ctx, cf: CFrame, titulo: string)
    local m = ctx.m
    local p = Cajas.caja(ctx.bloque, "PanelArte", cf, Vector3.new(m(2.4), m(1.6), m(0.1)), {
        color = Color3.fromRGB(150, 120, 80),
        material = Enum.Material.Slate,
        colision = false,
    })
    Modulos.texto(p, titulo, Color3.fromRGB(110, 86, 58), Color3.fromRGB(240, 225, 200))
    Modulos.rotuloProvisional(ctx, p, "arte")
end

-- Acceso cerrado: muro con letrero y barrera (Barreras.server avisa al tocarla).
function Modulos.accesoCerrado(ctx: Ctx, cf: CFrame, ancho: number, texto: string)
    local m = ctx.m
    local muro = Cajas.caja(
        ctx.bloque,
        "AccesoCerrado",
        cf + Vector3.new(0, m(1.5), 0),
        Vector3.new(m(ancho), m(3), m(0.3)),
        {
            color = Color3.fromRGB(90, 92, 96),
            material = Enum.Material.Metal,
        }
    )
    muro:SetAttribute("Barrera", texto)
    local letrero = Cajas.caja(
        ctx.bloque,
        "LetreroAcceso",
        cf * CFrame.new(0, m(2.4), -m(0.2)),
        Vector3.new(m(math.min(ancho, 3.2)), m(0.5), m(0.05)),
        {
            color = Color3.fromRGB(30, 30, 30),
            colision = false,
        }
    )
    Modulos.texto(letrero, texto, Color3.fromRGB(30, 30, 30), Color3.fromRGB(255, 255, 255))
    return muro
end

-- Barrera invisible con aviso (salidas y bordes).
function Modulos.barrera(ctx: Ctx, cf: CFrame, tam: Vector3, texto: string): Part
    local p = Cajas.caja(ctx.bloque, "Barrera", cf, tam, {
        color = Color3.fromRGB(255, 0, 0),
        transparencia = 1,
    })
    p.CanTouch = true
    p.CanQuery = false
    p:SetAttribute("Barrera", texto)
    return p
end

-- ===== Señalización =====

-- Pictograma propio y simplificado desde la descripción del ADN (H-33), sobre un panel.
function Modulos.pictograma(ctx: Ctx, cf: CFrame, lado: number, icono: string, color: Color3)
    local m = ctx.m
    local fondo = Cajas.caja(ctx.bloque, "Pictograma", cf, Vector3.new(m(lado), m(lado), m(0.06)), {
        color = Color3.new(1, 1, 1),
        colision = false,
    })
    Modulos.rotuloProvisional(ctx, fondo, "icono")
    local function trazo(x0: number, y0: number, x1: number, y1: number, grosor: number)
        local a = cf * CFrame.new(m(x0 * lado), m(y0 * lado), -m(0.05))
        local b = cf * CFrame.new(m(x1 * lado), m(y1 * lado), -m(0.05))
        local largo = (b.Position - a.Position).Magnitude
        local medio = (a.Position + b.Position) / 2
        local ang = math.atan2(y1 - y0, x1 - x0)
        local orient = cf - cf.Position
        Cajas.caja(
            ctx.bloque,
            "Trazo",
            CFrame.new(medio) * orient * CFrame.Angles(0, 0, ang),
            Vector3.new(largo, m(grosor * lado), m(0.03)),
            {
                color = color,
                colision = false,
            }
        )
    end
    if icono == "espigas" then
        for _, x in { -0.15, 0.15 } do
            trazo(x, -0.4, x, 0.25, 0.04)
            for k = 0, 3 do
                local y = -0.05 + k * 0.1
                trazo(x, y, x - 0.1, y + 0.08, 0.05)
                trazo(x, y, x + 0.1, y + 0.08, 0.05)
            end
        end
    elseif icono == "canoa" then
        trazo(-0.35, -0.05, 0.25, -0.05, 0.1)
        trazo(0.25, -0.05, 0.38, 0.12, 0.08)
        trazo(-0.4, -0.3, -0.1, -0.25, 0.04)
        trazo(-0.1, -0.25, 0.2, -0.3, 0.04)
        trazo(0.2, -0.3, 0.4, -0.25, 0.04)
    elseif icono == "banderas" then
        for _, x in { -0.2, 0.15 } do
            trazo(x, -0.4, x, 0.35, 0.04)
            trazo(x + 0.02, 0.33, x + 0.22, 0.22, 0.14)
        end
    else
        trazo(-0.3, 0, 0.3, 0, 0.1)
    end
    return fondo
end

-- Letrero de nombre: panel grande del color de la línea con el nombre y el pictograma.
-- Legible desde el tren a 40 km/h (3.2 × 0.7 m a 2.6 m de altura, cada 25 m).
function Modulos.letrerosNombre(ctx: Ctx, lats: { { number } })
    local m = ctx.m
    local nombre = DatosRed.Estaciones[ctx.id].nombre
    local senal = Modulos.color(ctx, "senal", "#981D97")
    for _, par in lats do
        local lat, mira = par[1], par[2]
        local a = -ctx.L / 2 + 15
        while a <= ctx.L / 2 - 15 do
            local base = ctx.punto(a, lat, ctx.piso + 2.6)
            local cf = CFrame.lookAt(base, base + ctx.derecha * mira)
            local p = Cajas.caja(ctx.bloque, "LetreroNombre", cf, Vector3.new(m(3.2), m(0.7), m(0.1)), {
                color = senal,
                colision = false,
            })
            Modulos.texto(p, nombre, senal, Color3.new(1, 1, 1))
            Modulos.pictograma(
                ctx,
                cf * CFrame.new(-m(2.1), 0, 0),
                0.7,
                (ctx.adn and ctx.adn.icono) or "generico",
                senal
            )
            a += 25
        end
    end
end

-- Letrero de dirección (H-17): en los extremos del andén.
function Modulos.letreroDireccion(ctx: Ctx, a: number, lat: number, texto: string)
    local m = ctx.m
    local base = ctx.punto(a, lat, ctx.piso + 3)
    local cf = CFrame.lookAt(base, base - ctx.t * math.sign(a))
    local p = Cajas.caja(ctx.bloque, "LetreroDireccion", cf, Vector3.new(m(2.6), m(0.5), m(0.08)), {
        color = Color3.fromRGB(20, 20, 24),
        colision = false,
    })
    Modulos.texto(p, texto, Color3.fromRGB(20, 20, 24), Color3.new(1, 1, 1))
end

-- Mapa de la rebanada: SurfaceGui con las 12 líneas atenuadas y las estaciones construidas
-- resaltadas (EditableImage exige verificación de identidad y no se replica; ver decisiones).
function Modulos.mapa(ctx: Ctx, cf: CFrame, ancho: number, alto: number)
    local m = ctx.m
    local panel = Cajas.caja(ctx.bloque, "MapaRebanada", cf, Vector3.new(m(ancho), m(alto), m(0.1)), {
        color = Color3.fromRGB(245, 245, 240),
        colision = false,
    })
    local g = Instance.new("SurfaceGui")
    g.Name = "Mapa"
    g.Face = Enum.NormalId.Front
    g.PixelsPerStud = 12
    g.LightInfluence = 0.2
    g.Parent = panel
    -- Extensión de la red.
    local xmin, xmax, ymin, ymax = math.huge, -math.huge, math.huge, -math.huge
    for _, plano in DatosRed.Trazas do
        for i = 1, #plano, 2 do
            xmin, xmax = math.min(xmin, plano[i]), math.max(xmax, plano[i])
            ymin, ymax = math.min(ymin, plano[i + 1]), math.max(ymax, plano[i + 1])
        end
    end
    local margen = 0.05
    local function aUI(x: number, y: number): (number, number)
        local u = margen + (1 - 2 * margen) * (x - xmin) / (xmax - xmin)
        local v = margen + (1 - 2 * margen) * (1 - (y - ymin) / (ymax - ymin))
        return u, v
    end
    local rebanada = {}
    for _, id in DatosRed.Rebanada do
        rebanada[DatosRed.Estaciones[id].linea] = true
    end
    local proporcion = ancho / alto
    for linea, plano in DatosRed.Trazas do
        local color = Color3.fromHex(DatosRed.Lineas[linea].color_hex)
        local activa = rebanada[linea] ~= nil
        local paso = 6
        local i = 1
        while i + paso * 2 <= #plano do
            local x0, y0 = aUI(plano[i], plano[i + 1])
            local j = math.min(i + paso * 2, #plano - 1)
            local x1, y1 = aUI(plano[j], plano[j + 1])
            local dx, dy = (x1 - x0) * proporcion, y1 - y0
            local largo = math.sqrt(dx * dx + dy * dy)
            local f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.fromScale((x0 + x1) / 2, (y0 + y1) / 2)
            f.Size = UDim2.new(largo / proporcion, 0, 0, if activa then 6 else 3)
            f.Rotation = math.deg(math.atan2(dy, dx))
            f.BorderSizePixel = 0
            f.BackgroundColor3 = color
            f.BackgroundTransparency = if activa then 0 else 0.6
            f.Parent = g
            i = j
        end
    end
    for _, id in DatosRed.Rebanada do
        local e = DatosRed.Estaciones[id]
        local u, v = aUI(e.x_m, e.y_m)
        local punto = Instance.new("Frame")
        punto.AnchorPoint = Vector2.new(0.5, 0.5)
        punto.Position = UDim2.fromScale(u, v)
        punto.Size = UDim2.fromOffset(12, 12)
        punto.BackgroundColor3 = Color3.new(1, 1, 1)
        punto.BorderSizePixel = 2
        punto.Parent = g
        local nombre = Instance.new("TextLabel")
        nombre.Position = UDim2.new(u, 8, v, -8)
        nombre.Size = UDim2.fromOffset(180, 18)
        nombre.BackgroundTransparency = 1
        nombre.TextXAlignment = Enum.TextXAlignment.Left
        nombre.TextScaled = true
        nombre.FontFace = Modulos.fuente()
        nombre.TextColor3 = Color3.fromRGB(20, 20, 20)
        nombre.Text = e.nombre
        nombre.Parent = g
    end
    return panel
end

-- Cono de vista de un andén (vista-ciudad §2): para que la Fase 12 genere ciudad solo donde se ve.
function Modulos.cono(ctx: Ctx, lat: number, lado: number, anguloGrados: number, alcanceMetros: number)
    local origen = ctx.punto(0, lat, ctx.piso + 1.6)
    table.insert(ctx.conos, {
        origen = { origen.X, origen.Y, origen.Z },
        direccion = { ctx.derecha.X * lado, 0, ctx.derecha.Z * lado },
        angulo = anguloGrados,
        alcanceMetros = alcanceMetros,
    })
end

return Modulos
