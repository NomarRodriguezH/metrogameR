# Prompt inicial para la IA implementadora — Rebanada de prueba Metro CDMX: Hora Pico

> **Nota de revisión (2026-12-14):** este prompt queda reemplazado por `CLAUDE.md`, `docs/flujo-de-trabajo.md` y `docs/plan-de-fases.md`. Sus fases 0 a 7 ya no rigen; se conserva como registro.

Copia y pega el bloque siguiente como primer mensaje, adjuntando o dando acceso a los archivos listados en el propio bloque.

---

Vas a implementar la rebanada de prueba de un juego de Roblox llamado **Metro CDMX: Hora Pico**. Es un simulador jugable del Metro de la Ciudad de México con red fiel en proporción, ciudad exterior visible y reconocible, rol pasajero con misiones y rol conductor con turnos. Esta rebanada prueba el sistema completo en pequeño antes de generar las 12 líneas.

## Lee primero, en este orden

1. `requerimientos-rebanada-prueba.md` — el documento que manda. Define alcance, flujo paso a paso, textos exactos, fases y criterios de aceptación.
2. `adn-rebanada.md` — la ficha visual de las seis estaciones con interior: tipo de andén, paleta, materiales, cubierta, arte, referencias con licencia y campos provisionales marcados.
3. `core-v1.md` — el concepto completo del juego y la regla de fidelidad de la red.
4. `ejecucion-tecnica-v1.md` — cómo se construye: datos abiertos, ADN por estación, ciudad por capas, rendimiento.
5. `datos/README.md` y `datos/reporte-validacion.md` — diccionario de la base de datos, fuentes, licencias y limitaciones.
6. `datos/estaciones.csv`, `datos/lineas.csv`, `datos/tramos.csv`, `datos/correspondencias.csv` — los datos reales. La rebanada usa los ids `LA-01`, `LA-02`, `LA-03`, `L9-01`, `L7-08`, `L4-02`, `LB-17`, `LB-18` y `LB-19`.

Si algo del core o del anexo contradice los requerimientos de la rebanada, mandan los requerimientos de la rebanada para este alcance.

## Alcance de esta entrega

- Tramo jugable continuo de Línea A: Pantitlán – Agrícola Oriental – Canal de San Juan, con correspondencia caminable en Pantitlán hacia el andén de Línea 9.
- Dos estaciones arquetipo alcanzables por menú interno de pruebas: Auditorio de Línea 7 y Jamaica de Línea 4.
- Corredor Múzquiz – Ecatepec – Olímpica de Línea B solo como prueba de generación de ciudad densa, sin gameplay.
- Pasajero con misión de ruta y misión secundaria, conductor con turno completo y calificación, trenes automáticos, NPC, evento de lluvia con inundación y evento de objeto en vías.
- Ciudad exterior visible en el corredor de superficie y elevado. Fuera del Metro no se juega; las salidas a la calle van cerradas y señalizadas.

## Reglas que rigen todo el trabajo

