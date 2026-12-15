--!nocheck
-- Arnés de carga para Lune: construye el árbol de Rojo (default.project.json) como instancias
-- reales de @lune/roblox y ejecuta los módulos de src/ con `script` y `require(instancia)`,
-- igual que en Roblox. Así el mismo archivo corre en Studio y en las pruebas sin cambios.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local Cargador = {}

local function claseDeArchivo(nombre: string): (string?, string?)
    for _, ext in { ".luau", ".lua" } do
        if nombre:sub(-#(".server" .. ext)) == ".server" .. ext then
            return "Script", nombre:sub(1, -#(".server" .. ext) - 1)
        elseif nombre:sub(-#(".client" .. ext)) == ".client" .. ext then
            return "LocalScript", nombre:sub(1, -#(".client" .. ext) - 1)
        elseif nombre:sub(-#ext) == ext then
            return "ModuleScript", nombre:sub(1, -#ext - 1)
        end
    end
    return nil, nil
end

function Cargador.nuevo(raiz: string?)
    raiz = raiz or "."
    local proyecto = serde.decode("json", fs.readFile(raiz .. "/default.project.json"))
    local juego = roblox.Instance.new("DataModel")
    local rutas: { [string]: string } = {} -- nombre completo de la instancia -> archivo
    local cache: { [string]: any } = {}
    local mundo = { juego = juego, roblox = roblox, rutas = rutas }

    -- Mapea un archivo o directorio de disco a una instancia, como lo hace Rojo.
    local function mapear(ruta: string, nombre: string, padre: any)
        if fs.isDir(ruta) then
            local initClase, initArchivo
            for _, n in fs.readDir(ruta) do
                local clase, base = claseDeArchivo(n)
                if base == "init" then
                    initClase, initArchivo = clase, ruta .. "/" .. n
                end
            end
            local inst = roblox.Instance.new(initClase or "Folder")
            inst.Name = nombre
            inst.Parent = padre
            if initArchivo then
                rutas[inst:GetFullName()] = initArchivo
            end
            local hijos = fs.readDir(ruta)
            table.sort(hijos)
            for _, n in hijos do
                local clase, base = claseDeArchivo(n)
                if base ~= "init" and (clase or fs.isDir(ruta .. "/" .. n)) then
                    mapear(ruta .. "/" .. n, base or n, inst)
                end
            end
            return inst
        end
        local clase, base = claseDeArchivo(ruta:match("[^/]+$"))
        local inst = roblox.Instance.new(clase or "ModuleScript")
        inst.Name = nombre ~= "" and nombre or base
        inst.Parent = padre
        rutas[inst:GetFullName()] = ruta
        return inst
    end

    local function nodo(def: any, nombre: string, padre: any)
        local inst
        if padre == juego then
            inst = juego:GetService(nombre)
        elseif def["$path"] then
            inst = mapear(raiz .. "/" .. def["$path"], nombre, padre)
        else
            -- Como Rojo: sin $className ni $path, el nombre es la clase si es una clase válida.
            local clase = def["$className"]
            if not clase then
                local ok = pcall(roblox.Instance.new, nombre)
                clase = if ok then nombre else "Folder"
            end
            inst = padre:FindFirstChild(nombre) or roblox.Instance.new(clase)
            inst.Name = nombre
            inst.Parent = padre
        end
        if def["$path"] and padre == juego then
            error("Cargador: $path directo en un servicio no soportado (" .. nombre .. ")")
        end
        for prop, valor in def["$properties"] or {} do
            pcall(function()
                inst[prop] = valor
            end)
        end
        for clave, hijo in def do
            if clave:sub(1, 1) ~= "$" then
                nodo(hijo, clave, inst)
            end
        end
    end
    for clave, def in proyecto.tree do
        if clave:sub(1, 1) ~= "$" then
            nodo(def, clave, juego)
        end
    end

    local requerir
    local function entorno(script: any)
        local env = {
            script = script,
            game = juego,
            workspace = juego:GetService("Workspace"),
            task = task,
            tick = os.clock,
        }
        -- Tipos de datos y Enum de Roblox que expone @lune/roblox.
        for nombre, valor in roblox do
            if type(nombre) == "string" and nombre:match("^%u") then
                env[nombre] = valor
            end
        end
        env.require = requerir
        return env
    end

    local function ejecutar(inst: any)
        local clave = inst:GetFullName()
        local ruta = rutas[clave]
        if not ruta then
            error("Cargador: no hay archivo para " .. clave, 3)
        end
        local f = luau.load(fs.readFile(ruta), { debugName = ruta, environment = entorno(inst) })
        return f()
    end

    requerir = function(objetivo: any)
        if type(objetivo) == "string" then
            error("Cargador: usa require(script.Parent.Modulo), no rutas de texto: " .. objetivo, 2)
        end
        local clave = objetivo:GetFullName()
        if cache[clave] == nil then
            cache[clave] = ejecutar(objetivo)
        end
        return cache[clave]
    end

    mundo.requerir = requerir

    -- Busca una instancia por ruta con puntos: "ReplicatedStorage.Compartido.Config".
    function mundo.instancia(ruta: string)
        local actual = juego
        for parte in ruta:gmatch("[^%.]+") do
            actual = actual:FindFirstChild(parte)
            if not actual then
                error("Cargador: no existe " .. ruta, 2)
            end
        end
        return actual
    end

    function mundo.modulo(ruta: string)
        return requerir(mundo.instancia(ruta))
    end

    -- Ejecuta un Script de servidor (por ejemplo, Arranque.server.luau).
    function mundo.ejecutarScript(ruta: string)
        return ejecutar(mundo.instancia(ruta))
    end

    return mundo
end

return Cargador
