--!strict
-- Familia «A subterránea terminal» (Fase 06 §3.4): Pantitlán A. Cajón a −6 m, dos andenes laterales
-- porticados, lucernario, puente central con escaleras piramidales, vestíbulo con torniquetes,
-- taquilla, mapa de la rebanada y accesos cerrados a las Líneas 1 y 5.
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local DatosRed = require(ReplicatedStorage.Compartido.DatosRed)
local Textos = require(ReplicatedStorage.Compartido.Textos)

local Cajas = require(script.Parent.Parent.Cajas)
local Modulos = require(script.Parent.Modulos)

local ASubterraneaTerminal = {}

function ASubterraneaTerminal.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
        Modulos.mobiliario(ctx, lat + (if lat > 0 then 0.9 else -0.9))
    end
    Modulos.columnas(ctx, ctx.andenes, 4.2)
    -- Muros del cajón con el color del ADN (provisional de familia) y franja de la línea.
    for _, lado in { -1, 1 } do
        local muro = ctx.caja(
            "MuroCajon",
            0,
            lado * (ctx.anchoTotal + 0.35),
            2.2,
            Vector3.new(m(0.1), m(4.4), m(ctx.L)),
            {
                color = Modulos.color(ctx, "muro", "#D8D2C4"),
                material = Modulos.material(ctx, "muro", Enum.Material.Concrete),
            }
        )
        Modulos.rotuloProvisional(ctx, muro, "paleta.muro")
    end
    Modulos.franja(ctx, 2.1, { -(ctx.anchoTotal + 0.29), ctx.anchoTotal + 0.29 })
    Modulos.letrerosNombre(ctx, { { -(ctx.anchoTotal + 0.25), 1 }, { ctx.anchoTotal + 0.25, -1 } })
    local linea = DatosRed.Lineas.A
    for _, lat in ctx.andenes do
        Modulos.letreroDireccion(
            ctx,
            ctx.haciaLinea * (ctx.L / 2 - 4),
            lat,
            Textos.f(Textos.senalizacion.direccion, { terminal = linea.terminal_b })
        )
    end
    -- Puente central sobre las vías con escaleras piramidales a cada andén.
    local altoPuente = 4.6
    ctx.caja("PuenteCentral", 0, 0, ctx.piso + altoPuente, Vector3.new(m(2 * ctx.anchoTotal), m(0.4), m(3)), {
        color = Modulos.color(ctx, "columna", "#C9C3B6"),
        material = Enum.Material.Concrete,
    })
    local pend = Config.v.PendienteEscalera
    local corrida = altoPuente / pend
    for _, lat in ctx.andenes do
        for _, s in { -1, 1 } do
            local arriba = ctx.punto(s * 1.5, lat, ctx.piso + altoPuente + 0.2)
            local abajo = ctx.punto(s * (1.5 + corrida), lat, ctx.piso)
            Cajas.escalera(ctx.bloque, "EscaleraPiramidal", abajo, arriba, m(2.2), {
                color = Color3.fromRGB(150, 146, 138),
                material = Enum.Material.Concrete,
            })
        end
    end
    -- Escaleras eléctricas que suben de cada andén al vestíbulo, junto a las escaleras fijas.
    for _, p in ctx.bloque:GetChildren() do
        if p.Name == "Escalera" and p:IsA("BasePart") then
            local largo = p.Size.Z / 2
            local cf = p.CFrame + p.CFrame.UpVector * (p.Size.Y / 2)
            local a, b = cf.Position - cf.LookVector * largo, cf.Position + cf.LookVector * largo
            local abajo, arriba = if a.Y < b.Y then a else b, if a.Y < b.Y then b else a
            local lado = if ctx.derecha:Dot(cf.Position - ctx.punto(0, 0, 0)) > 0 then 1 else -1
            Modulos.escaleraElectrica(ctx, abajo, arriba, lado, true)
        end
    end
    -- Vestíbulo: torniquetes, taquilla, mapa de la rebanada y accesos cerrados a 1 y 5.
    local vest = ctx.bloque:GetAttribute("Vestibulo")
    if typeof(vest) == "Vector3" then
        local centro = vest - Vector3.new(0, m(0.1), 0)
        Modulos.torniquetes(ctx, centro - ctx.t * ctx.haciaLinea * m(6), ctx.anchoTotal * 2, 8)
        Modulos.taquilla(ctx, CFrame.lookAt(centro + ctx.derecha * m(ctx.anchoTotal + 1), centro))
        local alturaMapa = Vector3.new(0, m(2), 0)
        local posMapa = centro - ctx.derecha * m(ctx.anchoTotal + 2.6) + alturaMapa
        Modulos.mapa(ctx, CFrame.lookAt(posMapa, posMapa + ctx.derecha), 6, 3.6)
        for i, l in { "1", "5" } do
            local pos = centro - ctx.t * ctx.haciaLinea * m(14) + ctx.derecha * m((i - 1.5) * 6)
            local acceso = Modulos.accesoCerrado(
                ctx,
                CFrame.lookAt(pos, pos + ctx.t * ctx.haciaLinea),
                4,
                Textos.anden.accesoCerrado
            )
            acceso:SetAttribute("Linea", l)
            local franja = Cajas.caja(
                ctx.bloque,
                "FranjaAcceso",
                CFrame.lookAt(
                    pos + Vector3.new(0, m(3.2), 0),
                    pos + Vector3.new(0, m(3.2), 0) + ctx.t * ctx.haciaLinea
                ),
                Vector3.new(m(4), m(0.3), m(0.05)),
                {
                    color = Color3.fromHex(DatosRed.Lineas[l].color_hex),
                    colision = false,
                }
            )
            franja:SetAttribute("Linea", l)
        end
        ctx.puntos.spawn = vest
    end
    ctx.puntos.entrega = ctx.punto(-ctx.haciaLinea * (ctx.L / 2 - 10), ctx.andenes[1], ctx.piso + 0.1)
    ctx.puntos.zonasNPC = {}
    for _, lat in ctx.andenes do
        table.insert(
            ctx.puntos.zonasNPC,
            { centro = ctx.punto(0, lat, ctx.piso), largoMetros = ctx.L - 10, anchoMetros = ctx.Wa - 1.6 }
        )
    end
    -- Vista cerrada (subterránea): sin conos.
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return ASubterraneaTerminal
