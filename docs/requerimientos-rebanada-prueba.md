# Metro CDMX: Hora Pico — Requerimientos de la rebanada de prueba

Documento de implementación para la primera rebanada jugable. La rebanada prueba el sistema completo en pequeño: datos reales, traza fiel en proporción, estaciones por familia constructiva, ciudad exterior visible, tren automático y conducido, pasajero con misiones, conductor con turno, eventos, NPC y rendimiento en celular.

> **Nota de revisión (2026-12-14):** `resolucion-huecos.md` corrige y completa este documento y manda sobre él. El orden de fases de la sección 14 lo reemplaza `plan-de-fases.md`. Todo lo relativo a conducción (secciones 6.4, 10.4, 10.7 y 11.3) lo amplía y reemplaza `conduccion-y-capacitacion.md` (2026-12-15).

## 1. Objetivo y preguntas que responde la rebanada

La rebanada existe para responder, con evidencia jugable y medible, estas preguntas antes de generar la red completa:

1. **Escala:** ¿qué factor único de compresión uniforme conserva las proporciones reales y produce un viaje entre estaciones divertido, una vista exterior creíble y rendimiento estable en celular?
2. **Fidelidad de red:** ¿la traza generada desde coordenadas y distancias reales se siente como el tramo real Pantitlán – Agrícola Oriental – Canal de San Juan, con su salida de túnel, su recorrido de superficie y su correspondencia?
3. **Fidelidad de estación:** ¿el sistema familia constructiva + ADN produce estaciones reconocibles y distintas entre sí sin modelar cada estación como proyecto único?
4. **Ciudad exterior:** ¿qué fuente abierta de edificios —OpenStreetMap, Microsoft o el método INEGI— da la ciudad más fiel por zona en el corredor visible, con el menor costo de rendimiento?
5. **Loop de juego:** ¿pasajero con misión y conductor con turno se entienden sin tutorial largo, se completan en una sesión corta y dan ganas de repetir con otro rol u otra misión?
6. **Red viva:** ¿el servicio automático mantiene el mundo funcionando con un solo jugador, y el relevo entre tren automático y conductor ocurre sin romper el servicio?
7. **Rendimiento:** ¿la rebanada corre en celular de gama media y baja y en servidor con varios jugadores dentro de presupuestos medibles de instancias, triángulos, texturas y memoria?

Cada fase de la sección 14 entrega evidencia para una o más de estas preguntas. La rebanada se considera exitosa cuando las siete tienen respuesta registrada con mediciones, capturas comparativas y una lista de decisiones devueltas según la sección 16.

## 2. Alcance exacto

### 2.1 Tramo jugable continuo

- **Línea A:** Pantitlán (`LA-01`) – Agrícola Oriental (`LA-02`) – Canal de San Juan (`LA-03`), en ambos sentidos, con doble vía, catenaria y pantógrafo.
- **Correspondencia de Pantitlán hacia Línea 9:** andén de Pantitlán Línea 9 (`L9-01`) conectado por pasillo de transbordo caminable desde el andén de Línea A, con señalización de ambas líneas y tren automático de Línea 9 que llega, abre puertas, cierra y sale hacia un portal de desarrollo en dirección a Puebla. La estación Puebla queda fuera del alcance; el portal marca el límite de la rebanada.
- **Límites del tramo:** más allá de Canal de San Juan la vía continúa hasta un portal de desarrollo en dirección a Tepalcates. Los trenes automáticos entran y salen por ese portal; el jugador pasajero termina su viaje en Canal de San Juan y el turno de conductor termina en Canal de San Juan o en Pantitlán según el sentido. El portal se presenta como continuación del servicio, con señalización de destino real de la línea.
- **Pantitlán como terminal de Línea A:** maniobra de cambio de sentido en la terminal, con vía de llegada, vía de salida y anuncio de destino correcto en cada sentido.

La elección de Línea 9 para la correspondencia se justifica con datos de la base: el punto de andén de Línea 9 (`L9-01`, x_m 6296.4, y_m −1907.1) es el más cercano al punto de Línea A (`LA-01`, x_m 6326.1, y_m −1913.0), a unos 30 m en el plano local, y contrasta una estación subterránea de Línea A con una elevada de Línea 9, probando el transbordo vertical dentro del mismo nodo. Pantitlán conecta en la red real con las líneas 1, 5, 9 y A; en la rebanada se construyen los andenes de A y 9, y la señalización del pasillo indica también las líneas 1 y 5 con sus accesos cerrados y marcados como fuera de la rebanada.

### 2.2 Estaciones arquetipo de familia constructiva

Estas dos estaciones son pruebas de familia constructiva. Se alcanzan por teletransporte de desarrollo desde un menú interno de pruebas, claramente separado del juego normal. Forman parte de la evaluación visual y de rendimiento; el tramo jugable continuo es el de la sección 2.1.

- **Línea 7, Auditorio (`L7-08`):** estación subterránea de túnel profundo, sin correspondencia, entre Polanco y Constituyentes. Se elige porque representa la familia profunda de la Línea 7 en su forma pura —caverna, acceso largo con escaleras y escaleras eléctricas, vestíbulo profundo— y porque es una estación insignia reconocible, lo que permite juzgar si la familia más el ADN alcanzan reconocimiento. Incluye andén, vías con tren automático de paso que para y abre puertas, vestíbulo, torniquetes y acceso cerrado a calle.
- **Línea 4, Jamaica (`L4-02`):** estación elevada, con correspondencia real con Línea 9. Se elige porque representa la familia elevada prefabricada de la Línea 4 y porque su entorno de mercado prueba la ciudad exterior cercana con identidad propia. Incluye andén elevado, viaducto con tren automático que para y abre puertas, vestíbulo bajo el viaducto, torniquetes, acceso cerrado a calle y señalización de correspondencia con Línea 9 con el pasillo cerrado y marcado como fuera de la rebanada.

### 2.3 Prueba de generación de ciudad densa, Línea B en Ecatepec

- Corredor **Múzquiz (`LB-17`) – Ecatepec (`LB-18`) – Olímpica (`LB-19`)**, generado solo como prueba de ciudad exterior densa de periferia: traza de superficie, vía y estaciones en versión de volumen simple, y ciudad por capas alrededor.
- Esta pieza es una fase separada de generación sin gameplay: sin misiones, sin turno de conductor y sin NPC. Se visita con cámara libre de desarrollo para comparar fuentes de edificios y medir rendimiento.
- Los tres registros están en municipio de Ecatepec según la base de datos, con distancias reales de tramo de 1641.4 m y 748.7 m sobre traza.

### 2.4 Dentro y fuera de la rebanada

Dentro:

- Spawn, menú de rol, rol pasajero y rol conductor.
- Misión de ruta de pasajero y una misión secundaria simple.
- Turno de conductor completo en el tramo de Línea A.
- Trenes automáticos en Línea A y en el andén de Línea 9; tren de paso en las estaciones arquetipo.
- NPC pasajeros que esperan, abordan, viajan y bajan.
- Eventos: lluvia con inundación y servicio lento en el tramo Pantitlán – Agrícola Oriental, y objeto en vías.
- Ciudad exterior visible y reconocible en el corredor de superficie y elevado, con salidas a la calle cerradas.
- Guardado mínimo de progreso de la rebanada: pesos, misiones completadas, mejor calificación de turno y estaciones visitadas.
- Menú interno de pruebas con teletransporte a las estaciones arquetipo y al corredor de Línea B, activación manual de eventos y cambio de escala candidata.

Fuera:

