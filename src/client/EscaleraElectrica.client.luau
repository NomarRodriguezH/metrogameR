--!strict
-- Escaleras eléctricas (Fase 06 §3.7): si el personaje está sobre una parte «EscaleraElectrica»,
-- se le suma su movimiento (atributos Direccion y Velocidad) antes de la física. La banda de
-- Roblox (AssemblyLinearVelocity en una parte anclada) no arrastra bien a un personaje que camina
-- ni en pendiente (ver decisiones).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local jugador = Players.LocalPlayer
local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude

RunService.PreSimulation:Connect(function(dt: number)
    local personaje = jugador.Character
    local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not (personaje and raiz) or raiz.Anchored then
        return
    end
    filtro.FilterDescendantsInstances = { personaje }
    local r = workspace:Raycast(raiz.Position, Vector3.new(0, -6, 0), filtro)
    if r and r.Instance.Name == "EscaleraElectrica" then
        local dir = r.Instance:GetAttribute("Direccion")
        local vel = r.Instance:GetAttribute("Velocidad")
        if typeof(dir) == "Vector3" and type(vel) == "number" then
            raiz.CFrame += dir * vel * dt
        end
    end
end)
