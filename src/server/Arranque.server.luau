--!strict
-- Arranque del servidor (Fase 02): valida Config y datos, crea los canales de red, genera los
-- marcadores y activa el menú de pruebas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Escala = require(Compartido.Escala)
local Red = require(Compartido.Red)

local problemas = Config.validar()
if #problemas > 0 then
    for _, p in problemas do
        warn("[Config] " .. p)
    end
    error("Config inválida; revisa los avisos")
end
print("[metrogame] Config.validar OK · DatosRed " .. DatosRed.Meta.hashDatos)

local inviables = Escala.tramosInviables(DatosRed.Tramos)
if #inviables > 0 then
    warn(
        string.format(
            "[Escala] F = %s deja %d tramos inviables: %s",
            tostring(Escala.factor()),
            #inviables,
            table.concat(inviables, ", ")
        )
    )
end

local red = Red.crear(ReplicatedStorage)
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent

if Config.v.GenerarEscenaPrueba then
    require(script.Parent.Generacion.GeneradorPrueba).generar(workspace)
end

if Config.v.GenerarMarcadores then
    local Marcadores = require(script.Parent.Generacion.Marcadores)
    local actual = Marcadores.generar(workspace)
    print("[metrogame] Marcadores generados con F = " .. tostring(Escala.factor()))
    Escala.cambio(function(f)
        actual:Destroy()
        actual = Marcadores.generar(workspace)
        print("[metrogame] Marcadores regenerados con F = " .. tostring(f))
    end)
end

local Pruebas = require(script.Parent.Pruebas)

if Config.v.GenerarEscena03 then
    -- Fase 03: escena en gris y regeneración al cambiar escala o hipótesis.
    local Escena03 = require(script.Parent.Generacion.Escena03)
    local ServicioTrenes = require(script.Parent.ServicioTrenes)
    local ABordoServidor = require(script.Parent.ABordoServidor)
    local inicio = os.clock()
    local actual = Escena03.generar(workspace)
    print(
        string.format(
            "[metrogame] Escena 03 con F = %s, hipótesis %s (%.1f s)",
            tostring(Escala.factor()),
            Escala.hipotesis(),
            os.clock() - inicio
        )
    )
    Escala.cambio(function()
        actual:Destroy()
        local t0 = os.clock()
        actual = Escena03.generar(workspace)
        print(
            string.format(
                "[metrogame] Escena 03 regenerada con F = %s, hipótesis %s (%.1f s)",
                tostring(Escala.factor()),
                Escala.hipotesis(),
                os.clock() - t0
            )
        )
    end)
    -- Fase 04: motor de trenes con autoridad del servidor y jugadores a bordo validados.
    ServicioTrenes.iniciar(red)
    ABordoServidor.iniciar(red, ServicioTrenes)
    -- Fase 08: NPC pasajeros (simulación lógica en el servidor, dibujo en el cliente).
    require(script.Parent.ServicioNPC).iniciar(red, ServicioTrenes)
    -- Fase 07: rol de pasajero con misiones y guardado (ProfileStore).
    local sesion = require(script.Parent.ServicioGuardado).nuevo()
    require(script.Parent.ServicioPasajero).iniciar(red, sesion, ServicioTrenes)
    -- Fase 09: conductor (cabina, SACEM, PCC simulado, puertas, turnos y relevo).
    local ServicioConductor = require(script.Parent.ServicioConductor)
    ServicioConductor.iniciar(red, ServicioTrenes, sesion)
    Pruebas.alAlternarDBO(ServicioConductor.alternarDBO)
    Pruebas.alAlternarMarchaSeguridad(ServicioConductor.alternarMarchaSeguridad)
    -- Fase 10: eventos de servicio (lluvia e inundación, objeto en vías).
    local ServicioEventos = require(script.Parent.ServicioEventos)
    ServicioEventos.iniciar(red, ServicioTrenes, ServicioConductor)
    Pruebas.alActivarEvento(function(tipo)
        ServicioEventos.activar(tipo)
    end)
    -- Fase 06: barreras de salidas y bordes, y regreso al andén tras caer a la vía.
    require(script.Parent.Barreras).iniciar(red, require(Compartido.Textos))
    Pruebas.alAcelerarReloj(ServicioTrenes.acelerarReloj)
    Pruebas.alForzarPico(function()
        ServicioTrenes.reloj.minutos = 7.5 * 60
    end)
    Pruebas.alIniciarRecorrido(function()
        print(
            string.format("[TRENES] recorrido medido: %.0f B/s por jugador", ServicioTrenes.bytesPorSegundo())
        )
    end)
end

if Config.v.GenerarEscena13 then
    -- Fase 13: arquetipo Jamaica Línea 4 con su tren de paso (no toca la rebanada ni su servicio).
    local Escena13 = require(script.Parent.Generacion.Escena13)
    local ServicioTrenPaso = require(script.Parent.ServicioTrenPaso)
    local jamaica = Escena13.generar(workspace)
    ServicioTrenPaso.iniciar(red, Escena13.geometria(Escala.factor()), "L4")
    Pruebas.alIrJamaica(function()
        return jamaica:GetAttribute("Aparicion")
    end)
    Escala.cambio(function()
        jamaica:Destroy()
        jamaica = Escena13.generar(workspace)
        ServicioTrenPaso.iniciar(red, Escena13.geometria(Escala.factor()), "L4")
    end)
end

if Config.v.GenerarEscena14 then
    -- Fase 14: arquetipo Auditorio Línea 7 (túnel profundo) con su tren de paso.
    local Escena14 = require(script.Parent.Generacion.Escena14)
    local ServicioTrenPaso = require(script.Parent.ServicioTrenPaso)
    local auditorio = Escena14.generar(workspace)
    ServicioTrenPaso.iniciar(red, Escena14.geometria(Escala.factor()), "L7")
    Pruebas.alIrAuditorio(function()
        return auditorio:GetAttribute("Aparicion")
    end)
    Escala.cambio(function()
        auditorio:Destroy()
        auditorio = Escena14.generar(workspace)
        ServicioTrenPaso.iniciar(red, Escena14.geometria(Escala.factor()), "L7")
    end)
end

if Config.v.GenerarEscena15 then
    -- Fase 15: corredor B en Ecatepec (sin juego).
    local Escena15 = require(script.Parent.Generacion.Escena15)
    local corredorB = Escena15.generar(workspace)
    Pruebas.alIrCorredorB(function()
        return corredorB:GetAttribute("Aparicion")
    end)
    Escala.cambio(function()
        corredorB:Destroy()
        corredorB = Escena15.generar(workspace)
    end)
end

Pruebas.iniciar(red, eventoJuego)