- El resto de estaciones y líneas de la red, incluidos los andenes de Líneas 1 y 5 en Pantitlán y la estación Puebla de Línea 9.
- Jugar fuera del sistema del Metro: calles, edificios y espacios exteriores son escenario visible; los accesos a calle permanecen cerrados con señalización.
- Economía completa, tienda, cosméticos comprables, niveles de conductor por línea y álbum completo de 195 estaciones. La rebanada registra pesos y estaciones visitadas como base de esos sistemas.
- Otros transportes de la ciudad y eventos de temporada.

## 3. Datos reales de la rebanada

Todos los valores de esta sección salen de la base de datos del proyecto. La implementación consume la base de datos como fuente; esta tabla es la referencia de control para verificar que el consumo es correcto.

### 3.1 Estaciones

| id | Línea | Orden | Nombre | Tipo | Construcción fuente | Lat | Lon | x_m | y_m | Alcaldía / municipio | Terminal | Correspondencia |
|---|---|---:|---|---|---|---:|---:|---:|---:|---|---|---|
| LA-01 | A | 1 | Pantitlán | subterránea | Subterránea | 19.4152975 | −99.0719229 | 6326.1 | −1913.0 | Iztacalco | sí | 1, 5, 9 |
| LA-02 | A | 2 | Agrícola Oriental | superficie | Superficie | 19.4046189 | −99.0695665 | 6573.2 | −3100.5 | Iztacalco | no | — |
| LA-03 | A | 3 | Canal de San Juan | superficie | Superficie | 19.3987629 | −99.0594228 | 7636.8 | −3751.6 | Iztacalco | no | — |
| L9-01 | 9 | 1 | Pantitlán | elevada | Elevado | 19.4153512 | −99.0722053 | 6296.4 | −1907.1 | Venustiano Carranza / Iztacalco | sí | 1, 5, A |
| L7-08 | 7 | 8 | Auditorio | subterránea | Túnel Profundo | 19.4257638 | −99.1920289 | −6268.3 | −749.2 | Miguel Hidalgo | no | — |
| L4-02 | 4 | 2 | Jamaica | elevada | Elevada | 19.4109151 | −99.1217436 | 1101.8 | −2400.4 | Venustiano Carranza | no | 9 |
| LB-17 | B | 17 | Múzquiz | superficie | Superficie | 19.5014903 | −99.0420672 | 9456.7 | 7671.2 | Estado de México - Ecatepec | no | — |
| LB-18 | B | 18 | Ecatepec | superficie | Superficie | 19.5151251 | −99.0360693 | 10085.7 | 9187.3 | Estado de México - Ecatepec | no | — |
| LB-19 | B | 19 | Olímpica | superficie | Superficie | 19.5213449 | −99.0333425 | 10371.6 | 9878.9 | Estado de México - Ecatepec | no | — |

Coordenadas x_m/y_m: plano local en metros con origen en Zócalo/Tenochtitlan, x al oriente y y al norte, según la fórmula documentada en el README de la base de datos.

### 3.2 Tramos

| id_tramo | Desde | Hasta | Distancia sobre traza (m) | Interestación oficial STC (m) | Distancia acumulada en línea (m) |
|---|---|---|---:|---:|---:|
| LA-01-02 | Pantitlán | Agrícola Oriental | 1556.4 | 1409 | 1556.4 |
| LA-02-03 | Agrícola Oriental | Canal de San Juan | 1247.2 | 1093 | 2803.6 |
| LB-17-18 | Múzquiz | Ecatepec | 1641.4 | 1485 | 17964.1 |
| LB-18-19 | Ecatepec | Olímpica | 748.7 | 596 | 18712.8 |

La distancia de juego es `distancia_traza_m`, medida centro a centro siguiendo la traza. La interestación oficial más la longitud de estación aproxima ese mismo valor; la diferencia de cada tramo está registrada en `tramos.csv`.

### 3.3 Líneas involucradas

| Línea | Color | Hex | Terminales | Estaciones | Longitud en servicio oficial (km) | Rodadura | Tren de referencia |
|---|---|---|---|---:|---:|---|---|
| A | Morada | #981D97 | Pantitlán – La Paz | 10 | 14.893 | férrea | FM-86 / FE-07 |
| 9 | Café | #512F2E | Pantitlán – Tacubaya | 12 | 13.033 | neumática | NM-79 / NC-82 / NM-83 |
| 7 | Naranja | #E87722 | El Rosario – Barranca del Muerto | 14 | 17.011 | neumática | NM-73BR / NM-79 / NM-83 / NM-02 |
| 4 | Cian | #6BBBAE | Santa Anita – Martín Carrera | 10 | 9.363 | neumática | NM-73AR / NM-73BR |
| B | Verde y gris | #B1B3B3 | Buenavista – Ciudad Azteca | 21 | 20.278 | neumática | MP-68R93 / MP-68R96B |

### 3.4 Estado del ADN y del tipo de andén

El ADN visual de las seis estaciones con interior de la rebanada (LA-01, LA-02, LA-03, L9-01, L7-08, L4-02) está llenado en la base de datos y documentado estación por estación en `adn-rebanada.md`, con paleta, materiales, cubierta, arte, referencias con licencia y nivel de confianza. Cuatro registros están en estado `completo_rebanada` (LA-02, LA-03, L9-01, L7-08) y dos en `parcial_rebanada` (LA-01 y L4-02), con los campos provisionales marcados en la propia ficha. Los tres registros del corredor B (LB-17, LB-18, LB-19) están en `pendiente` con los campos de ADN en null, porque ese corredor solo prueba generación de ciudad. La implementación aplica esta regla:

- Cada estación con interior se genera con los valores de ADN de su registro y de su ficha en `adn-rebanada.md`. Esos valores mandan sobre los valores por defecto de la familia constructiva.
- Cada campo marcado como provisional en la ficha, y cada valor en null del corredor B, se resuelve con el valor por defecto de la familia constructiva de la línea, marcado en código y en escena como **provisional**.
- Cada provisional se registra en una lista de pendientes visuales con estación, campo, valor usado y qué referencia fotográfica lo debe confirmar.
- La señalización usa nombre real de estación, color real de línea y textos de dirección reales. La iconografía de estación se recrea como forma simple a partir de la descripción de la ficha de ADN, sin copiar la imagen original.
- Paneles de arte, murales y vitrales se recrean como paneles simplificados con los colores y motivos descritos en la ficha de ADN; los marcados como provisionales llevan rótulo interno de pendiente.

## 4. Datos de entrada y consumo de la base de datos

Archivos de entrada, en la carpeta de datos del proyecto:

- `estaciones.csv` / `estaciones.json`: 195 registros estación-línea. La rebanada consume los ids `LA-01`, `LA-02`, `LA-03`, `L9-01`, `L7-08`, `L4-02`, `LB-17`, `LB-18` y `LB-19`, y conserva el archivo completo como referencia de red.
- `lineas.csv` / `lineas.json`: color, hex, terminales, sentido del orden en datos, longitudes oficiales, rodadura y tren de referencia por línea.
- `tramos.csv`: distancia sobre traza, distancia geodésica, interestación oficial y acumulada por tramo.
- `correspondencias.csv`: estaciones físicas de transbordo y separación entre puntos de andén por línea. Pantitlán: líneas 1, 5, 9 y A, ids `L1-01`, `L5-13`, `L9-01`, `LA-01`, separación máxima entre puntos de 316.7 m.
- `README.md` y `reporte-validacion.md`: diccionario de campos, fuentes, licencias, método y limitaciones.
- `adn-rebanada.md` (en la carpeta del proyecto, junto a este documento): ficha visual de las seis estaciones con interior, con paleta, materiales, cubierta, arte, referencias con licencia, confianza y campos provisionales marcados.
- `crudos/sgirpc_metro_lineas.geojson`: polilíneas de traza por línea para la forma fina del recorrido.
- `crudos/sgirpc_metro_estaciones.geojson`: puntos de estación de la capa oficial.

