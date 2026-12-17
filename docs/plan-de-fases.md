# Metro CDMX: Hora Pico — Plan de fases de la rebanada de prueba

Reemplaza la sección 14 de `requerimientos-rebanada-prueba.md`. Las razones están en
`resolucion-huecos.md` (H-01).

Hay 21 fases, de la 00 a la 19 más la 09B (modo capacitación, agregada el 2026-12-15), en este
orden de prioridad:

1. Primero lo que más riesgo tiene: datos, escala y tren.
2. Después el juego: pasajero, NPC, conductor y eventos.
3. Al final lo que se ve y se oye: estaciones con ADN, ciudad real, arquetipos y audio.
4. Al cierre, rendimiento y reporte.

Cada fase tiene especificación propia en `docs/fases/fase-NN-*.md`, escrita y aprobada antes de
empezarla (ver `flujo-de-trabajo.md`). La investigación de vista de ciudad, alturas, tráfico,
referencias reconocibles y horizonte lejano está en `vista-ciudad-por-linea.md`.

**Plan aprobado por el dueño el 2026-12-14.**

**Columnas de cada fase:**

- **Nube:** lo que Claude construye y verifica solo, en la nube.
- **Studio:** lo que verifica la sesión de Windows con Roblox Studio.
- **Dueño:** lo que te toca a ti.

Las preguntas de la sección 1 de los requerimientos (P1 a P7) se marcan donde se responden.

---

## Mapa de dependencias

```
00 Herramientas ─► 01 Datos v2 ─► 02 Núcleo compartido ─► 03 Escala en gris ──┬─► 04 Motor de tren ─► 05 Servicio automático ─┬─► 07 Pasajero ─► 08 NPC ─┐
                                                                              │                                              │                          ├─► 09 Conductor ─► 10 Eventos ─► 09B Capacitación ─┐
                                                                              │                                              └─► 06 Estaciones A y 9 ───┘                                 │
                                                                              ├─► 11 Pipeline de ciudad (Python + Blender) ─► 12 Ciudad integrada en Línea A ─────────────────────────────┤
                                                                              │                                                 ├─► 13 Arquetipo Jamaica L4                            │
                                                                              │                                                 ├─► 14 Arquetipo Auditorio L7 (solo necesita 06)        │
                                                                              │                                                 └─► 15 Corredor B Ecatepec                              │
                                                                              └─► 16 Audio (desde 05) ──────────────────────────────────────────────────────────────────────────────────┤
                                                                                                                                                       17 HUD final ─► 18 Rendimiento ─► 19 Cierre
```

**Fases que pueden ir en paralelo**, sin tocar los mismos archivos:

- **Bloque de juego:** 04 → 05 → 07 → 08 → 09 → 10 → 09B (`src/` de tren, servicio, pasajero,
  NPC, conductor, eventos y capacitación).
- **Bloque de ciudad:** 11 → 12 → 15 (`tools/ciudad/`, `assets/ciudad/` y el generador de ciudad).
- **Bloque de estaciones:** 06 → 13 → 14 (generador de estaciones y familias).
- **Audio:** 16, desde que exista 05.

---

## Fase 00 — Herramientas, repositorio y arnés de pruebas

**Objetivo.** Que cualquier sesión de Claude pueda construir, probar y entregar sin Studio.

**Nube:**

1. Estructura del repositorio (ver `flujo-de-trabajo.md` §4) con `CLAUDE.md`, `default.project.json` y
   `rokit.toml`.
2. StyLua y Selene configurados, y Luau en modo estricto.
3. Instalación reproducible de Lune y Rojo en la nube (compilados desde crates.io, porque las
   descargas de GitHub están bloqueadas en la red de la sesión). El script de configuración del
   entorno lo instala en cada sesión nueva.
4. **Arnés de pruebas con Lune:** carga los módulos tal como Roblox los requiere
   (`require(script.Parent.X)`) emulando el árbol de Rojo, e inyecta los tipos de datos de
   Roblox (`Vector3`, `CFrame`, `Instance`) desde `@lune/roblox`.
5. **Construcción de escena fuera de Roblox:** ejecutar los generadores en un DataModel de Lune
   y guardar un `.rbxl`.
6. **Visor de evidencia:** exportar la geometría generada a JSON y fotografiarla en Chromium sin
   pantalla con three.js (vista cenital, desde cabina y desde andén).
7. **GitHub Actions:** formato, análisis, pruebas con Lune, validación de datos y `rojo build`
   en cada pull request.

**Studio:** clonar el repositorio, conectar Rojo y comprobar que el lugar vacío sincroniza sin
errores.

