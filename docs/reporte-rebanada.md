# Reporte de cierre de la rebanada de prueba (Fase 19)

**Fecha:** 2026-12-17 · **Rama:** `fase/19-cierre` · **Estado:** construida y probada en la nube
(N1–N4); falta la verificación en Studio y en celular (N6–N7) de las Fases 00 a 19.

Este documento responde las siete preguntas de la sección 1 de los requerimientos, devuelve las
decisiones de la sección 16, revisa el checklist de la sección 15, estima el costo de la red
completa y propone el plan para construirla. Cada afirmación enlaza su evidencia.

Convención de niveles: **N1** lógica en Lune · **N2** datos (pytest) · **N3** escena generada en
Lune · **N4** render o captura fuera de Studio · **N6** Studio · **N7** celular o personas.
«Pendiente N6» quiere decir que está construido y probado en la nube, pero falta verlo en Studio.

---

## 1. Las siete preguntas

| # | Pregunta | Respuesta | Evidencia | Falta |
|---|---|---|---|---|
| 1 | **Escala** | **F = 2** (decisión del dueño, 2026-12-15), `MetrosPorStud` 0.28, hipótesis de ciudad A. Viajes de 71 s (Pantitlán → Agrícola Oriental) y 51 s (→ Canal de San Juan): cortos para jugar y proporcionales a lo real; ningún bloque sobre presupuesto con ninguna escala candidata. | `evidencia/fase-03/mediciones.md`, capturas `evidencia/fase-03/` | Cuadros por segundo por escala en Studio (N6) |
| 2 | **Fidelidad de red** | Sí, en datos: orden, nombres, tipos y distancias (1556.4 m y 1247.2 m) salen de la base SGIRPC/OSM y se respetan a escala; salida de túnel, superficie y viaducto de la 9 con su perfil. | `tests/compartido/traza.prueba.luau`, `tests/datos/test_fase01.py`, `evidencia/mapa/rebanada.png`, `evidencia/mapa/perfiles.png` | Que se *sienta* como el tramo real: recorrido en Studio y opinión del dueño |
| 3 | **Fidelidad de estación** | Sí, el sistema escala: 7 familias + ADN produjeron 9 estaciones distintas (subterránea terminal, superficie, elevada terminal, elevada L4, profunda L7, volumen simple B) sin modelado único; 22 provisionales registrados. | `docs/adn-rebanada.md`, `datos/adn/juego/`, `tests/escena/estaciones06`, `escena13`, `escena14`, `escena15`, `evidencia/fase-19/provisionales.md` | Reconocimiento por personas (N7) |
| 4 | **Ciudad exterior** | **Fusión** (OSM + Overture con Microsoft y Google) en todos los bloques, salvo L9-02 y L9-03 donde OSM ya es completo. INEGI no se pudo usar (su servidor no responde desde la nube). Costo medido: ~39 000 triángulos/km en bandas 0 y 1. | `evidencia/fase-11/comparacion.md`, renders `evidencia/fase-11/`, `evidencia/fase-12/`, `evidencia/fase-19/costos.md` | Decisión del dueño viendo las láminas |
| 5 | **Loop de juego** | Construido completo: pasajero con misiones de ruta, transbordo y objeto perdido; conductor con turno, calificación y relevo; modo capacitación C1–C10; HUD con ayuda por dispositivo. | `tests/compartido/fase07`, `fase09`, `fase09b`, `fase17`; `evidencia/fase-17/` | Que se entienda sin tutorial y dé ganas de repetir (N7, guía de la Fase 19) |
| 6 | **Red viva** | Sí: el servicio automático mantiene 7 trenes en A y 9 con un solo jugador; el relevo automático ↔ conductor y la desconexión del conductor no rompen el servicio. | `tests/compartido/fase05`, `fase09` («relevo y desconexión»), `evidencia/fase-18/carga.md` | Ver el relevo en Studio con 2 clientes |
| 7 | **Rendimiento** | En la nube, dentro de presupuesto: todos los bloques ≤ 2 000 instancias y ≤ 60 000 triángulos (el más denso, 31 546); 30 jugadores con lluvia y pico: paso del servidor 0.46 ms promedio en Lune, red 1.5 KB/s por pasajero y 2.5 KB/s por conductor. | `evidencia/fase-18/presupuestos.md`, `evidencia/fase-18/carga.md` | Cuadros por segundo y memoria en emulador y celulares (N6, N7) |

