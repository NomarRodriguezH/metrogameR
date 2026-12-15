--!strict
-- Familia «9 elevada terminal» (Fase 06 §3.6): Pantitlán L9. Viaducto a +9 m, tres vías y dos
-- andenes isla (H-17), plafón perforado oscuro, piso de mármol en damero, señalización de
-- correspondencia con franjas A, 5 y 1, placas conmemorativas simplificadas y vista abierta.
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local DatosRed = require(ReplicatedStorage.Compartido.DatosRed)
local Textos = require(ReplicatedStorage.Compartido.Textos)

local Cajas = require(script.Parent.Parent.Cajas)
local Modulos = require(script.Parent.Modulos)

local NueveElevadaTerminal = {}

function NueveElevadaTerminal.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
        Modulos.mobiliario(ctx, lat + (if lat > 0 then 0.9 else -0.9))
    end
    local alto = Config.v.AlturaCubiertaMetros
    Modulos.columnas(ctx, ctx.andenes, alto)
    Modulos.plafon(ctx, alto + 0.1, 2 * ctx.anchoTotal + 1, true)
    -- Franja café de la línea en el canto del plafón.
    Modulos.franja(ctx, alto - 0.1, { -(ctx.anchoTotal + 0.5), ctx.anchoTotal + 0.5 })
    -- Letreros de nombre en las islas, mirando a las vías laterales y a la central.
    local pares = {}
    for _, lat in ctx.andenes do
        local fuera = if lat > 0 then 1 else -1
        table.insert(pares, { lat + fuera * 1.4, fuera })
        table.insert(pares, { lat - fuera * 1.4, -fuera })
    end
    Modulos.letrerosNombre(ctx, pares)
    -- H-17: en la terminal solo «Dirección Tacubaya».
    local linea = DatosRed.Lineas["9"]
    for _, lat in ctx.andenes do
        Modulos.letreroDireccion(
            ctx,
            ctx.haciaLinea * (ctx.L / 2 - 4),
            lat,
            Textos.f(Textos.senalizacion.direccion, { terminal = linea.terminal_b })
        )
    end
    -- Correspondencia con las Líneas A, 5 y 1: panel amarillo con franjas de color.
    for _, lat in ctx.andenes do
        local base = ctx.punto(-ctx.haciaLinea * (ctx.L / 2 - 6), lat, ctx.piso + 2.8)
        local cf = CFrame.lookAt(base, base + ctx.t * ctx.haciaLinea)
        local panel = Cajas.caja(ctx.bloque, "Correspondencia", cf, Vector3.new(m(3.4), m(1.2), m(0.08)), {
            color = Modulos.color(ctx, "correspondencia", "#F2C500"),
            colision = false,
        })
        Modulos.texto(
            panel,
            Textos.f(Textos.anden.correspondencia, { linea = "A · 5 · 1" }),
            Modulos.color(ctx, "correspondencia", "#F2C500"),
            Color3.fromRGB(20, 20, 20)
        )
        for i, l in { "A", "5", "1" } do
            Cajas.caja(
                ctx.bloque,
                "FranjaCorrespondencia",
                cf * CFrame.new(m((i - 2) * 1.1), -m(0.8), 0),
                Vector3.new(m(1), m(0.25), m(0.08)),
                {
                    color = Color3.fromHex(DatosRed.Lineas[l].color_hex),
                    colision = false,
                }
            )
        end
    end
    -- Placas conmemorativas (paneles simplificados).
    for i, titulo in { "Isabel Tecuichpo", "Cuauhtémoc" } do
        local lat = ctx.andenes[i] or ctx.andenes[1]
        local base = ctx.punto(0, lat, ctx.piso + 1.6)
        Modulos.panelArte(ctx, CFrame.lookAt(base, base + ctx.t), titulo)
    end
    -- Escaleras eléctricas junto a las escaleras de cada isla (suben al andén).
    for _, p in ctx.bloque:GetChildren() do
        if p.Name == "Escalera" and p:IsA("BasePart") then
            local largo = p.Size.Z / 2
            local cf = p.CFrame + p.CFrame.UpVector * (p.Size.Y / 2)
            local a, b = cf.Position - cf.LookVector * largo, cf.Position + cf.LookVector * largo
            local abajo, arriba = if a.Y < b.Y then a else b, if a.Y < b.Y then b else a
            local lado = if ctx.derecha:Dot(cf.Position - ctx.punto(0, 0, 0)) > 0 then 1 else -1
            local e = Modulos.escaleraElectrica(ctx, abajo, arriba, lado * 0.8, true)
            e.Size = Vector3.new(m(1.0), e.Size.Y, e.Size.Z)
        end
    end
    -- Vista abierta a la ciudad por ambos costados.
    for _, lado in { -1, 1 } do
        Modulos.cono(ctx, lado * ctx.anchoTotal, lado, 80, Config.v.RadioCorredorCiudadMediaMetros)
    end
    local vest = ctx.bloque:GetAttribute("Vestibulo")
    if typeof(vest) == "Vector3" then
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
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return NueveElevadaTerminal
