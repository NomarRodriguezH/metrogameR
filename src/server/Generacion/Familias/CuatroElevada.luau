--!strict
-- Familia «L4 elevada» (Fase 13 §3.1): prefabricada de la Línea 4 (Jamaica). Viaducto sobre el
-- eje de la avenida, andenes laterales (provisional H-03), paneles bajos naranja con la banda cian
-- encima, cubierta de lucernario con franjas translúcidas sobre cada andén, vestíbulo bajo el
-- viaducto con escaleras eléctricas y torniquetes, y correspondencia a la Línea 9 señalizada y
-- cerrada. La vista desde el andén es híbrida: por encima de los paneles bajos se ve la ciudad.
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local DatosRed = require(ReplicatedStorage.Compartido.DatosRed)
local Textos = require(ReplicatedStorage.Compartido.Textos)

local Cajas = require(script.Parent.Parent.Cajas)
local Modulos = require(script.Parent.Modulos)

local CuatroElevada = {}

CuatroElevada.ALTO_PANEL = 1.1 -- m: paneles bajos naranja del borde exterior del andén
CuatroElevada.FRANJAS = 6 -- franjas translúcidas a lo largo de la cubierta de cada andén

function CuatroElevada.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    local alto = Config.v.AlturaCubiertaMetros
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
        -- Mobiliario hacia el borde exterior (el borde de la vía queda libre).
        Modulos.mobiliario(ctx, lat + (if lat > 0 then 1.0 else -1.0))
    end
    Modulos.columnas(ctx, ctx.andenes, alto)
    -- Andenes laterales: provisional de familia (sin foto directa del andén de Jamaica, H-03).
    for _, p in ctx.bloque:GetChildren() do
        if p.Name == "Anden" and p:IsA("BasePart") then
            Modulos.rotuloProvisional(ctx, p, "tipo_anden")
        end
    end

    -- Paneles bajos naranja en el borde exterior de cada andén y la banda cian encima.
    local naranja = Modulos.color(ctx, "panel", "#D96C1E")
    for _, lat in ctx.andenes do
        local fuera = if lat > 0 then 1 else -1
        local borde = lat + fuera * (ctx.Wa / 2 - 0.15)
        local p = ctx.caja(
            "PanelBajo",
            0,
            borde,
            ctx.piso + CuatroElevada.ALTO_PANEL / 2,
            Vector3.new(m(0.2), m(CuatroElevada.ALTO_PANEL), m(ctx.L)),
            { color = naranja, material = Modulos.material(ctx, "panel", Enum.Material.SmoothPlastic) }
        )
        Modulos.rotuloProvisional(ctx, p, "paleta")
        Modulos.franja(ctx, ctx.piso + CuatroElevada.ALTO_PANEL + 0.12, { borde })
    end

    -- Cubierta de lucernario sobre cada andén: losa gris con franjas translúcidas.
    local gris = Modulos.color(ctx, "muro", "#9A9A96")
    local claro = Modulos.color(ctx, "cubierta", "#D9E2DE")
    for _, lat in ctx.andenes do
        local ancho = ctx.Wa + 1.2
        local losa = ctx.caja(
            "Cubierta",
            0,
            lat,
            ctx.piso + alto + 0.15,
            Vector3.new(m(ancho), m(0.3), m(ctx.L + 4)),
            { color = gris, material = Enum.Material.Metal }
        )
        Modulos.rotuloProvisional(ctx, losa, "cubierta")
        local paso = (ctx.L + 4) / CuatroElevada.FRANJAS
        for i = 1, CuatroElevada.FRANJAS do
            local a = -(ctx.L + 4) / 2 + paso * (i - 0.5)
            ctx.caja(
                "Lucernario",
                a,
                lat,
                ctx.piso + alto + 0.32,
                Vector3.new(m(ancho - 1), m(0.06), m(paso * 0.55)),
                {
                    color = claro,
                    material = Enum.Material.Glass,
                    transparencia = 0.45,
                    colision = false,
                }
            )
        end
        -- Luminarias fluorescentes bajo la cubierta.
        local x = -ctx.L / 2 + 8
        while x <= ctx.L / 2 - 8 do
            local luz =
                ctx.caja("Luminaria", x, lat, ctx.piso + alto - 0.1, Vector3.new(m(0.15), m(0.05), m(2.4)), {
                    color = Color3.fromRGB(120, 120, 118),
                    colision = false,
                })
            local foco = Instance.new("PointLight")
            foco.Range = 14
            foco.Brightness = 1
            foco.Enabled = false
            foco.Parent = luz
            x += 12
        end
    end

    -- Letreros de nombre mirando a cada vía y de dirección en los extremos.
    local pares = {}
    for _, lat in ctx.andenes do
        local haciaVia = if lat > 0 then -1 else 1
        table.insert(pares, { lat + haciaVia * (ctx.Wa / 2 - 1.2), haciaVia })
    end
    Modulos.letrerosNombre(ctx, pares)
    local linea = DatosRed.Lineas["4"]
    -- Andén de la derecha (lat > 0): trenes con d creciente; el de la izquierda, al revés.
    for _, lat in ctx.andenes do
        local destino = if lat > 0 then linea.terminal_b else linea.terminal_a
        local frente = if lat > 0 then 1 else -1
        Modulos.letreroDireccion(
            ctx,
            frente * (ctx.L / 2 - 4),
            lat,
            Textos.f(Textos.senalizacion.direccion, { terminal = destino })
        )
    end

    -- Escaleras eléctricas junto a las escaleras de cada andén (suben al andén).
    for _, p in ctx.bloque:GetChildren() do
        if p.Name == "Escalera" and p:IsA("BasePart") then
            local largo = p.Size.Z / 2
            local cf = p.CFrame + p.CFrame.UpVector * (p.Size.Y / 2)
            local a, b = cf.Position - cf.LookVector * largo, cf.Position + cf.LookVector * largo
            local abajo, arriba = if a.Y < b.Y then a else b, if a.Y < b.Y then b else a
            local lado = if ctx.derecha:Dot(cf.Position - ctx.punto(0, 0, 0)) > 0 then -1 else 1
            local e = Modulos.escaleraElectrica(ctx, abajo, arriba, lado * 0.8, true)
            e.Size = Vector3.new(m(1.0), e.Size.Y, e.Size.Z)
        end
    end

    -- Vestíbulo bajo el viaducto: torniquetes y la correspondencia a la Línea 9, cerrada.
    local vest = ctx.bloque:GetAttribute("Vestibulo")
    if typeof(vest) == "Vector3" then
        ctx.puntos.spawn = vest
        Modulos.torniquetes(ctx, vest + ctx.t * ctx.haciaLinea * m(4), m(8), 4)
        local cfPaso = CFrame.lookAt(
            vest - ctx.derecha * m(ctx.anchoTotal + 2),
            vest - ctx.derecha * m(ctx.anchoTotal + 3)
        )
        local muro = Modulos.accesoCerrado(ctx, cfPaso, 4, Textos.anden.accesoCerrado)
        muro:SetAttribute("Correspondencia", "L9-06")
        local base = vest - ctx.derecha * m(ctx.anchoTotal + 1.6) + Vector3.new(0, m(2.8), 0)
        local cf = CFrame.lookAt(base, base + ctx.derecha)
        local color = Modulos.color(ctx, "correspondencia", "#F2C500")
        local panel = Cajas.caja(ctx.bloque, "Correspondencia", cf, Vector3.new(m(3.4), m(1.0), m(0.08)), {
            color = color,
            colision = false,
        })
        Modulos.texto(
            panel,
            Textos.f(Textos.anden.correspondencia, { linea = "9" }),
            color,
            Color3.fromRGB(20, 20, 20)
        )
        Cajas.caja(
            ctx.bloque,
            "FranjaCorrespondencia",
            cf * CFrame.new(0, -m(0.7), 0),
            Vector3.new(m(1), m(0.25), m(0.08)),
            {
                color = Color3.fromHex(DatosRed.Lineas["9"].color_hex),
                colision = false,
            }
        )
    end

    -- Vista híbrida: por encima de los paneles bajos, a ambos lados y hasta el horizonte.
    for _, lado in { -1, 1 } do
        Modulos.cono(ctx, lado * ctx.anchoTotal, lado, 90, Config.v.RadioCorredorCiudadMediaMetros)
    end
    ctx.puntos.entrega = ctx.punto(0, ctx.andenes[1], ctx.piso + 0.1)
    ctx.puntos.zonasNPC = {}
    for _, lat in ctx.andenes do
        table.insert(
            ctx.puntos.zonasNPC,
            { centro = ctx.punto(0, lat, ctx.piso), largoMetros = ctx.L - 10, anchoMetros = ctx.Wa - 1.6 }
        )
    end
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return CuatroElevada
