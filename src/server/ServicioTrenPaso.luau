--!strict
-- Tren de paso de la Línea 4 en Jamaica (Fase 13 §3.2). El servidor fija el origen de tiempo del
-- recorrido en EstadoServicio («TrenPasoOrigen», hora del servidor); el recorrido es la función
-- determinista TrenPaso.estado, así que el cliente lo dibuja sin más tráfico de red (H-14: una sola
-- fuente de verdad). No usa GrafoVia ni ServicioTrenes.

local TrenPaso = require(game:GetService("ReplicatedStorage").Compartido.TrenPaso)

local ServicioTrenPaso = {}

ServicioTrenPaso.plan = nil :: TrenPaso.Plan?

function ServicioTrenPaso.iniciar(red: Instance, geo: any)
    local estado = red:WaitForChild("EstadoServicio")
    local e = TrenPaso.ESCENA
    ServicioTrenPaso.plan = TrenPaso.plan(geo, e.linea, e.estacion, e.carros)
    estado:SetAttribute("TrenPasoOrigen", math.floor(workspace:GetServerTimeNow()))
end

-- Estado actual (para pruebas y para el NPC o la cámara si hiciera falta).
function ServicioTrenPaso.estado(): TrenPaso.Estado?
    local p = ServicioTrenPaso.plan
    return if p then TrenPaso.estado(p, workspace:GetServerTimeNow()) else nil
end

return ServicioTrenPaso