**Dueño:** aprobar el flujo y dar acceso al repositorio a la nube (ver `flujo-de-trabajo.md` §10).

**Salida:** CI en verde con una prueba de ejemplo por cada nivel de `pruebas-en-la-nube.md`.

---

## Fase 01 — Datos v2

**Objetivo.** Cerrar los huecos de datos H-22 a H-27.

**Nube:**

1. Segmentar cada tramo en túnel, superficie o elevado desde las vías de OpenStreetMap, con
   validación contra los kilómetros oficiales por línea. Resultado: `datos/segmentos.csv`.
2. Comparar la traza SGIRPC contra las vías de OSM; usar la forma más fina por tramo, anclada a
   los puntos oficiales.
3. Medir los pasillos de correspondencia de la rebanada (Pantitlán A–9 y Jamaica 4–9).
   Resultado: `datos/pasillos.csv`.
4. Añadir `color_hex_secundario` a `lineas.csv` (Línea B `#00843D`).
5. Pasar el ADN a `datos/adn/<id>.json` con esquema validado; `construir_base.py` lo mezcla y
   nunca lo borra.
6. Verificar en la web los hechos recientes: reapertura de Auditorio, método INEGI y flota por
   línea.
7. Buscar referencias del trazo de vías de las terminales Pantitlán A y L9.
8. **Validador de factibilidad de escala** sobre los 183 tramos (H-07), dentro de CI.

**Dueño:** permitir los hosts de datos que pida la fase (OSM y, si hace falta, INEGI).

**Salida:** `reporte-validacion.md` v2 sin errores bloqueantes y huecos de datos cerrados o
marcados con fuente.

---

## Fase 02 — Núcleo compartido

**Objetivo.** Los módulos que todo lo demás usa.

**Nube:**

1. Importador → `src/shared/DatosRed.luau` generado, con encabezado, fecha, hash de los datos y
   validaciones que detienen la generación nombrando registro y campo.
2. `Config` completo: sección 6 más H-29, cada variable con propósito, valor y nota.
3. `Escala`: metros reales → studs; plano x/y → mundo; candidatas intercambiables en caliente.
4. `Traza`:
   - suavizado y remuestreo;
   - cadenamiento y posición y rumbo por distancia;
   - doble vía por desplazamiento lateral;
   - reanclaje de estaciones y ajuste exacto de cada tramo a `distancia / F`.
5. `Textos`: todos los textos de la sección 11 más los de H-38, sin cadenas sueltas en otros
   módulos.
6. Pruebas:
   - proporción 1556.4 : 1247.2 en las tres escalas;
   - factibilidad;
   - rumbo continuo;
   - radio mínimo de curva;
   - simetría de correspondencias.

**Studio:** la escena de la Fase 0 original: traza, puntos de estación y recorrido con cámara
libre.

**Salida:** responde la revisión de la Fase 0 de los requerimientos (distancias y proporciones
contra la sección 3).

---

## Fase 03 — Escala en gris (P1, P2)

**Objetivo.** Decidir la escala con la mínima construcción posible.

**Nube:**

1. Generador de vía en gris: doble vía, túnel con portal (fracción provisional o segmento de la
   Fase 01), superficie, viaducto de Línea 9 y portales de retorno.
2. Andenes caja a tamaño real (150 m), pasillo A–9 caja con escaleras caja.
3. Tren automático simple sobre la traza (solo cinemática, sin interior).
4. Ciudad de cajas en las hipótesis A y B de H-13, desde huellas de OSM si ya existen o desde
   manzanas sintéticas por densidad.
5. Las tres escalas candidatas regenerables desde el menú de pruebas.
6. Tabla de mediciones por escala:
   - tiempos de viaje por tramo (simulados y en servidor);
   - tiempo de transbordo caminando a velocidad de avatar;
   - conteos de instancias;
   - renders desde la cabina en Agrícola Oriental y Canal de San Juan.

**Studio:**

- Recorrer las tres escalas como pasajero, de pie en el tren, y en cámara de cabina.
- Medir cuadros por segundo con el emulador de dispositivo.
- Capturas.

**Dueño:**

- Jugar la rama.
- Probar en tu celular.
- Elegir F, el tiempo objetivo, la hipótesis de ciudad y el largo del tren (puerta de decisión).

**Salida:** decisión de escala registrada en `docs/decisiones.md`. Las demás escalas se retiran
del código.

---

## Fase 04 — Motor de tren (P6)

**Objetivo.** El riesgo técnico mayor de Roblox, resuelto antes de construir encima.

**Nube:**

1. Simulación 1D en el servidor a paso fijo (H-14):
   - estado y cinemática;
   - velocidad máxima por tramo y por tipo de segmento;
   - frenado de servicio y de emergencia;
   - parada alineada.