## 2. Decisiones de la sección 16

### 16.1 Escala elegida

F = 2 con hipótesis A (ciudad comprimida igual que la vía). Tabla completa de las tres
candidatas (1.5, 2, 2.5) en `evidencia/fase-03/mediciones.md`. Recomendación sostenida: F = 2.

### 16.2 Config final

`Config` congelado como **v1 de la rebanada**: 207 variables, cada una con propósito, unidad,
rango y nota de origen. Tabla completa: `evidencia/fase-19/config-v1.md`. Cambios con motivo
medido durante las fases: `docs/decisiones.md` (por ejemplo, Fase 18: `PeriodoEstadoCompletoSegundos`,
`LucesConSombraCadaN`, `ReintentosGuardado`).

### 16.3 Provisionales visuales

22 provisionales en 9 estaciones (iconos, arte, colores y alturas por confirmar con foto):
`evidencia/fase-19/provisionales.md`; pendientes visuales de la Fase 06 en
`evidencia/fase-06/pendientes-visuales.md`. En el juego se ven con la «capa de depuración» del
menú de pruebas (rótulos PROVISIONAL).

### 16.4 Fuentes de ciudad por zona

| Zona | Fuente recomendada | Motivo |
|---|---|---|
| Línea A Pantitlán – portal (LA) | Fusión | OSM incompleto en colonias de Iztacalco/Iztapalapa |
| Línea 9 Pantitlán (L9-01) | Fusión | Igual |
| L9-02 y L9-03 | OSM | OSM ya completo |
| Jamaica (JAM) | Fusión | Mercado y naves: OSM + Google |
| Línea B Ecatepec (LB) | Fusión | OSM tiene 65 huellas; la fusión, 1 935 |

Detalle con conteos y defectos por fuente: `evidencia/fase-11/comparacion.md`. Decisión final del
dueño pendiente (no bloquea).

### 16.5 Referencias reales del corredor

12 referencias de la sección 9.3 en `datos/referencias_visuales.csv`: 9 encontradas en OSM con
línea de visión calculada (confianza C, sin relieve) y 3 no encontradas por nombre en OSM. Ninguna
confirmada todavía con foto; la comparación con fotos con licencia es de Studio (N6).

### 16.6 Presupuestos alcanzados

| Medida | Objetivo | Resultado | Nivel |
|---|---|---|---|
| Instancias por bloque | ≤ 2 000 | todas dentro | N3 |
| Triángulos por bloque | ≤ 60 000 | máx. 31 546 (LA-06-cercana) | N3 |
| Texturas por bloque | ≤ 8 | 0 en estaciones (color por material) | N3 |
| Red por jugador | ≤ 4 KB/s | 1.5 pasajero · 2.5 conductor | N1 |
| Paso del servidor (30 jugadores) | estable | 0.46 ms promedio, p99 1.3 ms (Lune) | N1 |
| Cuadros por segundo gama media / baja | 45 / 30 | **sin medir** | N6/N7 |
| Memoria gama media / baja | ≤ 1.2 GB / 800 MB | **sin medir** | N6/N7 |
| Carga inicial | ≤ 25 s | **sin medir** | N6 |

Lo no alcanzado no tiene causa medida todavía: se mide con el guion de `entregas/ENTREGA-23.md`.

### 16.7 Huecos de datos

