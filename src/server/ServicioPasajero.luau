--!strict
-- Rol de pasajero en el servidor (Fase 07): roles, ofertas, misiones de ruta y de objeto perdido,
-- detección de abordaje y dirección, llegada, vencimiento, guardado, reaparecer y cambio de rol.
-- El estado visible va en atributos del jugador (el HUD solo los lee) y los avisos y resúmenes
-- por EventoJuego{ tipo = "mision" | "aviso" }.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage.Compartido
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Guardado = require(Compartido.Guardado)
local Mision = require(Compartido.Mision)
local Red = require(Compartido.Red)
local Reloj = require(Compartido.Reloj)
local Textos = require(Compartido.Textos)

local ServicioPasajero = {}

type Estado = {
    rol: string,
    mision: Mision.Mision?,
    objeto: Mision.Mision?,
    ofertas: { Mision.Mision },
    estacion: string?,
    tren: number?,
    estacionAbordo: string?,
    pendienteTransbordo: number?, -- t límite para el resto del bono de transbordo (H-30)
    parteObjeto: BasePart?,
}

local estados: { [Player]: Estado } = {}

local function nombre(id: string): string
    return DatosRed.Estaciones[id].nombre
end

-- Bloques de estación generados (Fase 06).
local function bloques(): { [string]: Instance }
    local r = {}
    for _, x in workspace:GetDescendants() do
        if x:IsA("Model") and string.sub(x.Name, 1, 9) == "Estacion_" then
            r[string.sub(x.Name, 10)] = x
        end
    end
    return r
end

local function dentroCaja(cf: CFrame, tam: Vector3, p: Vector3, margen: number): boolean
    local l = cf:PointToObjectSpace(p)
    return math.abs(l.X) <= tam.X / 2 + margen
        and math.abs(l.Y) <= tam.Y / 2 + margen
        and math.abs(l.Z) <= tam.Z / 2 + margen
end

-- Estación donde está el jugador (dentro de su caja) o nil.
local function estacionDe(p: Vector3): string?
    for id, b in bloques() do
        local cf, tam = (b :: Model):GetBoundingBox()
        if dentroCaja(cf, tam, p, 4) then
            return id
        end
    end
    return nil
end

-- ¿Está en el andén de la estación (a menos de RadioDeteccionLlegadaStuds de un andén)?
local function enAnden(id: string, p: Vector3): boolean
    local b = bloques()[id]
    if not b then
        return false
    end
    for _, x in b:GetChildren() do
        if x.Name == "Anden" and x:IsA("BasePart") then
            if dentroCaja(x.CFrame, x.Size, p, Config.v.RadioDeteccionLlegadaStuds) then
                return true
            end
        end
    end
    return false
end

local function publicar(jugador: Player, e: Estado, ahora: number)
    local m = e.mision
    jugador:SetAttribute("Rol", e.rol)
    if m then
        jugador:SetAttribute("MisionEstado", m.estado)
        jugador:SetAttribute("MisionOrigen", nombre(m.origen))
        jugador:SetAttribute("MisionDestino", nombre(m.destino))
        jugador:SetAttribute(
            "MisionLimite",
            if m.inicio then (m.inicio :: number) + m.limiteSegundos else nil
        )
        jugador:SetAttribute("MisionRecompensa", m.recompensa)
        jugador:SetAttribute("MisionTransbordo", m.ruta ~= nil and m.ruta.transbordos > 0)
    else
        for _, a in
            {
                "MisionEstado",
                "MisionOrigen",
                "MisionDestino",
                "MisionLimite",
                "MisionRecompensa",
                "MisionTransbordo",
            }
        do
            jugador:SetAttribute(a, nil)
        end
    end
    local o = e.objeto
    jugador:SetAttribute("ObjetoEstado", o and o.estado or nil)
    jugador:SetAttribute("ObjetoEn", o and nombre(o.origen) or nil)
    jugador:SetAttribute("ObjetoDestino", o and nombre(o.destino) or nil)
    jugador:SetAttribute("ObjetoRecogido", o and o.recogido or nil)
    local _ = ahora
end

