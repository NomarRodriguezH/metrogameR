--!strict
-- Trenes de paso de las escenas de arquetipo (Fase 13: Jamaica L4; Fase 14: Auditorio L7). El
-- servidor fija el origen de tiempo de cada recorrido en EstadoServicio («TrenPasoOrigen_<clave>»,
-- hora del servidor); el recorrido es la función determinista TrenPaso.estado, así que el cliente
-- lo dibuja sin más tráfico de red (H-14: una sola fuente de verdad). No usa GrafoVia ni
-- ServicioTrenes.

local TrenPaso = require(game:GetService("ReplicatedStorage").Compartido.TrenPaso)

local ServicioTrenPaso = {}

ServicioTrenPaso.planes = {} :: { [string]: TrenPaso.Plan }

function ServicioTrenPaso.iniciar(red: Instance, geo: any, clave: string?)
    local c = clave or "L4"
    local estado = red:WaitForChild("EstadoServicio")
    local e = TrenPaso.ESCENAS[c]
    ServicioTrenPaso.planes[c] = TrenPaso.plan(geo, e.linea, e.estacion, e.carros)
    estado:SetAttribute("TrenPasoOrigen_" .. c, math.floor(workspace:GetServerTimeNow()))
end

-- Estado actual de un tren de paso (para pruebas, cámaras o NPC).
function ServicioTrenPaso.estado(clave: string?): TrenPaso.Estado?
    local p = ServicioTrenPaso.planes[clave or "L4"]
    return if p then TrenPaso.estado(p, workspace:GetServerTimeNow()) else nil
end

return ServicioTrenPaso
