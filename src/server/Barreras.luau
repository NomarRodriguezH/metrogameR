--!strict
-- Barreras de la rebanada (Fase 06 §3.10).
-- - Partes con atributo «Barrera» (texto): al tocarlas, aviso al jugador por EventoJuego.
-- - Zona permitida: estaciones, pasillo y trenes. Quien sale de ella (por ejemplo, a la ciudad
--   desde un vestíbulo) vuelve a su última posición válida con «Permanece dentro de la estación».
-- - Caer a la vía en una estación (fuera de un evento) devuelve al andén.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Barreras = {}

type Caja = { cf: CFrame, medio: Vector3 }

local function dentro(c: Caja, p: Vector3): boolean
    local l = c.cf:PointToObjectSpace(p)
    return math.abs(l.X) <= c.medio.X and math.abs(l.Y) <= c.medio.Y and math.abs(l.Z) <= c.medio.Z
end

function Barreras.iniciar(red: Instance, textos: any)
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local estado = red:WaitForChild("EstadoServicio")
    local ultimoAviso: { [Player]: number } = {}
    local function avisar(jugador: Player, texto: string)
        local t = os.clock()
        if (ultimoAviso[jugador] or 0) + 2 > t then
            return
        end
        ultimoAviso[jugador] = t
        eventoJuego:FireClient(jugador, { tipo = "aviso", texto = texto })
    end

    local conectadas: { [BasePart]: boolean } = {}
    local function conectar(x: Instance)
        if x:IsA("BasePart") and type(x:GetAttribute("Barrera")) == "string" and not conectadas[x] then
            conectadas[x] = true
            x.Touched:Connect(function(otra)
                local jugador = Players:GetPlayerFromCharacter(otra.Parent)
                if jugador then
                    avisar(jugador, x:GetAttribute("Barrera"))
                end
            end)
        end
    end
    for _, x in workspace:GetDescendants() do
        conectar(x)
    end
    workspace.DescendantAdded:Connect(conectar)

    -- Zonas permitidas (se recalculan cuando cambia la escena).
    local zonas: { Caja } = {}
    local estaciones: { { caja: Caja, centro: Vector3, altura: number } } = {}
    local function recalcular()
        zonas, estaciones = {}, {}
        for _, x in workspace:GetDescendants() do
            if
                x:IsA("Model")
                and (string.sub(x.Name, 1, 9) == "Estacion_" or string.sub(x.Name, 1, 8) == "Pasillo_")
            then
                local cf, tam = x:GetBoundingBox()
                local caja = { cf = cf, medio = tam / 2 + Vector3.new(6, 30, 6) }
                table.insert(zonas, caja)
                local centro = x:GetAttribute("Centro")
                local altura = x:GetAttribute("AlturaAnden")
                if typeof(centro) == "Vector3" and type(altura) == "number" then
                    table.insert(
                        estaciones,
                        { caja = { cf = cf, medio = tam / 2 }, centro = centro, altura = altura }
                    )
                end
            end
        end
    end
    recalcular()
    workspace.ChildAdded:Connect(function(x)
        if x.Name == "Escena03" then
            task.defer(recalcular)
        end
    end)

    local validas: { [Player]: Vector3 } = {}
    local espera = 0
    RunService.Heartbeat:Connect(function(dt)
        espera -= dt
        if espera > 0 then
            return
        end
        espera = 0.5
        local eventoActivo = estado:GetAttribute("EventoActivo")
        for _, jugador in Players:GetPlayers() do
            local personaje = jugador.Character
            local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
            if raiz and personaje and personaje:GetAttribute("ABordoTren") == nil then
                local p = raiz.Position
                -- Caída a la vía: dentro de una estación y por debajo del andén.
                for _, e in estaciones do
                    if
                        (eventoActivo == nil or eventoActivo == "")
                        and dentro(e.caja, p)
                        and p.Y < e.altura - 1.5
                    then
                        -- Quien va a bordo no llega aquí (atributo ABordoTren); el piso del tren
                        -- está a la altura del andén.
                        personaje:PivotTo(CFrame.new(e.centro + Vector3.new(0, 4, 0)))
                        avisar(jugador, textos.anden.avisoBarrera)
                    end
                end
                local ok = #zonas == 0
                for _, z in zonas do
                    if dentro(z, p) then
                        ok = true
                        break
                    end
                end
                if ok then
                    validas[jugador] = p
                elseif validas[jugador] then
                    personaje:PivotTo(CFrame.new(validas[jugador] + Vector3.new(0, 2, 0)))
                    avisar(jugador, textos.anden.avisoBarrera)
                end
            end
        end
    end)
    Players.PlayerRemoving:Connect(function(j)
        validas[j] = nil
        ultimoAviso[j] = nil
    end)
end

return Barreras
