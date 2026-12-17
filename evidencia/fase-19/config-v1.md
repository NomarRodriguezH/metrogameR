# Config v1 de la rebanada (Fase 19, generado)

Generado por `tools/evidencia/anexos19.luau` desde `src/shared/Config.luau`. Es el `Config`
congelado como v1 de la rebanada: cada valor con su propósito y la nota que explica de dónde
salió o por qué cambió (ver también `docs/decisiones.md`).

Total: 207 variables en 18 grupos.

## Escala

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `MetrosPorStud` | 0.28 | m/stud | Escala de avatar para todo objeto jugable | Convención de Roblox; H-06 |
| `EscalasCandidatas` | [2] | F | Factores de compresión candidatos de la geografía | Decisión del dueño (Fase 03, 2026-12-15): F = 2; 1.5 y 2.5 descartadas (H-07: 3 y 4 inviables) |
| `EscalaCandidataActiva` | 2 | F | Factor de compresión activo (FactorCompresionCiudad) | H-07; decisión del dueño en la Fase 03 (2026-12-15) |
| `FactorExageracionAlturaEdificios` | 1.3 | × | Exageración de altura en la capa media | H-13 hipótesis A; bandas 2 y 3 comprimen altura (vista-ciudad §6.2) |
| `HipotesisCiudad` | A |  | Mapeo de la capa cercana: A (lateral real) o B (uniforme) | H-13; decisión del dueño en la Fase 03 (2026-12-15): A. La B queda en el menú de pruebas solo para comparar |
| `ExponenteFrenteCercano` | 0.5 |  | Frente de edificios cercanos escalado por F^-exponente | H-13: 1/√F |
| `LongitudAndenMetros` | 150 | m | Largo real del andén, a escala de avatar | datos/README; H-11 |
| `AnchoAndenMetros` | 4 | m | Ancho por defecto del andén (cada familia lo ajusta) | Fase 06 |
| `AlturaCubiertaMetros` | 4.5 | m | Altura libre de la cubierta por defecto | Fase 06 |
| `LongitudCarroMetros` | 16.4 | m | Largo de cada carro (si la ficha no lo trae) | FM-86: formación de 147.62 m / 9 carros (ficha); con 16.6 el tren no cabía en el andén |
| `CantidadCochesTren` | 9 | carros | Carros por tren en la rebanada | H-11: FE-07 y FM-86 de 9 carros; confirmado por el dueño en la Fase 03 |
| `HuecoMinimoEntreAndenesMetros` | 60 | m | Hueco mínimo entre extremos de andenes al comprimir | H-07, factibilidad |
| `DistanciaPortalLimiteMetros` | 400 | m reales | Vía más allá del último andén hasta el portal de retorno | H-16; se comprime con F |
| `PasoRemuestreoTrazaMetros` | 5 | m de juego | Paso del remuestreo de la traza suavizada | H-23 |
| `EntreejeViasMetros` | 3.6 | m | Separación entre ejes de vía (escala de avatar) | H-23 |
| `RadioMinimoCurvaMetros` | 60 | m de juego | Radio mínimo aceptable de curva en planta | H-23; la Fase 02 reporta los tramos que no cumplen |
| `PendienteMaximaJuego` | 0.105 |  | Pendiente máxima de rampa en juego (la altura no se comprime) | vista-ciudad §3: 1.5 × 7 % |
| `LongitudTransicionVerticalMetros` | 20 | m de juego | Suavizado de los extremos de cada rampa (curva vertical) | vista-ciudad §3 |