Reglas de consumo:

1. Un script de importación convierte los archivos de datos a un módulo de datos del juego generado automáticamente. El módulo generado lleva encabezado de archivo generado y la fecha y versión de los datos de origen.
2. Ningún valor de red se escribe a mano en código de juego: nombres, orden, coordenadas, distancias, colores, tipos y correspondencias salen del módulo generado.
3. La importación valida al generar: ids presentes, órdenes consecutivos en el tramo, distancias positivas, coordenadas dentro del área metropolitana y correspondencia simétrica en Pantitlán. Una validación fallida detiene la generación con mensaje que nombra el registro y el campo.
4. Los campos en null llegan al juego como ausencia explícita; el sistema de estaciones aplica el provisional de familia y lo registra según la sección 3.4.
5. El sentido de viaje se deriva del orden de datos y de las terminales: en Línea A el orden crece de Pantitlán hacia La Paz; el sentido contrario se nombra por su terminal destino, Pantitlán.

## 5. Arquitectura técnica en Roblox

### 5.1 Módulos propuestos

Estructura en Luau con módulos de responsabilidad única. Los nombres son la propuesta de partida; la implementación conserva la separación de responsabilidades aunque ajuste nombres.

- `Config`: único módulo con todas las variables de ajuste de la sección 6. Ningún otro módulo contiene números de ajuste sueltos.
- `DatosRed` (generado): estaciones, líneas, tramos y correspondencias importados de la base de datos.
- `Escala`: conversión de metros reales a studs con el factor único de compresión, conversión de x_m/y_m a posición en el mundo y factor de exageración de altura de edificios.
- `Traza`: construcción de la polilínea de cada tramo, suavizado de curvas, cálculo de rumbo y de posición sobre la vía por distancia acumulada.
- `GeneradorVia`: riel fijo, doble vía, túnel, tramo de superficie, viaducto elevado, catenaria, señales, topes de terminal y portales de límite.
- `GeneradorEstacion`: módulos de estación por familia constructiva con parámetros de ADN o provisionales registrados.
- `GeneradorCiudad`: capas de ciudad exterior por bloque, desde las mallas fusionadas generadas fuera de Studio y desde reglas de detalle cercano.
- `Tren`: estado del tren, movimiento sobre la traza, puertas, anuncios, ocupación y pasajeros a bordo.
- `ServicioAutomatico`: horarios, intervalos, entrada y salida por portales, maniobra en terminal y relevo con conductor jugador.
- `Conductor`: toma de turno, controles, calificación y entrega del tren.
- `Pasajero`: misiones de ruta y secundarias, detección de abordaje, viaje y llegada.
- `NPC`: aparición, espera en andén, abordaje, viaje, bajada y salida del sistema.
- `Eventos`: lluvia e inundación, objeto en vías, anuncios de evento y efectos sobre servicio y misiones.
- `HUD`: interfaz de pasajero, de conductor, de misión, de evento y menú de rol y de pruebas.
- `Audio`: anuncios por voz sintetizada o grabación propia, puertas, frenado, lluvia y ambiente por zona.
- `Guardado`: pesos, misiones completadas, mejor calificación y estaciones visitadas por jugador.
- `Pruebas`: menú interno de desarrollo, teletransportes, activación de eventos, cambio de escala y registro de mediciones.

### 5.2 Generación por scripts

- La vía, las estaciones y la señalización se generan en Studio por scripts desde `DatosRed` y `Config`. Regenerar con otra escala candidata o con datos corregidos produce la escena completa sin edición manual.
- La ciudad exterior se genera fuera de Studio con scripts en Python y Blender sin interfaz: huellas de edificios extruidas, fusión de mallas por bloque y material, capas por distancia y exportación de mallas optimizadas para importar a Studio.
- Cada bloque de ciudad y cada tramo de vía llevan nombre con su id de tramo o de estación, para que las mediciones de rendimiento y las correcciones visuales apunten a una pieza concreta.
- El código de generación y el código de juego viven separados: el juego consume la escena generada y los datos; la regeneración es una operación de desarrollo.

### 5.3 Riel fijo y movimiento del tren

- Cada tren se mueve sobre la polilínea de su vía. Su estado es distancia acumulada sobre la traza, velocidad, sentido, puertas y ocupación.
- La posición y orientación de cada coche se calculan desde la traza en el servidor y se replican a los clientes. Los coches siguen la curva de la vía uno tras otro con la separación de su longitud.
- El tren automático y el tren conducido comparten el mismo modelo de movimiento: aceleración, frenado, velocidad máxima por tramo, parada alineada en estación y apertura de puertas del lado del andén.
- La colisión entre trenes se resuelve por bloques de vía: un tren mantiene distancia de seguridad con el tren de adelante en su misma vía y sentido, con frenado automático al acercarse.
- El jugador dentro del tren viaja como pasajero del coche: su posición se ancla al coche mientras el tren se mueve y se libera al bajar. Caminar dentro del tren en movimiento funciona con el anclaje activo y sin atravesar puertas cerradas.

### 5.4 Servidor, clientes y guardado

- El servidor es la autoridad de trenes, puertas, misiones, calificación, eventos, NPC y pesos. El cliente envía intenciones: abordar, bajar, acelerar, frenar, abrir y cerrar puertas, aceptar misión.
- El HUD lee estado replicado; ningún resultado de misión o de turno se calcula en el cliente.
- Guardado mínimo por jugador: pesos, misiones de ruta completadas, misiones secundarias completadas, mejor calificación de turno, estaciones visitadas y rol usado por última vez. El guardado ocurre al completar misión o turno y al salir el jugador.
- Un jugador que entra a un servidor en curso recibe el estado actual del servicio: trenes en circulación, evento activo y hora del juego.

### 5.5 Streaming y bloques

- `StreamingEnabled` activo desde el inicio, con la escena dividida en bloques por tramo entre estaciones y por estación.
- Cada bloque declara su contenido: vía, estación, ciudad cercana, ciudad media y silueta lejana. La silueta lejana y los cerros permanecen visibles en versión simplificada.
- Las estaciones arquetipo y el corredor de Línea B viven en zonas separadas del mundo, alcanzables por el menú de pruebas, y entran en el mismo sistema de bloques y presupuestos.

## 6. Variables de configuración

Todas las variables viven en el módulo `Config`, cada una con nombre, propósito y valor propuesto por la implementación con una nota de cómo se eligió. Los datos reales de la red —distancias, coordenadas, colores, nombres— quedan fuera de `Config` porque salen de la base de datos.

### 6.1 Escala y mundo

- `FactorCompresionCiudad`: relación entre metros reales y studs para la geografía. Se prueba en tres valores candidatos según la sección 7.
- `FactorExageracionAlturaEdificios`: altura visual de edificios exteriores respecto a la compresión del suelo.
- `LongitudAndenStuds`, `AnchoAndenStuds`, `AlturaCubiertaStuds`: tamaño jugable del módulo de estación por familia.
- `LongitudCocheStuds`, `CantidadCochesTren`: tamaño y composición del tren de la rebanada por línea.
- `DistanciaPortalLimiteStuds`: vía extra más allá de Canal de San Juan y del andén de Línea 9 hasta el portal de desarrollo.

### 6.2 Servicio y tren

- `IntervaloTrenesSegundos`: separación de salida entre trenes automáticos por sentido.
- `VelocidadMaximaTramoStudsPorSegundo`: tope por tipo de tramo, túnel, superficie y elevado.
- `AceleracionTren`, `FrenadoServicio`, `FrenadoEmergencia`: curvas de movimiento del tren.
- `TiempoPuertasAbiertasSegundos`: espera mínima con puertas abiertas en estación.
- `TiempoAvisoCierreSegundos`: aviso sonoro y visual antes del cierre.
- `ToleranciaParadaStuds`: ventana de alineación con el andén que cuenta como parada correcta.
- `DistanciaSeguridadTrenesStuds`: separación mínima entre trenes en la misma vía.
- `TiempoManiobraTerminalSegundos`: cambio de sentido en Pantitlán.

