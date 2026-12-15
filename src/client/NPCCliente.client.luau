--!strict
-- Dibujo de los NPC pasajeros (Fase 08 §3.3, §3.5–3.7).
-- - Estado compacto de EstadoNPC (solo cambios) y completo al entrar (EventoJuego npcCompleto).
-- - Posiciones finas calculadas aquí con semilla por id: todos los clientes ven lo mismo sin que
--   el servidor mande cada paso. Esperan detrás de la línea amarilla; a bordo, sentados o de pie
--   junto a los tubos del carro local.
-- - Muñecos sin Humanoid (6 piezas) en una reserva, movidos con BulkMoveTo. LOD: cerca, cada
--   cuadro; a más de 60 studs, uno de cada 3; a más de 120, solo el cuerpo; fuera de
--   RadioRenderNPCStuds, nada.
-- - Animación por código (sin recursos de animación todavía): caminar, esperar, de pie con tubo,
--   sentado, y caída y levantada con EventoJuego{tipo = "frenazo"}.
-- - Empuje suave del jugador contra NPC de pie a bordo; pasillo saturado en hora pico.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Config = require(Compartido:WaitForChild("Config"))
local ModeloTren = require(Compartido:WaitForChild("ModeloTren"))
local NPC = require(Compartido:WaitForChild("NPC"))
local PoseNPC = require(Compartido:WaitForChild("PoseNPC"))
local Red = require(Compartido:WaitForChild("Red"))
local EstadoCliente = require(script.Parent:WaitForChild("EstadoCliente"))

local jugador = Players.LocalPlayer
local red = Red.obtener(ReplicatedStorage)
local canal = red:WaitForChild("EstadoNPC") :: UnreliableRemoteEvent
local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
local estadoServicio = red:WaitForChild("EstadoServicio")
local mps = Config.v.MetrosPorStud
local function m(x: number): number
    return x / mps
end

type Npc = NPC.Registro & { desde: number, caida: number? }
local npcs: { [number]: Npc } = {}

local function recibir(paquete: any)
    if typeof(paquete) ~= "buffer" then
        return
    end
    local _, lista = NPC.decodificar(paquete)
    local ahora = os.clock()
    for _, r in lista do
        if r.estado == nil then
            npcs[r.id] = nil
        else
            local previo = npcs[r.id]
            local mismo = previo and previo.estado == r.estado
            local n = r :: any
            n.desde = if mismo then previo.desde else ahora
            n.caida = previo and previo.caida
            npcs[r.id] = n
        end
    end
end
canal.OnClientEvent:Connect(recibir)
eventoJuego.OnClientEvent:Connect(function(datos: any)
    if type(datos) ~= "table" then
        return
    end
    if datos.tipo == "npcCompleto" then
        npcs = {}
        recibir(datos.paquete)
    elseif datos.tipo == "frenazo" and type(datos.tren) == "number" then
        for _, n in npcs do
            if n.tren == datos.tren and n.estado == "aBordo" then
                n.caida = os.clock()
            end
        end
    end
end)

-- ===== Geometría de la escena =====

local function bloque(estacion: string): Instance?
    return workspace:FindFirstChild("Estacion_" .. estacion, true)
end

local function puntoEspera(n: Npc): CFrame?
    local b = bloque(n.estacion :: string)
    return b and PoseNPC.puntoEspera(n.id, n.vuelta, b)
end

local function puntoEntrada(n: Npc): Vector3?
    local b = bloque(n.estacion :: string)
    local v = b and (b:GetAttribute("EscaleraAbajo") or b:GetAttribute("Vestibulo"))
    if typeof(v) == "Vector3" then
        return v + Vector3.new(0, m(0.9), 0)
    end
    return nil
end

local puertasZ = ModeloTren.puertasZ()
local lugarCarro = PoseNPC.lugarCarro