## Servicio

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `IntervaloTrenesPicoSegundos` | 120 | s | Intervalo entre trenes automáticos en hora pico | Fase 05 |
| `IntervaloTrenesValleSegundos` | 240 | s | Intervalo entre trenes automáticos en valle | Fase 05 |
| `VelocidadMaximaPorTipoKmh` | {"cubierta":70,"elevado":70,"superficie":70,"trinchera":60,"tunel":70} | km/h | Velocidad máxima por tipo de segmento (respaldo si la línea no tiene dato) | 70 km/h operativo de PA 135 (reporte de conducción) |
| `AceleracionTren` | 1 | m/s² | Respaldo si la ficha del tren no trae aceleración | FM-86: 1.0 (ficha) |
| `FrenadoServicio` | 1 | m/s² | Respaldo de frenado de servicio | FM-86: 1.0 (ficha) |
| `FrenadoEmergencia` | 1.27 | m/s² | Respaldo de frenado de emergencia | FM-86: 1.27 (ficha) |
| `TiempoPuertasAbiertasSegundos` | 20 | s | Espera mínima con puertas abiertas en estación | Fase 05 |
| `TiempoPuertasAbiertasMinSegundos` | 12 | s | Parada mínima para recuperar retrasos | Fase 05 |
| `TiempoAvisoCierreSegundos` | 3 | s | Aviso sonoro y visual antes del cierre | Sección 6.2 |
| `ToleranciaParadaJuegoM` | 2 | m | Ventana de parada correcta en modo juego | Fase 09 |
| `ToleranciaParadaCapacitacionM` | 1 | m | Ventana de parada correcta en modo capacitación | Fase 09B |
| `DistanciaSeguridadTrenesMetros` | 50 | m | Margen dentro del cantón | H-15 |
| `LongitudCantonMetros` | 400 | m reales | Largo de cantón (se comprime con F) | H-15 |
| `TiempoManiobraTerminalSegundos` | 60 | s | Cambio de sentido en Pantitlán | Sección 6.2 |
| `TasaSimulacionServidorHz` | 10 | Hz | Paso fijo de la simulación 1D de trenes | H-14 |
| `TiempoRecorridoFueraRebanadaSegundos` | 40 | s | Tiempo fuera de escena en el portal de retorno | H-16 |
| `ViaServicioPantitlanL9` | central |  | Vía que opera la rebanada en Pantitlán L9 | H-17, por confirmar |
| `TiempoGraciaDesconexionSegundos` | 0 | s | Espera antes del relevo a automático | H-21 |
| `TrenesMaximosPorLinea` | 6 | trenes | Tope de trenes simultáneos por línea en la rebanada | Fase 05 |
| `SuavizadoCorreccionSegundos` | 0.25 | s | Corrección suave del dibujo del tren en el cliente | Fase 04 |
| `TiempoValidacionBajadaSegundos` | 0.5 | s | Tiempo fuera del coche para contar una bajada | Fase 04 |
| `BytesMaxPorJugadorSegundo` | 2048 | B/s | Objetivo de tráfico de red de trenes por jugador | Fase 04 |
| `DuracionDiaJuegoSegundos` | 2400 | s | Un día de servicio en tiempo real | Fase 05: 40 min |
| `FranjasHorarias` | [{"desde":5,"nombre":"apertura"},{"desde":6.5,"nombre":"pico_manana"},{"desde":9.5,"nombre":"valle"},{"desde":17.5,"nombre":"pico_tarde"},{"desde":20.5,"nombre":"noche"},{"desde":24,"nombre":"cierre"}] | h | Franjas del día de juego | H-29 |
| `CierreNocturnoActivo` | false | bool | Si el servicio cierra de 24:00 a 05:00 | Fase 05: desactivado en la rebanada |
| `HoraInicioServidor` | 7 | h | Hora del juego al arrancar el servidor | Fase 05: arranca en hora pico de la mañana |
| `TiempoCalentamientoServicioSegundos` | 600 | s | Servicio simulado en vacío al arrancar el servidor, para que el primer jugador vea los trenes en marcha | Fase 05 §1.1 |
| `RetencionMaximaParadaSegundos` | 15 | s | Tiempo extra máximo que un tren adelantado espera en una parada intermedia | Fase 05 §3.2 (regularidad) |
| `AvisoTrenLlegandoSegundos` | 15 | s | Con menos de este tiempo la pantalla de andén muestra «Tren llegando» | Fase 05 §3.5 |

## Pasajero

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `TiempoLimiteMisionBaseSegundos` | 120 | s | Base de la hora límite de una misión | Sección 6.3 |
| `TiempoLimitePorEstacionSegundos` | 90 | s | Tiempo adicional por estación de la ruta | Sección 6.3 |
| `RecompensaBasePesos` | 20 | pesos | Pago base de la misión de ruta | Sección 6.3 |
| `RecompensaPorEstacionPesos` | 10 | pesos | Pago por estación recorrida | Sección 6.3 |
| `RecompensaTransbordoPesos` | 15 | pesos | Bono por transbordo bien hecho | H-30 |
| `BonoLlegadaTempranaPesos` | 10 | pesos | Bono por llegar antes de la hora límite | Sección 6.3 |
| `RecompensaMisionSecundariaPesos` | 25 | pesos | Pago de la misión de objeto perdido | Sección 6.3 |
| `RadioDeteccionLlegadaStuds` | 40 | studs | Zona del andén destino que completa la misión | Sección 6.3 |
| `CantidadMisionesOfrecidas` | 3 | misiones | Opciones de misión en el menú | Sección 6.3 |
| `RadioMarcadorObjetoStuds` | 30 | studs | Distancia a la que brilla el objeto perdido | Fase 07 |
| `MultiplicadorRecompensaHoraPico` | 1.25 | × | Multiplicador de recompensa en hora pico | Core §8; H-29 |
| `MultiplicadorRecompensaEvento` | 1.25 | × | Multiplicador durante un evento | H-29 |
| `MultiplicadorTiempoLimiteFranja` | {"pico_manana":1.15,"pico_tarde":1.15} | × | Multiplicador de la hora límite por franja (más tiempo en hora pico); las demás, 1 | Fase 07 §3.1; provisional hasta medir con NPC (Fase 08) |