function ServicioPasajero.iniciar(red: Instance, sesion: any, servicioTrenes: any)
    local intencion = red:WaitForChild("Intencion") :: RemoteEvent
    local eventoJuego = red:WaitForChild("EventoJuego") :: RemoteEvent
    local estadoServicio = red:WaitForChild("EstadoServicio")

    local function franja(): string
        return Reloj.franja(servicioTrenes.reloj)
    end
    local function eventoActivo(): boolean
        local e = estadoServicio:GetAttribute("EventoActivo")
        return type(e) == "string" and e ~= ""
    end
    local function aviso(jugador: Player, texto: string)
        eventoJuego:FireClient(jugador, { tipo = "aviso", texto = texto })
    end

    -- Ofertas desde la estación actual (o Pantitlán A) más la secundaria de objeto perdido.
    local function ofrecer(jugador: Player, e: Estado)
        local origen = e.estacion or "LA-01"
        e.ofertas = Mision.ofertas(origen, franja(), eventoActivo(), jugador.UserId + os.time())
        local lista = {}
        for _, m in e.ofertas do
            table.insert(lista, {
                id = m.id,
                tipo = m.tipo,
                origen = nombre(m.origen),
                destino = nombre(m.destino),
                limite = m.limiteSegundos,
                recompensa = m.recompensa,
                transbordo = m.ruta ~= nil and m.ruta.transbordos > 0,
            })
        end
        if not e.objeto then
            local otras = {}
            for _, id in Mision.CONSTRUIDAS do
                if id ~= origen then
                    table.insert(otras, id)
                end
            end
            local en = otras[(jugador.UserId % #otras) + 1]
            local destino = if en == "LA-01" then "LA-03" else "LA-01"
            local obj = Mision.objeto(en, destino, franja())
            table.insert(e.ofertas, obj)
            table.insert(lista, {
                id = obj.id,
                tipo = "objeto",
                origen = nombre(obj.origen),
                destino = nombre(obj.destino),
                recompensa = obj.recompensa,
            })
        end
        eventoJuego:FireClient(jugador, { tipo = "mision", estado = "ofertas", datos = lista })
    end

    local function guardarCompletada(jugador: Player, m: Mision.Mision, pago: number)
        local datos = sesion:datos(jugador)
        if datos then
            local estaciones = if m.ruta then m.ruta.estaciones else { m.origen, m.destino }
            Guardado.misionCompletada(datos, m.tipo, pago, estaciones)
            sesion:guardar(jugador)
            jugador:SetAttribute("Pesos", datos.pesos)
        end
    end

    -- Objeto perdido: parte con brillo suave y ProximityPrompt; el punto de entrega, igual.
    local function prompt(parte: BasePart, texto: string, jugador: Player, fn: () -> ())
        local p = Instance.new("ProximityPrompt")
        p.ActionText = texto
        p.KeyboardKeyCode = Enum.KeyCode.E
        p.HoldDuration = 0
        p.MaxActivationDistance = 10
        p.RequiresLineOfSight = false
        p.Parent = parte
        p.Triggered:Connect(function(quien)
            if quien == jugador then
                fn()
            end
        end)
    end
    local function crearObjeto(jugador: Player, e: Estado, m: Mision.Mision)
        local b = bloques()[m.origen]
        local en = b and b:GetAttribute("PuntoEntrega")
        if typeof(en) ~= "Vector3" then
            return
        end
        local parte = Instance.new("Part")
        parte.Name = "ObjetoPerdido_" .. jugador.UserId
        parte.Size = Vector3.new(1.6, 1.2, 1)
        parte.Anchored = true
        parte.CanCollide = false
        parte.Color = Color3.fromRGB(255, 200, 80)
        parte.Material = Enum.Material.SmoothPlastic
        parte.CFrame = CFrame.new(en + Vector3.new(0, 1, 0))
        parte:SetAttribute("Dueno", jugador.UserId)
        parte:SetAttribute("RadioMarcador", Config.v.RadioMarcadorObjetoStuds)
        parte.Parent = workspace
        e.parteObjeto = parte
        prompt(parte, Textos.pasajero.recogerObjeto, jugador, function()
            if m.estado ~= "aceptada" and m.estado ~= "enCurso" then
                return
            end
            m.recogido = true
            Mision.pasar(m, "enCurso", workspace:GetServerTimeNow())
            parte:Destroy()
            e.parteObjeto = nil
            aviso(jugador, Textos.pasajeroUI.objetoRecogido)
            aviso(jugador, Textos.f(Textos.pasajero.entrega, { estacion = nombre(m.destino) }))
            -- Punto de entrega en la estación destino.
            local bd = bloques()[m.destino]
            local pe = bd and bd:GetAttribute("PuntoEntrega")
            if typeof(pe) == "Vector3" then
                local entrega = Instance.new("Part")
                entrega.Name = "PuntoEntrega_" .. jugador.UserId
                entrega.Size = Vector3.new(4, 0.3, 4)
                entrega.Anchored = true
                entrega.CanCollide = false
                entrega.Transparency = 0.5
                entrega.Color = Color3.fromRGB(80, 200, 120)
                entrega.CFrame = CFrame.new(pe)
                entrega.Parent = workspace
                e.parteObjeto = entrega
                prompt(entrega, Textos.pasajero.entregarObjeto, jugador, function()
                    local pago = Mision.completar(m, workspace:GetServerTimeNow())
                    if pago > 0 then
                        guardarCompletada(jugador, m, pago)
                        eventoJuego:FireClient(jugador, {
                            tipo = "mision",
                            estado = "completada",
                            datos = { tipo = "objeto", destino = nombre(m.destino), pago = pago, bono = 0 },
                        })
                    end
                    entrega:Destroy()
                    e.parteObjeto = nil
                    e.objeto = nil
                    publicar(jugador, e, workspace:GetServerTimeNow())
                end)
            end
            publicar(jugador, e, workspace:GetServerTimeNow())
        end)
    end

    local function cerrarObjeto(e: Estado)
        if e.parteObjeto then
            e.parteObjeto:Destroy()
            e.parteObjeto = nil
        end
        if e.objeto then
            Mision.pasar(e.objeto, "abandonada", workspace:GetServerTimeNow())
            e.objeto = nil -- el objeto vuelve a su estación de origen (se ofrece de nuevo)
        end
    end

    Red.registrar("aceptarMision", function(d)
        return type(d.id) == "string", "falta el id"
    end)
    Red.registrar("abandonarMision", function(d)
        return d.cual == nil or d.cual == "ruta" or d.cual == "objeto", "misión inválida"
    end)
    Red.registrar("cambiarRol", function(d)
        return d.rol == "pasajero" or d.rol == "conductor", "rol inválido"
    end)
    Red.registrar("reaparecer", function()
        return true, nil
    end)

    intencion.OnServerEvent:Connect(function(jugador: Player, d: any)
        local ok = Red.validar(d)
        if not ok then
            return
        end
        local e = estados[jugador]
        if not e then
            return
        end
        local ahora = workspace:GetServerTimeNow()
        if d.tipo == "cambiarRol" then
            if e.mision then
                Mision.pasar(e.mision, "abandonada", ahora)
                e.mision = nil
            end
            cerrarObjeto(e)
            if d.rol == "conductor" then
                aviso(jugador, Textos.pasajeroUI.conductorPendiente)
                e.rol = ""
            else
                e.rol = "pasajero"
                ofrecer(jugador, e)
            end
            local datos = sesion:datos(jugador)
            if datos then
                datos.ultimoRol = d.rol
            end
        elseif d.tipo == "aceptarMision" then
            if e.rol ~= "pasajero" then
                return
            end
            for _, m in e.ofertas do
                if m.id == d.id then
                    if m.tipo == "objeto" then
                        if not e.objeto and Mision.pasar(m, "aceptada", ahora) then
                            e.objeto = m
                            crearObjeto(jugador, e, m)
                            aviso(
                                jugador,
                                Textos.f(Textos.pasajero.misionSecundaria, { estacion = nombre(m.origen) })
                            )
                        end
                    elseif not e.mision and Mision.pasar(m, "aceptada", ahora) then
                        e.mision = m
                        if m.ruta and m.ruta.transbordos > 0 then
                            aviso(jugador, Textos.f(Textos.pasajero.transbordo, { linea = "9" }))
                        end
                    end
                end
            end
        elseif d.tipo == "abandonarMision" then
            if d.cual == "objeto" then
                cerrarObjeto(e)
            elseif e.mision then
                Mision.pasar(e.mision, "abandonada", ahora)
                e.mision = nil
                ofrecer(jugador, e)
            end
        elseif d.tipo == "reaparecer" then
            -- Al vestíbulo de la estación más cercana; la misión sigue.
            local personaje = jugador.Character
            if personaje then
                local p = personaje:GetPivot().Position
                local mejor, dist = nil, math.huge
                for _, b in bloques() do
                    local v = b:GetAttribute("Vestibulo")
                    if typeof(v) == "Vector3" and (v - p).Magnitude < dist then
                        mejor, dist = v, (v - p).Magnitude
                    end
                end
                if mejor then
                    personaje:PivotTo(CFrame.new(mejor + Vector3.new(0, 4, 0)))
                end
            end
        end
        publicar(jugador, e, ahora)
    end)

    Players.PlayerAdded:Connect(function(jugador)
        local datos = sesion:cargar(jugador)
        estados[jugador] = {
            rol = "",
            mision = nil,
            objeto = nil,
            ofertas = {},
            estacion = nil,
            tren = nil,
            estacionAbordo = nil,
        }
        if datos then
            jugador:SetAttribute("Pesos", datos.pesos)
            local n = 0
            for _ in datos.estacionesVisitadas do
                n += 1
            end
            jugador:SetAttribute("EstacionesVisitadas", n)
        end
    end)
    Players.PlayerRemoving:Connect(function(jugador)
        -- Desconexión: la misión se cierra sin penalización (§10.8.4); el progreso se guarda.
        local e = estados[jugador]
        if e then
            cerrarObjeto(e)
        end
        estados[jugador] = nil
        sesion:liberar(jugador)
    end)

    -- Detección a 4 Hz.
    local espera = 0
    RunService.Heartbeat:Connect(function(dt)
        espera -= dt
        if espera > 0 then
            return
        end
        espera = 0.25
        local ahora = workspace:GetServerTimeNow()
        for jugador, e in estados do
            local personaje = jugador.Character
            if not personaje then
                continue
            end
            local p = personaje:GetPivot().Position
            local tren = personaje:GetAttribute("ABordoTren")
            if tren == nil then
                e.estacion = estacionDe(p) or e.estacion
            end
            local m = e.mision
            -- Abordaje (validado por ABordoServidor) y dirección.
            if type(tren) == "number" and tren ~= e.tren then
                e.tren = tren
                e.estacionAbordo = e.estacion
                local t = servicioTrenes.motor.trenes[tren]
                if t and m and e.estacion then
                    if m.estado == "aceptada" then
                        Mision.pasar(m, "enCurso", ahora)
                    end
                    local siguiente = servicioTrenes.motor:siguienteParada(tren)
                    local correcta, terminal = Mision.direccion(m, e.estacion, t.linea, siguiente)
                    if not correcta and terminal then
                        aviso(jugador, Textos.f(Textos.pasajero.direccionIncorrecta, { terminal = terminal }))
                    end
                    if t.linea == "9" and m.ruta and m.ruta.transbordos > 0 then
                        m.abordoOtraLinea = true
                    end
                end
                -- H-30: resto del bono si aborda la Línea 9 tras completar en el andén.
                if t and t.linea == "9" and e.pendienteTransbordo and ahora <= e.pendienteTransbordo then
                    local resto = Config.v.RecompensaTransbordoPesos
                        - math.floor(Config.v.RecompensaTransbordoPesos / 2)
                    local datos = sesion:datos(jugador)
                    if datos then
                        datos.pesos += resto
                        jugador:SetAttribute("Pesos", datos.pesos)
                    end
                    e.pendienteTransbordo = nil
                    aviso(jugador, Textos.f(Textos.pasajero.bono, { pesos = resto }))
                end
            elseif tren == nil then
                e.tren = nil
            end
            -- Siguiente estación y restantes para el HUD durante el viaje.
            if type(tren) == "number" and m and m.ruta then
                local siguiente = servicioTrenes.motor:siguienteParada(tren)
                jugador:SetAttribute("MisionSiguiente", siguiente and nombre(siguiente) or nil)
                local i = siguiente and table.find(m.ruta.estaciones, siguiente)
                jugador:SetAttribute("MisionRestantes", if i then #m.ruta.estaciones - i + 1 else nil)
            else
                jugador:SetAttribute("MisionSiguiente", nil)
                jugador:SetAttribute("MisionRestantes", nil)
            end
            if m and m.tipo == "ruta" then
                if Mision.vencida(m, ahora) and (m.estado == "aceptada" or m.estado == "enCurso") then
                    Mision.pasar(m, "vencida", ahora)
                    e.mision = nil
                    aviso(jugador, Textos.pasajero.misionNoCompletada)
                    eventoJuego:FireClient(jugador, { tipo = "mision", estado = "vencida", datos = {} })
                    ofrecer(jugador, e)
                elseif
                    tren == nil
                    and enAnden(m.destino, p)
                    and (m.estado == "aceptada" or m.estado == "enCurso")
                then
                    local pago = Mision.completar(m, ahora)
                    guardarCompletada(jugador, m, pago)
                    local estaciones = {}
                    for _, id in (m.ruta :: any).estaciones do
                        table.insert(estaciones, nombre(id))
                    end
                    eventoJuego:FireClient(jugador, {
                        tipo = "mision",
                        estado = "completada",
                        datos = {
                            tipo = "ruta",
                            destino = nombre(m.destino),
                            pago = pago,
                            bono = m.bono,
                            estaciones = estaciones,
                        },
                    })
                    if m.ruta and m.ruta.transbordos > 0 and not m.abordoOtraLinea then
                        e.pendienteTransbordo = (m.inicio :: number) + m.limiteSegundos
                        aviso(jugador, Textos.resoluciones.transbordoParcial)
                    end
                    e.mision = nil
                    e.estacion = m.destino
                    ofrecer(jugador, e)
                end
            end
            publicar(jugador, e, ahora)
        end
    end)
end

return ServicioPasajero