| Hueco | Efecto en la rebanada | Dónde llenarlo |
|---|---|---|
| ADN de 189 de 195 estaciones (`estado_adn` = pendiente) | Solo 9 estaciones construibles | Fase ADN: fotos con licencia y campos de `datos/adn/esquema.json` |
| Profundidad de Auditorio: la ficha dice 28–30 m, la base −25 m por tipo | Se usa −25 m, rotulado provisional | Fuente oficial o medición |
| Alturas de edificios: casi todas por defecto o por niveles | Ciudad plausible, no exacta | Fuente de alturas (INEGI si responde, o Overture con alturas) |
| 3 referencias visuales sin geometría en OSM | No se dibujan | Agregar a OSM o modelar a mano |
| Fichas de trenes con confianza M/B (FE-07, aviso de puertas, VVVF) | FE-07 rotulado PROVISIONAL | Datos oficiales del STC o grabaciones de campo propias |
| Cabinas del NM-22 (CBTC L1) y del FE-07 | Pantalla CBTC genérica | Fotos y manuales (§3.7 de la Fase 19) |
| INEGI inaccesible desde la nube | No se comparó su método | Descarga manual desde Windows |
| 25 km de vías de maniobra y talleres sin tipo de segmento | No afecta la rebanada | Solo si se hacen talleres jugables |

### 16.8 Riesgos para las 12 líneas

| Parte | ¿Escala directo? | Evidencia / trabajo nuevo |
|---|---|---|
| Datos de red (estaciones, tramos, trazas, correspondencias) | **Sí** | 195 estaciones y 183 tramos validados (`datos/reporte-validacion.md`) |
| Traza 3D y perfil por línea | **Sí** | `Traza.luau`, `Perfil.luau` ya trabajan con las 12 líneas |
| Buscador de rutas de misión | **Sí** | `Rutas.luau` opera sobre la red completa |
| Familias de estación | **Parcial** | 7 familias cubren A, 9, 4, 7 y B; faltan cajón subterráneo de L1–L3, profunda de L12, superficie de L2/L8, elevadas de L12 y B completas, terminales y **correspondencias grandes** (Pantitlán con 4 líneas, Tacubaya, Pino Suárez, Hidalgo, Balderas, La Raza, Chabacano…) |
| ADN | **No** | 189 estaciones sin ADN: es el mayor trabajo y es de investigación (fotos y licencias) |
| Grafo de vía y servicio automático | **Trabajo nuevo** | `GrafoVia` y `Horario` están armados para A y 9 con portales; hay que generarlos desde `DatosRed` para 12 líneas, con interconexiones y sin portales |
| Ciudad | **Sí con costo** | Pipeline determinista por corredor; ~78 km visibles ≈ 3.1 M triángulos y ~6 100 piezas de malla que importar (Open Cloud con clave lo automatiza) |
| Trenes por modelo | **Parcial** | FM-86 completo, FE-07 provisional, neumático clásico; faltan NM-16/NM-22 (L1, CBTC), MP-68, NE-92, FE-10 (L12) |
| Control por línea | **Parcial** | SACEM jugable; PA 135 y CBTC solo con panel genérico (falta su lógica) |
| Eventos por línea | **Trabajo nuevo** | Lluvia e inundación y objeto ya generales; faltan hundimiento (L9, B) e inundación de L8 |
| Rendimiento a escala | **Riesgo** | Presupuesto por bloque cumple; con 226 km hay que decidir un lugar único con streaming o varios lugares por zona (TeleportService). Medir primero la rebanada en celular |
| Capacitación | **Parcial** | Solo Línea A con FM-86 y SACEM |

## 3. Checklist de la sección 15

Estado: ✔ nube = construido y probado en la nube; ◐ = construido, verificación pendiente en Studio
o celular; ✘ = sin evidencia.

### 15.1 Red y fidelidad

| Punto | Estado | Evidencia |
|---|---|---|
| Tramo con orden, nombres, tipos y proporción 1556.4 m / 1247.2 m | ✔ nube (N1/N2) | `tests/compartido/traza.prueba.luau`, `tests/datos/test_fase01.py` |
| Pantitlán A subterránea, Agrícola y Canal de superficie, Pantitlán 9 elevada | ✔ nube (N3) | `tests/escena/estaciones06.prueba.luau`, `evidencia/fase-06/` |
| Catenaria y pantógrafo en todo el tramo de A | ◐ | `GeneradorVia.luau` (catenaria), `ModeloTren` (pantógrafo); capturas `evidencia/fase-04/` |
| Transbordo A – 9 caminable con señalización | ◐ (N3) | `tests/escena/escena03.prueba.luau`, `estaciones06`; caminata en Studio pendiente |
| Auditorio profunda L7 y Jamaica elevada L4 reconocibles, provisionales registrados | ◐ (N3/N4) | `tests/escena/escena13`, `escena14`, `evidencia/fase-13/`, `evidencia/fase-14/`, `evidencia/fase-19/provisionales.md` |
| Ciudad reconocible con fuente por tramo registrada | ◐ (N4) | `evidencia/fase-11/`, `evidencia/fase-12/`; opinión del dueño pendiente |
| Salidas cerradas y señalizadas | ✔ nube (N3) | `Barreras.luau`, `tests/escena/estaciones06`, `escena13`, `escena14` |

