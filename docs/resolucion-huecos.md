# Metro CDMX: Hora Pico — Resolución de huecos de la documentación V1

Revisión técnica de los documentos generados por Muse (`core-v1.md`, `ejecucion-tecnica-v1.md`,
`requerimientos-rebanada-prueba.md`, `adn-rebanada.md`, `prompt-inicial-claude.md` y la base de
`datos/`). Cada hueco lleva su resolución, cómo se valida y quién lo valida.

**Regla de precedencia.** Para la rebanada de prueba manda, en este orden:

1. Este documento.
2. La especificación de la fase en curso (`docs/fases/fase-NN-*.md`).
3. `requerimientos-rebanada-prueba.md`.
4. `adn-rebanada.md`.
5. `core-v1.md` y `ejecucion-tecnica-v1.md`.

Cuando un punto de aquí contradice a un documento de abajo, gana este. Las correcciones simples
(erratas) ya se aplicaron directamente en los documentos originales y se marcan como **aplicada**.

**Quién valida:**

- **Nube:** pruebas automáticas que corren en la sesión de Claude en la nube o en GitHub Actions.
- **Studio:** la sesión de Claude Code en Windows con Roblox Studio, por MCP.
- **Dueño:** tú, en la puerta de aprobación de la fase o en un celular real.

**Estados:**

- **Resuelto:** la decisión está tomada y entra a la especificación de la fase.
- **Valor por defecto, decide el dueño:** hay una propuesta que se usa mientras decides.
- **Tarea de datos:** se resuelve en la Fase 01 con fuentes abiertas.

---

## A. Proceso, fases y documentos

### H-01 · El orden de fases no se puede cumplir

**Problema.** La escala se decide en la Fase 1, pero sus criterios (sección 7) piden:

- la vista exterior, que es de la Fase 3;
- el tiempo del transbordo, de la Fase 2;
- las pruebas con jugadores como pasajero y conductor, de las Fases 5 y 6;
- el rendimiento en celular.

Además, la sección 13.2.4 exige arrastrar las tres escalas hasta la Fase 7.

**Resolución.** La escala se decide con una **prueba en gris** (Fase 03 del plan nuevo): vía,
tren, andenes, pasillo y ciudad hechos de cajas, en las tres candidatas. Eso basta para medir:

- tiempos de viaje y de transbordo;
- sensación de distancia;
- relación de tamaño entre tren y ciudad;
- un primer rendimiento.

Solo la escala elegida sigue a las fases de contenido. La sección 13.2.4 queda reemplazada: la
comparación entre escalas se hace en gris y las pruebas completas de rendimiento solo con la
elegida.

**Valida.** Dueño, en la puerta de cierre de la Fase 03. **Estado:** resuelto.

### H-02 · Referencias cruzadas equivocadas en los requerimientos

**Problema.** La sección 1 dice "cada fase de la sección 13" (las fases están en la 14) y
"decisiones devueltas según la sección 15" (las decisiones están en la 16).

**Estado:** aplicada.

### H-03 · Lista de provisionales inconsistente

**Problema.** Los documentos no coinciden:

- El prompt inicial nombra dos provisionales.
- La ficha ADN lista cinco.
- La sección 3.4 de los requerimientos da a L7-08 como `completo_rebanada` aunque la ficha deja
  sus hex pendientes.

**Resolución.** Hay dos categorías, con definiciones fijas.

- **Provisional de familia:** el campo se construye con el valor de la familia constructiva,
  lleva rótulo interno «PROVISIONAL» en escena y va a la lista de pendientes visuales.
  - LA-01: paleta de muros, columnas y piso.
  - L4-02: tipo de andén, paleta y cubierta.
  - LB-17, LB-18 y LB-19: todo el ADN.
- **Por confirmar:** el campo usa el valor propio de la ficha, pero falta una mejor referencia
  (foto libre, hex exacto, revisión de derechos). No lleva rótulo en escena; va a la misma lista
  con otra etiqueta.
  - L7-08: hex de granito y madera.
  - Iconografía de las seis estaciones: dibujo definitivo y revisión de derechos.
  - Arte de las seis estaciones: paneles simplificados.

`estado_adn = completo_rebanada` significa que no hay provisionales de familia, aunque queden
campos por confirmar.

**Valida.** Nube: prueba que compara la lista generada contra la base. **Estado:** resuelto.

### H-04 · Tareas que la IA no puede hacer

**Problema.** Pruebas en celular, playtests con personas, juicio de parecido visual y revisión de
licencias aparecen como tareas de la implementación.

**Resolución.** Hay tres actores (ver `flujo-de-trabajo.md`):

