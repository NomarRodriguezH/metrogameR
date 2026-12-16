--!strict
-- Familia «B simple» (Fase 15 §3.2): estaciones del corredor B en Ecatepec como volumen simple,
-- sin juego. Andén con su piso, columnas, cubierta plana gris (#B1B3B3) con la franja verde de la
-- Línea B (#00843D) y letreros de nombre. Todo provisional (H-03): rótulo en la cubierta.
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)

local Modulos = require(script.Parent.Modulos)

local BSimple = {}

function BSimple.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    local alto = Config.v.AlturaCubiertaMetros
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
    end
    Modulos.columnas(ctx, ctx.andenes, alto)
    local cubierta = ctx.caja(
        "Cubierta",
        0,
        0,
        ctx.piso + alto + 0.2,
        Vector3.new(m(2 * ctx.anchoTotal), m(0.4), m(ctx.L + 6)),
        {
            color = Modulos.color(ctx, "cubierta", "#B1B3B3"),
            material = Modulos.material(ctx, "cubierta", Enum.Material.Metal),
        }
    )
    Modulos.rotuloProvisional(ctx, cubierta, "volumen")
    Modulos.franja(ctx, ctx.piso + alto - 0.1, { -(ctx.anchoTotal + 0.05), ctx.anchoTotal + 0.05 })
    local pares = {}
    for _, lat in ctx.andenes do
        local haciaVia = if lat > 0 then -1 elseif lat < 0 then 1 else 1
        table.insert(pares, { lat + haciaVia * 0.2, haciaVia })
    end
    Modulos.letrerosNombre(ctx, pares)
    for _, lado in { -1, 1 } do
        Modulos.cono(ctx, lado * ctx.anchoTotal, lado, 80, Config.v.RadioCorredorCiudadCercanaMetros)
    end
    ctx.puntos.entrega = ctx.punto(0, ctx.andenes[1], ctx.piso + 0.1)
    ctx.puntos.zonasNPC = {}
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return BSimple