## Conductor

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `PuntosParadaPrecisa` | 20 | puntos | Puntos por parada dentro de tolerancia | Sección 6.4 |
| `PuntosPuertasLadoCorrecto` | 10 | puntos | Puntos por abrir del lado del andén | Sección 6.4 |
| `PuntosPuntualidad` | 10 | puntos | Puntos por llegar dentro de la ventana | Sección 6.4 |
| `PuntosRespuestaEvento` | 15 | puntos | Puntos por responder bien a un evento | Sección 6.4 |
| `PenalizacionFrenazo` | 10 | puntos | Deducción por frenazo | Sección 6.4; H-31 |
| `PenalizacionPuertaLadoIncorrecto` | 10 | puntos | Deducción por puerta del lado contrario | Sección 6.4 |
| `PenalizacionSalidaConPuertasAbiertas` | 20 | puntos | Deducción por arrancar con puertas abiertas | Sección 6.4 |
| `UmbralFrenazo` | 1.2 | m/s² | Desaceleración que cuenta como frenazo | Fase 09: entre el frenado de servicio máximo (F6, 1.0) y el FU (1.27) del FM-86; con 1.6 ningún tren de la ficha llegaba |
| `VentanaPuntualidadSegundos` | 15 | s | Tolerancia contra el horario por estación | Sección 6.4 |
| `RecompensaTurnoBasePesos` | 30 | pesos | Pago base del turno | Sección 6.4 |
| `RecompensaPorPuntoCalificacionPesos` | 0.5 | pesos/punto | Pago por punto de calificación | Sección 6.4 |
| `TiempoHombreMuertoSegundos` | 3 | s | Tiempo entre soltar el arillo y el frenado de urgencia | Dato A (SIMCAB 2019) |
| `TopeCalificacionSinArillo` | 0.8 | × | Tope de calificación con el arillo desactivado | Fase 09 |
| `FrenazoAfectaJugadores` | true | bool | Si el frenazo hace tropezar a los jugadores | H-31 |
| `EnfriamientoFrenazoSegundos` | 8 | s | Tiempo mínimo entre tropiezos | H-31 |
| `DuracionTropiezoJugadorSegundos` | 1 | s | Duración del tropiezo del jugador | H-31 |
| `PuntuacionMinimaAprobado` | 0.85 | × | Umbral de aprobado en capacitación | Fase 09B |
| `PenalizacionEntradaZonaObjeto` | 15 | puntos | Deducción por entrar a la zona del objeto (emergencia automática) | Fase 10 §3.5 |
| `ToleranciaAperturaPuertasM` | 6 | m | Distancia máxima al punto de paro para que las puertas puedan abrir | Fase 09; fuera de ella el tren no está alineado con el andén |
| `PuntosVelocidadObjetivo` | 20 | puntos | Puntos por respetar la velocidad objetivo del VISUCAB | Fase 09 §3.10 |
| `PuntosModos` | 10 | puntos | Puntos por el uso correcto de los modos | Fase 09 §3.10 |
| `PuntosSuavidad` | 10 | puntos | Puntos por conducción suave (sin frenazos, patinajes ni FU) | Fase 09 §3.10 |
| `PenalizacionSobrevelocidad` | 5 | puntos | Deducción por cada pitido de sobrevelocidad | Fase 09 §3.10 |
| `PenalizacionFUConductor` | 20 | puntos | Deducción por FU debido al conductor | Fase 09 §3.10; código DAM «FU debido a los conductores» |
| `PenalizacionModoSinAutorizacion` | 10 | puntos | Deducción por cambiar la llave C sin autorización | Fase 09 §3.7 |
| `PenalizacionSecuenciaPuertas` | 5 | puntos | Deducción por romper la secuencia de puertas (OA rápido, FD sin V) | Fase 09 §3.8 |
| `PenalizacionPantografoEnMarcha` | 10 | puntos | Deducción por bajar el pantógrafo en marcha | Fase 09 §3.9 |
| `PenalizacionPatinaje` | 2 | puntos | Deducción por cada patinaje o deslizamiento | Fase 09 §3.3 |
| `AsistenciasPorDefecto` | {"arillo":true,"guiaParada":true,"puertas":true} |  | Asistencias del modo juego al empezar: puertas asistidas, arillo activo y guía de parada | Fase 09 §5; arillo activo por defecto (decisión del dueño, 2026-12-15) |
| `FrecuenciaEstadoConductorHz` | 10 | Hz | Envíos por segundo del estado de cabina al conductor | Fase 09 |

