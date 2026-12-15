-- N3: el árbol que construye el arnés coincide con el sourcemap de Rojo (mismos nombres y clases).
-- Requiere sourcemap.json (rojo sourcemap default.project.json --output sourcemap.json).
return function(t)
    if not t.fs.isFile("sourcemap.json") then
        t.probar("árbol igual al de Rojo (omitida: falta sourcemap.json)", function() end)
        return
    end
    local serde = require("@lune/serde")
    local mapa = serde.decode("json", t.fs.readFile("sourcemap.json"))
    local mundo = t.Cargador.nuevo(".")

    local esperado = {}
    local function recorrer(nodo, ruta)
        for _, hijo in nodo.children or {} do
            local r = ruta == "" and hijo.name or (ruta .. "." .. hijo.name)
            esperado[r] = hijo.className
            recorrer(hijo, r)
        end
    end
    recorrer(mapa, "")

    t.probar("árbol igual al de Rojo", function()
        for ruta, clase in esperado do
            local inst = mundo.instancia(ruta)
            if inst.ClassName ~= clase then
                error(ruta .. ": Rojo dice " .. clase .. ", el arnés construyó " .. inst.ClassName)
            end
        end
    end)
end
