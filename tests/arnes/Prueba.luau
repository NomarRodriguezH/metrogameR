--!nocheck
-- Mini marco de pruebas para Lune con salida TAP.
-- Cada archivo tests/**/*.prueba.luau devuelve function(t) y usa t.probar y t.esperar.

local Prueba = {}

function Prueba.nuevo()
    local t = { resultados = {} }

    function t.esperar(valor)
        local e = {}
        function e.igual(otro)
            if valor ~= otro then
                error(string.format("se esperaba %s y llegó %s", tostring(otro), tostring(valor)), 2)
            end
        end
        function e.cerca(otro, tolerancia)
            if math.abs(valor - otro) > tolerancia then
                error(
                    string.format(
                        "se esperaba %s ± %s y llegó %s",
                        tostring(otro),
                        tostring(tolerancia),
                        tostring(valor)
                    ),
                    2
                )
            end
        end
        function e.verdadero()
            if not valor then
                error("se esperaba verdadero y llegó " .. tostring(valor), 2)
            end
        end
        function e.falso()
            if valor then
                error("se esperaba falso y llegó " .. tostring(valor), 2)
            end
        end
        function e.lanza(patron)
            local ok, err = pcall(valor)
            if ok then
                error("se esperaba un error y no hubo", 2)
            end
            if patron and not tostring(err):find(patron, 1, true) then
                error("el error no contiene '" .. patron .. "': " .. tostring(err), 2)
            end
        end
        return e
    end

    function t.probar(nombre, fn)
        local ok, err = pcall(fn)
        table.insert(
            t.resultados,
            { nombre = (t.archivo and (t.archivo .. " · ") or "") .. nombre, ok = ok, error = err }
        )
    end

    return t
end

-- Imprime TAP y devuelve cuántas fallaron.
function Prueba.reportar(resultados)
    print("TAP version 13")
    print("1.." .. #resultados)
    local fallas = 0
    for i, r in resultados do
        if r.ok then
            print(string.format("ok %d - %s", i, r.nombre))
        else
            fallas += 1
            print(string.format("not ok %d - %s", i, r.nombre))
            print("  # " .. tostring(r.error):gsub("\n", "\n  # "))
        end
    end
    print(string.format("# %d pruebas, %d fallas", #resultados, fallas))
    return fallas
end

return Prueba
