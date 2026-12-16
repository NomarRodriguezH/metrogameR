--!strict
-- Audio del cliente (Fase 16 §4): Audio.reproducir(clave, contexto) y Audio.voz(texto).
-- - Cuatro SoundGroup (voz, tren, ambiente, efectos) con Config.VolumenesPorGrupo.
-- - Tope de MaxSonidosSimultaneos: al llegar se corta el de menor prioridad (MezclaAudio).
-- - Ducking: mientras habla la voz bajan el ambiente y el tren.
-- - Voz: AudioTextToSpeech del motor (Config.VozAnuncios.modo = "motor") o las frases generadas y
--   subidas como archivos ("archivos", Audio/Ids.Voz).
-- Un sonido sin id de asset (todavía no subido en Studio) simplemente no suena.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local Ids = require(Compartido:WaitForChild("Audio"):WaitForChild("Ids"))
local MezclaAudio = require(Compartido:WaitForChild("MezclaAudio"))

local Audio = {}

export type Contexto = {
    volumen: number?,
    velocidad: number?, -- PlaybackSpeed
    bucle: boolean?,
    padre: Instance?, -- parte o Attachment para sonido 3D; sin padre, sonido 2D
}

type Activo = { clave: string, grupo: string, inicio: number, sonido: Instance }

local grupos: { [string]: SoundGroup } = {}
for nombre, volumen in Config.v.VolumenesPorGrupo do
    local g = Instance.new("SoundGroup")
    g.Name = "Grupo_" .. nombre
    g.Volume = volumen
    g.Parent = SoundService
    grupos[nombre] = g
end

local activos: { Activo } = {}
local hablando = 0 -- voces sonando

local function quitar(sonido: Instance)
    for i = #activos, 1, -1 do
        if activos[i].sonido == sonido then
            table.remove(activos, i)
        end
    end
end

local function ducking()
    for nombre, g in grupos do
        g.Volume = Config.v.VolumenesPorGrupo[nombre] * MezclaAudio.ducking(nombre, hablando > 0)
    end
end

-- ¿Hay id para esta clave?
function Audio.disponible(clave: string): boolean
    local def = Ids.Sonidos[clave]
    return def ~= nil and def.id ~= ""
end

function Audio.reproducir(clave: string, contexto: Contexto?): Sound?
    local def = Ids.Sonidos[clave]
    if not def or def.id == "" then
        return nil
    end
    local ok, cortar = MezclaAudio.admitir(activos :: any, def.grupo)
    if not ok then
        return nil
    end
    if cortar then
        local viejo = activos[cortar]
        table.remove(activos, cortar)
        viejo.sonido:Destroy()
    end
    local c: Contexto = contexto or {} :: Contexto
    local s = Instance.new("Sound")
    s.Name = clave
    s.SoundId = "rbxassetid://" .. def.id
    if def.fin > def.inicio then
        -- Sonido dentro de una hoja (tools/audio/hojas.py): se toca solo su región.
        s.PlaybackRegionsEnabled = true
        s.PlaybackRegion = NumberRange.new(def.inicio, def.fin)
        s.LoopRegion = NumberRange.new(def.inicio, def.fin)
    end
    s.SoundGroup = grupos[def.grupo]
    s.Looped = if c.bucle == nil then def.bucle else c.bucle
    s.Volume = c.volumen or 1
    s.PlaybackSpeed = c.velocidad or 1
    s.Parent = c.padre or SoundService
    table.insert(
        activos,
        { clave = clave, grupo = def.grupo, inicio = os.clock(), sonido = s :: Instance } :: Activo
    )
    s.Ended:Connect(function()
        quitar(s)
        s:Destroy()
    end)
    s.Destroying:Connect(function()
        quitar(s)
    end)
    s:Play()
    if not s.Looped then
        -- Respaldo por si Ended no llega al terminar una región.
        task.delay(def.duracion / math.max(s.PlaybackSpeed, 0.05) + 0.5, function()
            if s.Parent then
                s:Destroy()
            end
        end)
    end
    return s
end

-- Voz de un anuncio (texto de la sección 11.4 o de llegada).
-- Una frase con archivo de respaldo (Ids.Voz). Devuelve el Sound o nil si no hay archivo subido.
local function vozArchivo(texto: string): Sound?
    local clave = Ids.Voz[texto]
    return if clave then Audio.reproducir(clave) else nil
end

-- Una frase con la voz del motor: AudioTextToSpeech conectado a la salida con un Wire. Devuelve la
-- instancia ya cargada o nil si el motor no pudo (sin servicio, sin voz, texto rechazado).
local function vozMotor(texto: string): Instance?
    local cfg = Config.v.VozAnuncios
    local tts = Instance.new("AudioTextToSpeech")
    tts.Text = texto
    tts.VoiceId = cfg.voz
    tts.Speed = cfg.velocidad
    tts.Volume = Config.v.VolumenesPorGrupo.voz
    local salida = Instance.new("AudioDeviceOutput")
    local cable = Instance.new("Wire")
    cable.SourceInstance = tts
    cable.TargetInstance = salida
    salida.Parent = tts
    cable.Parent = tts
    tts.Parent = SoundService
    local ok = pcall(function()
        tts:LoadAsync()
    end)
    if not ok then
        tts:Destroy()
        return nil
    end
    tts.Ended:Connect(function()
        tts:Destroy()
    end)
    tts:Play()
    return tts
end

-- Cola de anuncios: una frase a la vez, en orden; las repetidas seguidas se descartan.
local cola: { string } = {}
local atendiendo = false
local function atender()
    atendiendo = true
    while #cola > 0 do
        local texto = table.remove(cola, 1) :: string
        local sonido: Instance? = nil
        if Config.v.VozAnuncios.modo == "motor" then
            sonido = vozMotor(texto)
        end
        if not sonido then
            sonido = vozArchivo(texto) -- modo «archivos» o respaldo si el motor falló
        end
        if sonido then
            hablando += 1
            ducking()
            local limite = os.clock() + 15
            while sonido.Parent ~= nil and os.clock() < limite do
                task.wait(0.1)
            end
            if sonido.Parent ~= nil then
                sonido:Destroy()
            end
            hablando -= 1
            ducking()
            task.wait(0.25)
        end
    end
    atendiendo = false
end

function Audio.voz(texto: string)
    if cola[#cola] == texto then
        return
    end
    table.insert(cola, texto)
    if #cola > 3 then
        table.remove(cola, 1) -- anuncios viejos ya no sirven
    end
    if not atendiendo then
        task.spawn(atender)
    end
end

function Audio.hablando(): boolean
    return hablando > 0
end

function Audio.activos(): number
    return #activos
end

return Audio