- **Claude en la nube:** construye y verifica todo lo automatizable.
- **Sesión Studio (Windows):** verifica todo lo que necesita el motor con clientes y render.
- **Dueño:** celular real, sensación y decisiones de producto.

Cada criterio de aceptación de cada fase dice quién lo verifica. Lo no verificable en la nube se
marca así en el informe de cierre.

**Estado:** resuelto.

### H-05 · No hay herramientas ni control de versiones definidos

**Resolución.** El proyecto usa estas herramientas:

| Herramienta | Uso |
|---|---|
| Repositorio GitHub `NomarRodriguezH/metrogame` | Código, datos y documentos |
| Rojo | Sincronizar el código con Studio |
| Rokit | Fijar versiones de herramientas |
| Lune | Pruebas fuera de Roblox |
| StyLua y Selene | Formato y análisis estático |
| Wally | Paquetes de Luau |
| GitHub Actions | Integración continua |

Todo el código Luau va en modo `--!strict`. Detalle en `pruebas-en-la-nube.md`.

**Estado:** resuelto.

---

## B. Escala y mundo

### H-06 · No está definido cuánto vale un stud

**Resolución.** `MetrosPorStud = 0.28`, la convención de tamaño de avatar de Roblox. Todo objeto
jugable se construye a esa escala: tren, andén, escaleras, torniquetes, pasillos (en ancho y
alto) y vialidades de la capa cercana.

**Estado:** resuelto.

### H-07 · Choque entre módulos a tamaño de avatar y geografía comprimida

**Problema.** Si la geografía se comprime mucho, las estaciones no caben entre sí. El tramo más
corto de la red es San Juan de Letrán – Salto del Agua, con 434.1 m. Con factor 4 queda en
108 m, menos que un andén real de 150 m.

**Resolución. Regla de oro: se comprime la distancia, no los objetos.**

- **Se comprime con `FactorCompresionCiudad` (F):**
  - posiciones de estaciones y forma de la traza;
  - distancia centro a centro entre estaciones;
  - longitud de recorrido de los pasillos de correspondencia;
  - posiciones de la ciudad media y lejana.
- **No se comprime:** tamaño de trenes, andenes, escaleras, torniquetes, ancho de vías y de
  vialidades cercanas.

**Restricción de factibilidad.** Para cada uno de los 183 tramos de la red:

`distancia_traza_m / F − LongitudAndenMetros ≥ HuecoMinimoEntreAndenesMetros`

El importador la valida y nombra el tramo que falla.

**Medición con los datos reales.** Andén de 150 m, hueco mínimo de 60 m, aceleración y frenado de
1.0 m/s², velocidad máxima de 80 km/h y paradas de 20 s. Calculado sobre `tramos.csv`.

| F | Pantitlán → Agrícola Oriental | Agrícola Oriental → Canal de San Juan | Línea 2 completa | Tramos inviables (andén 150 m) | Tramos inviables (andén 100 m) | Distancia máxima al origen |
|---:|---:|---:|---:|---:|---:|---:|
| 1.5 | 69 s | 60 s | 26.6 min | 0 | 0 | 42 772 studs |
| **2** | **57 s** | **50 s** | **23.8 min** | **0** | **0** | **32 079 studs** |
| 2.5 | 50 s | 45 s | 22.1 min | 3 | 0 | 25 663 studs |
| 3 | 46 s | 41 s | 20.8 min | 13 | 2 | 21 386 studs |
| 4 | 39 s | 35 s | 19.0 min | 52 | 14 | 16 039 studs |

**Conclusiones.**

1. Con trenes de largo real, F = 3 y F = 4 son inviables para la red completa. Probarlas solo
   en la Línea A, que tiene tramos largos, daría una conclusión falsa.
2. F casi no cambia el tiempo de viaje. Acelerar, frenar y las paradas dominan: de F = 1.5 a
   F = 4 la Línea 2 completa solo baja de 27 a 19 minutos. F decide sobre todo el tamaño del
   mundo (carga, precisión, trabajo de ciudad), no la diversión del viaje.

**Candidatas para la Fase 03:** F = 1.5, **2 (activa por defecto)** y 2.5. Si el viaje se siente
lento, el ajuste correcto es de velocidad o paradas, no de F.

**Valida.** Nube: el validador de factibilidad corre en CI. Dueño: sensación en la Fase 03.
**Estado:** valor por defecto (F = 2), decide el dueño.

### H-08 · La proporción se conserva, pero ¿medida cómo?

**Resolución.** La proporción se conserva **centro a centro de andén, sobre la traza**, igual que
`distancia_traza_m`. Lo que se ve entre los extremos de los andenes no conserva la proporción
(se le resta el largo del andén), y eso se acepta y se documenta.