## NPC

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `DensidadNPCPorEstacion` | {"noche":4,"pico":70,"valle":15} | NPC | NPC esperando por estación y franja | Sección 6.5; Fase 08: con 30 el andén de 150 m no se veía lleno en pico. Medir en celular en la Fase 18 |
| `CapacidadTrenNPC` | 120 | NPC | Ocupación que cuenta como tren lleno (dibujable) | Sección 6.5; no es la capacidad real (1 530) |
| `TopeGlobalNPC` | 300 | NPC | Tope de NPC por servidor | H-29; Fase 08: acompaña a la densidad de pico. Medir en celular en la Fase 18 |
| `TopeNPCPorEstacion` | 90 | NPC | Tope de NPC por estación | H-29; Fase 08 |
| `VelocidadCaminataNPC` | 12 | studs/s | Velocidad de caminata de NPC | Sección 6.5 |
| `TiempoAbordajePorNPCSegundos` | 0.4 | s | Tiempo por NPC en cada puerta | Sección 6.5 |
| `RadioRenderNPCStuds` | 150 | studs | Radio de dibujo de NPC en el cliente | Fase 08 |
| `TiempoMaxBloqueoPuertaSegundos` | 4 | s | Máximo que un NPC puede bloquear una puerta | Fase 08 |
| `FactorVelocidadPasilloSaturado` | 0.6 | × | Velocidad del jugador en pasillo saturado | Fase 08 |

## Eventos

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `ProbabilidadEventoLluvia` | 0.0006 | por minuto de juego | Probabilidad de lluvia por minuto de juego y línea | H-32: por minuto de reloj de juego y por línea. Con el día de 40 min (36 min de juego por minuto real) da lluvia en ≈ 1 de cada 3 sesiones de 20 min (decisión del dueño, 2026-12-16); 0.02 la ponía en casi todas |
| `DuracionEventoLluviaSegundos` | 240 | s | Duración de la lluvia | Sección 6.5 |
| `FactorVelocidadInundacion` | 0.35 | × | Factor de velocidad en el segmento inundado | Sección 6.5 |
| `ProbabilidadObjetoEnVias` | 0.001 | por minuto de juego | Probabilidad de objeto en la vía | H-32: por minuto de juego y por línea; ≈ 1 de cada 2 sesiones de 20 min (0.03 lo ponía cada pocos minutos reales) |
| `TiempoRetiroObjetoSegundos` | 30 | s | Tiempo del personal para retirar el objeto | Sección 6.5 |
| `LongitudZonaObjetoStuds` | 40 | studs | Zona marcada alrededor del objeto | Fase 10 |
| `NivelAguaMaxStuds` | 1.2 | studs | Nivel máximo del agua en la vía | Fase 10 |
| `SegmentoInundableLA` | {"desdeM":575,"hastaM":735} | m de juego sobre la traza desde Pantitlán | Tramo de la Línea A donde sube el agua con lluvia | Fase 10, provisional: el punto descubierto más bajo del perfil (trinchera a -3 m a la salida del túnel de Pantitlán) y la superficie que le sigue |
| `DuracionAnuncioEventoSegundos` | 20 | s | Tiempo entre el anuncio de la lluvia y su inicio | Fase 10 |
| `DuracionTerminandoEventoSegundos` | 30 | s | Bajada del agua o regreso del trabajador antes del restablecimiento | Fase 10 |
| `SubidaAguaSegundos` | 60 | s | Tiempo en que el agua llega a su nivel máximo | Fase 10 |
| `VistaObjetoMetros` | 200 | m | Distancia a la que el conductor ve el objeto y el HUD lo avisa | Fase 10; la misma que en el escenario C8 |
| `PreajusteTormenta` | {"ambiente":"6a6f78","brillo":0.9,"bruma":2.5,"color":"8a9099","densidad":0.55,"nubes":0.85} |  | Atmósfera y luz durante la lluvia (se mezcla con la de la franja) | Fase 10 |
| `FactorTraficoLluvia` | 0.7 | × | Velocidad del tráfico de la calle con lluvia | Fase 10; vista-ciudad §4.1 |

