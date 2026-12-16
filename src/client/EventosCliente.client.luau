--!strict
-- Eventos de servicio en el cliente (Fase 10 §3.3–3.4; visuales provisionales, el arte final y el
-- audio son de otras fases).
-- Lee EstadoServicio.EventoActivo (JSON del servidor) y dibuja:
-- - lluvia: partículas en un volumen que sigue a la cámara y se apagan bajo techo; cielo de
--   tormenta (EstadoCliente.lluvia, que mezcla Luz.client); plano de agua que sube por curva en el
--   segmento inundable; salpicadura al paso de los trenes; piso mojado en los andenes de
--   superficie; tráfico más lento (EstadoCliente.factorTrafico);
-- - objeto en vías: el objeto con su zona marcada y el trabajador que camina desde la estación más
--   cercana, lo retira y regresa (animado con los tiempos de la fase, sin tráfico extra).

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local Eventos = require(Compartido:WaitForChild("Eventos"))
local ModeloEventos = require(Compartido:WaitForChild("ModeloEventos"))
local Red = require(Compartido:WaitForChild("Red"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local red = Red.obtener(ReplicatedStorage)
local estado = red:WaitForChild("EstadoServicio")

local evento: { [string]: any }? = nil
local function leer()
    local texto = estado:GetAttribute("EventoActivo")
    if type(texto) ~= "string" or texto == "" then
        evento = nil
        return
    end
    local ok, datos = pcall(function()
        return HttpService:JSONDecode(texto)
    end)
    evento = if ok and type(datos) == "table" then datos else nil
end
estado:GetAttributeChangedSignal("EventoActivo"):Connect(leer)
leer()

-- Lluvia: emisor sobre la cámara.
local nube = Instance.new("Part")
nube.Name = "Lluvia"
nube.Anchored = true
nube.CanCollide = false
nube.CanQuery = false
nube.CanTouch = false
nube.Transparency = 1
nube.Size = Vector3.new(160, 1, 160)
nube.Parent = workspace
local gotas = Instance.new("ParticleEmitter")
gotas.Enabled = false
gotas.Rate = 900
gotas.Lifetime = NumberRange.new(0.8, 1.1)
gotas.Speed = NumberRange.new(90, 110)
gotas.EmissionDirection = Enum.NormalId.Bottom
gotas.Size = NumberSequence.new(0.08)
gotas.Squash = NumberSequence.new(-2.5) -- gotas alargadas
gotas.Color = ColorSequence.new(Color3.fromRGB(190, 205, 220))
gotas.Transparency = NumberSequence.new(0.35)
gotas.LightInfluence = 1
gotas.Shape = Enum.ParticleEmitterShape.Box
gotas.Parent = nube
-- Gancho de sonido (Fase 16): un Sound vacío que la fase de audio llenará.
local sonido = Instance.new("Sound")
sonido.Name = "LluviaSonido"
sonido.Looped = true
sonido.Volume = 0
sonido.Parent = nube

local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Exclude

-- Agua del segmento inundable (se construye con el grafo del cliente).
local agua: ModeloEventos.Agua? = nil
local grafoAgua: any = nil
local function asegurarAgua()
    local g = EstadoCliente.grafo
    if g and g ~= grafoAgua then
        if agua then
            agua.modelo:Destroy()
        end
        grafoAgua = g
        local d0, d1 = Eventos.segmentoInundable(g)
        agua = ModeloEventos.agua(g.geo.trazas.A, d0, d1)
        local a = agua :: ModeloEventos.Agua
        ModeloEventos.nivel(a, 0)
        a.modelo.Parent = workspace
    end
end

-- Salpicadura: una por tren dentro del agua.
local salpicaduras: { [number]: { parte: BasePart, emisor: ParticleEmitter } } = {}
local function salpicadura(id: number)
    local s = salpicaduras[id]
    if s then
        return s
    end
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
    p.Transparency = 1
    p.Size = Vector3.new(8, 1, 2)
    p.Parent = workspace
    local e = Instance.new("ParticleEmitter")
    e.Rate = 0
    e.Lifetime = NumberRange.new(0.4, 0.7)
    e.Speed = NumberRange.new(8, 14)
    e.SpreadAngle = Vector2.new(50, 50)
    e.Acceleration = Vector3.new(0, -60, 0)
    e.Size = NumberSequence.new(0.3, 0.05)
    e.Color = ColorSequence.new(Color3.fromRGB(200, 215, 225))
    e.Transparency = NumberSequence.new(0.3, 1)
    e.EmissionDirection = Enum.NormalId.Top
    e.Parent = p
    local nueva = { parte = p :: BasePart, emisor = e }
    salpicaduras[id] = nueva
    return nueva
end

-- Piso mojado en los andenes de superficie (vista híbrida).
local mojados: { [BasePart]: number } = {}
local function mojar(intensidad: number)
    for _, id in { "LA-02", "LA-03" } do
        local est = workspace:FindFirstChild("Estacion_" .. id, true)
        if est then
            for _, x in est:GetDescendants() do
                if x:IsA("BasePart") and x.Name == "Anden" then
                    if mojados[x] == nil then
                        mojados[x] = x.Reflectance
                    end
                    x.Reflectance = mojados[x] + 0.25 * intensidad
                end
            end
        end
    end
end

-- Objeto y trabajador.
local objeto: Model? = nil
local trabajador: Model? = nil
local claveObjeto = ""

local function marcoEn(g: any, arista: number, s: number): CFrame
    local marcos = g:marcos(arista, s)
    return marcos[math.ceil(#marcos / 2)] -- el carro del centro está centrado en s
end

local intensidad = 0
local tiempoTrafico = workspace:GetServerTimeNow()
RunService.PreRender:Connect(function(dt: number)
    local e = evento
    local ahora = workspace:GetServerTimeNow()
    -- Intensidad de la lluvia (0–1) y nivel del agua con los tiempos de la fase.
    local objetivo, nivel = 0, 0
    if e and e.tipo == "lluvia" then
        local t = math.max(0, ahora - (e.inicio or ahora)) -- s en la fase
        local copia = { tipo = "lluvia", fase = e.fase, t = t, duracion = e.duracion or 1, linea = "A" }
        nivel = Eventos.nivelAgua(copia :: any)
        objetivo = if e.fase == "anunciado"
            then 0.4
            elseif e.fase == "activo" then 1
            else math.clamp(1 - t / (e.duracion or 1), 0, 1)
    end
    intensidad += (objetivo - intensidad) * math.min(1, dt / 3)
    EstadoCliente.lluvia = intensidad
    EstadoCliente.factorTrafico = 1 - (1 - Config.v.FactorTraficoLluvia) * intensidad
    tiempoTrafico += dt * EstadoCliente.factorTrafico
    EstadoCliente.tiempoTrafico = tiempoTrafico

    local camara = workspace.CurrentCamera
    if camara then
        local pos = camara.CFrame.Position
        nube.CFrame = CFrame.new(pos + Vector3.new(0, 45, 0))
        local techo = workspace:Raycast(pos, Vector3.new(0, 80, 0), rayo)
        gotas.Enabled = intensidad > 0.3 and techo == nil
        gotas.Rate = 900 * intensidad
        sonido.Volume = 0 -- hasta tener audio (Fase 16)
    end
    mojar(intensidad)

    asegurarAgua()
    local g = EstadoCliente.grafo
    if agua then
        ModeloEventos.nivel(agua, nivel)
    end
    -- Salpicaduras de los trenes dentro del agua.
    if g then
        for id, tren in EstadoCliente.trenes do
            local marcos = EstadoCliente.marcos[id]
            -- El cliente no recibe las zonas del servidor: se calcula con el segmento.
            local enAgua = false
            if nivel > 0.05 and marcos ~= nil and not EstadoCliente.ocultos[id] then
                local d0, d1 = Eventos.segmentoInundable(g)
                local a = g.aristas[tren.arista]
                local d = a and (a.d0 + a.sentido * tren.s)
                enAgua = a ~= nil and a.linea == "A" and d ~= nil and d >= d0 and d <= d1
            end
            if enAgua or salpicaduras[id] then
                local s = salpicadura(id)
                s.emisor.Rate = if enAgua then math.clamp(math.abs(tren.v) * 6, 0, 120) else 0
                if enAgua and marcos then
                    local a = g.aristas[tren.arista]
                    local frente = if a.sentido >= 0 then marcos[#marcos] else marcos[1]
                    s.parte.CFrame = frente * CFrame.new(0, 0.3, 0)
                end
            end
        end
    end

    -- Objeto en vías y trabajador.
    local ev: any = e
    local o = ev and ev.tipo == "objeto" and ev.objeto
    if not o or not g then
        if objeto then
            objeto:Destroy()
            objeto = nil
        end
        if trabajador then
            trabajador:Destroy()
            trabajador = nil
        end
        claveObjeto = ""
        return
    end
    local clave = string.format("%d:%.1f", o.arista, o.s0)
    local a = g.aristas[o.arista]
    local cfObjeto = marcoEn(g, o.arista, o.s0)
    if a and a.sentido < 0 then
        cfObjeto *= CFrame.Angles(0, math.pi, 0)
    end
    if clave ~= claveObjeto then
        claveObjeto = clave
        if objeto then
            objeto:Destroy()
        end
        if trabajador then
            trabajador:Destroy()
        end
        objeto = ModeloEventos.objeto(cfObjeto, Config.v.LongitudZonaObjetoStuds);
        (objeto :: Model).Parent = workspace
        trabajador = ModeloEventos.trabajador(cfObjeto);
        (trabajador :: Model).Parent = workspace
    end
    -- Trabajador: de la orilla del andén más cercano al objeto (70 % de la fase activa), lo
    -- levanta y, al terminar, regresa con él.
    local sEst = o.s0
    for _, p in a.paradas do
        if p.estacion == o.estacion then
            local medio = Config.v.LongitudAndenMetros / 2 / Config.v.MetrosPorStud
            sEst = if p.s < o.s0 then p.s + medio else p.s - medio
        end
    end
    local t = math.max(0, ahora - (ev.inicio or ahora))
    local f
    if ev.fase == "activo" then
        f = math.clamp(t / (0.7 * (ev.duracion or 1)), 0, 1)
    else
        f = 1 - math.clamp(t / (ev.duracion or 1), 0, 1)
    end
    local sTrab = sEst + (o.s0 - sEst) * f
    local cfTrab = marcoEn(g, o.arista, sTrab) * CFrame.new(1.5, 0, 0)
    local mirar = if o.s0 >= sEst then 0 else math.pi
    if ev.fase ~= "activo" then
        mirar += math.pi
    end
    local paso = math.sin(t * 8) * 0.15
    if trabajador then
        trabajador:PivotTo(
            cfTrab
                * CFrame.Angles(0, mirar, 0)
                * CFrame.new(0, math.abs(paso), 0)
                * CFrame.new(0, 1.15 / Config.v.MetrosPorStud, 0)
        )
    end
    if objeto and ev.fase == "terminando" then
        -- Retirado: la vía queda libre y la señal en verde.
        objeto:Destroy()
        objeto = nil
    end
end)
