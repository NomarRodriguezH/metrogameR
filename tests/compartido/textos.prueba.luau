-- N1: Textos idénticos a la sección 11 de los requerimientos (más H-38).
return function(t)
    local serde = require("@lune/serde")
    local mundo = t.Cargador.nuevo(".")
    local Textos = mundo.modulo("ReplicatedStorage.Compartido.Textos")
    local esperados = serde.decode("json", t.fs.readFile("tests/datos/textos_esperados.json"))
    local todos = {}
    for _, texto in Textos.todos() do
        todos[texto] = true
    end

    t.probar("cada texto de la sección 11 está en Textos, carácter por carácter", function()
        local faltan = {}
        for seccion, lista in esperados do
            for _, texto in lista do
                if not todos[texto] then
                    table.insert(faltan, seccion .. ": «" .. texto .. "»")
                end
            end
        end
        if #faltan > 0 then
            error("faltan " .. #faltan .. ":\n" .. table.concat(faltan, "\n"))
        end
    end)
    t.probar("formato con claves", function()
        t.esperar(Textos.f(Textos.pasajero.mision, { destino = "Canal de San Juan" }))
            .igual("Misión: llega a Canal de San Juan")
    end)
    t.probar("formato en orden para claves repetidas", function()
        t.esperar(Textos.f(Textos.conductor.componentes, { 20, 10, 5, 15 }))
            .igual("Paradas 20 · Puertas 10 · Puntualidad 5 · Eventos 15")
    end)
    t.probar("ningún texto dice «certificado»", function()
        for _, texto in Textos.todos() do
            t.esperar(string.find(string.lower(texto), "certific") == nil).verdadero()
        end
    end)
end
