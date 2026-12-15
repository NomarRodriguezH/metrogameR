--!strict
-- Todos los textos visibles del juego (requerimientos §11, resolucion-huecos H-38,
-- conduccion-y-capacitacion.md). Ningún otro módulo escribe cadenas visibles.
-- Formato: Textos.f(plantilla, { clave = valor }) o, si se repite la misma clave
-- (por ejemplo «{puntos}»), Textos.f(plantilla, { v1, v2, ... }) en orden de aparición.

local Textos = {
    -- §11.1 Pantalla inicial y menú de rol
    inicio = {
        titulo = "Metro CDMX: Hora Pico",
        subtitulo = "Rebanada de prueba · Línea A",
        servicioOperacion = "Servicio en operación",
        servicioLluvia = "Servicio lento por lluvia",
        servicioEvento = "Evento en la vía",
        botonPasajero = "Soy pasajero",
        botonConductor = "Soy conductor",
        botonComoJugar = "Cómo jugar",
        ayudaPasajero = "Acepta una misión, toma el tren correcto y llega antes de la hora límite. Transborda en Pantitlán si tu destino lo pide.",
        ayudaConductor = "Toma un turno, para alineado en cada estación, abre las puertas del lado del andén y cuida tu calificación.",
    },
    -- §11.2 HUD de pasajero
    pasajero = {
        mision = "Misión: llega a {destino}",
        ruta = "{origen} → {destino}",
        horaLimite = "Hora límite {hora} · quedan {tiempo}",
        recompensa = "Recompensa {pesos} pesos",
        siguienteEstacion = "Siguiente estación: {estacion}",
        direccionIncorrecta = "Vas en dirección contraria. Baja en la siguiente estación y toma el tren hacia {terminal}.",
        transbordo = "Transborda en Pantitlán hacia Línea {linea}",
        trenLleno = "Tren lleno. Espera el siguiente o aborda si encuentras espacio.",
        misionCompletada = "Llegaste a {destino}. +{pesos} pesos",
        bono = "Bono por llegar temprano: +{pesos} pesos",
        misionNoCompletada = "Se acabó el tiempo de la misión. Acepta otra desde esta estación.",
        misionSecundaria = "Objeto perdido: recógelo en {estacion}",
        entrega = "Entrega el objeto en {estacion}",
        recogerObjeto = "Recoger objeto",
        entregarObjeto = "Entregar objeto",
        sentarse = "Sentarse",
    },
    -- Fase 07: interfaz provisional del pasajero (diseño final en la Fase 17)
    pasajeroUI = {
        menuMisiones = "Misiones",
        aceptar = "Aceptar",
        abandonar = "Abandonar misión",
        restantes = "Estaciones restantes: {n}",
        estacionesSelladas = "Estaciones selladas: {estaciones}",
        reaparecer = "Reaparecer",
        cambiarRol = "Cambiar de rol",
        confirmarCambio = "¿Cerrar la actividad actual y cambiar de rol?",
        si = "Sí",
        no = "No",
        cerrar = "Cerrar",
        mapa = "Mapa",
        correr = "Correr",
        sesionDuplicada = "Tu partida se abrió en otro servidor. Vuelve a entrar.",
        pesos = "{pesos} pesos",
        objetoRecogido = "Objeto recogido",
    },
    -- §11.3 HUD de conductor
    conductor = {
        turno = "Turno Línea A · Dirección {terminal}",
        siguienteEstacion = "Siguiente estación: {estacion}",
        velocidad = "{velocidad} km/h",
        puertasCerradas = "Puertas cerradas",
        puertasAbiertas = "Puertas abiertas",
        cerrandoPuertas = "Cerrando puertas",
        parada = "Para alineado con el andén",
        paradaCorrecta = "Parada precisa",
        ladoIncorrecto = "Puertas del lado contrario al andén",
        abordaje = "Abordando… {cantidad} pasajeros",
        andenDespejado = "Andén despejado. Puedes cerrar puertas.",
        senalVerde = "Señal en verde",
        senalRojo = "Señal en rojo. Espera.",
        restriccionInundacion = "Velocidad reducida por agua en la vía",
        objetoEnVias = "Objeto en la vía adelante. Frena antes de la zona marcada.",
        finTurno = "Turno completado. Calificación {calificacion} · +{pesos} pesos",
        componentes = "Paradas {puntos} · Puertas {puntos} · Puntualidad {puntos} · Eventos {puntos}",
    },
    -- §11.4 Pantallas de andén y anuncios visuales
    anden = {
        proximoTren = "Próximo tren dirección {terminal}: {tiempo}",
        trenLlegando = "Tren llegando. Detrás de la línea amarilla.",
        correspondencia = "Correspondencia con Línea {linea}",
        sinServicio = "Servicio concluido. Reanuda a las 5:00",
        accesoCerrado = "Acceso fuera de la rebanada de prueba",
        salidaCerrada = "Salida a la calle cerrada en esta prueba",
        lluvia = "Servicio lento por lluvia en Línea A",
        restablecimiento = "Servicio restablecido en Línea A",
        objetoEnVias = "Retraso por objeto en la vía",
        avisoBarrera = "Permanece dentro de la estación",
    },
    -- §11.5 Menú de pruebas (más los de la Fase 02)
    pruebas = {
        titulo = "Pruebas de desarrollo",
        irAuditorio = "Ir a Auditorio · Línea 7",
        irJamaica = "Ir a Jamaica · Línea 4",
        irCorredorB = "Ir a corredor Línea B · Ecatepec",
        volverPantitlan = "Volver a Pantitlán",
        activarLluvia = "Activar lluvia",
        activarObjeto = "Activar objeto en vías",
        cambiarEscala = "Cambiar escala candidata",
        registrarMedicion = "Registrar medición",
        irEstacion = "Ir a la estación…",
        escalaActiva = "Escala candidata activa: F = {factor}",
        medicionRegistrada = "Medición registrada: {descripcion}",
        cambiarHipotesis = "Cambiar hipótesis de ciudad",
        hipotesisActiva = "Hipótesis de ciudad: {hipotesis}",
        iniciarRecorrido = "Iniciar recorrido medido",
        recorridoIniciado = "Recorrido medido: sube al tren en Pantitlán",
        recorridoCompleto = "Recorrido medido completo con F = {factor}",
        acelerarReloj = "Acelerar reloj ×{factor}",
        relojActual = "Hora {hora} · {franja}",
        capaDepuracion = "Capa de depuración (provisionales)",
        forzarPico = "Forzar hora pico",
        alternarDBO = "DBO al tren conducido (sí/no)",
        alternarMarchaSeguridad = "Marcha de seguridad Línea A (sí/no)",
    },
    -- H-38: textos que piden las resoluciones
    resoluciones = {
        portalPasajero = "El tren continúa fuera de la rebanada de prueba",
        llegadaTerminal = "Fin de recorrido. Favor de desabordar.",
        destinoPantitlan = "Pantitlán",
        transbordoParcial = "Transbordo completo: aborda el tren de Línea 9 para ganar el bono",
        creditosNoAfiliado = "Proyecto de fans no afiliado al Sistema de Transporte Colectivo",
        tropiezo = "¡Frenazo! Sujétate.",
        -- Fase 05 §3.6: anuncios en el letrero interior del tren
        anuncioSiguiente = "Siguiente estación: {estacion}",
        anuncioEstacion = "Estación {estacion}",
        anuncioCorrespondencia = "Estación {estacion}. Correspondencia con Línea {linea}",
    },
    -- Señalización de andén (H-17)
    senalizacion = {
        direccion = "Dirección {terminal}",
    },
    -- Conducción y capacitación (conduccion-y-capacitacion.md)
    capacitacion = {
        aviso = "Este simulador no sustituye la formación del INCADE ni autoriza a operar trenes del STC",
        autorizacionCMC = "Tren {tren}, autorizado en CMC hasta {estacion}",
        marchaSeguridad = "Marcha de seguridad: no rebases 35 km/h en recta ni 15 km/h en curva",
        noSalida = "No salida",
        hombreMuerto = "Sujeta el manipulador",
    },
    -- Cabina, turnos y HUD del conductor (Fase 09)
    cabina = {
        turnoMenu = "Elige tu turno",
        turnoIda = "Ida: Pantitlán → Canal de San Juan",
        turnoVuelta = "Regreso: Canal de San Juan → Pantitlán",
        flotaFM86 = "FM-86",
        flotaFE07 = "FE-07 (PROVISIONAL)",
        tomarTurno = "Tomar turno",
        esperandoTren = "Esperando tren en {estacion}…",
        terminarTurno = "Dejar el turno",
        provisional = "PROVISIONAL: cabina y dinámica sin referencia confirmada",
        modo = "Modo {modo}",
        llaveC = "Llave C",
        pantografo = "Pantógrafo",
        bocina = "Bocina",
        vg = "VG",
        radio = "Radio",
        lop = "LOP",
        ladoIzquierdo = "T1 Izq.",
        ladoDerecho = "T2 Der.",
        preparar = "OA",
        anuncio = "V",
        cierre = "FD",
        secuencia = "Puertas",
        asistencias = "Asistencias",
        asistPuertas = "Puertas asistidas",
        asistArillo = "Arillo de hombre muerto",
        asistGuia = "Guía de parada",
        topeSinArillo = "Sin arillo, la calificación máxima es {tope}",
        objetivo = "Objetivo {velocidad} km/h",
        guiaParada = "Punto de paro: {metros} m",
        siguiente = "Siguiente: {estacion}",
        destino = "Destino: {estacion}",
        fu = "Frenado de urgencia",
        fuSobrevelocidad = "FU por sobrevelocidad",
        fuHombreMuerto = "FU: soltaste el arillo",
        fuModo = "FU: cambio de modo sin autorización",
        rearme = "Detén el tren y lleva el manipulador a FU para rearmar",
        rearmado = "SACEM rearmado",
        sobrevelocidad = "Velocidad excedida: frena",
        patinaje = "Patinaje: baja la tracción",
        inhPuertas = "Sin tracción: puertas abiertas",
        inhPantografo = "Sin tracción: pantógrafo abajo",
        inhDBO = "No salida: espera la orden del PCC",
        modoEnMarcha = "La llave C solo se gira con el tren detenido",
        noAlineado = "No estás alineado con el andén",
        sinLado = "Elige primero el lado (T1 o T2)",
        puertasNoAbiertas = "Las puertas no están abiertas",
        puertasNoCerradas = "Primero cierra las puertas",
        vgFueraDeCMC = "El VG solo funciona en CMC",
        sinAsistencia = "Activa las puertas asistidas en Asistencias",
        oaVelocidad = "OA por encima de 24 km/h: no se preparó la apertura",
        cierreSinAnuncio = "Cerraste sin dar el anuncio de partida (V)",
        traccionConPuertas = "Tracción con puertas abiertas",
        modoSinAutorizacion = "Cambio de modo sin autorización del PCC",
        pantografoEnMarcha = "Bajaste el pantógrafo en marcha",
        frenazo = "Frenazo",
        paradaError = "Parada a {metros} m del punto",
        rebasada = "Rebasaste {estacion}",
        componentesTurno = "Paradas {puntos} · Puertas {puntos} · Puntualidad {puntos} · Velocidad {puntos} · Modos {puntos} · Seguridad {puntos} · Suavidad {puntos}",
        finSinPago = "Turno terminado sin pago",
        ayudaPC = "W/S: manipulador (empuja dos veces para pasar a N o a FU) · Mantén Espacio: arillo · Q/E: lado · R: OA · F: V · G: FD · V: VG · H: bocina · P: pantógrafo · T: radio · K: llave C",
        ayudaCelular = "Mantén el dedo sobre la palanca (arillo) y deslízala por las muescas · Puertas, modo y radio a la derecha",
        ayudaMando = "Gatillos: manipulador · RB: arillo · Cruceta: puertas · A: V y FD · Y: VG · X: radio · B: bocina",
    },
    -- Radio con el PCC (Fase 09): fraseología del juego, no oficial (conduccion-y-capacitacion §5)
    radio = {
        rotulo = "Radio PCC (fraseología del juego, no oficial)",
        autorizacion = "PCC: Tren {tren}, autorizado en {modo} hasta {estacion}",
        noSalida = "PCC: Tren {tren}, no salida. Espere orden.",
        salidaAutorizada = "PCC: Tren {tren}, salida autorizada.",
        esperarSalida = "PCC: Tren {tren}, espere. No salida.",
        autorizacionVG = "PCC: Tren {tren}, autorizado VG.",
        marchaSeguridad = "PCC: A todos los trenes, marcha de seguridad. MAV a 35 km/h, 15 en curva.",
        finMarchaSeguridad = "PCC: A todos los trenes, termina la marcha de seguridad.",
        modoNegado = "PCC: Tren {tren}, {modo} no autorizado.",
        enterado = "PCC: Enterado, tren {tren}.",
        menuEnterado = "Enterado",
        menuSolicitarSalida = "Solicito salida",
        menuSolicitarCMC = "Solicito CMC",
        menuSolicitarPA = "Solicito PA",
        menuSolicitarMAV = "Solicito MAV",
        menuInforme = "Informo al PCC",
    },
}

-- Sustituye {clave} por valores con nombre o, si `valores` es una lista, en orden.
function Textos.f(plantilla: string, valores: { [any]: any }?): string
    if not valores then
        return plantilla
    end
    local v = valores :: { [any]: any }
    if #v > 0 then
        local i = 0
        return (
            string.gsub(plantilla, "{(%w+)}", function()
                i += 1
                local x = v[i]
                return if x ~= nil then tostring(x) else nil
            end)
        )
    end
    return (
        string.gsub(plantilla, "{(%w+)}", function(clave)
            local x = v[clave]
            return if x ~= nil then tostring(x) else nil
        end)
    )
end

-- Lista plana de todos los textos (para pruebas).
function Textos.todos(): { string }
    local lista = {}
    for _, grupo in Textos :: any do
        if type(grupo) == "table" then
            for _, texto in grupo do
                table.insert(lista, texto)
            end
        end
    end
    return lista
end

return Textos