## Ciudad

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `RadioCorredorCiudadCercanaMetros` | 300 | m reales | Alcance de la capa cercana | vista-ciudad §6.1 |
| `RadioCorredorCiudadMediaMetros` | 1500 | m reales | Alcance de la capa media | vista-ciudad §6.1 |
| `AlturaMinimaHorizonteMetros` | 35 | m | Altura mínima de edificio en el horizonte | vista-ciudad §6.2 |
| `TriangulosMaxMalla` | 20000 | triángulos | Límite de triángulos por malla importada | H-35 |
| `AreaHuellaGiganteM2` | 3000 | m² | Huella a partir de la cual un edificio se trata como gigante (se parte o se limita su altura) | Fase 11 §5; tools/ciudad/corredores.py AREA_GIGANTE |
| `AlturaNivelMetros` | 3 | m | Altura de un nivel para convertir building:levels en metros | Fase 11 §5; tools/ciudad/corredores.py ALTURA_NIVEL |
| `PresupuestoTriangulosPorBloque` | 60000 | triángulos | Límite que la generación verifica por bloque | Sección 6.6 |
| `PresupuestoInstanciasPorBloque` | 2000 | instancias | Límite de instancias por bloque | Sección 6.6 |
| `PresupuestoTexturasPorBloque` | 8 | texturas | Límite de texturas por bloque | Sección 6.6 |
| `DistanciaStreamingObjetivoStuds` | 1024 | studs | Radio de carga alrededor del jugador | Sección 6.6 |
| `CantidadTraficoVisible` | 60 | vehículos | Reserva de vehículos de fondo por cliente | vista-ciudad §4.1 |
| `RadioTraficoStuds` | 600 | studs | Radio donde existen vehículos | vista-ciudad §4.1 |
| `CantidadPersonasVisibles` | 120 | personas | Reserva de personas de calle por cliente | vista-ciudad §4.2 |
| `DistanciaImpostorPersonasStuds` | 150 | studs | Distancia a la que la persona pasa a silueta | vista-ciudad §4.2 |
| `CantidadArbolesPorBloque` | 80 | árboles | Detalle de identidad en la capa cercana | Sección 6.6 |
| `DensidadDetalleCercano` | 0.6 | × | Densidad de tinacos, antenas y puestos | Sección 6.6 |
| `CielosRespaldo` | {"atardecer":{"L4-02":"","L9-01":"","LA-03":""},"dia":{"L4-02":"","L9-01":"","LA-03":""},"noche":{"LA-03":""}} | prefijo de asset | Cielos de respaldo por familia y variante: id de la carpeta de imágenes subidas en Studio, en formato «Ft,Bk,Lf,Rt,Up,Dn» con seis rbxassetid separados por coma; vacío = sin cielo propio | Fase 12 §3.2 (vista-ciudad §6.3); las variantes salen de evidencia/fase-11/cielos.json (DatosCielos); las llena la sesión de Studio al subir build/ciudad/cielos-1024 |
| `OrientacionCieloGrados` | 0 | ° | Giro en Y del Sky (SkyboxOrientation) para que la cara «Ft» renderizada hacia el norte (−Z) quede al norte | Fase 12; se fija en Studio con el cubo de prueba rotulado (assets/ciudad/cielo-prueba) |
| `DuracionAireLimpioSegundos` | 900 | s reales | Tras la lluvia el aire queda limpio (menos bruma, volcanes visibles) y vuelve a lo normal con esta constante de tiempo | Fase 12 §3.6; vista-ciudad §6.2.4 |
| `ReduccionBrumaAireLimpio` | 0.55 | × | Fracción de densidad y bruma que se quita justo al terminar la lluvia | Fase 12 §3.6 |
| `IntensidadVentanasNoche` | 1.2 | EmissiveStrength | Brillo de las ventanas (máscara emisiva de SurfaceAppearance) de noche | Fase 12 §3.6; menos de 10 por el aviso del DevForum (4250112) |
| `HorizonteSLIM` | false | bool | Marca el modelo del horizonte con LevelOfDetail = SLIM además de Persistent | Fase 12 §3.2; SLIM sigue en beta de cliente (2026): se mide en la Fase 18 |
| `VelocidadesPorTipoVia` | {"living_street":15,"motorway":80,"motorway_link":50,"primary":60,"primary_link":40,"residential":30,"secondary":50,"secondary_link":35,"service":15,"tertiary":40,"tertiary_link":30,"trunk":70,"trunk_link":40,"unclassified":30} | km/h | Velocidad deseada del tráfico por tipo de vía (OSM highway) cuando el carril no trae la suya | Fase 12 §5; reglamento de tránsito de la CDMX: 50 km/h en vías primarias, 80 en acceso controlado |
| `CicloSemaforoSegundos` | 30 | s | Duración del verde de cada eje en un cruce; el ciclo completo es el doble | Fase 12 §5 |
| `DensidadTraficoPorFranja` | {"apertura":0.35,"cierre":0.15,"noche":0.4,"pico_manana":1,"pico_tarde":1,"valle":0.6} | × | Fracción de la reserva de tráfico activa por franja (hora pico más densa) | Fase 12 §3.3; criterio 2 |
| `DensidadPersonasPorFranja` | {"apertura":0.3,"cierre":0.1,"noche":0.35,"pico_manana":1,"pico_tarde":1,"valle":0.6} | × | Fracción de la reserva de personas de calle activa por franja | Fase 12 §3.4 |
| `RadioPersonasStuds` | 400 | studs | Radio alrededor de la cámara donde existen personas de calle | Fase 12 §3.4 |
| `DistanciaTraficoLejanoStuds` | 250 | studs | Más allá, vehículos y personas se mueven cada 3 cuadros en lugar de cada cuadro | Fase 12 §3.3 (BulkMoveTo por frecuencia) |
| `DistanciaSeguimientoMetros` | 6 | m | Hueco mínimo entre defensas en el modelo de seguimiento del tráfico (detenidos) | Fase 12 §3.3 |
| `TiempoSeguimientoSegundos` | 1.5 | s | Hueco de tiempo deseado detrás del vehículo de adelante | Fase 12 §3.3 (modelo tipo IDM simplificado) |
| `DesaceleracionTraficoMS2` | 3 | m/s² | Aceleración y frenado cómodos del tráfico | Fase 12 §3.3 |
| `SeparacionVehiculosMetros` | 14 | m | Separación media entre vehículos del mismo carril | vista-ciudad §4.1, versión mínima de la Fase 03 |
| `AnchoCarrilMetros` | 3.2 | m | Ancho de carril de las avenidas | vista-ciudad §4.1 |
| `RefrescoTraficoSegundos` | 0.25 | s | Cada cuánto el cliente reasigna la reserva de vehículos | vista-ciudad §4.1 |
| `PreajustesAtmosfera` | {"apertura":{"ambiente":"#6E6A74","brillo":1.6,"bruma":2.2,"color":"#C9A98B","densidad":0.38},"cierre":{"ambiente":"#2C3040","brillo":0.4,"bruma":3,"color":"#2A2F3D","densidad":0.42},"noche":{"ambiente":"#3A3E4E","brillo":0.6,"bruma":2.8,"color":"#3B4256","densidad":0.4},"pico_manana":{"ambiente":"#87858A","brillo":2.4,"bruma":1.8,"color":"#C8C2B6","densidad":0.34},"pico_tarde":{"ambiente":"#7E7069","brillo":2.2,"bruma":2.4,"color":"#D2A47C","densidad":0.36},"valle":{"ambiente":"#8F949A","brillo":3,"bruma":1.4,"color":"#C7CDD3","densidad":0.3}} |  | Atmósfera por franja: nubosidad urbana y bruma (Lighting y Atmosphere) | Fase 05 §3.4; valores de partida para ajustar en Studio |

