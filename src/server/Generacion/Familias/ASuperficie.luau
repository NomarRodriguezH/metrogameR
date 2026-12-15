--!strict
-- Familia «A superficie» (Fase 06 §3.5): prototipo intermedio de la Línea A (Agrícola Oriental,
-- Canal de San Juan). Andén isla, bóveda de cañón metálica abierta por los costados, triadas de
-- tubos, muros bajos de cerámica, mezzanine amarillo y vista híbrida a la Calz. Zaragoza.
-- Contrato: generar(ctx) -> { modelo, conosVista, puntosInteres }.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartido.Config)
local DatosRed = require(ReplicatedStorage.Compartido.DatosRed)
local Textos = require(ReplicatedStorage.Compartido.Textos)

local Modulos = require(script.Parent.Modulos)

local ASuperficie = {}

function ASuperficie.generar(ctx: Modulos.Ctx)
    local m = ctx.m
    for _, lat in ctx.andenes do
        Modulos.andenVestido(ctx, lat)
        Modulos.mobiliario(ctx, lat + 1.0)
    end
    local altoColumnas = Config.v.AlturaCubiertaMetros
    Modulos.columnas(ctx, ctx.andenes, altoColumnas)
    Modulos.boveda(ctx, altoColumnas, ctx.anchoTotal + 0.8, 9)
    -- Muro bajo de cerámica: la vista híbrida pasa por encima (vista-ciudad §2).
    Modulos.murosBajos(ctx, 1.2)
    Modulos.franja(ctx, 0.75, { -(ctx.anchoTotal + 0.14), ctx.anchoTotal + 0.14 })
    Modulos.letrerosNombre(ctx, { { -(ctx.anchoTotal + 0.1), 1 }, { ctx.anchoTotal + 0.1, -1 } })
    local linea = DatosRed.Lineas.A
    Modulos.letreroDireccion(
        ctx,
        ctx.haciaLinea * (ctx.L / 2 - 4),
        0,
        Textos.f(Textos.senalizacion.direccion, { terminal = linea.terminal_b })
    )
    Modulos.letreroDireccion(
        ctx,
        -ctx.haciaLinea * (ctx.L / 2 - 4),
        0,
        Textos.f(Textos.senalizacion.direccion, { terminal = linea.terminal_a })
    )
    -- Anuncios en los muros bajos, de espaldas a la vía.
    for _, lado in { -1, 1 } do
        for _, a in { -35, 35 } do
            local base = ctx.punto(a, lado * (ctx.anchoTotal + 0.2), ctx.piso + 1.6)
            Modulos.anuncio(ctx, CFrame.lookAt(base, base - ctx.derecha * lado), 3)
        end
    end
    -- Mezzanine amarillo: la pasarela de la base toma el color del ADN.
    for _, p in ctx.bloque:GetChildren() do
        if (p.Name == "Pasarela" or p.Name == "Pretil") and p:IsA("BasePart") then
            p.Color = Modulos.color(ctx, "puente", "#E3B505")
            p.Material = Enum.Material.Metal
        end
    end
    -- Salidas a la calle cerradas: barrera al pie de cada escalera de calle.
    local pend = Config.v.PendienteEscalera
    local fin = ctx.haciaLinea * ctx.L / 2
    for _, lado in { -1, 1 } do
        local pie = ctx.punto(fin - ctx.haciaLinea * (7.5 / pend + 1.5), lado * 31, 0)
        pie = Vector3.new(pie.X, m(1.5), pie.Z)
        Modulos.barrera(
            ctx,
            CFrame.lookAt(pie, pie + ctx.t),
            Vector3.new(m(3.5), m(3), m(0.5)),
            Textos.anden.salidaCerrada
        )
    end
    -- Cono de vista híbrido a ambos lados (la Calz. Zaragoza).
    for _, lado in { -1, 1 } do
        Modulos.cono(ctx, 0, lado, 70, Config.v.RadioCorredorCiudadCercanaMetros)
    end
    ctx.puntos.entrega = ctx.punto(ctx.haciaLinea * (ctx.L / 2 - 10), 0, ctx.piso + 0.1)
    ctx.puntos.zonasNPC =
        { { centro = ctx.punto(0, 0, ctx.piso), largoMetros = ctx.L - 10, anchoMetros = ctx.Wa - 1.6 } }
    return { modelo = ctx.bloque, conosVista = ctx.conos, puntosInteres = ctx.puntos }
end

return ASuperficie