1. **Datos primero.** Nombres, orden, coordenadas, distancias, colores, tipos de estación y correspondencias salen de la base de datos por un importador que genera el módulo de datos del juego. Ningún valor de red se escribe a mano en código de juego.
2. **Proporciones reales.** La geografía se comprime con un solo factor uniforme. El tramo Pantitlán – Agrícola Oriental mide 1556.4 m reales y Agrícola Oriental – Canal de San Juan mide 1247.2 m reales; esa relación se conserva en cualquier escala candidata.
3. **Tres escalas candidatas.** Genera el tramo en tres valores de factor de compresión, mídelos con los criterios de la sección 7 de los requerimientos y devuelve la tabla de mediciones. La elección final se revisa con la persona dueña del proyecto; hasta entonces el valor activo queda marcado como candidato.
4. **Configuración en un solo módulo.** Todos los números de ajuste —tiempos, velocidades, umbrales, recompensas, intervalos, densidades, presupuestos— viven en el módulo `Config`, cada uno con nombre, propósito, valor propuesto por ti y nota de cómo lo elegiste. Sin números de ajuste sueltos en otros módulos.
5. **ADN de estación y provisionales marcados.** Las seis estaciones con interior traen su ADN llenado en la base de datos y en `adn-rebanada.md`; esos valores mandan sobre los de la familia constructiva. Solo los campos marcados como provisionales en la ficha (paleta exacta de Pantitlán Línea A y valores de familia de Jamaica Línea 4) y los registros del corredor B usan el valor por defecto de la familia, marcado como provisional en código y escena y registrado en la lista de pendientes visuales. La señalización usa nombres, colores y direcciones reales, y la iconografía se recrea como forma simple desde la descripción de la ficha.
6. **Ciudad desde datos abiertos.** OpenStreetMap, Microsoft Global ML Building Footprints y el método INEGI son las fuentes candidatas, comparadas en el mismo corredor según la sección 9 de los requerimientos, con licencia y atribución registradas. Google Maps y Google Earth quedan fuera de las fuentes de construcción.
7. **Servidor autoridad.** Trenes, puertas, misiones, calificación, eventos, NPC y pesos se calculan en el servidor. El cliente envía intenciones.
8. **Textos exactos.** El HUD, las pantallas de andén y los anuncios usan los textos en español de la sección 11 de los requerimientos, tal cual.
9. **Rendimiento medido.** Presupuestos por bloque verificados al generar y pruebas en celular de gama media y baja y en servidor con varios jugadores, con registros comparables entre escalas.

## Orden de trabajo por fases

Trabaja en este orden y detente en cada punto de revisión con el entregable indicado. La descripción completa de cada fase está en la sección 14 de los requerimientos.

- **Fase 0 — Datos y generación base.** Importador de la base de datos, módulo `Config` completo y traza del tramo. Revisión: distancias y proporciones contra la tabla de datos reales.
- **Fase 1 — Vía, tren automático y escala.** Doble vía con catenaria, túnel y salida a superficie, tren automático y tres escalas candidatas. Revisión: elección de escala con la tabla de mediciones.
- **Fase 2 — Estaciones y correspondencia.** Familias de Líneas A y 9, estaciones del tramo, transbordo Pantitlán y lista de provisionales. Revisión: reconocimiento visual.
- **Fase 3 — Ciudad exterior y comparación de fuentes.** Corredor por capas, comparación OSM/Microsoft/INEGI y corredor de Línea B en Ecatepec. Revisión: fuente ganadora por zona.
- **Fase 4 — Estaciones arquetipo.** Auditorio Línea 7 y Jamaica Línea 4 con menú de pruebas. Revisión: familias profunda y elevada.
- **Fase 5 — Pasajero y NPC.** Misiones, abordaje, transbordo jugable, NPC y guardado mínimo. Revisión: el loop se entiende sin ayuda externa.
- **Fase 6 — Conductor y eventos.** Turno completo, calificación, lluvia con inundación, objeto en vías, relevo y desconexión. Revisión: sensación de conducir el tramo real.
- **Fase 7 — Audio, HUD final y rendimiento.** Audio completo, textos exactos y reporte de rendimiento. Revisión: aceptación contra el checklist.

## Cómo reportar

Al cerrar cada fase entrega: qué se construyó, cómo se verifica, capturas o grabación del recorrido, mediciones cuando la fase las pide y la lista actualizada de provisionales y decisiones pendientes.

Al cerrar la rebanada entrega el reporte de la sección 16 de los requerimientos: escala recomendada con evidencia, variables de configuración propuestas con justificación, provisionales visuales, fuentes de ciudad ganadoras por zona, referencias reales confirmadas y no confirmadas, presupuestos de rendimiento alcanzados, huecos de datos encontrados y riesgos para generar la red completa.

Si un dato, una referencia visual o una decisión de diseño no está en los documentos ni en la base de datos, regístralo como pendiente en tu reporte y sigue con el provisional marcado. Las decisiones de la sección 16 se devuelven con evidencia para revisión; el resto del alcance se implementa tal como está escrito.

Empieza por la Fase 0 y presenta primero tu plan de módulos y la lista de variables de `Config` que vas a crear, antes de generar la escena.