### 6.3 Pasajero y misiones

- `TiempoLimiteMisionBaseSegundos` y `TiempoLimitePorEstacionSegundos`: cálculo de la hora límite según distancia de la misión.
- `RecompensaBasePesos`, `RecompensaPorEstacionPesos`, `RecompensaTransbordoPesos`, `BonoLlegadaTempranaPesos`: economía de la misión de ruta.
- `RecompensaMisionSecundariaPesos`: pago de la misión secundaria.
- `RadioDeteccionLlegadaStuds`: zona de andén destino que completa la misión al bajar.
- `CantidadMisionesOfrecidas`: opciones de misión que presenta el menú de pasajero.

### 6.4 Conductor y calificación

- `PuntosParadaPrecisa`, `PuntosPuertasLadoCorrecto`, `PuntosPuntualidad`, `PuntosRespuestaEvento`: componentes de la calificación del turno.
- `PenalizacionFrenazo`, `PenalizacionPuertaLadoIncorrecto`, `PenalizacionSalidaConPuertasAbiertas`: deducciones de la calificación.
- `UmbralFrenazo`: desaceleración que cuenta como frenazo y tira a pasajeros de pie.
- `VentanaPuntualidadSegundos`: tolerancia contra el horario del turno por estación.
- `RecompensaTurnoBasePesos` y `RecompensaPorPuntoCalificacionPesos`: pago del turno.

### 6.5 NPC y eventos

- `DensidadNPCPorEstacion`: pasajeros NPC esperando por estación y por franja de hora del juego.
- `CapacidadTrenNPC`: ocupación que cuenta como tren lleno para abordaje.
- `VelocidadCaminataNPC`, `TiempoAbordajePorNPCSegundos`: flujo de abordaje y bajada.
- `ProbabilidadEventoLluvia`, `DuracionEventoLluviaSegundos`, `FactorVelocidadInundacion`: evento de lluvia e inundación.
- `ProbabilidadObjetoEnVias`, `TiempoRetiroObjetoSegundos`: evento de objeto en vías.
- `DuracionDiaJuegoSegundos`: ciclo completo de hora del juego, con franjas de hora pico y valle.

### 6.6 Rendimiento y ciudad

- `RadioCorredorCiudadCercanaMetros`, `RadioCorredorCiudadMediaMetros`: alcance de cada capa de ciudad desde la vía.
- `PresupuestoTriangulosPorBloque`, `PresupuestoInstanciasPorBloque`, `PresupuestoTexturasPorBloque`: límites que la generación verifica por bloque.
- `DistanciaStreamingObjetivoStuds`: radio de carga alrededor del jugador.
- `CantidadTraficoVisible`: vehículos de fondo en avenidas visibles.
- `CantidadArbolesPorBloque` y `DensidadDetalleCercano`: detalle de identidad en la capa cercana.

## 7. Escala y prueba de tres candidatas

- La geografía se comprime con un solo factor uniforme. Las proporciones reales se conservan: el tramo Pantitlán – Agrícola Oriental mide 1556.4 m reales y el tramo Agrícola Oriental – Canal de San Juan mide 1247.2 m reales; en el juego, el primero es más largo que el segundo en la misma relación en cualquier escala candidata.
- Los módulos jugables —andén, tren, pasillos, torniquetes— se construyen a tamaño jugable para el avatar y se insertan en su nodo real orientados al rumbo de la traza. Los tramos entre estaciones absorben la diferencia entre el tamaño del módulo y la distancia comprimida.
- La implementación genera el tramo jugable en tres escalas candidatas, con valores de `FactorCompresionCiudad` propuestos y justificados en el reporte de la fase correspondiente.
- Cada candidata se mide con los mismos criterios:
  1. Tiempo de viaje en tren entre Pantitlán y Agrícola Oriental y entre Agrícola Oriental y Canal de San Juan, con paradas incluidas.
  2. Tiempo caminando el transbordo Pantitlán Línea A a Línea 9.
  3. Vista exterior: capturas desde el tren en Agrícola Oriental y Canal de San Juan comparadas con la referencia de la zona; edificios y avenida se reconocen sin verse como maqueta.
  4. Rendimiento en celular de gama media y baja: cuadros por segundo, memoria y tiempo de carga del bloque más denso.
  5. Sensación de distancia: registro de prueba con jugadores que recorren el tramo como pasajero y como conductor y califican si el viaje se siente corto, correcto o largo.
- La elección final de escala es un punto de revisión con la persona dueña del proyecto, con la tabla de mediciones de las tres candidatas como evidencia. Hasta esa revisión, el valor activo queda marcado como candidato en `Config`.

## 8. Construcción del tramo y las estaciones

### 8.1 Traza y vía

1. La traza de Línea A se construye desde la polilínea de la capa oficial guardada en `crudos/sgirpc_metro_lineas.geojson`, recortada entre Pantitlán y el portal más allá de Canal de San Juan, y se ancla a los puntos de estación `LA-01`, `LA-02` y `LA-03` de la tabla de la sección 3.1.
2. La distancia jugable entre estaciones respeta la proporción de `distancia_traza_m`: 1556.4 m y 1247.2 m reales convertidos por `FactorCompresionCiudad`, con el ajuste de módulos de la sección 7 registrado por tramo.
3. Doble vía en todo el tramo, una por sentido, con balasto, durmientes y rieles de rodadura férrea, malla o muro de contención lateral según la zona, y señalización de vía en entradas de estación y en el portal.
4. Catenaria continua sobre ambas vías en todo el tramo de Línea A, con postes o pórticos, hilo de contacto y pantógrafo visible en el tren en contacto con el hilo. En el túnel de Pantitlán la catenaria continúa bajo la bóveda.
5. Transición de túnel a superficie entre Pantitlán y Agrícola Oriental: el tren sale del túnel de la terminal subterránea a la superficie antes de llegar a Agrícola Oriental, con portal de túnel, cambio de luz y vista de la ciudad al salir.
6. Agrícola Oriental y Canal de San Juan son estaciones de superficie con cubierta sobre andenes, según su tipo en la base de datos.
7. El andén de Pantitlán Línea 9 es elevado, con viaducto, barandal y vista exterior, y su vía continúa hasta el portal de desarrollo en dirección a Puebla.
8. Cruce de vías en Pantitlán para la maniobra de terminal y vía de escape más allá de Canal de San Juan para la entrada y salida de trenes automáticos por el portal.

### 8.2 Estaciones por familia y ADN

Cada estación se genera con la familia constructiva de su línea y los parámetros de su registro. Los valores en null siguen la regla de provisionales de la sección 3.4.

- **Familia Línea A, superficie férrea:** andenes con cubierta ligera, franja y señalización moradas #981D97, estructura metálica, malla perimetral y vista a la avenida. Pantitlán usa la variante subterránea de la familia: caja bajo tierra con vestíbulo y conexión al pasillo de correspondencia.
- **Familia Línea 9, elevada:** viaducto y andén elevado con franja y señalización cafés #512F2E, barandal y cubierta de andén.
- **Familia Línea 7, túnel profundo:** caverna de andén, acceso largo con escaleras y escaleras eléctricas en tramos, vestíbulo profundo, franja y señalización naranjas #E87722.
- **Familia Línea 4, elevada prefabricada:** estructura prefabricada de viaducto y estación, franja y señalización cian #6BBBAE, vestíbulo bajo el viaducto y entorno de mercado en la capa cercana de ciudad.
- **Familia Línea B, superficie:** volumen simple de estación para la prueba de generación, franja verde y gris con hex #B1B3B3 de la base de datos.