2. Cantones y señales (H-15), portales de retorno (H-16) y maniobra en terminal (H-19).
3. Réplica compacta con marca de tiempo; cliente que dibuja los coches desde la traza con
   extrapolación y corrección suave.
4. Puertas: estado en el servidor y lado calculado de la geometría (H-18); paneles y colisión en
   el cliente.
5. Jugador a bordo: plataforma móvil en el cliente, posición relativa publicada, validación en el
   servidor y dibujo relativo de otros jugadores.
6. Pruebas Lune:
   - determinismo (misma entrada, mismo estado);
   - parada dentro de `ToleranciaParadaStuds`;
   - no hay alcance entre trenes;
   - el portal devuelve el tren a la vía contraria;
   - abordaje inválido rechazado;
   - simulación de 8 clientes virtuales con latencia y pérdida.

**Studio:** servidor local con 2 a 4 clientes y latencia simulada:

- caminar dentro del tren en curva y en frenado;
- dos jugadores en el mismo coche se ven estables entre sí;
- grabación.

**Dueño:** la sensación de ir de pie en el tren.

---

## Fase 05 — Servicio automático y red viva

**Nube:**

1. Intervalos por sentido y entrada y salida por portales.
2. Reloj del día de juego con franjas horarias (H-29).
3. Horario ideal por simulación (H-20).
4. Pantallas de andén: próximo tren, destino y avisos, como datos replicados más su dibujo.
5. Anuncios en texto (el audio llega en la Fase 16).
6. Estado inicial para jugadores que entran a un servidor en curso.
7. Pruebas:
   - 2 horas de juego simuladas sin trenes atascados;
   - intervalos dentro de tolerancia;
   - el horario coincide con la simulación.

**Studio:** 20 minutos de servicio con un solo jugador observando; reentrada a mitad de servicio.

---

## Fase 06 — Estaciones de Línea A y Línea 9 con ADN (P3)

**Nube:**

1. Familias constructivas:
   - A superficie (bóveda, triadas de tubos rojos, cerámica azul, mezzanine con puentes
     amarillos);
   - A subterránea (Pantitlán: nave, lucernario, andén porticado);
   - 9 elevada terminal (tres vías y dos islas).
2. Parámetros desde `datos/adn/`, con provisionales y por confirmar marcados (H-03).
3. Señalización:
   - nombres;
   - direcciones (H-17);
   - franjas de color;
   - mapa esquemático de la rebanada con el resto de la red atenuado;
   - pictogramas propios (H-33).
4. Pasillo de transbordo A–9 jugable, con accesos a Líneas 1 y 5 cerrados y señalizados.
5. Vestíbulos, torniquetes, taquillas, escaleras y escaleras eléctricas, salidas cerradas y
   barreras.
6. Lista de pendientes visuales generada automáticamente.
7. Renders por estación lado a lado con las fotos de referencia de la ficha ADN.

**Studio:** recorrido caminable vestíbulo → andén A → transbordo → andén 9, con capturas por
estación.

**Dueño:** reconocimiento visual («¿se ve como Agrícola Oriental?») y la lista de provisionales.

---

## Fase 07 — Pasajero (P5)

**Nube:**

1. Spawn en el vestíbulo de Pantitlán A, pantalla inicial y menú de rol.
2. Misiones de ruta (las cuatro de la sección 10.2 más las generadas), hora límite, recompensa,
   dirección incorrecta, transbordo (H-30) y llegada por radio.
3. Misión secundaria de objeto perdido.
4. Guardado mínimo con migraciones versionadas (ProfileStore vía Wally o el equivalente vigente,
   verificado en la web al especificar).
5. HUD de pasajero con los textos exactos.
6. Pruebas:
   - cálculo de hora límite y recompensa;
   - estados de misión (aceptada, en curso, completada, vencida, abandonada);
   - guardado y migración;
   - desconexión a bordo.

**Studio:** misión completada y misión vencida, grabadas, solo y con dos clientes.

**Dueño:** ¿el loop se entiende sin ayuda?

---

## Fase 08 — NPC pasajeros

**Nube:**

1. NPC sin Humanoid (modelo compartido y animaciones reutilizadas), dibujados en el cliente.
2. Ocupación y destino lógicos en el servidor.
3. Densidad por estación y franja, con `TopeGlobalNPC`.
4. Flujo: esperar detrás de la línea amarilla → bajar primero → abordar por puertas →
   sentarse o ir de pie → bajar → salir o transbordar.