### 15.2 Gameplay

| Punto | Estado | Evidencia |
|---|---|---|
| Pasajero completa misión con transbordo, recompensa y resumen | ✔ nube (N1) · ◐ N6 | `tests/compartido/fase07.prueba.luau` |
| Misión vence por hora límite sin quitar pesos | ✔ nube (N1) | `tests/compartido/fase07.prueba.luau` |
| Objeto perdido de recogida a entrega | ◐ | `ServicioPasajero.luau`, `Mision.luau`; sin prueba de punta a punta en la nube |
| Conductor: turno, paradas, puertas del lado correcto, calificación | ✔ nube (N1) | `tests/compartido/fase09.prueba.luau` («turno completo…») |
| Puertas del lado contrario: penalización y aviso | ✔ nube (N1) | `tests/compartido/fase09.prueba.luau` |
| Frenazo: tira pasajeros de pie y una sola penalización | ✔ nube (N1) · ◐ caída en Studio | `tests/compartido/fase10.prueba.luau` |
| Pasajero en tren de conductor jugador | ◐ | Mismo motor y validación de abordo; prueba con 2 clientes pendiente |
| Conductor se desconecta en movimiento: sigue en automático | ✔ nube (N1) | `tests/compartido/fase09.prueba.luau` («relevo y desconexión») |
| Conductor se desconecta con puertas abiertas | ✔ nube (N1) | ídem |
| Tren lleno detiene abordaje NPC y avisa | ✔ nube (N1) | `tests/compartido/fase08.prueba.luau` |
| Lluvia: velocidad, agua y anuncios | ✔ nube (N1) · ◐ visual | `tests/compartido/fase10.prueba.luau`, `evidencia/fase-10/` |
| Objeto en vías: detiene al automático y premia al conductor | ✔ nube (N1) | `tests/compartido/fase10.prueba.luau` |
| NPC sin bloquear puertas ni pasillos | ✔ nube (N1) | `tests/compartido/fase08.prueba.luau` |
| Reaparecer y cambiar de rol con progreso guardado | ◐ | `ServicioPasajero.luau`; guardado en `tests/compartido/fase07` y `fase18_guardado` |

### 15.3 Rendimiento y escala

| Punto | Estado | Evidencia |
|---|---|---|
| Tres escalas con tabla de mediciones y decisión | ◐ (N3 completa, N6 pendiente) | `evidencia/fase-03/mediciones.md`; decisión F = 2 |
| Celular gama media y baja dentro de presupuesto | ✘ | Guía de `entregas/ENTREGA-23.md` |
| Servidor con varios jugadores y lluvia estable | ✔ nube (N1) · ◐ N6 | `evidencia/fase-18/carga.md` |
| Cada bloque dentro de presupuesto | ✔ nube (N3) | `evidencia/fase-18/presupuestos.md` |

**Excepciones justificadas:** ninguna en presupuestos. Lo marcado ◐ o ✘ no es excepción: es
verificación que solo puede hacerse en Studio o con personas.

## 4. Costo de la red completa

Medido en `evidencia/fase-19/costos.md` (`tools/evidencia/costos19.py`):