Módulos mínimos por estación jugable: andén con borde de seguridad y línea amarilla, vías, muros o barandal según tipo, cubierta o bóveda, columnas, señalización con nombre de estación y dirección por terminal, letreros de correspondencia cuando aplica, bancas, botes, anuncios genéricos sin marcas, torniquetes, taquilla, escaleras y escaleras eléctricas donde la familia las incluye, iluminación de andén y de vestíbulo, y acceso a calle cerrado con señalización.

### 8.3 Correspondencia Pantitlán Línea A – Línea 9

1. Desde el andén de Línea A, la señalización de correspondencia guía con el color café de Línea 9 hacia el pasillo de transbordo.
2. El pasillo se camina completo, con subida desde el nivel subterráneo de Línea A al nivel elevado de Línea 9 por escaleras y escaleras eléctricas, y con señalización intermedia de dirección.
3. El pasillo muestra también los accesos señalizados hacia Líneas 1 y 5, cerrados y marcados con el texto de la sección 11.
4. Al llegar al andén de Línea 9, el jugador puede esperar el tren automático, abordar, viajar hasta el portal y regresar en el siguiente tren, o volver caminando a Línea A.
5. El tiempo caminando el transbordo se mide en cada escala candidata según la sección 7.

### 8.4 Señalización y anuncios visuales

- Letrero de estación con nombre real en ambos andenes, visible desde el tren en movimiento.
- Letreros de dirección por terminal: en Línea A, «Dirección La Paz» y «Dirección Pantitlán»; en el andén de Línea 9, «Dirección Tacubaya» y «Dirección Pantitlán».
- Franja de color de línea continua en andén y pasillos, con el hex de la base de datos.
- Mapa esquemático de la rebanada en vestíbulos, con las estaciones construidas y el resto de la red en versión atenuada de referencia.
- Pantallas de andén con próximo tren, destino y avisos de evento, con los textos de la sección 11.
- Destino visible en el frente y costados del tren, actualizado según sentido.

## 9. Ciudad exterior del corredor

### 9.1 Corredor y capas

La ciudad se construye solo donde se ve: alrededor del tramo de superficie de Línea A, del andén elevado de Línea 9 en Pantitlán, de la estación elevada Jamaica y del corredor de Línea B en Ecatepec. Alrededor de Auditorio, subterránea profunda, la ciudad aparece solo en el acceso cerrado y como silueta lejana si el punto de vista de pruebas lo requiere.

- **Capa cercana:** huellas reales de edificios extruidas a su altura, avenidas con banquetas y camellones, árboles, postes, mallas, puestos y paraderos. Sin colisión, sin sombra y sin consultas físicas.
- **Capa media:** manzanas simplificadas y fusionadas por bloque y material, con color y altura por zona.
- **Capa lejana:** silueta de la ciudad y cerros como mallas fusionadas de muy baja poligonización, con relieve desde modelo de elevación de datos abiertos.

### 9.2 Fuentes y comparación

- Fuentes de ciudad: OpenStreetMap para huellas, alturas etiquetadas, vialidades y uso de suelo; Microsoft Global ML Building Footprints para rellenar huecos; método INEGI de modelo 3D abierto para huellas y alturas donde su cobertura alcance. Cada fuente se usa con su licencia y atribución registradas en el reporte de la fase.
- La comparación se genera sobre el mismo corredor de la rebanada con las tres fuentes y se evalúa por conteo de edificios, huellas fusionadas de manzana completa, alturas plausibles, parecido visual contra fotografía de referencia con licencia verificada y costo de triángulos por bloque.
- La fuente ganadora puede variar por zona. La elección por tramo queda registrada con su evidencia y entra en las decisiones devueltas de la sección 15.
- Una huella gigante que cubre una manzana completa se trata como manzana por subdividir con reglas de la capa media, y queda contada en la comparación como defecto de la fuente.

### 9.3 Referencias reales del tramo Pantitlán – Canal de San Juan

La generación identifica desde los datos abiertos y registra en el reporte qué referencias reales caen dentro del corredor visible. La lista de verificación inicial incluye:

- La avenida que sigue la Línea A en superficie y sus cruces principales entre Pantitlán y Canal de San Juan, con camellón, carriles y tráfico de fondo.
- El entorno de terminal y paraderos de Pantitlán visible desde el andén elevado de Línea 9.
- Tejido urbano bajo y denso de Iztacalco alrededor de Agrícola Oriental y Canal de San Juan, con azoteas, tinacos y antenas como detalle de identidad.
- Siluetas lejanas de cerros hacia el oriente y el suroriente en días despejados del juego, según el relieve de datos abiertos.

Cada referencia confirmada en datos se modela en la capa que le corresponde por distancia; cada referencia de la lista que los datos no confirmen queda registrada como no confirmada, con la fuente consultada.

### 9.4 Tráfico y detalle de identidad

- Vehículos de fondo simples circulando por las avenidas visibles, con rutas rectas por carril y colores variados, en cantidad gobernada por `CantidadTraficoVisible`.
- Tinacos, antenas, colores de fachada por zona, anuncios genéricos sin marcas, árboles de camellón y banqueta, postes y cableado simplificado en la capa cercana.
- Luz del día según la hora del juego, con cambio visible en superficie y elevado entre franjas de hora pico y valle.

## 10. Gameplay paso a paso

### 10.1 Entrada del jugador y elección de rol

1. El jugador entra al servidor y aparece en el vestíbulo de Pantitlán Línea A, frente al mapa de la rebanada y los torniquetes.
2. La pantalla inicial muestra el título del juego, el estado del servicio y dos botones de rol con los textos de la sección 11.
3. Al elegir **Pasajero**, el jugador conserva su avatar, recibe la oferta de misiones y queda libre en el vestíbulo.
4. Al elegir **Conductor**, el jugador recibe uniforme provisional de conductor y la lista de turnos disponibles en el tramo; si un tren ya tiene conductor jugador, ese turno se muestra ocupado y se ofrece el siguiente tren automático para relevo.
5. El jugador cambia de rol desde el menú en cualquier estación, fuera de un tren en movimiento. Al cambiar de rol con una misión o turno activo, el sistema pide confirmación y cierra la actividad activa con el resultado registrado hasta ese momento.
6. Un jugador nuevo completa su primera misión o su primer turno guiado solo por HUD, señalización y anuncios, sin texto de tutorial fuera del juego.

### 10.2 Misión de ruta de pasajero, paso a paso

1. En el menú de pasajero, el sistema ofrece misiones generadas desde las estaciones construidas: origen en la estación actual del jugador, destino en otra estación de la rebanada y hora límite calculada con las variables de la sección 6.3. Las misiones de la rebanada incluyen al menos: Pantitlán a Canal de San Juan, Canal de San Juan a Pantitlán, Agrícola Oriental a Pantitlán con transbordo a Línea 9, y Canal de San Juan a Pantitlán Línea 9 con transbordo.
2. El jugador acepta una misión. El HUD muestra origen, destino, hora límite, cuenta regresiva y recompensa, con los textos de la sección 11.
3. El jugador pasa torniquetes, baja o sube al andén correcto según la dirección del destino y espera el tren. Las pantallas de andén anuncian el próximo tren y su destino.
4. Al llegar el tren y abrir puertas, el jugador aborda caminando al interior. El sistema registra abordaje cuando el jugador está dentro del coche con puertas cerradas o al arrancar el tren.
5. Durante el viaje, el HUD muestra estación siguiente y estaciones restantes. El jugador puede caminar dentro del tren y sentarse en asientos libres.
6. Si la misión requiere transbordo, el jugador baja en Pantitlán, camina el pasillo de correspondencia siguiendo la señalización y aborda el tren de la otra línea.
7. Al bajar en la estación destino, el sistema detecta la llegada dentro de `RadioDeteccionLlegadaStuds` y completa la misión: suma pesos con bono de llegada temprana si aplica, sella las estaciones visitadas y muestra el resumen con los textos de la sección 11.
8. Si la hora límite vence antes de llegar, la misión se marca como no completada, sin quitar pesos, y el HUD ofrece aceptar otra misión desde la estación actual.
9. Si el jugador aborda un tren en dirección contraria, el HUD avisa la dirección incorrecta y la misión sigue activa; el jugador puede bajar en la siguiente estación y corregir la ruta.
10. Si el tren viene lleno según `CapacidadTrenNPC`, el abordaje de NPC se detiene en la puerta y el jugador decide esperar el siguiente tren o abordar entre la multitud si encuentra espacio físico.

