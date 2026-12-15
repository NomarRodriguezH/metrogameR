--!strict
-- Sesiones de guardado por jugador (Fase 07 §3.8) sobre un almacén con la interfaz de ProfileStore
-- (StartSessionAsync → perfil con Data, Save, EndSession, AddUserId, OnSessionEnd).
-- - Al cargar, migra los datos a Guardado.v1.
-- - Si la misma cuenta abre sesión en otro servidor, ProfileStore termina esta sesión: el
--   jugador sale con aviso (sesión duplicada) y sus datos quedan del lado de la sesión nueva.
-- El servidor le inyecta ProfileStore; las pruebas, un almacén falso.
-- Pura: no usa servicios (la presencia del jugador y el kick llegan inyectados).

local Guardado = require(script.Parent.Guardado)

export type Jugador = { UserId: number, Kick: (any, string?) -> () }

local SesionGuardado = {}
SesionGuardado.__index = SesionGuardado

function SesionGuardado.nuevo(almacen: any, presente: (jugador: any) -> boolean, textoDuplicada: string)
    return setmetatable({
        almacen = almacen,
        presente = presente,
        texto = textoDuplicada,
        perfiles = {} :: { [any]: any },
        migraciones = {} :: { [any]: number },
    }, SesionGuardado)
end

function SesionGuardado.clave(jugador: Jugador): string
    return "jugador_" .. tostring(jugador.UserId)
end

-- Carga el perfil del jugador. Devuelve sus datos (v1) o nil si no se pudo o ya se fue.
function SesionGuardado.cargar(self: any, jugador: Jugador): Guardado.V1?
    local perfil = self.almacen:StartSessionAsync(SesionGuardado.clave(jugador), {
        Cancel = function()
            return not self.presente(jugador)
        end,
    })
    if not perfil then
        if self.presente(jugador) then
            jugador:Kick(self.texto)
        end
        return nil
    end
    perfil:AddUserId(jugador.UserId)
    local datos, origen = Guardado.migrar(perfil.Data)
    perfil.Data = datos
    self.migraciones[jugador] = origen
    perfil.OnSessionEnd:Connect(function()
        self.perfiles[jugador] = nil
        if self.presente(jugador) then
            jugador:Kick(self.texto)
        end
    end)
    if not self.presente(jugador) then
        perfil:EndSession()
        return nil
    end
    self.perfiles[jugador] = perfil
    return datos
end

function SesionGuardado.datos(self: any, jugador: any): Guardado.V1?
    local p = self.perfiles[jugador]
    return p and p.Data
end

-- Guarda ya (al completar misión o turno).
function SesionGuardado.guardar(self: any, jugador: any)
    local p = self.perfiles[jugador]
    if p then
        p:Save()
    end
end

-- Al salir: termina la sesión (ProfileStore guarda y libera el candado).
function SesionGuardado.liberar(self: any, jugador: any)
    local p = self.perfiles[jugador]
    if p then
        self.perfiles[jugador] = nil
        p:EndSession()
    end
end

return SesionGuardado