| Concepto | Medido en la rebanada | Estimación red completa |
|---|---|---|
| Ciudad, bandas 0 y 1 | ~39 000 triángulos y ~78 piezas por km de corredor | ~78 km visibles: ~3.1 M triángulos, ~6 100 piezas de malla |
| Horizonte global | 136 852 triángulos | ya hecho (una vez) |
| Vía | ~705 instancias por km | ~159 000 instancias en 226 km |
| Estación | 128 (volumen simple) a 673 instancias; 1 100 a 7 600 triángulos | ~67 000 instancias, ~0.76 M triángulos para 195 |
| Generación | ~0.15 s por estación en Lune | ~29 s para 195 (pregenerar o generar por zona) |

Con streaming lo que limita es el presupuesto por bloque, que ya se cumple; el total define el
tamaño del lugar y el trabajo de importación de mallas.

## 5. Estado del modo capacitación

- **Qué tan cerca está de un uso real:** es un simulador de procedimiento creíble para la Línea A
  con FM-86 y SACEM (10 escenarios, evaluación por procedimiento, repetición, instructor), con la
  dinámica contra la ficha (±5 %). No sirve para formación oficial: la fraseología del PCC es del
  juego, los manuales no son oficiales y el FE-07 es provisional. Cada informe lo dice.
- **Datos oficiales que faltan:** cabinas del NM-22 (CBTC, L1) y del FE-07; manual de conducción
  del STC; fraseología oficial del PCC; curvas de tracción y frenado confirmadas.
- **Recomendación sobre el INCADE:** buscar una colaboración solo cuando la rebanada esté
  verificada en Studio y aprobada (para mostrar algo terminado), con un acuerdo que cubra los datos
  oficiales y la revisión legal de los registros nominales. Hasta entonces, seguir sin registros
  nominales (el informe vive en memoria). Es una decisión del dueño (no técnica).

## 6. Plan propuesto para la red completa (para aprobación)

Fases R01–R10, en este orden por dependencias. Cada una sigue el mismo ciclo que las Fases 00–19
(`docs/guia-para-ia.md`). Antes de R01: verificar en Studio y celular las Fases 00–19 y medir
rendimiento real; si la gama baja no alcanza, ajustar presupuestos antes de escalar.

| Fase | Contenido | Depende de | Quién |
|---|---|---|---|
| R01 · Grafo y servicio de 12 líneas | `GrafoVia` y `Horario` generados desde `DatosRed` para todas las líneas, sin portales, con interconexiones; servicio automático en la red completa; carga del servidor medida | — | IA |
| R02 · Arquitectura de mundo | Decidir lugar único con streaming o lugares por zona; prototipo con 3 líneas y medición en celular | R01 | IA + dueño (decisión) |
| R03 · ADN de la red | Herramienta de captura de ADN; fotos con licencia por estación; 189 ADN | — (en paralelo) | Investigación humana asistida por IA |
| R04 · Familias faltantes | Cajón subterráneo (L1–L3), profunda (L12), superficie (L2, L8), elevadas (L12, B), terminales | R03 parcial | IA |
| R05 · Correspondencias grandes | Pantitlán completo, Tacubaya, Pino Suárez, Hidalgo, Balderas, La Raza, Chabacano, Bellas Artes…; pasillos desde `datos/pasillos.csv` | R04 | IA |
| R06 · Ciudad de la red | Pipeline en los ~78 km visibles por lotes; subida por Open Cloud (pide clave) | R02 | IA + dueño (clave) |
| R07 · Trenes y control por línea | Fichas NM-16/22, MP-68, NE-92, FE-10; lógica PA 135 y CBTC | R01 | IA + datos oficiales |
| R08 · Eventos por línea | Hundimiento L9 y B, inundación L8, eventos de correspondencias | R01 | IA |
| R09 · Juego en la red | Misiones en toda la red, economía y progresión, tienda (fuera de la rebanada) | R01, R05 | IA + dueño (diseño) |
| R10 · Lanzamiento | Rendimiento final, moderación, revisión legal de marca y créditos, arte y audio finales | todas | dueño + IA |

## 7. Plano de la red con el avance

`evidencia/mapa/red.png`: 9 estaciones generadas en el juego (halo amarillo), 6 con ADN
investigado y 4 zonas con ciudad de mallas (círculos naranjas de 1.5 km). La leyenda tiene el
conteo por línea (estaciones, ADN, en juego).
