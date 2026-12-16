--!nocheck
-- Ejecuta todas las pruebas N1 y N3: tests/**/*.prueba.luau. Uso: lune run tests/correr [filtro]
-- (con filtro, solo los archivos cuya ruta lo contiene).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Cargador = require("./arnes/Cargador")
local Prueba = require("./arnes/Prueba")
local BotCapacitacion = require("./arnes/BotCapacitacion")
local PantallasHUD = require("./arnes/PantallasHUD")
local CargaServidor = require("./arnes/CargaServidor")

local archivos = {}
local function buscar(dir)
    for _, n in fs.readDir(dir) do
        local ruta = dir .. "/" .. n
        if fs.isDir(ruta) then
            buscar(ruta)
        elseif n:sub(-#".prueba.luau") == ".prueba.luau" then
            table.insert(archivos, ruta)
        end
    end
end
buscar("tests")
table.sort(archivos)
local filtro = process.args[1]
if filtro then
    local elegidos = {}
    for _, ruta in archivos do
        if ruta:find(filtro, 1, true) then
            table.insert(elegidos, ruta)
        end
    end
    archivos = elegidos
end

local t = Prueba.nuevo()
t.Cargador = Cargador
t.roblox = roblox
t.fs = fs
t.BotCapacitacion = BotCapacitacion
t.PantallasHUD = PantallasHUD
t.CargaServidor = CargaServidor
for _, ruta in archivos do
    t.archivo = ruta:gsub("^tests/", "")
    local ok, err = pcall(function()
        local f = luau.load(fs.readFile(ruta), { debugName = ruta })
        f()(t)
    end)
    if not ok then
        table.insert(t.resultados, { nombre = t.archivo .. " · carga", ok = false, error = err })
    end
end

local fallas = Prueba.reportar(t.resultados)
process.exit(if fallas > 0 then 1 else 0)