### 10.3 Misión secundaria simple, paso a paso

1. Con una misión de ruta activa o sin ella, el menú de pasajero ofrece la misión secundaria de objeto perdido: un objeto quedó en una estación de la rebanada y se entrega en otra.
2. El HUD indica la estación donde está el objeto sin marcar su punto exacto; el objeto se ve en el andén con un marcador suave al acercarse.
3. El jugador viaja a esa estación, recoge el objeto con la interacción de la sección 10.7 y el HUD cambia el objetivo a la estación de entrega.
4. Al entregar el objeto en el punto de entrega de la estación destino, el sistema suma la recompensa de la sección 6.3 y muestra el resumen.
5. La misión secundaria se abandona desde el menú sin penalización; el objeto regresa a su estación de origen.

### 10.4 Turno de conductor, paso a paso

1. El jugador elige un turno disponible: tren automático en Pantitlán listo para salir hacia Canal de San Juan, o relevo de un tren automático al llegar a una estación del tramo.
2. El jugador aparece en la cabina del tren asignado. El HUD de conductor muestra línea, destino, estación siguiente, velocidad, estado de puertas y horario del turno.
3. Con puertas cerradas y señal de salida en verde, el jugador acelera con los controles de la sección 10.7. El tren sale de Pantitlán, recorre el túnel y sale a superficie antes de Agrícola Oriental.
4. Al acercarse a Agrícola Oriental, el HUD marca la zona de parada. El jugador frena y detiene el tren alineado con el andén dentro de `ToleranciaParadaStuds`.
5. Con el tren detenido, el jugador abre las puertas. El sistema verifica el lado: abrir del lado del andén suma puntos; abrir del lado contrario registra la penalización y las puertas de ese lado se cierran de inmediato con aviso en el HUD.
6. Los NPC bajan y abordan durante `TiempoPuertasAbiertasSegundos` como mínimo. El HUD muestra el conteo de abordaje y avisa cuando el andén queda despejado.
7. El jugador cierra puertas con aviso sonoro y visual de `TiempoAvisoCierreSegundos`. Con puertas cerradas y señal en verde, acelera hacia Canal de San Juan.
8. En Canal de San Juan se repite la parada con puertas. Al completar el abordaje y cerrar puertas, el turno de ida termina: el tren pasa a operación automática, continúa hacia el portal y el jugador recibe su calificación y recompensa en el andén.
9. El turno de regreso sigue el mismo flujo en sentido contrario, de Canal de San Juan a Pantitlán, y termina con la maniobra de terminal en Pantitlán.
10. La calificación suma parada precisa, puertas del lado correcto, puntualidad por estación y respuesta a eventos; resta frenazos, puerta de lado incorrecto y salidas anticipadas. El resumen final muestra cada componente con los textos de la sección 11.
11. Un frenazo según `UmbralFrenazo` tira a los pasajeros de pie dentro del tren, NPC y jugadores, con animación de caída y levantada, y registra la penalización una vez por frenazo.

### 10.5 Eventos

**Lluvia e inundación en Línea A:**

1. El evento se anuncia en pantallas y por altavoz con los textos de la sección 11, y el cielo del tramo de superficie se nubla con lluvia visible y sonido de lluvia.
2. El agua sube en la zona baja del tramo Pantitlán – Agrícola Oriental hasta el nivel visual definido por la implementación, con reflejo en la vía y salpicadura al paso del tren.
3. La velocidad máxima del tramo afectado se multiplica por `FactorVelocidadInundacion` para trenes automáticos y conducidos; el HUD del conductor muestra la restricción.
4. Las misiones de pasajero activas conservan su hora límite; el HUD avisa el retraso esperado y la recompensa de misiones nuevas durante el evento incluye el bono de hora pico definido en `Config`.
5. Al terminar `DuracionEventoLluviaSegundos`, la lluvia cesa, el agua baja y el servicio recupera su velocidad normal con anuncio de restablecimiento.

**Objeto en vías:**

1. Un objeto aparece sobre la vía en un tramo entre estaciones y se anuncia al conductor del tren que se acerca y en pantallas de andén.
2. El tren automático frena antes del objeto y espera; el conductor jugador frena por su cuenta y gana los puntos de respuesta si se detiene antes de la zona del objeto sin frenazo.
3. Personal NPC de estación llega al punto, retira el objeto durante `TiempoRetiroObjetoSegundos` y libera la vía con señal en verde.
4. Si el tren conducido alcanza la zona del objeto sin detenerse, el sistema aplica frenado de emergencia, registra la penalización correspondiente y el evento sigue su curso de retiro.

### 10.6 NPC pasajeros

1. Los NPC aparecen en vestíbulos y andenes según `DensidadNPCPorEstacion` y la franja de hora del juego, caminan al andén de su dirección y esperan detrás de la línea amarilla.
2. Al abrirse las puertas, primero bajan los NPC que llegan a su destino y después abordan los que esperan, repartidos por las puertas del tren.
3. Dentro del tren, los NPC se sientan en asientos libres o viajan de pie tomados de los tubos; con frenazo, los de pie se caen y se levantan.
4. Cada NPC tiene estación destino dentro de la rebanada; al llegar, baja, camina al vestíbulo o al pasillo de correspondencia y sale del sistema.
5. La ocupación del tren suma NPC y jugadores y alimenta la regla de tren lleno de la sección 10.2.

### 10.7 Controles

**Pasajero, PC:** movimiento con WASD y cámara con ratón; correr con Shift; interactuar y recoger objeto con E; sentarse con E frente a un asiento libre; abrir menú de rol y misiones con M; mapa de la rebanada con Tab.

**Pasajero, celular:** joystick virtual de movimiento, arrastre para cámara, botón de correr, botón de interacción contextual y botones de menú y mapa en pantalla.

**Conductor, PC:** acelerar con W o flecha arriba, frenar con S o flecha abajo, freno de emergencia con Espacio, puertas izquierdas con Q, puertas derechas con E, claxon con H, cambio de cámara de cabina y exterior con C, menú con M.

**Conductor, celular:** palanca vertical de tracción y freno en pantalla, botón de freno de emergencia, botones de puertas izquierda y derecha, botón de claxon, botón de cámara y botón de menú.

Todos los controles se muestran en una pantalla de ayuda dentro del juego, con los textos de la sección 11, y funcionan igual en tren automático relevado y en tren tomado en terminal.

### 10.8 Desconexión, respawn y relevo

