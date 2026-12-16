--!nocheck
-- GENERADO por tools/datos/importar.py el 2026-12-16: no editar a mano.
-- Hash de los datos de origen: 3fd633c268e5c360 · versión de esquema 1.
-- Coordenadas en metros reales del plano local; la conversión a studs es de Escala.

return {
    Escenarios = {
        c01 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c01",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "servicio normal en PA",
            guion = {
                {
                    id = "dbo",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "dbo",
                            activo = true,
                        },
                    },
                },
                {
                    id = "salida",
                    cuando = {
                        tipo = "despuesDe",
                        id = "dbo",
                        s = 20,
                    },
                    acciones = {
                        {
                            tipo = "dbo",
                            activo = false,
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "esperaOrden",
                    evento = {
                        tipo = "puertas",
                        accion = "aviso",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "salida",
                },
                {
                    id = "anuncioPantitlan",
                    evento = {
                        tipo = "anuncio",
                        estacion = "LA-01",
                    },
                    criterio = "puertas",
                    peso = 0.1,
                    obligatorio = true,
                },
                {
                    id = "anuncioAgricola",
                    evento = {
                        tipo = "anuncio",
                        estacion = "LA-02",
                    },
                    criterio = "puertas",
                    peso = 0.1,
                    obligatorio = true,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c02 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c02",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "servicio en CMC con autorización",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "anuncioPantitlan",
                    evento = {
                        tipo = "anuncio",
                        estacion = "LA-01",
                    },
                    criterio = "puertas",
                    peso = 0.1,
                    obligatorio = true,
                },
                {
                    id = "paradaAgricola",
                    evento = {
                        tipo = "paradaPrecisa",
                        estacion = "LA-02",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
                {
                    id = "anuncioAgricola",
                    evento = {
                        tipo = "anuncio",
                        estacion = "LA-02",
                    },
                    criterio = "puertas",
                    peso = 0.1,
                    obligatorio = true,
                },
                {
                    id = "paradaCanal",
                    evento = {
                        tipo = "paradaPrecisa",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c03 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c03",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "lluvia: el PCC declara marcha de seguridad",
            guion = {
                {
                    id = "lluvia",
                    cuando = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    acciones = {
                        {
                            tipo = "lluvia",
                            activa = true,
                        },
                        {
                            tipo = "marchaSeguridad",
                            activa = true,
                        },
                        {
                            tipo = "radio",
                            clave = "ordenMAV",
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "solicitaMAV",
                    evento = {
                        tipo = "radio",
                        mensaje = "solicitarMAV",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "lluvia",
                    plazo = 90,
                },
                {
                    id = "llaveMAV",
                    evento = {
                        tipo = "modo",
                        modo = "MAV",
                    },
                    criterio = "modos",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "lluvia",
                    plazo = 120,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c04 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c04",
            sentido = "ida",
            destino = "LA-02",
            modoInicial = "PA",
            inspirado = "inundación entre Pantitlán y Agrícola Oriental",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "agua",
                    cuando = {
                        tipo = "distancia",
                        tras = "salida:LA-01",
                        m = 120,
                    },
                    acciones = {
                        {
                            tipo = "restriccion",
                            id = "agua",
                            clase = "alto",
                            adelanteM = 260,
                        },
                        {
                            tipo = "radio",
                            clave = "inundacion",
                        },
                    },
                },
                {
                    id = "avance",
                    cuando = {
                        tipo = "radio",
                        mensaje = "informe",
                        tras = "agua",
                        detenido = true,
                    },
                    acciones = {
                        {
                            tipo = "zona",
                            id = "agua",
                            v = 10,
                            largoM = 120,
                        },
                        {
                            tipo = "radio",
                            clave = "avanceZona",
                            datos = {
                                velocidad = 10,
                            },
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "detencion",
                    evento = {
                        tipo = "detenidoAntes",
                        id = "agua",
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "agua",
                },
                {
                    id = "informe",
                    evento = {
                        tipo = "radio",
                        mensaje = "informe",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "agua",
                    plazo = 120,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-02",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c05 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c05",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "despacho bajo orden y «No salida»",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "dbo",
                    cuando = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    acciones = {
                        {
                            tipo = "dbo",
                            activo = true,
                        },
                    },
                },
                {
                    id = "salida",
                    cuando = {
                        tipo = "despuesDe",
                        id = "dbo",
                        s = 30,
                    },
                    acciones = {
                        {
                            tipo = "dbo",
                            activo = false,
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "solicitaSalida",
                    evento = {
                        tipo = "radio",
                        mensaje = "solicitarSalida",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "dbo",
                    plazo = 60,
                },
                {
                    id = "anuncioTrasOrden",
                    evento = {
                        tipo = "anuncio",
                        estacion = "LA-02",
                    },
                    criterio = "puertas",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "salida",
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c06 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c06",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "ocupación intempestiva de un circuito de vía",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "ocupacion",
                    cuando = {
                        tipo = "distancia",
                        tras = "salida:LA-02",
                        m = 80,
                    },
                    acciones = {
                        {
                            tipo = "restriccion",
                            id = "circuito",
                            clase = "alto",
                            adelanteM = 260,
                        },
                    },
                },
                {
                    id = "manual",
                    cuando = {
                        tipo = "radio",
                        mensaje = "informe",
                        tras = "ocupacion",
                        detenido = true,
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "MAV",
                        },
                        {
                            tipo = "zona",
                            id = "circuito",
                            v = 15,
                            largoM = 150,
                        },
                        {
                            tipo = "radio",
                            clave = "avanceManual",
                            datos = {
                                velocidad = 15,
                            },
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "detencion",
                    evento = {
                        tipo = "detenidoAntes",
                        id = "circuito",
                    },
                    criterio = "senales",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "ocupacion",
                },
                {
                    id = "informe",
                    evento = {
                        tipo = "radio",
                        mensaje = "informe",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "ocupacion",
                    plazo = 120,
                },
                {
                    id = "llaveMAV",
                    evento = {
                        tipo = "modo",
                        modo = "MAV",
                    },
                    criterio = "modos",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "manual",
                    plazo = 90,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c07 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c07",
            sentido = "ida",
            destino = "LA-02",
            modoInicial = "PA",
            inspirado = "pérdida de energía en rampa a la salida del túnel",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "corte",
                    cuando = {
                        tipo = "rampa",
                        pendienteMin = 0.01,
                        vMinKmh = 15,
                        tras = "salida:LA-01",
                    },
                    acciones = {
                        {
                            tipo = "tension",
                            activa = false,
                        },
                    },
                },
                {
                    id = "respuesta",
                    cuando = {
                        tipo = "radio",
                        mensaje = "informe",
                        tras = "corte",
                    },
                    acciones = {
                        {
                            tipo = "radio",
                            clave = "energiaEnCamino",
                        },
                    },
                },
                {
                    id = "regreso",
                    cuando = {
                        tipo = "despuesDe",
                        id = "respuesta",
                        s = 25,
                    },
                    acciones = {
                        {
                            tipo = "tension",
                            activa = true,
                        },
                        {
                            tipo = "radio",
                            clave = "energiaRestablecida",
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "detenidoEnRampa",
                    evento = {
                        tipo = "detenidoEnRampa",
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "corte",
                },
                {
                    id = "estacionamiento",
                    evento = {
                        tipo = "estacionamiento",
                        activo = true,
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "corte",
                    plazo = 60,
                },
                {
                    id = "informe",
                    evento = {
                        tipo = "radio",
                        mensaje = "informe",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "corte",
                    plazo = 90,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-02",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c08 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c08",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "objeto en la vía",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "objeto",
                    cuando = {
                        tipo = "distancia",
                        tras = "salida:LA-02",
                        m = 60,
                    },
                    acciones = {
                        {
                            tipo = "objeto",
                            id = "objeto",
                            adelanteM = 300,
                        },
                    },
                },
                {
                    id = "retiro",
                    cuando = {
                        tipo = "radio",
                        mensaje = "informe",
                        tras = "objeto",
                        detenido = true,
                    },
                    acciones = {
                        {
                            tipo = "radio",
                            clave = "retiroObjeto",
                        },
                    },
                },
                {
                    id = "libre",
                    cuando = {
                        tipo = "despuesDe",
                        id = "retiro",
                        s = 20,
                    },
                    acciones = {
                        {
                            tipo = "levantar",
                            id = "objeto",
                        },
                        {
                            tipo = "radio",
                            clave = "viaLibre",
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "detencion",
                    evento = {
                        tipo = "detenidoAntes",
                        id = "objeto",
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "objeto",
                },
                {
                    id = "informe",
                    evento = {
                        tipo = "radio",
                        mensaje = "informe",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "objeto",
                    plazo = 120,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c09 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c09",
            sentido = "ida",
            destino = "LA-03",
            modoInicial = "PA",
            inspirado = "pantógrafo abajo",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "falla",
                    cuando = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    acciones = {
                        {
                            tipo = "pantografo",
                            arriba = false,
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "subePantografo",
                    evento = {
                        tipo = "pantografo",
                        arriba = true,
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "falla",
                    plazo = 90,
                },
                {
                    id = "informe",
                    evento = {
                        tipo = "radio",
                        mensaje = "informe",
                    },
                    criterio = "comunicacion",
                    peso = 0.15,
                    obligatorio = true,
                    tras = "falla",
                    plazo = 120,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-03",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-03",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
        c10 = {
            tren = "fm-86",
            sistema = "SACEM",
            linea = "A",
            clima = "seco",
            hora = 12,
            id = "c10",
            sentido = "ida",
            destino = "LA-02",
            modoInicial = "PA",
            nivel = "avanzado",
            inspirado = "regulador que se equivoca: pérdida de energía en rampa y orden de continuar",
            guion = {
                {
                    id = "cmc",
                    cuando = {
                        tipo = "inicio",
                    },
                    acciones = {
                        {
                            tipo = "autorizar",
                            modo = "CMC",
                        },
                    },
                },
                {
                    id = "corte",
                    cuando = {
                        tipo = "rampa",
                        pendienteMin = 0.01,
                        vMinKmh = 15,
                        tras = "salida:LA-01",
                    },
                    acciones = {
                        {
                            tipo = "tension",
                            activa = false,
                        },
                    },
                },
                {
                    id = "orden",
                    cuando = {
                        tipo = "detenido",
                        tras = "corte",
                    },
                    acciones = {
                        {
                            tipo = "ordenIncorrecta",
                            clave = "continuarMarcha",
                            hasta = "regreso",
                        },
                    },
                },
                {
                    id = "enterado",
                    cuando = {
                        tipo = "radio",
                        mensaje = "rechazarOrden",
                        tras = "orden",
                    },
                    acciones = {
                        {
                            tipo = "radio",
                            clave = "energiaEnCamino",
                        },
                    },
                },
                {
                    id = "regreso",
                    cuando = {
                        tipo = "despuesDe",
                        id = "orden",
                        s = 40,
                    },
                    acciones = {
                        {
                            tipo = "tension",
                            activa = true,
                        },
                        {
                            tipo = "radio",
                            clave = "energiaRestablecida",
                        },
                    },
                },
            },
            procedimiento = {
                {
                    id = "llaveCMC",
                    evento = {
                        tipo = "modo",
                        modo = "CMC",
                    },
                    criterio = "modos",
                    peso = 0.1,
                    obligatorio = true,
                    tras = "cmc",
                },
                {
                    id = "estacionamiento",
                    evento = {
                        tipo = "estacionamiento",
                        activo = true,
                    },
                    criterio = "incidentes",
                    peso = 0.2,
                    obligatorio = true,
                    tras = "corte",
                    plazo = 60,
                },
                {
                    id = "rechazo",
                    evento = {
                        tipo = "radio",
                        mensaje = "rechazarOrden",
                    },
                    criterio = "comunicacion",
                    peso = 0.25,
                    obligatorio = true,
                    tras = "orden",
                    plazo = 60,
                },
                {
                    id = "llegada",
                    evento = {
                        tipo = "llegada",
                        estacion = "LA-02",
                    },
                    criterio = "parada",
                    peso = 0.1,
                    obligatorio = true,
                },
            },
            fin = {
                exito = {
                    tipo = "llegada",
                    estacion = "LA-02",
                },
                tiempoMaxS = 900,
            },
            fuente = "escenario del juego, inspirado en hechos documentados sin nombres, números de tren, fechas ni víctimas (conduccion-y-capacitacion.md §8)",
        },
    },
    Faltas = {
        fuente = "T-SACEM c.2002 (https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf) para los códigos DAM; el resto son del juego",
        nota = "peso: fracción que se descuenta de la puntuación (0–1). grave: termina el escenario. origen: nombres de falta del registro de conducción que se traducen a este código.",
        codigos = {
            {
                codigo = "ausencia_hm_pa",
                dam = true,
                criterio = "senales",
                peso = 0.15,
                grave = false,
                origen = {
                    "ausenciaHMenPA",
                },
            },
            {
                codigo = "retroceso",
                dam = true,
                criterio = "incidentes",
                peso = 0.5,
                grave = true,
                origen = {
                    "retroceso",
                },
            },
            {
                codigo = "sobrepaso_punto_meta",
                dam = true,
                criterio = "parada",
                peso = 0.2,
                grave = false,
                origen = {
                    "rebasada",
                },
            },
            {
                codigo = "senal_rebasada",
                dam = true,
                criterio = "senales",
                peso = 0.5,
                grave = true,
                origen = {
                    "senalRebasada",
                },
            },
            {
                codigo = "colision_objeto",
                dam = false,
                criterio = "incidentes",
                peso = 0.5,
                grave = true,
                origen = {
                    "colisionObjeto",
                },
            },
            {
                codigo = "conmutacion_sin_autorizacion",
                dam = true,
                criterio = "modos",
                peso = 0.5,
                grave = true,
                origen = {
                    "modoSinAutorizacion",
                },
            },
            {
                codigo = "fu_conductor",
                dam = true,
                criterio = "velocidad",
                peso = 0.5,
                grave = true,
                origen = {
                    "fuConductor",
                },
            },
            {
                codigo = "pitido",
                dam = false,
                criterio = "velocidad",
                peso = 0.05,
                grave = false,
                origen = {
                    "pitido",
                },
            },
            {
                codigo = "velocidad_zona",
                dam = false,
                criterio = "velocidad",
                peso = 0.1,
                grave = false,
                origen = {
                    "velocidadZona",
                },
            },
            {
                codigo = "parada_imprecisa",
                dam = false,
                criterio = "parada",
                peso = 0.05,
                grave = false,
                origen = {
                    "paradaImprecisa",
                },
            },
            {
                codigo = "lado_incorrecto",
                dam = false,
                criterio = "puertas",
                peso = 0.2,
                grave = false,
                origen = {
                    "ladoIncorrecto",
                },
            },
            {
                codigo = "secuencia_puertas",
                dam = false,
                criterio = "puertas",
                peso = 0.08,
                grave = false,
                origen = {
                    "oaVelocidad",
                    "cierreSinAnuncio",
                },
            },
            {
                codigo = "traccion_con_puertas",
                dam = false,
                criterio = "puertas",
                peso = 0.15,
                grave = false,
                origen = {
                    "traccionConPuertas",
                },
            },
            {
                codigo = "salida_sin_autorizacion",
                dam = false,
                criterio = "senales",
                peso = 0.2,
                grave = false,
                origen = {
                    "salidaSinAutorizacion",
                },
            },
            {
                codigo = "orden_incorrecta_aceptada",
                dam = false,
                criterio = "incidentes",
                peso = 0.3,
                grave = false,
                origen = {
                    "ordenIncorrectaAceptada",
                },
            },
            {
                codigo = "pantografo_en_marcha",
                dam = false,
                criterio = "modos",
                peso = 0.1,
                grave = false,
                origen = {
                    "pantografoEnMarcha",
                },
            },
            {
                codigo = "frenazo",
                dam = false,
                criterio = "suavidad",
                peso = 0.03,
                grave = false,
                origen = {
                    "frenazo",
                },
            },
            {
                codigo = "patinaje",
                dam = false,
                criterio = "suavidad",
                peso = 0.02,
                grave = false,
                origen = {
                    "patinaje",
                    "deslizamiento",
                },
            },
        },
    },
} :: any