local function puntoPuerta(n: Npc): CFrame?
    local marcos = EstadoCliente.marcos[n.tren]
    if not marcos then
        return nil
    end
    local d = n.lugar
    local coche = ((d - 1) // 4) % #marcos + 1
    local z = puertasZ[((d - 1) % 4) + 1]
    local espera = puntoEspera(n)
    local marco = marcos[coche]
    local lado = 1
    if espera then
        lado = if marco:PointToObjectSpace(espera.Position).X < 0 then -1 else 1
    end
    return marco
        * CFrame.new(
            lado * m(Config.v.AnchoCarroMetros / 2 + 0.3),
            m(Config.v.AlturaPisoCarroMetros + 0.9),
            z
        )
end

-- Puntos del pasillo A–9 para quien transborda.
local function rutaPasillo(): { Vector3 }
    local p = workspace:FindFirstChild("Pasillo_LA-01_L9-01", true)
    local r = {}
    if p then
        for _, x in p:GetChildren() do
            if x.Name == "FranjaLinea9" and x:IsA("BasePart") then
                table.insert(r, x.Position - x.CFrame.LookVector * (x.Size.Z / 2) + Vector3.new(0, m(0.9), 0))
            end
        end
    end
    return r
end

-- Posición, si camina, si va sentado y si va de pie a bordo.
local function pose(n: Npc, ahora: number): (CFrame?, boolean, boolean, boolean)
    local edad = ahora - n.desde
    if n.estado == "esperando" then
        return puntoEspera(n), false, false, false
    elseif n.estado == "entrando" then
        local a, b = puntoEntrada(n), puntoEspera(n)
        if not (a and b) then
            return b, false, false, false
        end
        local u = math.clamp(edad / 10, 0, 1)
        local p = a:Lerp(b.Position, u)
        return CFrame.lookAt(p, b.Position + Vector3.new(0, 0, 0.001)), u < 1, false, false
    elseif n.estado == "abordando" or n.estado == "bajando" then
        local a, b = puntoEspera(n), puntoPuerta(n)
        if not (a and b) then
            return a or b, false, false, false
        end
        local u = math.clamp(edad / 1.5, 0, 1)
        if n.estado == "bajando" then
            u = 1 - u
        end
        return a:Lerp(b, u), true, false, false
    elseif n.estado == "aBordo" then
        local marcos = EstadoCliente.marcos[n.tren]
        if not marcos or EstadoCliente.ocultos[n.tren] or n.coche < 1 then
            return nil, false, false, false
        end
        local local_, sentado = lugarCarro(n.lugar)
        return marcos[math.min(n.coche, #marcos)] * local_, false, sentado, not sentado
    elseif n.estado == "saliendo" then
        if n.pasillo then
            local r = rutaPasillo()
            if #r >= 2 then
                local u = math.clamp(edad / 40, 0, 0.999) * (#r - 1)
                local i = math.floor(u) + 1
                local p = r[i]:Lerp(r[i + 1], u - math.floor(u))
                return CFrame.lookAt(p, r[i + 1] + Vector3.new(0, 0, 0.001)), true, false, false
            end
        end
        local a, b = puntoEspera(n), puntoEntrada(n)
        if not (a and b) then
            return nil, false, false, false
        end
        local u = math.clamp(edad / 12, 0, 1)
        local p = a.Position:Lerp(b, u)
        return CFrame.lookAt(p, b + Vector3.new(0, 0, 0.001)), u < 1, false, false
    end
    return nil, false, false, false
end

-- ===== Muñecos =====
local carpeta = Instance.new("Folder")
carpeta.Name = "NPCLocales"
carpeta.Parent = workspace

type Muneco = { partes: { BasePart }, id: number? }
local reserva: { Muneco } = {}
local asignado: { [number]: Muneco } = {}
local PIEZAS = PoseNPC.PIEZAS
local function nuevoMuneco(): Muneco
    local mu: Muneco = { partes = {}, id = nil }
    local modelo = Instance.new("Model")
    modelo.Name = "NPC"
    for _, pz in PIEZAS do
        local p = Instance.new("Part")
        p.Name = pz[1]
        p.Size = pz[2] / mps
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Material = Enum.Material.SmoothPlastic
        p.Parent = modelo
        table.insert(mu.partes, p)
    end
    modelo.Parent = carpeta
    return mu
end
local function vestir(mu: Muneco, id: number)
    for i, c in PoseNPC.colores(id) do
        mu.partes[i].Color = c
    end
end

local LEJOS = workspace:GetPivot() * CFrame.new(0, -5000, 0)
local cuadro = 0

RunService.PreRender:Connect(function()
    cuadro += 1
    local ahora = os.clock()
    local camara = workspace.CurrentCamera
    local foco = if camara then camara.CFrame.Position else Vector3.zero
    local radio = Config.v.RadioRenderNPCStuds
    local partes, cframes = {}, {}
    local enUso: { [number]: boolean } = {}
    local raiz = jugador.Character and jugador.Character:FindFirstChild("HumanoidRootPart") :: BasePart?

    for id, n in npcs do
        local cf, camina, sentado, dePie = pose(n, ahora)
        if not cf then
            continue
        end
        local dist = (cf.Position - foco).Magnitude
        if dist > radio then
            continue
        end
        enUso[id] = true
        local mu = asignado[id]
        if not mu then
            mu = table.remove(reserva) or nuevoMuneco()
            asignado[id] = mu
            mu.id = id
            vestir(mu, id)
        end
        -- LOD: a más de 60 studs, uno de cada 3 cuadros.
        if dist > 60 and (cuadro + id) % 3 ~= 0 then
            continue
        end
        local base = cf
        local caida = n.caida
        if caida and dePie then
            local e = ahora - caida
            if e < 2.2 then
                -- Cae (0.4 s), queda en el piso (1.2 s) y se levanta (0.6 s).
                local k = if e < 0.4 then e / 0.4 elseif e < 1.6 then 1 else 1 - (e - 1.6) / 0.6
                base = cf * CFrame.new(0, -m(0.6) * k, 0) * CFrame.Angles(math.rad(-80) * k, 0, 0)
            else
                n.caida = nil
            end
        end
        local fase = math.sin(ahora * 8 + id)
        for i, pz in PIEZAS do
            local p = pz[3] / mps
            local rot = CFrame.identity
            if dist <= 120 then
                if camina and (i == 3 or i == 4) then
                    rot = CFrame.Angles(fase * 0.5 * (if i == 3 then 1 else -1), 0, 0)
                elseif sentado and (i == 3 or i == 4) then
                    rot = CFrame.Angles(math.rad(-90), 0, 0)
                elseif dePie and i == 6 then
                    rot = CFrame.Angles(math.rad(170), 0, 0) -- tomado del tubo
                elseif camina and (i == 5 or i == 6) then
                    rot = CFrame.Angles(-fase * 0.4 * (if i == 5 then 1 else -1), 0, 0)
                end
            elseif i > 1 then
                -- Impostor: solo el cuerpo; el resto se esconde.
                table.insert(partes, mu.partes[i])
                table.insert(cframes, LEJOS)
                continue
            end
            local ajuste = if sentado then CFrame.new(0, -m(0.35), 0) else CFrame.identity
            table.insert(partes, mu.partes[i])
            table.insert(cframes, base * ajuste * CFrame.new(p) * rot)
        end
        -- Empuje suave: el jugador no atraviesa a un NPC de pie a bordo.
        if raiz and dePie and dist < 6 then
            local d = raiz.Position - cf.Position
            local plano = Vector3.new(d.X, 0, d.Z)
            if plano.Magnitude < m(0.5) and plano.Magnitude > 1e-3 then
                raiz.CFrame += plano.Unit * m(0.05)
            end
        end
    end
    -- Devuelve a la reserva los que ya no se dibujan.
    for id, mu in asignado do
        if not enUso[id] then
            for _, p in mu.partes do
                table.insert(partes, p)
                table.insert(cframes, LEJOS)
            end
            asignado[id] = nil
            table.insert(reserva, mu)
        end
    end
    workspace:BulkMoveTo(partes, cframes, Enum.BulkMoveMode.FireCFrameChanged)

    -- Pasillo saturado (hora pico): menos velocidad dentro del pasillo de transbordo.
    if cuadro % 15 == 0 and raiz then
        local pasillo = workspace:FindFirstChild("Pasillo_LA-01_L9-01", true)
        local dentro = false
        if pasillo and pasillo:IsA("Model") then
            local cfp, tam = pasillo:GetBoundingBox()
            local l = cfp:PointToObjectSpace(raiz.Position)
            dentro = math.abs(l.X) <= tam.X / 2
                and math.abs(l.Y) <= tam.Y / 2 + 4
                and math.abs(l.Z) <= tam.Z / 2
        end
        local densidad = estadoServicio:GetAttribute("DensidadPasillo") or 0
        local factor = if dentro and densidad >= 0.5 then Config.v.FactorVelocidadPasilloSaturado else 1
        if jugador:GetAttribute("FactorVelocidad") ~= factor then
            jugador:SetAttribute("FactorVelocidad", factor)
        end
    end
end)