1. Si el conductor se desconecta o abandona el turno con el tren en movimiento, el tren pasa a operación automática en el acto, conserva su velocidad y su siguiente parada, y el servicio continúa sin salto visible para los pasajeros.
2. Si el conductor se desconecta con puertas abiertas en estación, el tren automático completa el abordaje, cierra puertas con aviso y sale según horario.
3. El turno abandonado queda registrado como incompleto, sin recompensa, y el tren queda disponible para relevo de otro jugador en la siguiente estación.
4. Si un pasajero se desconecta dentro de un tren, su misión activa se cierra sin penalización y al reconectar aparece en el vestíbulo de Pantitlán con su progreso guardado.
5. Si un jugador cae fuera del área jugable o queda atrapado, el botón de reaparecer lo lleva al vestíbulo de la estación más cercana, conservando misión activa si el destino sigue alcanzable y cerrando el turno si era conductor, con relevo automático del tren.
6. Las salidas a la calle cerradas y los bordes de andén con vías usan barreras invisibles que regresan al jugador al área jugable con el aviso de la sección 11; caer a las vías fuera de un evento coloca al jugador de vuelta en el andén.

## 11. HUD y textos exactos

Todos los textos visibles del juego están en español. Los textos entre llaves se sustituyen por valores del juego. La implementación usa estos textos tal cual en la rebanada.

### 11.1 Pantalla inicial y menú de rol

- Título: «Metro CDMX: Hora Pico»
- Subtítulo: «Rebanada de prueba · Línea A»
- Estado del servicio: «Servicio en operación» / «Servicio lento por lluvia» / «Evento en la vía»
- Botón: «Soy pasajero»
- Botón: «Soy conductor»
- Botón: «Cómo jugar»
- Ayuda pasajero: «Acepta una misión, toma el tren correcto y llega antes de la hora límite. Transborda en Pantitlán si tu destino lo pide.»
- Ayuda conductor: «Toma un turno, para alineado en cada estación, abre las puertas del lado del andén y cuida tu calificación.»

### 11.2 HUD de pasajero

- Misión: «Misión: llega a {destino}»
- Ruta: «{origen} → {destino}»
- Hora límite: «Hora límite {hora} · quedan {tiempo}»
- Recompensa: «Recompensa {pesos} pesos»
- Siguiente estación: «Siguiente estación: {estacion}»
- Dirección incorrecta: «Vas en dirección contraria. Baja en la siguiente estación y toma el tren hacia {terminal}.»
- Transbordo: «Transborda en Pantitlán hacia Línea {linea}»
- Tren lleno: «Tren lleno. Espera el siguiente o aborda si encuentras espacio.»
- Misión completada: «Llegaste a {destino}. +{pesos} pesos»
- Bono: «Bono por llegar temprano: +{pesos} pesos»
- Misión no completada: «Se acabó el tiempo de la misión. Acepta otra desde esta estación.»
- Misión secundaria: «Objeto perdido: recógelo en {estacion}»
- Entrega: «Entrega el objeto en {estacion}»
- Interacción: «Recoger objeto» / «Entregar objeto» / «Sentarse»

### 11.3 HUD de conductor

- Turno: «Turno Línea A · Dirección {terminal}»
- Siguiente estación: «Siguiente estación: {estacion}»
- Velocidad: «{velocidad} km/h»
- Puertas: «Puertas cerradas» / «Puertas abiertas» / «Cerrando puertas»
- Parada: «Para alineado con el andén»
- Parada correcta: «Parada precisa»
- Lado incorrecto: «Puertas del lado contrario al andén»
- Abordaje: «Abordando… {cantidad} pasajeros»
- Andén despejado: «Andén despejado. Puedes cerrar puertas.»
- Señal: «Señal en verde» / «Señal en rojo. Espera.»
- Restricción por inundación: «Velocidad reducida por agua en la vía»
- Objeto en vías: «Objeto en la vía adelante. Frena antes de la zona marcada.»
- Fin de turno: «Turno completado. Calificación {calificacion} · +{pesos} pesos»
- Componentes: «Paradas {puntos} · Puertas {puntos} · Puntualidad {puntos} · Eventos {puntos}»

### 11.4 Pantallas de andén y anuncios visuales

- Próximo tren: «Próximo tren dirección {terminal}: {tiempo}»
- Tren llegando: «Tren llegando. Detrás de la línea amarilla.»
- Correspondencia: «Correspondencia con Línea {linea}»
- Acceso cerrado: «Acceso fuera de la rebanada de prueba»
- Salida cerrada: «Salida a la calle cerrada en esta prueba»
- Lluvia: «Servicio lento por lluvia en Línea A»
- Restablecimiento: «Servicio restablecido en Línea A»
- Objeto en vías: «Retraso por objeto en la vía»
- Aviso de barrera: «Permanece dentro de la estación»

### 11.5 Menú de pruebas

- Título: «Pruebas de desarrollo»
- Botones: «Ir a Auditorio · Línea 7», «Ir a Jamaica · Línea 4», «Ir a corredor Línea B · Ecatepec», «Volver a Pantitlán», «Activar lluvia», «Activar objeto en vías», «Cambiar escala candidata», «Registrar medición»

## 12. Audio

- Anuncios de estación y de evento con voz sintetizada o grabación propia, con el texto de la sección 11.4 y anuncios de llegada: «Siguiente estación: {estacion}» y «Estación {estacion}. Correspondencia con Línea {linea}» cuando aplica.
- Sonido de aviso de cierre de puertas, apertura y cierre de puertas, arranque, frenado de servicio, frenado de emergencia y claxon.
- Ambiente por zona: túnel, estación subterránea, estación de superficie con ciudad de fondo, estación elevada con viento y tráfico, interior de tren en movimiento.
- Lluvia sobre cubierta de estación y sobre el tren durante el evento, con intensidad según la fase del evento.
- Pasos, torniquetes y murmullo de andén según densidad de NPC.
- Cada sonido se genera o se graba para el proyecto, o proviene de una biblioteca con licencia registrada en el reporte de la fase. Las grabaciones y voces oficiales del Metro quedan fuera de las fuentes de audio.

## 13. Rendimiento

### 13.1 Presupuestos y verificación

- Cada bloque de tramo o estación declara su conteo de instancias, triángulos y texturas al generarse, y la generación reporta los bloques que superan `PresupuestoTriangulosPorBloque`, `PresupuestoInstanciasPorBloque` o `PresupuestoTexturasPorBloque`.
- La ciudad exterior usa mallas fusionadas por bloque y material, sin colisión, sin sombra y sin consultas físicas.
- Texturas compartidas en atlas por familia de estación y por tipo de edificio; la variación de color va en el material.
- NPC con modelo simple compartido y animaciones reutilizadas; la cantidad activa sigue a `DensidadNPCPorEstacion` con tope global en `Config`.
- Luces con sombra limitadas a las zonas jugables principales; el resto de iluminación usa luz sin sombra y materiales emisivos en señalización.

### 13.2 Pruebas de rendimiento

1. Celular de gama media y celular de gama baja recorren el tramo completo como pasajero y como conductor, con registro de cuadros por segundo promedio y mínimo, memoria y tiempo de carga inicial.
2. Servidor con varios jugadores simultáneos en roles mezclados, con evento de lluvia activo y NPC en densidad de hora pico, con registro de rendimiento del servidor y de replicación.
3. Bloque más denso identificado por medición entre Pantitlán, el corredor de superficie y Jamaica, con su conteo de instancias, triángulos y texturas en el reporte.
4. Cada escala candidata de la sección 7 pasa las mismas pruebas con los mismos registros, para comparar en igualdad de condiciones.

## 14. Fases de implementación

Cada fase termina con un entregable verificable y un punto de revisión. La siguiente fase empieza con la revisión de la anterior registrada.

### Fase 0 — Datos y generación base
- Importador de la base de datos a `DatosRed`, módulo `Config` con todas las variables de la sección 6 y valores propuestos, y generador de traza del tramo de Línea A.
- Entregable: escena con la traza, las posiciones de estación y el recorrido en cámara libre, con reporte de validación de importación.
- Revisión: distancias y proporciones del tramo contra la tabla de la sección 3.

