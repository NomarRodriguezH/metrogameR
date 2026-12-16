--!strict
-- Sesiones de guardado por jugador (Fase 07 §3.8) sobre un almacén con la interfaz de ProfileStore
-- (StartSessionAsync → perfil con Data, Save, EndSession, AddUserId, OnSessionEnd).
-- - Al cargar, migra los datos a Guardado.v1.
-- - Si la misma cuenta abre sesión en otro servidor, ProfileStore termina esta sesión: el
--   jugador sale con aviso (sesión duplicada) y sus datos quedan del lado de la sesión nueva.
-- El servidor le inyecta ProfileStore; las pruebas, un almacén falso.
-- Pura: no usa servicios (la presencia del jugador, el kick y la espera llegan inyectados).
-- Fase 18 (robustez):
-- - si abrir la sesión lanza un error, reintenta con espera creciente; si al final no hay perfil,
--   saca al jugador con «no se pudo cargar» (no con el aviso de sesión duplicada);
-- - si guardar falla, lo cuenta y lo reintenta en el siguiente guardado o al salir;
-- - `liberarTodos` termina todas las sesiones (lo llama BindToClose al cerrar el servidor).

local Guardado = require(script.Parent.Guardado)

export type Jugador = { UserId: number, Kick: (any, string?) -> () }

local SesionGuardado = {}
SesionGuardado.__index = SesionGuardado

export type Opciones = {
    textoNoDisponible: string?, -- aviso si no se pudo cargar tras los reintentos
    reintentos: number?, -- intentos extra al abrir la sesión
    esperar: ((segundos: number) -> ())?, -- espera entre intentos (task.wait en el servidor)
}

function SesionGuardado.nuevo(
    almacen: any,
    presente: (jugador: any) -> boolean,
    textoDuplicada: string,
    opciones: Opciones?
)
    local o: Opciones = opciones or {}
    return setmetatable({
        almacen = almacen,
        presente = presente,
        texto = textoDuplicada,
        textoNoDisponible = o.textoNoDisponible or textoDuplicada,
        reintentos = o.reintentos or 0,
        esperar = o.esperar or function(_: number) end,
        perfiles = {} :: { [any]: any },
        migraciones = {} :: { [any]: number },
        fallasGuardado = 0,
        pendientes = {} :: { [any]: boolean },
    }, SesionGuardado)
end

function SesionGuardado.clave(jugador: Jugador): string
    return "jugador_" .. tostring(jugador.UserId)
end

-- Carga el perfil del jugador. Devuelve sus datos (v1) o nil si no se pudo o ya se fue.
function SesionGuardado.cargar(self: any, jugador: Jugador): Guardado.V1?
    local perfil = nil
    for intento = 0, self.reintentos do
        local ok, resultado = pcall(function()
            return self.almacen:StartSessionAsync(SesionGuardado.clave(jugador), {
                Cancel = function()
                    return not self.presente(jugador)
                end,
            })
        end)
        if ok then
            perfil = resultado
            break
        end
        if not self.presente(jugador) or intento == self.reintentos then
            break
        end
        self.esperar(2 ^ intento) -- 1, 2, 4… s
    end
    if not perfil then
        if self.presente(jugador) then
            jugador:Kick(self.textoNoDisponible)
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

-- Guarda ya (al completar misión o turno). Si falla, queda pendiente para el próximo intento.
function SesionGuardado.guardar(self: any, jugador: any): boolean
    local p = self.perfiles[jugador]
    if not p then
        return false
    end
    local ok = pcall(function()
        p:Save()
    end)
    if ok then
        self.pendientes[jugador] = nil
    else
        self.fallasGuardado += 1
        self.pendientes[jugador] = true
    end
    return ok
end

-- Al salir: termina la sesión (ProfileStore guarda y libera el candado). Si falla, lo reintenta.
function SesionGuardado.liberar(self: any, jugador: any)
    local p = self.perfiles[jugador]
    if not p then
        return
    end
    self.perfiles[jugador] = nil
    self.pendientes[jugador] = nil
    for intento = 0, self.reintentos do
        local ok = pcall(function()
            p:EndSession()
        end)
        if ok then
            return
        end
        self.fallasGuardado += 1
        if intento < self.reintentos then
            self.esperar(2 ^ intento)
        end
    end
end

-- Cierre del servidor (BindToClose): termina todas las sesiones.
function SesionGuardado.liberarTodos(self: any)
    local jugadores = {}
    for j in self.perfiles do
        table.insert(jugadores, j)
    end
    for _, j in jugadores do
        SesionGuardado.liberar(self, j)
    end
end

return SesionGuardado