## Tren

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `AnchoCarroMetros` | 2.9 | m | Ancho de caja del carro (escala de avatar) | H-13; FM-86 de Línea A, provisional hasta la ficha completa |
| `AltoCarroMetros` | 3.6 | m | Altura de la caja sobre el riel | Fase 03, caja gris; provisional |
| `AlturaPisoCarroMetros` | 1.1 | m | Altura del piso del carro y del andén sobre el riel | Fase 03; andén a nivel del piso |
| `SeparacionCarrosMetros` | 0.1 | m | Hueco entre carros acoplados | Fase 04: 9 × 16.4 + 8 × 0.1 = 148.4 m, cabe en el andén de 150 m |
| `VelocidadMaximaCruceKmh` | 30 | km/h | Velocidad máxima en cambios de vía y aproximación a terminal | Fase 03; prototipo, la Fase 04 usa el sistema de control |
| `TiempoAperturaPuertasSegundos` | 2 | s | Duración de la animación de apertura de puertas | Fase 04 |
| `TiempoCierrePuertasSegundos` | 2.5 | s | Duración del cierre de puertas tras el aviso | Fase 04 |
| `CoeficienteAdherenciaFerrea` | 0.2 |  | Adherencia rueda de acero contra riel, seco | Fase 04; conduccion-y-capacitacion §2.3, provisional |
| `CoeficienteAdherenciaNeumatica` | 0.5 |  | Adherencia neumático contra pista, seco | Fase 04; conduccion-y-capacitacion §2.3, provisional |
| `FactorAdherenciaLluvia` | 0.6 | × | Reducción de adherencia en tramo descubierto con lluvia | Fase 04; se activa con el evento de la Fase 10 |
| `ResistenciaAvanceBase` | 0.01 | m/s² | Resistencia al avance a velocidad baja | Fase 04, provisional |
| `ResistenciaAvanceCuadratica` | 0.00003 | m/s² por (m/s)² | Término aerodinámico de la resistencia al avance | Fase 04, provisional |
| `VelocidadNeutralizacionFrenoElectricoKmh` | 6 | km/h | Por debajo, el freno eléctrico se neutraliza y entra el neumático | conduccion-y-capacitacion §2.4 |
| `ConstanteTiempoFrenoNeumaticoSegundos` | 0.5 | s | Retardo del freno neumático al conjugarse con el eléctrico | Fase 04, provisional |
| `ZonaPuertaMetros` | 3 | m | Ancho de la franja de andén frente a una puerta que cuenta como zona de abordaje | Fase 04 §3.9 |
| `TrenesIniciales` | {"9":1,"A":3} | trenes | Trenes que crea el servicio al arrancar, por línea | Fase 04; el servicio con horario es de la Fase 05 |
| `MasaPasajeroKg` | 70 | kg | Masa media por pasajero para la masa del tren con carga | Fase 09 §3.3 |
| `UmbralPatinajeFactor` | {"mojado":0.8,"seco":1} | × | Fracción del límite de adherencia a la que la rueda empieza a patinar o deslizar, seco y mojado | Fase 09 §5 (tabla); mojado: con T5 a 3/4 de carga el FM-86 patina, con T4 no |
| `FactorAdherenciaDeslizando` | 0.8 | × | Esfuerzo útil mientras la rueda patina o desliza, sobre el umbral | Fase 09, provisional |