La generación fuerza que la distancia en juego de cada tramo sea `distancia_traza_m / F` con
tolerancia de 0.5 studs, aunque el suavizado de curvas cambie la longitud de la polilínea.

**Valida.** Nube: prueba de proporción por tramo. **Estado:** resuelto.

### H-09 · Falta un tiempo objetivo entre estaciones

**Resolución.** Objetivo de diseño: **45 a 75 s entre estaciones típicas, con parada incluida**.
Con F = 2, la Línea A queda en 50 a 57 s. Se confirma en la Fase 03.

**Estado:** valor por defecto, decide el dueño.

### H-10 · No está definida la velocidad que muestra el HUD

**Resolución.** El HUD muestra la velocidad a escala de avatar: `studs/s × 0.28 × 3.6` km/h.
El tren y el avatar están a la misma escala, así que lo que ves y lo que lees coinciden. La
velocidad máxima por línea se fija en km/h en `Config` (80 km/h propuesto, por confirmar por
línea) y se convierte a studs/s.

**Estado:** resuelto.

### H-11 · Largo del tren y del andén

**Resolución.**

- **Línea A:** trenes de **9 carros**. Los FE-07 son de 9 carros y los FM-86 fueron convertidos
  a 9 carros ([FE-07](https://en.wikipedia.org/wiki/FE-07),
  [Plan Maestro citado por Grupo Animal](https://grupoanimal.mx/estados/linea-a-metro-fallas-renovacion-2026),
  [El Universal 2016](https://www.eluniversal.com.mx/articulo/metropoli/df/2016/01/11/agregan-vagones-convoyes-de-la-linea-del-metro/)).
- **Andén:** `LongitudAndenMetros = 150`, el valor de la base de datos (unos 536 studs).
- **Carro:** `LongitudCarroMetros = 16.6`, provisional por línea.
- **Alternativa:** recortar a 6 carros por jugabilidad es posible, pero rompe la fidelidad. Queda
  como palanca del dueño si en la Fase 03 el andén se siente demasiado largo; con F ≤ 2.5 no
  hace falta para que quepa.

**Estado:** valor por defecto, decide el dueño.

### H-12 · Dónde va el origen del mundo y qué pasa con la precisión

**Resolución.** El origen del mundo es Zócalo/Tenochtitlan, el mismo origen del plano de la base
(x al oriente → +X, y al norte → −Z).

Con F = 2, la estación más lejana queda a unos 32 000 studs, dentro del rango donde la precisión
de punto flotante de Roblox no da problemas visibles.

Las estaciones arquetipo y el corredor B se colocan **en su posición real**. Eso cumple por sí
solo "zonas separadas del mundo" y no rompe la regla de datos primero. Los teletransportes del
menú de pruebas llevan a esas posiciones.

**Estado:** resuelto. Si en Studio aparece temblor lejos del origen, se recentra por zona;
lo detecta la Fase 18.

### H-13 · La ciudad se ve como maqueta junto a un tren de tamaño real

**Problema.** Si la ciudad se comprime igual que la traza, una casa de 8 m queda en 4 m junto a
un carro de 2.9 m de ancho.

**Resolución. Hipótesis A (por defecto): cadenamiento comprimido y lateral real.**

- **Capa cercana**, dentro de `RadioCorredorCiudadCercanaMetros` de la vía:
  - Cada edificio se ubica por su posición a lo largo de la vía (s) y su distancia lateral (d).
  - En juego se coloca en (s / F, d): se comprime a lo largo de la vía y se conserva la
    distancia real a los lados.
  - El frente de cada edificio se escala por `FactorFrenteCercano = 1/√F` y se ralea el
    sobrante con esta prioridad: referencias, edificios altos, esquinas, resto.
  - Las avenidas paralelas a la vía, como la Calz. Ignacio Zaragoza, conservan su sección real.
- **Capas media y lejana:** compresión uniforme con F y altura exagerada por
  `FactorExageracionAlturaEdificios`, como propuso Muse.

**Hipótesis B (alternativa):** compresión uniforme en todas las capas, con exageración de
altura.

Las dos se generan en cajas en la Fase 03 y se comparan con capturas desde el tren.

**Valida.** Nube: renders comparativos. Dueño: elige. **Estado:** valor por defecto (A), decide el
dueño.

---

## C. Tren y red viva

### H-14 · Cómo se mueven los trenes con jugadores caminando adentro

**Problema.** La sección 5.3 pide calcular la posición y orientación de cada coche en el
servidor y replicarlas. En Roblox, partes ancladas movidas por el servidor se ven a tirones
(unas 20 a 30 actualizaciones por segundo con latencia), y los personajes parados encima no se
mueven con ellas.

**Resolución.**

1. **El servidor simula el tren en una dimensión.** Su estado es: distancia sobre la traza,
   velocidad, aceleración, sentido, puertas, cantón y ocupación. Paso fijo de
   `TasaSimulacionServidorHz = 10`, determinista.
2. **Réplica compacta.** El estado se replica con marca de tiempo del servidor, no como
   posiciones de partes.
3. **Cada cliente dibuja su propio tren** a la frecuencia de cuadro, calculando la posición de
   cada coche desde la traza. Extrapola con la cinemática y corrige suavemente cuando llega el
   estado del servidor.
4. **El jugador a bordo:** su cliente aplica a su personaje el movimiento del coche en cada
   cuadro (plataforma móvil) y publica en qué coche va y su posición relativa dentro de él.
   Los demás clientes dibujan a ese jugador relativo a su propio tren local, así nadie se ve
   resbalar.
5. **El servidor valida las intenciones** en una dimensión: un abordaje solo es válido con
   puertas abiertas y en zona de puerta; un "estoy a bordo" sin abordaje válido se rechaza.
6. **NPC a bordo:** el servidor los lleva como ocupación lógica (coche y asiento); los clientes
   los dibujan.

**Descartado:**

- Trenes con física libre: inestables y caros en celular.
- Partes ancladas movidas por el servidor: tirones y jugadores que resbalan.

**Valida.**

- Nube: pruebas de cinemática, determinismo y validación de abordaje con Lune, más una simulación
  de varios clientes virtuales.
- Studio: servidor local con dos a cuatro clientes y latencia simulada.

**Estado:** resuelto.

### H-15 · Separación entre trenes

**Resolución.** Bloqueo por cantones de `LongitudCantonMetros` (comprimidos con F). Un tren no
entra a un cantón ocupado. Las señales de vía y del HUD («Señal en verde» y «Señal en rojo.
Espera.») se derivan de los cantones. `DistanciaSeguridadTrenesStuds` queda como margen dentro
del cantón.

**Estado:** resuelto.

### H-16 · ¿Qué pasa si el pasajero sigue a bordo cuando el tren entra al portal?

**Resolución. Portal de retorno.** Cada portal (dirección Tepalcates en Línea A y dirección
Puebla en Línea 9) es un túnel corto que esconde una vuelta:

1. El tren entra al portal.
2. Pasa `TiempoRecorridoFueraRebanadaSegundos` fuera de la escena (propuesto 40 s).
3. Reaparece por la vía contraria con destino Pantitlán.

Si un pasajero va a bordo:

- La pantalla se funde a negro con el texto «El tren continúa fuera de la rebanada de prueba».
- El pasajero regresa con el tren.
- Su misión sigue activa con el tiempo corriendo.

El conductor jugador nunca entra al portal: su turno termina en Canal de San Juan y el tren pasa
a automático antes del portal, como ya decía la sección 10.4.

**Estado:** resuelto. Los textos nuevos están en H-38.

### H-17 · Pantitlán Línea 9 es terminal

**Problemas.**

- El letrero «Dirección Pantitlán» no aplica en la terminal.
- La ficha ADN describe dos andenes isla y tres vías, mientras los requerimientos hablan de un
  solo andén.

**Resolución.**

- **Letreros:** en Pantitlán L9 solo «Dirección Tacubaya».
- **Trenes que llegan:** muestran «Pantitlán» y anuncian «Fin de recorrido. Favor de
  desabordar.».
- **Geometría:** se construyen las tres vías y los dos andenes isla según el ADN.
- **Operación:** la rebanada opera una sola vía de servicio. Su número es un parámetro de la
  plantilla de terminal (`ViaServicioPantitlanL9`, propuesto: vía central) y queda **por
  confirmar** con foto o video de la operación real.

**Estado:** valor por defecto.

### H-18 · El lado de las puertas no está definido

**Resolución.** El lado se calcula de la geometría generada: el lado del andén respecto al
sentido de avance. Nunca se escribe a mano. Con circulación por la derecha:

- Andén isla → puertas a la izquierda (Agrícola Oriental y Canal de San Juan).
- Andenes laterales → puertas a la derecha (Pantitlán A).

**Valida.** Nube: prueba que comprueba el lado en las cuatro estaciones con tren. **Estado:**
resuelto.

### H-19 · Maniobra en la terminal Pantitlán A

**Problema.** La base no trae el trazo de vías de la terminal.

**Resolución.** Plantilla de terminal «cruce delantero»:

- un cruce de vías antes del andén;
- llegada alternada a cualquiera de las dos vías;
- salida desde la misma vía.

Queda por confirmar con referencia real en la Fase 01. Pantitlán A es terminal de dos andenes
laterales y dos vías centrales; eso sí está confirmado por la ficha de Wikipedia guardada en
`crudos/`.

**Estado:** valor por defecto.

### H-20 · Horario del turno y puntualidad

**Resolución.** El horario sale de la misma simulación del tren automático: el recorrido ideal
con aceleración, frenado y velocidad máxima de cada tramo, más `TiempoPuertasAbiertasSegundos`.
La puntualidad por estación es la diferencia contra ese horario, con ventana
`VentanaPuntualidadSegundos`.

**Estado:** resuelto.

### H-21 · Desconexión del conductor

**Resolución.** Se añade `TiempoGraciaDesconexionSegundos = 0`: el relevo a automático es
inmediato, como piden los requerimientos. Si el conductor reconecta, no recupera el tren.

**Estado:** resuelto.

---

## D. Datos

### H-22 · No se sabe dónde sale del túnel la Línea A

**Problema.** `tramos.csv` no dice qué parte de cada tramo es túnel, superficie o elevado.

**Resolución (tarea de datos, Fase 01).**

- Segmentar cada tramo de la red con las vías de OpenStreetMap (`railway=subway` con
  `tunnel=*`, `bridge=*` y `layer=*`).
- Validar contra los kilómetros oficiales por tipo de `lineas.csv` (Línea A: 2.041 km
  subterráneos y 15.151 km de superficie) con tolerancia por línea.
- Guardar el resultado en `datos/segmentos.csv`.

Hasta entonces, el portal del túnel de LA-01-02 va en una fracción provisional del tramo
(`FraccionPortalTunelLA0102 = 0.5`), marcada como provisional.

**Estado:** tarea de datos.

### H-23 · La traza es una línea central simplificada

**Problema.** La línea A tiene unos 115 puntos en 15 km, una sola línea central y no trae vías
de terminal.

**Resolución.**

1. Suavizado Catmull-Rom centrípeto, remuestreado cada `PasoRemuestreoTrazaMetros` (5 m en
   juego).
2. Prueba de radio mínimo de curva.
3. Doble vía por desplazamiento lateral de `EntreejeViasMetros` (3.6 m, escala de avatar).
4. Reanclaje de las estaciones tras el suavizado (ver H-08).

En la Fase 01 se compara la traza SGIRPC contra las vías de OSM. Si OSM es más fino en un tramo,
se usa su forma, siempre anclada a los puntos de estación oficiales.

**Estado:** resuelto, con tarea de datos.

### H-24 · Los "30 m" del transbordo Pantitlán A–9

**Problema.** Los puntos LA-01 y L9-01 coinciden con el **primer vértice de la polilínea** de su
línea en la capa SGIRPC. Son extremos de línea, no centros de andén comprobados; el README da
por hecho que lo son. El transbordo real es largo. Además, si el pasillo fuera un módulo de
tamaño fijo, su tiempo no cambiaría con la escala, y la sección 7 lo mide por escala.

**Resolución.**

- El largo del pasillo es un dato: `longitud_recorrido_m` de cada par de andenes, en
  `datos/pasillos.csv`. Se comprime con F (H-07).
- Su longitud mínima es la suma de los módulos que contiene: escaleras para subir del nivel
  subterráneo al elevado, torniquetes y vestíbulo.
- **Fase 01:** medir el recorrido A–9 con las rutas peatonales y escaleras de OSM en Pantitlán,
  o con una fuente publicada.
- **Provisional:** 316.7 m, la separación máxima entre puntos de Pantitlán que ya trae
  `correspondencias.csv`, marcado como provisional.

**Estado:** tarea de datos.

### H-25 · Falta el segundo color de la Línea B

**Resolución.** El verde está en la fuente ya descargada: `crudos/wikipedia_linea_B.wikitext.txt`
trae `color_título = #00843D`. Se añade la columna `color_hex_secundario` a `lineas.csv`
(B: `#00843D`; el resto vacío) en la Fase 01.

**Estado:** tarea de datos.

### H-26 · El ADN vive dentro de un script que se sobrescribe

**Problema.** El ADN está escrito en Python dentro de `llenar_adn_rebanada.py`, y
`construir_base.py` lo borra al regenerar. Así no escala a 195 estaciones.

**Resolución.**

- El ADN pasa a un archivo por estación: `datos/adn/<id>.json`, con esquema validado.
- `construir_base.py` lo mezcla por id y nunca lo borra.
- El script actual se usa una sola vez para migrar.

**Estado:** tarea de datos.

### H-27 · Hechos recientes sin verificar

**Problema.** No están confirmados:

- la reapertura de Auditorio remodelada el 2026-05-18;
- la investigación del método INEGI de noviembre de 2026;
- la flota y la composición actuales de cada línea.

**Resolución.** La Fase 01 los verifica con búsqueda web y deja la fuente. Lo que no se confirme
queda como «por confirmar» y no cambia el plan.

**Estado:** tarea de datos.

### H-28 · Erratas del core

**Correcciones.**

- La Línea 9 no pasa por Mixcoac (Mixcoac es de las Líneas 7 y 12).
- La Línea 12 es mixta: 11.4 km subterránea al poniente y 11.5 km elevada al oriente, según la
  propia tabla de `lineas.csv`.

**Estado:** aplicada en `core-v1.md`.

---

## E. Variables de configuración que faltaban

### H-29 · Variables nombradas en el texto pero ausentes de la sección 6, más las nuevas de este documento

| Variable | Propuesta | Motivo |
|---|---|---|
| `MetrosPorStud` | 0.28 | H-06 |
| `EscalasCandidatas` / `EscalaCandidataActiva` | {1.5, 2, 2.5} / 2 | H-07 |
| `HuecoMinimoEntreAndenesMetros` | 60 | H-07 |
| `LongitudAndenMetros`, `LongitudCarroMetros`, `CantidadCochesTren` | 150, 16.6, 9 | H-11 |
| `FactorFrenteCercano` | 1/√F | H-13 |
| `TasaSimulacionServidorHz` | 10 | H-14 |
| `LongitudCantonMetros` | 400 (real, comprimido con F) | H-15 |
| `TiempoRecorridoFueraRebanadaSegundos` | 40 | H-16 |
| `ViaServicioPantitlanL9` | central | H-17 |
| `TiempoGraciaDesconexionSegundos` | 0 | H-21 |
| `FraccionPortalTunelLA0102` | 0.5 (provisional) | H-22 |
| `PasoRemuestreoTrazaMetros`, `EntreejeViasMetros`, `RadioMinimoCurvaMetros` | 5, 3.6, 80 | H-23 |
| `MultiplicadorRecompensaEvento` | 1.25 | La sección 10.5.4 menciona un "bono de hora pico" que no existe en `Config` |
| `MultiplicadorRecompensaHoraPico` | 1.25 | Core, sección 8 |
| `TopeGlobalNPC` | 120 por servidor, 40 por estación | Sección 13.1, valor sin variable |
| `FranjasHorarias` | apertura 05:00, pico 06:30–09:30, valle, pico 17:30–20:30, cierre 24:00 | Sección 6.5, franjas sin definir |
| `ProbabilidadEventoLluvia`, `ProbabilidadObjetoEnVias` | por minuto de juego: 0.02 y 0.03 | La unidad no estaba definida |
| `FrenazoAfectaJugadores`, `EnfriamientoFrenazoSegundos`, `DuracionTropiezoJugadorSegundos` | true, 8, 1.0 | H-31 |

Todos los números de esta tabla son propuestas iniciales. La especificación de la Fase 02 los
fija con su nota y las fases siguientes los ajustan dentro de `Config`.

**Estado:** resuelto.

---

## F. Juego, riesgos y textos

### H-30 · Misiones de transbordo

**Problema.** «Agrícola Oriental a Pantitlán con transbordo a Línea 9» termina en el andén de
Línea 9, así que no obliga a subir al tren de Línea 9.

**Resolución.** Se mantienen así: prueban el pasillo. Si el pasajero aborda el tren de Línea 9
dentro del tiempo, gana el bono `RecompensaTransbordoPesos` completo; si solo llega al andén,
gana la mitad.

**Estado:** resuelto.

### H-31 · El frenazo puede usarse para molestar

**Problema.** Si el frenazo tira a los jugadores, un conductor puede usarlo para molestar en
multijugador.

**Resolución.**

- Los NPC caen y se levantan.
- Los jugadores solo **tropiezan**: animación de `DuracionTropiezoJugadorSegundos`, sin perder
  el control más de ese tiempo y sin empuje.
- Hay un enfriamiento entre tropiezos, y la penalización se cuenta una vez por frenazo.
- Se puede desactivar con `FrenazoAfectaJugadores`.
- El freno de emergencia justificado por un evento activo no penaliza el frenazo, pero tampoco
  da los puntos del evento.

**Estado:** resuelto.

### H-32 · Probabilidades sin unidad

**Resolución.** Todas las probabilidades de evento son por minuto de reloj de juego y por línea.

**Estado:** resuelto.

### H-33 · Nombre, logotipo e iconografía

**Problema.** El STC registra su iconografía y tipografía, como reconoce la propia ficha ADN. El
nombre "Metro CDMX" y la librea también pueden ser marcas.

**Resolución durante el desarrollo:**

- Título de trabajo sin cambios.
- Ningún logotipo, tipografía ni pictograma oficial calcado.
- Pictogramas propios y simplificados desde la descripción textual.
- Aviso de proyecto no afiliado al STC en la pantalla de créditos.

**Antes de cualquier publicación pública:** puerta de decisión del dueño sobre nombre y
pictogramas. Esto no es asesoría legal; si el juego se monetiza, conviene revisarlo con alguien
que la dé.

**Estado:** decide el dueño, antes de publicar.

### H-34 · Atribuciones de datos abiertos

**Resolución.** Si entra cualquier dato de OpenStreetMap o de Microsoft Building Footprints
(licencia ODbL), el juego muestra una pantalla de créditos:

- «© Colaboradores de OpenStreetMap (ODbL)»
- Microsoft (ODbL)
- INEGI, según sus términos
- Copernicus DEM, si se usa

`docs/atribuciones.md` lleva el registro por fuente.

**Estado:** resuelto.

### H-35 · Límite de triángulos por malla

**Resolución.** Cada malla importada lleva como máximo 20 000 triángulos; es el límite de
importación más citado por personal de Roblox
([DevForum](https://devforum.roblox.com/t/3d-importer-support-for-gltf-files-beta/2320761/15)).
Se verifica en la Fase 11. Los bloques de ciudad se parten en varias mallas por bloque y
material, y el presupuesto por bloque suma todas sus mallas.

**Estado:** resuelto.

### H-36 · Subida de mallas y audio a Roblox

**Problema.** Subir archivos a Roblox necesita una cuenta.

**Resolución.** Hay dos caminos:

- La sesión Studio los importa.
- Claude los sube con la API de Open Cloud usando una clave del dueño, guardada como secreto del
  entorno y nunca en el chat.

**Estado:** decide el dueño, en la Fase 11.

### H-37 · Voz de los anuncios

**Resolución.** Los anuncios se generan fuera de Roblox con un sintetizador de voz de licencia
abierta. Se registra la licencia de la voz usada. Si Roblox ofrece voz sintetizada en el motor al
llegar a la Fase 16, se compara.

**Estado:** resuelto. La elección de voz la decide el dueño en la Fase 16.

**Fase 16 (2026-12-16).** Roblox sí ofrece voz en el motor (`AudioTextToSpeech`). Se usa por
defecto, con respaldo de archivos generados con espeak-ng (licencia abierta). Ver
`docs/decisiones.md`.

### H-38 · Textos nuevos que piden las resoluciones

| Clave | Texto |
|---|---|
| Portal con pasajero a bordo | «El tren continúa fuera de la rebanada de prueba» |
| Llegada a terminal | «Fin de recorrido. Favor de desabordar.» |
| Destino en tren que llega a Pantitlán L9 | «Pantitlán» |
| Aviso de restricción de transbordo parcial | «Transbordo completo: aborda el tren de Línea 9 para ganar el bono» |
| Créditos | «Proyecto de fans no afiliado al Sistema de Transporte Colectivo» |
| Tropiezo por frenazo | «¡Frenazo! Sujétate.» |

**Estado:** propuesta. Entran a la sección 11 en la Fase 17.

---

## G. Conducción y capacitación (agregado el 2026-12-15)

Por decisión del dueño, la conducción es pilar del juego con doble propósito. El detalle está en
`conduccion-y-capacitacion.md`, con la evidencia de `investigacion/conduccion-y-material-rodante.md`.

### H-39 · Muse trató la conducción como un simulador genérico

**Resolución.** Arquitectura de tres capas (tren, sistema de control y línea) con dinámica propia
por tren, y modo juego y modo capacitación sobre el mismo motor.

**Estado:** resuelto.

### H-40 · La Línea A no usa el pilotaje genérico

**Problema.** Los requerimientos asumían una conducción genérica.

**Resolución.** La Línea A usa **SACEM**: modos PA, CMC y MAV, con VISUCAB en cabina. El tren de
la rebanada es el **FM-86**, el mejor documentado; el FE-07 es la segunda flota, con datos
provisionales.

**Estado:** resuelto.

### H-41 · Los controles de la sección 10.7 eran genéricos

**Problema.** W/S para acelerar y frenar, y Q/E para abrir puertas directamente.

**Resolución.**

- Manipulador real de 13 posiciones con **arillo de hombre muerto (FU a 3 s)**.
- Secuencia real de puertas: lado → OA por debajo de 24 km/h → apertura a 6 km/h o menos → V →
  FD.
- Mapeo para PC, celular (el pulgar sobre la palanca es el arillo) y gamepad.

**Estado:** resuelto.

### H-42 · Faltaba el regulador del PCC

**Resolución.**

- Regulador simulado que autoriza modos, impone el Despacho Bajo Orden (DBO) y declara la
  marcha de seguridad.
- En capacitación, un instructor puede jugar el puesto del PCC.
- Toda degradación de modo requiere autorización, como en el STC.

**Estado:** resuelto.

### H-43 · La calificación de la sección 6.4 solo servía al modo juego

**Resolución.** Se agrega la evaluación por procedimiento, con la plantilla del registrador DAM
de SACEM, un informe y una repetición determinista (Fase 09B).

**Estado:** resuelto.

### H-44 · La lluvia no conectaba con un procedimiento real

**Resolución.** La lluvia lleva a la marcha de seguridad, declarada por el PCC: MAV o CMR, con
35 km/h en recta y 15 km/h en curva, y adherencia mojada. En capacitación, no seguirla es falta
grave.

**Estado:** resuelto.

### H-45 · Riesgos del doble propósito

**Resolución.**

- Aviso de que no sustituye la formación del INCADE.
- Sin «certificaciones».
- No publicar procedimientos sensibles.
- Registro local a la sesión, sin datos nominales.
- Accidentes reales solo como escenarios inspirados.

**Estado:** resuelto.

### H-46 · Faltan datos de los trenes nuevos

**Problema.** La cabina y la dinámica del NM-22, el NM-16, el FE-07 y el FE-10 no son públicas.

**Resolución.** Aproximación declarada y rotulada PROVISIONAL. El camino para conseguirlos es
una colaboración con el INCADE.

**Estado:** decide el dueño.

**Decisiones del dueño que agrega este bloque:**

| Decisión | Recomendación |
|---|---|
| Arillo activo por defecto en el modo juego | Sí, desactivable en Asistencias |
| Colaboración con el INCADE | Buscarla después de la Fase 09B, con la rebanada como demostración |
| Registros nominales en capacitación | No, hasta tener revisión legal |

### H-47 · El relieve cercano: cerros junto a las líneas (agregado el 2026-12-15)

**Problema.** El plan ponía las sierras y los volcanes solo en la banda lejana (> 12 km). Pero hay
cerros a menos de 1.5 km de la vía, y son de lo más reconocible del viaje: el Cerro del Marqués
(Peñón Viejo) junto a la Línea A, el Peñón de los Baños junto a Oceanía, el Cerro de la Estrella
junto a la Línea 8 y el Tepeyac junto a Martín Carrera. El Ajusco se ve desde Universidad.

**Resolución.** Relieve desde el DEM (Terrain Tiles públicos de AWS, con atribución) como capa
propia de la Fase 11, una sola para toda la red, con altura sobre el fondo del valle. En las
bandas 2 y 3, distancia y altura comprimidas con F (ángulo real); en la banda 1, posición como la
ciudad y altura con F, ajustada con capturas en la Fase 12. Detalle en vista-ciudad §6.5.

**Valida.** Nube: render N4 desde Canal de San Juan al oriente (el Marqués) y al sur (la
Estrella). Dueño: reconocimiento visual. **Estado:** resuelto en el plan; se construye en las
Fases 11 y 12.

---

## Resumen de lo que decide el dueño

| Decisión | Propuesta por defecto | Cuándo |
|---|---|---|
| Escala F | 2 (candidatas 1.5, 2 y 2.5) | Cierre de la Fase 03 |
| Tiempo objetivo entre estaciones | 45–75 s | Cierre de la Fase 03 |
| Ciudad: hipótesis A o B | A | Cierre de la Fase 03 |
| Largo de tren | 9 carros reales | Cierre de la Fase 03 |
| Vía de servicio en Pantitlán L9 | Central | Fase 06, con referencia |
| Subida de mallas y audio | Sesión Studio o clave Open Cloud | Fase 11 |
| Voz de anuncios | Voz abierta generada | Fase 16 |
| Nombre y pictogramas | Título de trabajo, pictogramas propios | Antes de publicar |
| Arillo activo en el modo juego | Sí, desactivable | Fase 09 |
| Colaboración con el INCADE | Después de la Fase 09B | Fase 19 |
| Registros nominales en capacitación | No, sin revisión legal | Fase 09B |