5. Tren lleno (sección 10.2.10) y transbordo saturado.
6. Pruebas:
   - nunca bloquean una puerta más de N segundos;
   - la ocupación cuadra;
   - el tren lleno detiene el abordaje.

**Studio:** hora pico en Pantitlán con medición de cuadros por segundo.

---

## Fase 09 — Conductor: cabina, SACEM y PCC (P5, P6)

> Reescrita el 2026-12-15: la conducción es pilar del juego con doble propósito. Ver
> `conduccion-y-capacitacion.md` y `fases/fase-09-conductor.md`.

**Nube:**

1. Fichas FM-86 y FE-07 y sistema SACEM como datos.
2. Dinámica por tren: señal P, curvas, adherencia, jerk y conjugación.
3. Cabina del FM-86 con VISUCAB.
4. Manipulador de 13 posiciones con arillo de hombre muerto (PC, celular y gamepad).
5. Modos PA, CMC y MAV.
6. Regulador del PCC simulado.
7. Puertas con la secuencia real.
8. Calificación del modo juego, turnos y relevo.

**Studio:** turnos con el FM-86 y el FE-07, el arillo, la sobrevelocidad, las puertas y la
desconexión.

**Dueño:** ¿se siente como conducir un tren de verdad?

---

## Fase 09B — Modo capacitación

**Nube:**

1. Escenarios C1–C10 de la Línea A como datos.
2. Evaluación por procedimiento con la plantilla del registrador DAM.
3. Informe y repetición deterministas.
4. Regulador IA con errores a propósito.
5. Panel de instructor en servidores privados.
6. Privacidad del registro.
7. Aviso de que no sustituye la formación oficial.

**Studio:** escenarios, e instructor y aprendiz en 2 clientes.

**Dueño:** ¿enseña? Y la decisión sobre una colaboración con el INCADE.

---

## Fase 10 — Eventos

**Nube:**

1. Lluvia con inundación: nubes, lluvia y sonido como gancho para la Fase 16, nivel de agua en
   el segmento bajo, reflejo y salpicadura, `FactorVelocidadInundacion`, anuncios de inicio y
   restablecimiento, y `MultiplicadorRecompensaEvento`.
2. Objeto en vías: aparición, anuncio, frenado del tren automático, puntos del conductor que
   frena a tiempo, personal NPC que lo retira y emergencia automática si no frena.
3. Activación manual desde el menú de pruebas.
4. Pruebas de máquina de estados de cada evento y de su efecto en servicio y misiones.

**Studio:** los dos eventos activados desde el menú, con capturas desde el tren y el andén.

---

## Fase 11 — Pipeline de ciudad fuera de Studio (P4)

**Objetivo.** Responder qué fuente de edificios es más fiel por zona.

**Nube:**

1. Descarga y recorte del corredor visible (Línea A en superficie, alrededor de Pantitlán L9,
   Jamaica y corredor B) de:
   - OpenStreetMap;
   - Microsoft Global ML Building Footprints;
   - método INEGI, si su cobertura alcanza;
   - Copernicus DEM para cerros.
2. Comparación por zona:
   - conteo de edificios;
   - huellas fusionadas (manzanas gigantes como defecto);
   - alturas plausibles;
   - costo de triángulos;
   - renders contra fotos de referencia con licencia.
3. Blender sin interfaz (Python `bpy`): extrusión, mapeo de capa cercana (H-13), fusión por
   bloque y material, mallas de hasta 20 000 triángulos (H-35), atlas y exportación.
4. Registro de licencias en `docs/atribuciones.md` (H-34).

**Dueño:**

- Elegir la fuente por zona, viendo los renders.
- Decidir cómo se suben las mallas (H-36).

---

## Fase 12 — Ciudad integrada en Línea A y Pantitlán L9

**Nube:**

1. Importar las mallas (o colocarlas por Open Cloud).
2. Capas cercana, media y lejana por bloque con streaming.
3. Tráfico de fondo, detalle de identidad (tinacos, antenas, camellones), luz del día por
   franja y el puente del Periférico en Canal de San Juan.
4. Lista de verificación de referencias de la sección 9.3: confirmadas y no confirmadas, con
   fuente.
5. Presupuestos por bloque verificados al generar.

**Studio:** capturas desde el tren y desde el andén de Línea 9; cuadros por segundo en el
emulador de celular.

**Dueño:** ¿se reconoce la zona?

---

## Fase 13 — Arquetipo Jamaica Línea 4

Familia elevada prefabricada, viaducto con tren de paso que para y abre puertas, vestíbulo bajo
el viaducto, correspondencia con Línea 9 cerrada y entorno de mercado en la capa cercana.