## Estaciones

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `HolguraAndenMetros` | 0.08 | m | Hueco entre el costado del carro y el borde del andén | Fase 03 |
| `PendienteEscalera` | 0.6 |  | Pendiente (alto/largo) de las escaleras en caja | Fase 03; ~31° |
| `AnchoPasilloMetros` | 4 | m | Ancho libre de los pasillos de transbordo | Fase 03 |
| `VelocidadEscaleraElectricaStuds` | 2 | studs/s | Velocidad con que la escalera eléctrica mueve al jugador (0.56 m/s, de las comunes en el Metro) | Fase 14 §5; antes fijo en 0.75 m/s en Modulos |

## Traza

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `LongitudTransicionEntreejeMetros` | 50 | m de juego | Largo en que las vías se abren para un andén isla o una terminal de tres vías | Fase 03; geometría en caja |
| `SeparacionPostesCatenariaMetros` | 45 | m de juego | Separación de los postes de catenaria en la Línea A | Fase 03 §3.1; real ~50–60 m, a escala de avatar |
| `SeparacionDurmientesMetros` | 0.9 | m | Separación de durmientes en barras (solo en andenes) | Fase 03; fuera de andenes la losa va lisa hasta tener textura |
| `AlturaTunelSobreRielMetros` | 5.5 | m | Altura libre del túnel en caja | Fase 03; gálibo con catenaria |
| `SeparacionColumnasViaductoMetros` | 30 | m de juego | Separación de columnas del viaducto | Fase 03 |

## Jugador

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `VelocidadCaminataAvatar` | 16 | studs/s | Velocidad de caminata del avatar para medir transbordos | WalkSpeed por defecto de Roblox |
| `VelocidadCorrerAvatar` | 24 | studs/s | Velocidad al correr con Shift o el botón de correr | Requerimientos §10.7 |

