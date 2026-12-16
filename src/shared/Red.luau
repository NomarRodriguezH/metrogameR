--!strict
-- Canales de red (Fase 02 §3.11). El servidor los crea; el cliente los espera.
-- Toda intención del cliente se valida con el esquema registrado para su tipo; una intención
-- inválida se descarta y se cuenta.

local Config = require(script.Parent.Config)

local Red = {}

Red.CANALES = {
    Intencion = "RemoteEvent", -- cliente → servidor
    EventoJuego = "RemoteEvent", -- servidor → cliente
    EstadoTrenes = "UnreliableRemoteEvent", -- servidor → cliente (Fase 04)
    ABordo = "UnreliableRemoteEvent", -- cliente → servidor (Fase 04)
    EstadoNPC = "UnreliableRemoteEvent", -- servidor → cliente (Fase 08)
    EstadoConductor = "UnreliableRemoteEvent", -- servidor → conductor (Fase 09)
}

type Validador = (datos: { [string]: any }) -> (boolean, string?)
local esquemas: { [string]: Validador } = {}
Red.rechazos = {} :: { [string]: number }

-- Registra el validador de un tipo de intención.
function Red.registrar(tipo: string, validador: Validador)
    esquemas[tipo] = validador
end

-- Valida una intención recibida del cliente. Devuelve (válida, motivo).
function Red.validar(intencion: any): (boolean, string?)
    local motivo: string? = nil
    if type(intencion) ~= "table" or type(intencion.tipo) ~= "string" then
        motivo = "formato"
    elseif not esquemas[intencion.tipo] then
        motivo = "tipo desconocido: " .. intencion.tipo
    else
        local ok, m = esquemas[intencion.tipo](intencion)
        if not ok then
            motivo = m or "inválida"
        end
    end
    if motivo then
        local clave = if type(intencion) == "table" and type(intencion.tipo) == "string"
            then intencion.tipo
            else "?"
        Red.rechazos[clave] = (Red.rechazos[clave] or 0) + 1
        return false, motivo
    end
    return true, nil
end

-- Crea la carpeta Red con los canales y EstadoServicio con sus atributos (servidor).
function Red.crear(raiz: Instance): Instance
    local carpeta = raiz:FindFirstChild("Red") or Instance.new("Folder")
    carpeta.Name = "Red"
    for nombre, clase in Red.CANALES do
        if not carpeta:FindFirstChild(nombre) then
            local canal = Instance.new(clase)
            canal.Name = nombre
            canal.Parent = carpeta
        end
    end
    local estado = carpeta:FindFirstChild("EstadoServicio") or Instance.new("Folder")
    estado.Name = "EstadoServicio"
    estado:SetAttribute("Reloj", 0)
    estado:SetAttribute("EventoActivo", "")
    estado:SetAttribute("EscalaActiva", Config.v.EscalaCandidataActiva)
    estado:SetAttribute("HipotesisActiva", Config.v.HipotesisCiudad)
    estado.Parent = carpeta
    carpeta.Parent = raiz
    return carpeta
end

-- Espera los canales (cliente).
function Red.obtener(raiz: Instance): Instance
    return raiz:WaitForChild("Red")
end

-- Esquema de las intenciones del menú de pruebas (Fase 02 §3.13).
local ACCIONES_PRUEBAS = {
    cambiarEscala = true,
    irEstacion = true,
    registrarMedicion = true,
    cambiarHipotesis = true, -- Fase 03
    iniciarRecorrido = true, -- Fase 03
    acelerarReloj = true, -- Fase 05
    forzarPico = true, -- Fase 08
    alternarDBO = true, -- Fase 09
    alternarMarchaSeguridad = true, -- Fase 09
    activarLluvia = true, -- Fase 10
    activarObjeto = true, -- Fase 10
    irJamaica = true, -- Fase 13
    irAuditorio = true, -- Fase 14
    irCorredorB = true, -- Fase 15
    volverPantitlan = true, -- Fase 13
}
Red.registrar("pruebas", function(d)
    if not ACCIONES_PRUEBAS[d.accion] then
        return false, "acción de pruebas desconocida"
    end
    if d.accion == "irEstacion" and type(d.estacion) ~= "string" then
        return false, "falta la estación"
    end
    if d.accion == "registrarMedicion" and d.descripcion ~= nil and type(d.descripcion) ~= "string" then
        return false, "descripción inválida"
    end
    return true, nil
end)

return Red