### Fase 1 — Vía, tren automático y escala
- Doble vía con catenaria, túnel y salida a superficie, tren automático en ambos sentidos con paradas en las tres estaciones, y las tres escalas candidatas generables desde `Config`.
- Entregable: viaje completo en tren automático en cada escala, con la tabla de mediciones de la sección 7.
- Revisión: elección de escala con la persona dueña del proyecto.

### Fase 2 — Estaciones y correspondencia
- Familias constructivas de Líneas A y 9, estaciones del tramo, pasillo de transbordo Pantitlán, señalización, pantallas y lista de provisionales visuales.
- Entregable: recorrido caminable vestíbulo – andén A – transbordo – andén 9, con capturas por estación.
- Revisión: reconocimiento visual de estaciones y lista de provisionales.

### Fase 3 — Ciudad exterior y comparación de fuentes
- Corredor de ciudad por capas en el tramo de Línea A y en Jamaica, comparación OSM/Microsoft/INEGI en el mismo corredor y corredor de Línea B en Ecatepec como generación sin gameplay.
- Entregable: capturas desde el tren y desde andenes, tabla comparativa de fuentes por zona y conteos por bloque.
- Revisión: fuente ganadora por zona y referencias reales confirmadas.

### Fase 4 — Estaciones arquetipo
- Auditorio Línea 7 y Jamaica Línea 4 con sus familias, tren de paso que para y abre puertas, y menú de pruebas con teletransportes.
- Entregable: recorrido de ambas estaciones con capturas y registro de provisionales.
- Revisión: la familia profunda y la elevada se reconocen como tales y rinden dentro de presupuesto.

### Fase 5 — Pasajero y NPC
- Spawn, menú de rol, misión de ruta, misión secundaria, abordaje con anclaje al tren, transbordo jugable, NPC completos y guardado mínimo.
- Entregable: misión de ruta completada y fallada en prueba grabada, solo y con varios jugadores.
- Revisión: el loop de pasajero se entiende sin ayuda externa.

### Fase 6 — Conductor y eventos
- Turno completo en ambos sentidos, calificación, frenazo, lluvia con inundación, objeto en vías, relevo a tren automático y desconexión.
- Entregable: turno completado con resumen de calificación y eventos activados desde el menú de pruebas.
- Revisión: el turno se siente como conducir el tramo real y los eventos se entienden por HUD y anuncios.

### Fase 7 — Audio, HUD final y rendimiento
- Audio completo de la sección 12, textos exactos de la sección 11, pruebas de rendimiento de la sección 13.2 y ajustes dentro de `Config`.
- Entregable: reporte de rendimiento en celular y servidor, con presupuestos por bloque.
- Revisión: aceptación final de la rebanada contra la sección 15.

## 15. Criterios de aceptación y checklist de pruebas

La rebanada se acepta cuando cada punto de esta lista tiene evidencia registrada: captura, grabación, medición o reporte.

### 15.1 Red y fidelidad

- [ ] El tramo Pantitlán – Agrícola Oriental – Canal de San Juan respeta el orden, los nombres, los tipos de estación y la proporción de distancias 1556.4 m y 1247.2 m de la base de datos en la escala elegida.
- [ ] Pantitlán Línea A es subterránea, Agrícola Oriental y Canal de San Juan son de superficie, y Pantitlán Línea 9 es elevada, según la tabla de la sección 3.1.
- [ ] La catenaria y el pantógrafo están presentes en todo el tramo de Línea A.
- [ ] El transbordo Pantitlán A – 9 se camina completo con señalización de colores y direcciones correctas.
- [ ] Auditorio se reconoce como estación profunda de Línea 7 y Jamaica como estación elevada de Línea 4, con su lista de provisionales registrada.
- [ ] La ciudad visible desde el tren en superficie y desde el andén elevado se reconoce como la zona, con la fuente ganadora por tramo registrada.
- [ ] Las salidas a la calle están cerradas y señalizadas; el jugador permanece dentro del sistema en todo el recorrido.

### 15.2 Gameplay

- [ ] Un jugador solo entra, elige pasajero, acepta una misión, aborda, viaja, transborda si la misión lo pide y completa la misión con recompensa y resumen.
- [ ] Una misión vence por hora límite y se cierra con el texto correcto, sin quitar pesos.
- [ ] La misión secundaria de objeto perdido se completa de recogida a entrega.
- [ ] Un jugador solo elige conductor, toma un turno, para en Agrícola Oriental y Canal de San Juan, abre puertas del lado correcto y recibe calificación y recompensa.
- [ ] Abrir puertas del lado contrario registra penalización y aviso, y el turno continúa.
- [ ] Un frenazo tira a pasajeros de pie y registra una sola penalización por frenazo.
- [ ] Con varios jugadores, un pasajero viaja en el tren de un conductor jugador y su misión se completa igual que en tren automático.
- [ ] El conductor se desconecta en movimiento y el tren continúa en automático hasta su siguiente parada sin salto visible.
- [ ] El conductor se desconecta con puertas abiertas y el tren completa abordaje, cierra y sale.
- [ ] Un tren lleno según `CapacidadTrenNPC` detiene el abordaje de NPC y muestra el aviso al pasajero.
- [ ] El evento de lluvia reduce la velocidad del tramo Pantitlán – Agrícola Oriental, muestra agua en la vía y anuncia inicio y restablecimiento.
- [ ] El evento de objeto en vías detiene al tren automático y premia al conductor que frena antes de la zona.
- [ ] Los NPC esperan, bajan, abordan, viajan y salen del sistema sin bloquear puertas ni pasillos de forma permanente.
- [ ] Reaparecer y cambiar de rol funcionan según la sección 10.8, con progreso guardado al reconectar.

### 15.3 Rendimiento y escala

- [ ] Las tres escalas candidatas tienen tabla de mediciones completa según la sección 7 y la escala elegida quedó registrada como decisión.
- [ ] Celular de gama media y de gama baja completan el recorrido como pasajero y como conductor dentro de los presupuestos registrados.
- [ ] Servidor con varios jugadores y evento de lluvia mantiene el servicio estable, con registro de rendimiento.
- [ ] Cada bloque reporta instancias, triángulos y texturas dentro de presupuesto o con la excepción registrada y justificada.

## 16. Decisiones que devuelve la implementación

La implementación devuelve estas decisiones con evidencia, en un reporte de cierre de rebanada, en lugar de resolverlas en silencio dentro del código:

1. **Escala elegida:** valores candidatos de `FactorCompresionCiudad`, tabla de mediciones de la sección 7 y recomendación, para revisión con la persona dueña del proyecto.
2. **Variables de configuración propuestas:** valor y justificación de cada variable de la sección 6, con los valores que cambiaron durante las pruebas y el motivo.
3. **Provisionales visuales:** lista completa por estación y campo, con el valor de familia usado y la referencia fotográfica que lo debe confirmar en la fase ADN.
4. **Fuentes de ciudad ganadoras por zona:** comparación OSM/Microsoft/INEGI con conteos, defectos y capturas, y la fuente elegida en cada tramo.
5. **Referencias reales confirmadas y no confirmadas** del corredor, según la lista de verificación de la sección 9.3, con la fuente consultada en cada caso.
6. **Presupuestos de rendimiento alcanzados:** conteos por bloque, resultados en celular y servidor, y cualquier presupuesto que la rebanada no alcanzó con su causa medida.
7. **Huecos de datos encontrados:** campos de la base de datos que la implementación necesitó y llegaron en null o insuficientes, para llenarlos en la fase ADN o en una actualización de la base.
8. **Riesgos para generar la red completa:** qué parte del sistema escala directo a las 12 líneas y qué parte requiere trabajo nuevo, con la evidencia de la rebanada.