## Audio

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `VolumenesPorGrupo` | {"ambiente":0.55,"efectos":0.8,"tren":0.8,"voz":1} | × | Volumen de cada grupo de sonido (SoundGroup) | Fase 16 §3.5 |
| `MaxSonidosSimultaneos` | 24 | sonidos | Tope de sonidos sonando a la vez en el cliente (celular); al llegar se cortan los de menor prioridad | Fase 16 §3.5 |
| `DuckingAmbienteVoz` | 0.35 | × | Factor del volumen del ambiente mientras habla la voz | Fase 16 §3.5 |
| `VozAnuncios` | {"modo":"motor","velocidad":0.95,"voz":"102"} |  | Voz de los anuncios: «motor» = AudioTextToSpeech de Roblox (VoiceId); «archivos» = frases generadas fuera (Audio/Ids) | Fase 16 §3.1 (H-37); 102 = voz femenina en español según el tutorial de Roblox, por confirmar en Studio; decisión del dueño (§9) |
| `DuckingTrenVoz` | 0.6 | × | Factor del volumen del tren mientras habla la voz | Fase 16 |
| `FundidoAudioSegundos` | 2 | s | Duración del fundido al cambiar de ambiente, lluvia o capa de rodadura | Fase 16 |
| `RadioZonaAudioStuds` | 60 | studs | Radio en que el cliente busca andén o vestíbulo para decidir el ambiente de estación | Fase 16 |
| `DistanciaAudioTrenStuds` | 300 | studs | Distancia máxima al tren más cercano para oír su rodadura, frenado y puertas desde fuera | Fase 16 |
| `VelocidadAvisoLlegadaKmh` | 30 | km/h | Por debajo de esta velocidad, al frenar, suena el rechinido y «Tren llegando» | Fase 16 |
| `EsperaAvisoLlegadaSegundos` | 30 | s | Mínimo entre dos «Tren llegando» en el andén | Fase 16 |
| `RetrasoCierrePuertasSegundos` | 1.2 | s | Tiempo entre el aviso de cierre y el sonido de las puertas al cerrar | Fase 16 |

## Pruebas

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `GenerarEscena15` | true | bool | Genera el corredor B en Ecatepec (Fase 15), sin juego, para recorrerlo con cámara libre | Fase 15; se llega con el menú de pruebas |
| `GenerarEscena14` | true | bool | Genera la escena de Auditorio Línea 7 (Fase 14) en su lugar del mapa, con el tren de paso | Fase 14; se llega con el menú de pruebas |
| `GenerarEscena13` | true | bool | Genera la escena de Jamaica Línea 4 (Fase 13) en su lugar del mapa, con el tren de paso | Fase 13; se llega con el menú de pruebas |
| `GenerarEscena03` | true | bool | Genera la escena de la Fase 03 (vía, andenes, pasillo, ciudad) y el tren simple | Fase 03 |
| `AceleracionesReloj` | [1,10,60] | × | Factores del botón «Acelerar reloj» del menú de pruebas | Fase 05 §7 |
| `GenerarEscenaPrueba` | false | bool | Genera la escena de la Fase 00 al arrancar | Sustituida por los marcadores de la Fase 02 |
| `GenerarMarcadores` | false | bool | Genera la escena de marcadores de traza y estaciones | Fase 02; desde la Fase 03 la sustituye la escena en gris |
| `AdministradoresPrueba` | {} | UserIds | Jugadores con acceso al menú de pruebas fuera de Studio | Fase 02 y 17; en Studio siempre hay acceso. Lista corta de UserIds (no es secreta); el servidor la revisa en cada acción |

## Red

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `CorreccionMaximaPorCuadroStuds` | 1.5 | studs | Corrección máxima del dibujo del tren por cuadro | Fase 04 §3.6 |
| `DistanciaSaltoDibujoStuds` | 60 | studs | Error a partir del cual el dibujo salta al estado del servidor | Fase 04 §3.6 |
| `PeriodoEstadoCompletoSegundos` | 1 | s | Cada cuánto va completo el estado de cabina; entre medio solo las diferencias (EstadoDelta) | Fase 18 §3.6: de ~6.9 a ~1.5 KB/s por conductor (medido en tools/rendimiento/carga) |

## HUD

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `VersionJuego` | 0.17.0 |  | Versión que muestran los créditos (fase de la rebanada) | Fase 17 |
| `TamanoToqueMinimo` | 44 | pt | Alto y ancho mínimo de todo botón (guía de Apple y Android, fase-17 §3.1) | Fase 17 |
| `DuracionAvisoSegundos` | 6 | s | Tiempo en pantalla de un aviso del HUD | Fase 17 |
| `MaxAvisosVisibles` | 3 |  | Avisos a la vez; el más viejo se va al llegar uno nuevo | Fase 17 |

## Rendimiento

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `LucesConSombraCadaN` | 2 | luminarias | En andenes con luces puntuales con sombra (Auditorio), solo una de cada N proyecta sombra | Fase 18 §3.6: Auditorio pasa de 24 a 12 luces con sombra; 1 = todas |

## Guardado

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `ReintentosGuardado` | 3 | intentos | Intentos extra al abrir o cerrar la sesión de guardado si el almacén falla (espera 1, 2, 4… s) | Fase 18 §3.7; ProfileStore además reintenta por dentro |

## Capacitacion

| Variable | Valor | Unidad | Propósito | Nota |
|---|---|---|---|---|
| `InstructoresCapacitacion` | {} | UserId | Jugadores que pueden abrir el panel de instructor en un servidor privado | Fase 09B; en Studio, cualquiera. Lista vacía: nadie fuera de Studio |
