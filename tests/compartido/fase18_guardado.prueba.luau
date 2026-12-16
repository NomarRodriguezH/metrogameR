-- N1 (Fase 18 §3.7, criterio 5): robustez del guardado con un almacén falso que imita a
-- ProfileStore (candado por clave, OnSessionEnd, Save y EndSession) y que puede fallar.
return function(t)
    local mundo = t.Cargador.nuevo(".")
    local SesionGuardado = mundo.modulo("ReplicatedStorage.Compartido.SesionGuardado")

    -- Almacén falso: `fallas` cuenta cuántas llamadas seguidas fallan por operación.
    local function almacenFalso()
        local a = { tabla = {}, activas = {}, fallas = { abrir = 0, guardar = 0, cerrar = 0 }, llamadas = 0 }
        function a.StartSessionAsync(self, clave, parametros)
            self.llamadas += 1
            if self.fallas.abrir > 0 then
                self.fallas.abrir -= 1
                error("DataStore no disponible")
            end
            if parametros and parametros.Cancel and parametros.Cancel() then
                return nil
            end
            local vieja = self.activas[clave]
            if vieja then
                self.tabla[clave] = table.clone(vieja.Data)
                self.activas[clave] = nil
                for _, fn in vieja.oyentes do
                    fn()
                end
            end
            local perfil =
                { Data = if self.tabla[clave] then table.clone(self.tabla[clave]) else {}, oyentes = {} }
            perfil.OnSessionEnd = {
                Connect = function(_, fn)
                    table.insert(perfil.oyentes, fn)
                end,
            }
            function perfil.AddUserId() end
            function perfil.Save(p)
                if a.fallas.guardar > 0 then
                    a.fallas.guardar -= 1
                    error("límite de escritura")
                end
                a.tabla[clave] = table.clone(p.Data)
            end
            function perfil.EndSession(p)
                if a.fallas.cerrar > 0 then
                    a.fallas.cerrar -= 1
                    error("límite de escritura")
                end
                a.tabla[clave] = table.clone(p.Data)
                a.activas[clave] = nil
            end
            self.activas[clave] = perfil
            return perfil
        end
        return a
    end

    local function jugador(id)
        local j = { UserId = id, expulsado = nil, presente = true }
        function j.Kick(self, texto)
            self.expulsado = texto
        end
        return j
    end

    local function servidor(almacen, esperas)
        return SesionGuardado.nuevo(
            almacen,
            function(j)
                return j.presente
            end,
            "duplicada",
            {
                textoNoDisponible = "no disponible",
                reintentos = 3,
                esperar = function(s)
                    table.insert(esperas, s)
                end,
            }
        )
    end

    t.probar("abrir sesión: reintenta con espera creciente si el almacén falla", function()
        local a, esperas = almacenFalso(), {}
        a.fallas.abrir = 2
        local j = jugador(1)
        local datos = servidor(a, esperas):cargar(j)
        t.esperar(datos ~= nil).verdadero()
        t.esperar(#esperas).igual(2)
        t.esperar(esperas[2] > esperas[1]).verdadero()
        t.esperar(j.expulsado).igual(nil)
    end)

    t.probar(
        "abrir sesión: tras agotar los intentos, sale con «no disponible» (no «duplicada»)",
        function()
            local a, esperas = almacenFalso(), {}
            a.fallas.abrir = 10
            local j = jugador(2)
            t.esperar(servidor(a, esperas):cargar(j)).igual(nil)
            t.esperar(j.expulsado).igual("no disponible")
            t.esperar(a.llamadas).igual(4)
        end
    )

    t.probar("salir a mitad de la carga: no queda sesión abierta ni se expulsa a nadie", function()
        local a, esperas = almacenFalso(), {}
        a.fallas.abrir = 1
        local j = jugador(3)
        local s = servidor(a, {})
        -- Se va durante la espera del reintento.
        s.esperar = function(seg)
            table.insert(esperas, seg)
            j.presente = false
        end
        t.esperar(s:cargar(j)).igual(nil)
        t.esperar(#esperas).igual(1)
        t.esperar(j.expulsado).igual(nil)
        t.esperar(next(a.activas)).igual(nil)
    end)

    t.probar("guardar falla una vez: queda pendiente y el siguiente guardado lo recupera", function()
        local a = almacenFalso()
        local j = jugador(4)
        local s = servidor(a, {})
        local d = s:cargar(j)
        d.pesos = 50
        a.fallas.guardar = 1
        t.esperar(s:guardar(j)).falso()
        t.esperar(s.pendientes[j]).verdadero()
        t.esperar(s.fallasGuardado).igual(1)
        d.pesos = 80
        t.esperar(s:guardar(j)).verdadero()
        t.esperar(s.pendientes[j]).igual(nil)
        t.esperar(a.tabla["jugador_4"].pesos).igual(80)
    end)

    t.probar("salir con el almacén fallando: reintenta cerrar y no pierde los datos", function()
        local a, esperas = almacenFalso(), {}
        local j = jugador(5)
        local s = servidor(a, esperas)
        local d = s:cargar(j)
        d.pesos = 123
        a.fallas.cerrar = 2
        s:liberar(j)
        t.esperar(a.tabla["jugador_5"].pesos).igual(123)
        t.esperar(a.activas["jugador_5"]).igual(nil)
        t.esperar(#esperas).igual(2)
    end)

    t.probar("cambio rápido de servidor: sale de A y entra a B con sus datos", function()
        local a = almacenFalso()
        local j = jugador(6)
        local A, B = servidor(a, {}), servidor(a, {})
        A:cargar(j).pesos = 300
        A:liberar(j)
        local dB = B:cargar(j)
        t.esperar(dB.pesos).igual(300)
        t.esperar(j.expulsado).igual(nil)
    end)

    t.probar("entra a B antes de que A libere: A lo suelta y B se queda con los datos", function()
        local a = almacenFalso()
        local j = jugador(7)
        local A, B = servidor(a, {}), servidor(a, {})
        A:cargar(j).pesos = 410
        local dB = B:cargar(j)
        t.esperar(dB.pesos).igual(410)
        t.esperar(A:datos(j)).igual(nil)
        -- Si A intenta guardar o liberar después, no pisa los datos de B.
        A:liberar(j)
        dB.pesos = 420
        B:guardar(j)
        t.esperar(a.tabla["jugador_7"].pesos).igual(420)
    end)

    t.probar("cierre del servidor: liberarTodos guarda y suelta a todos", function()
        local a = almacenFalso()
        local s = servidor(a, {})
        for id = 10, 39 do
            s:cargar(jugador(id)).pesos = id
        end
        s:liberarTodos()
        t.esperar(next(a.activas)).igual(nil)
        t.esperar(next(s.perfiles)).igual(nil)
        t.esperar(a.tabla["jugador_25"].pesos).igual(25)
    end)
end
