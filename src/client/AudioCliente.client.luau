--!strict
-- Audio del juego (Fase 16 §1.1 y §3): ambientes por zona con transición suave, murmullo según
-- la gente del andén, lluvia por fase y por techo, sonidos del tren (rodadura por velocidad,
-- tracción, frenado férreo o neumático, puertas y aviso de cierre), voz de los anuncios,
-- escaleras eléctricas, torniquetes y alarmas de cabina. Todo en el cliente; el servidor solo
-- manda los anuncios por EventoJuego (contrato §4).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local MezclaAudio = require(Compartido:WaitForChild("MezclaAudio"))
local PaqueteTrenes = require(Compartido:WaitForChild("PaqueteTrenes"))
local Red = require(Compartido:WaitForChild("Red"))
local Textos = require(Compartido:WaitForChild("Textos"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local mps = Config.v.MetrosPorStud
local KMH = 3.6 * mps -- studs/s → km/h
local FUNDIDO = TweenInfo.new(Config.v.FundidoAudioSegundos, Enum.EasingStyle.Sine)

-- ===== Voz =====
local textosEvento = {
    [Textos.anden.lluvia] = true,
    [Textos.anden.objetoEnVias] = true,
    [Textos.anden.restablecimiento] = true,
}
eventoJuego.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" then
        return
    end
    -- Anuncios: solo los del tren en el que va el jugador. Avisos: los de eventos de la línea.
    local delTren = datos.tipo == "anuncio" and datos.tren ~= nil and datos.tren == EstadoCliente.aBordo
    local deEvento = datos.tipo == "aviso" and textosEvento[datos.texto] == true
    if delTren or deEvento then
        Audio.voz(datos.texto)
    end
end)

-- ===== Bucles con fundido =====
type Bucle = { clave: string?, sonido: Sound? }
local function fundir(b: Bucle, clave: string?, volumen: number, padre: Instance?)
    if b.clave == clave then
        if b.sonido then
            b.sonido.Volume = volumen
        end
        return
    end
    local viejo = b.sonido
    if viejo then
        local tw = TweenService:Create(viejo, FUNDIDO, { Volume = 0 })
        tw.Completed:Connect(function()
            viejo:Destroy()
        end)
        tw:Play()
    end
    b.clave, b.sonido = clave, nil
    if clave then
        local s = Audio.reproducir(clave, { volumen = 0, bucle = true, padre = padre })
        if s then
            TweenService:Create(s, FUNDIDO, { Volume = volumen }):Play()
            b.sonido = s
        end
    end
end

local ambiente: Bucle = {}
local murmullo: Bucle = {}
local lluvia: Bucle = {}
local escalera: Bucle = {}
local alarmaCabina: Bucle = {}
local capas: { [string]: Bucle } = { baja = {}, media = {}, alta = {} }
local traccion: Bucle = {}

-- Emisor 3D del tren más cercano (cuando no se va a bordo).
local emisor = Instance.new("Part")
emisor.Name = "EmisorTren"
emisor.Anchored = true
emisor.CanCollide = false
emisor.CanQuery = false
emisor.CanTouch = false
emisor.Transparency = 1
emisor.Size = Vector3.one
emisor.Parent = workspace

local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude

local function lineaDe(tren: any): string
    local g = EstadoCliente.grafo
    local a = g and g.aristas[tren.arista]
    return if a then a.linea else "A"
end

-- ===== Ambiente, gente, lluvia y escaleras (2 veces por segundo) =====
local espera = 0
local ultimoTorniquete = 0
local function zona(raiz: BasePart)
    local p = raiz.Position
    local prof = -p.Y * mps
    local aBordo = EstadoCliente.aBordo ~= nil
    -- Sin el tren: a bordo, el techo que cuenta es el del túnel o la estación.
    local trenes = workspace:FindFirstChild("TrenesLocales")
    filtro.FilterDescendantsInstances = if trenes
        then { jugador.Character :: Instance, emisor, trenes }
        else { jugador.Character :: Instance, emisor }
    local techo = workspace:Raycast(p, Vector3.new(0, 60, 0), filtro) ~= nil
    EstadoCliente.cieloAbierto = not techo -- Fase 17: el HUD se compacta a bordo en superficie
    local enEstacion = false
    local escaleraCerca: BasePart? = nil
    local gente = 0
    for _, parte in workspace:GetPartBoundsInRadius(p, Config.v.RadioZonaAudioStuds) do
        if parte.Name == "Anden" or parte.Name == "Vestibulo" then
            enEstacion = true
        elseif parte.Name == "EscaleraElectrica" and not escaleraCerca then
            escaleraCerca = parte
        elseif
            parte.Name == "Torniquete"
            and (parte.Position - p).Magnitude < 4
            and os.clock() - ultimoTorniquete > 2
        then
            ultimoTorniquete = os.clock()
            Audio.reproducir("torniquete", { padre = parte })
        end
    end
    local npc = workspace:FindFirstChild("NPCLocales")
    if npc then
        for _, m in npc:GetChildren() do
            if m:IsA("Model") and (m:GetPivot().Position - p).Magnitude < 80 then
                gente += 1
            end
        end
    end
    fundir(
        ambiente,
        MezclaAudio.ambiente({
            aBordo = aBordo,
            profundidadMetros = prof,
            alturaMetros = p.Y * mps,
            enEstacion = enEstacion,
            enTunel = techo,
        }),
        0.8
    )
    fundir(
        murmullo,
        if enEstacion and not aBordo and gente > 0 then "murmullo" else nil,
        MezclaAudio.murmullo(gente)
    )
    local claveLluvia, vol = MezclaAudio.lluvia(EstadoCliente.lluvia, techo, aBordo, prof)
    fundir(lluvia, claveLluvia, vol)
    fundir(escalera, if escaleraCerca then "escalera_electrica" else nil, 0.6, escaleraCerca)
end

-- ===== Trenes =====
type Previo = { v: number, puertas: number, frenando: boolean }
local previos: { [number]: Previo } = {}
local ultimoLlegando = 0

local function sonidosTren(id: number, tren: any, cerca: boolean, aBordo: boolean)
    local linea = lineaDe(tren)
    local cab = EstadoCliente.cabina
    local modelo = if cab and jugador:GetAttribute("ConductorTren") == id then cab.modelo else nil
    local s = MezclaAudio.sonidosTren(linea, modelo)
    local kmh = math.abs(tren.v) * KMH
    local previo = previos[id] or { v = tren.v, puertas = tren.puertas, frenando = false }
    -- Rodadura por capas y tracción (a bordo, o 3D en el tren más cercano).
    if aBordo or cerca then
        local padre = if aBordo then nil else emisor
        local mezcla = MezclaAudio.rodadura(kmh)
        for nivel, b in capas do
            local volumen = (mezcla :: any)[nivel]
            fundir(b, if volumen > 0 then s.rodadura .. "_" .. nivel else nil, volumen, padre)
        end
        local acelera = math.abs(tren.v) > math.abs(previo.v) + 0.01
        -- FE-07: la secuencia de modulación suena al arrancar desde parado.
        if s.arranque and acelera and math.abs(previo.v) * KMH < 1 then
            Audio.reproducir(s.arranque, { padre = padre :: Instance? })
        end
        fundir(traccion, if acelera or kmh > 5 then s.traccion else nil, if acelera then 0.7 else 0.3, padre)
        if traccion.sonido then
            traccion.sonido.PlaybackSpeed = 0.8 + kmh / 120
        end
    end
    -- Frenado al llegar: desacelerando por debajo de 30 km/h.
    local frena = math.abs(tren.v) < math.abs(previo.v) - 0.02
        and kmh < Config.v.VelocidadAvisoLlegadaKmh
        and kmh > 3
    if (aBordo or cerca) and frena and not previo.frenando then
        Audio.reproducir(s.frenado, { padre = if aBordo then nil else emisor :: Instance? })
        if cerca and not aBordo and os.clock() - ultimoLlegando > Config.v.EsperaAvisoLlegadaSegundos then
            ultimoLlegando = os.clock()
            Audio.voz(Textos.anden.trenLlegando)
        end
    end
    -- Puertas: aviso de cierre y cierre; apertura.
    if aBordo or cerca then
        local antes, ahora = previo.puertas, tren.puertas
        if
            PaqueteTrenes.bit(ahora, PaqueteTrenes.ABRIENDO)
            and not PaqueteTrenes.bit(antes, PaqueteTrenes.ABRIENDO)
        then
            Audio.reproducir("puertas_abrir", { padre = if aBordo then nil else emisor :: Instance? })
        end
        if
            PaqueteTrenes.bit(ahora, PaqueteTrenes.CERRANDO)
            and not PaqueteTrenes.bit(antes, PaqueteTrenes.CERRANDO)
        then
            Audio.reproducir(s.avisoCierre, { padre = if aBordo then nil else emisor :: Instance? })
            task.delay(Config.v.RetrasoCierrePuertasSegundos, function()
                Audio.reproducir("puertas_cerrar", { padre = if aBordo then nil else emisor :: Instance? })
            end)
        end
    end
    previos[id] = { v = tren.v, puertas = tren.puertas, frenando = frena }
end

-- ===== Cabina =====
local ultimoPitido = false
local function cabina()
    local e = EstadoCliente.cabina
    if not e or jugador:GetAttribute("ConductorTren") == nil then
        fundir(alarmaCabina, nil, 0)
        return
    end
    fundir(alarmaCabina, if e.fu then "sacem_fu" elseif e.alarmaHM then "arillo_alarma" else nil, 0.7)
    if e.pitido and not ultimoPitido then
        Audio.reproducir("sacem_pitido")
    end
    ultimoPitido = e.pitido == true
end

RunService.Heartbeat:Connect(function(dt: number)
    local personaje = jugador.Character
    local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not raiz then
        return
    end
    espera -= dt
    if espera <= 0 then
        espera = 0.5
        zona(raiz)
        cabina()
    end
    -- Tren más cercano (o el de a bordo).
    local p = raiz.Position
    local mejor, mejorId = math.huge, nil
    for id, marcos in EstadoCliente.marcos do
        local medio = marcos[math.ceil(#marcos / 2)]
        if medio then
            local d = (medio.Position - p).Magnitude
            if d < mejor then
                mejor, mejorId = d, id
            end
        end
    end
    local aBordo = EstadoCliente.aBordo
    for id, tren in EstadoCliente.trenes do
        local cerca = id == mejorId and mejor < Config.v.DistanciaAudioTrenStuds and aBordo == nil
        if cerca then
            local marcos = EstadoCliente.marcos[id]
            emisor.CFrame = marcos[math.ceil(#marcos / 2)]
        end
        sonidosTren(id, tren, cerca, id == aBordo)
    end
    if mejorId == nil and aBordo == nil then
        for _, b in capas do
            fundir(b, nil, 0)
        end
        fundir(traccion, nil, 0)
    end
end)