- **Nube:** generación, renders y presupuestos.
- **Studio:** recorrido y capturas.
- **Dueño:** ¿se reconoce como estación elevada de Línea 4?

---

## Fase 14 — Arquetipo Auditorio Línea 7

Familia de túnel profundo: caverna, accesos largos con escaleras y escaleras eléctricas,
vestíbulo profundo, paleta de la remodelación 2026 si la Fase 01 la confirma, paneles de arte
simplificados y tren de paso.

- **Nube:** generación, renders y presupuestos.
- **Studio:** recorrido y capturas.
- **Dueño:** ¿se reconoce como estación profunda de Línea 7?

---

## Fase 15 — Corredor B en Ecatepec

Generación sin juego: traza de superficie, estaciones como volumen simple con colores de la
Línea B y ciudad densa de periferia por capas, usando la fuente elegida en la Fase 11. Se visita
con cámara libre.

- **Nube:** generación, renders y conteos.
- **Studio:** cuadros por segundo en el bloque más denso.

---

## Fase 16 — Audio

**Nube:**

1. Anuncios de estación, de correspondencia y de evento con voz sintetizada de licencia abierta
   (H-37).
2. Puertas, aviso de cierre, arranque, frenados y claxon.
3. Ambientes por zona, lluvia por fase del evento, pasos, torniquetes y murmullo según densidad.
4. Registro de licencias.

**Dueño:** elegir la voz y subir el audio, o dar acceso para subirlo.

**Studio:** mezcla y volúmenes en recorrido.

---

## Fase 17 — HUD final, textos y menú de pruebas

**Nube:**

1. Textos exactos de la sección 11 más los de H-38, con prueba que compara cada cadena en
   pantalla contra `Textos`.
2. Pantalla «Cómo jugar».
3. Controles móviles completos.
4. Menú de pruebas completo (sección 11.5).
5. Pantalla de créditos y atribuciones.

**Studio:** revisión en resoluciones de celular, tableta y PC.

---

## Fase 18 — Rendimiento y endurecimiento (P7)

**Nube:**

1. Reporte de presupuestos por bloque.
2. Identificación del bloque más denso.
3. Estimación de ancho de banda de réplica por jugador.
4. Pruebas de carga lógica: 30 jugadores virtuales, lluvia y hora pico.

**Studio:**

- servidor local con el máximo de clientes;
- MicroProfiler;
- memoria por categoría;
- emulador de gama baja.

**Dueño:** celular de gama media y de gama baja recorriendo como pasajero y como conductor, con
cuadros por segundo y memoria (la fase deja una guía de un minuto para medirlo).

---

## Fase 19 — Cierre de la rebanada

Reporte de la sección 16 de los requerimientos:

1. escala elegida;
2. variables de configuración;
3. provisionales;
4. fuentes de ciudad por zona;
5. referencias confirmadas y no confirmadas;
6. presupuestos alcanzados;
7. huecos de datos;
8. riesgos para generar las 12 líneas.

Más el checklist de la sección 15 con su evidencia.

**Dueño:** aprobación final de la rebanada.

---

## Después de la rebanada: plan de la red completa (R01–R10)

Propuesto en la Fase 19 con su evidencia (`docs/reporte-rebanada.md` §6), pendiente de aprobación
del dueño. Cada fase tiene su especificación en `docs/fases/fase-RNN-*.md`.

| Fase | Especificación | Depende de |
|---|---|---|
| R01 · Grafo de vías y servicio de las 12 líneas | `fase-R01-red-de-vias.md` | rebanada |
| R02 · Arquitectura del mundo (lugar único o por zonas) | `fase-R02-arquitectura-mundo.md` | R01 |
| R03 · ADN de las estaciones de la red | `fase-R03-adn-red.md` | en paralelo |
| R04 · Familias de estación faltantes | `fase-R04-familias.md` | R01, R02, R03 parcial |
| R05 · Correspondencias grandes | `fase-R05-correspondencias.md` | R04 |
| R06 · Ciudad de la red completa | `fase-R06-ciudad-red.md` | R02 |
| R07 · Trenes y sistemas de control por línea | `fase-R07-trenes-control.md` | R01 |
| R08 · Eventos por línea | `fase-R08-eventos-linea.md` | R01 |
| R09 · Juego en la red completa | `fase-R09-juego-red.md` | R01, R05 |
| R10 · Lanzamiento | `fase-R10-lanzamiento.md` | todas |

Orden sugerido: R01 → R02 (decisión del mundo) → R04, R06, R07 y R08 en paralelo con R03 → R05 →
R09 → R10. Las estaciones insignia hechas a mano y los lugares emblemáticos entran en R05 y R06.
