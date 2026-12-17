# Fase R02 — Arquitectura del mundo para la red completa

**Rama:** `fase/R02-arquitectura-mundo` (sale de `fase/R01-red-de-vias`) · **Depende de:** R01 ·
**Bloque:** núcleo y rendimiento

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10.

## 1. Objetivo

Decidir con mediciones cómo cabe la red completa (226 km, 195 estaciones, ~78 km de ciudad
visible) en Roblox: **un solo lugar con streaming** o **varios lugares por zona** unidos con
`TeleportService`. Todas las fases R04–R10 construyen sobre esta decisión. Responde P7 para la red.

## 1.1 Experiencia de juego

El jugador entra, viaja por cualquier línea y transborda sin pantallas de carga largas ni
apariciones bruscas de la ciudad. Si hay varios lugares, el cambio ocurre en un punto natural
(una correspondencia) y su misión sigue.

## 2. Alcance

**Dentro:** prototipo con 3 líneas generadas (A, 9 y 1, que comparten Pantitlán) en las dos
arquitecturas; medición en emulador y en celular; decisión; dirección de origen del mundo y
precisión numérica; interés de red por zona.

**Fuera:** estaciones de detalle (R04–R05), ciudad nueva (R06).

## 3. Requisitos

1. **Precisión:** la red completa a F = 2 mide hasta ~40 000 studs desde el origen (Zócalo). Medir
   el temblor de partes y cámara a esa distancia en Studio; si aparece, proponer origen flotante
   (recentrar el mundo por zona) o lugares por zona.
2. **Lugar único con streaming:** `StreamingEnabled`, `ModelStreamingMode` por estación y bloque
   de ciudad (Atomic), vías y trazas Persistent solo cerca; medir memoria y cuadros por segundo
   en un recorrido largo (Pantitlán → Observatorio por la 1).
3. **Lugares por zona:** partir la red en 3–5 zonas por correspondencias (ej. oriente, centro,
   poniente, norte, sur); transferir jugador, misión y rol con `TeleportService` y
   `TeleportData`; el guardado ya es por jugador (ProfileStore) y sobrevive.
4. **Interés de red:** el servidor manda solo los trenes y NPC cercanos a cada jugador (si R01 no
   lo hizo ya); objetivo ≤ 4 KB/s por jugador.
5. **Generación:** medir el tiempo de generación de 3 líneas en el servidor; si pasa de ~10 s,
   pregenerar en un archivo de lugar con Rojo/Lune en vez de generar al arrancar.
6. **Decisión documentada** en `docs/decisiones.md` con la tabla de mediciones de las dos
   opciones y la recomendación, y aprobación del dueño.

## 4. Contratos

- Si hay lugares por zona: `Zonas.luau` (puro) con `zonaDe(estacion)` y los puntos de paso;
  `TeleportData` = `{ rol, mision, estacionDestino, version }`.
- Si es lugar único: `IntegracionCiudad` y las escenas cargan por bloques con `ModelStreamingMode`.

## 5. Datos y Config

`Config`: `ZonasMundo` (si aplica), `RadioInteresRedStuds`, `StreamingTargetRadius`/`MinRadius`
documentados en `default.project.json` con su medición.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Prototipo de 3 líneas en las dos arquitecturas | N3 | Pruebas de escena |
| 2 | Tabla de memoria, cuadros por segundo y carga en emulador de gama baja | N6 | `evidencia/fase-R02/` |
| 3 | Temblor a 40 000 studs medido | N6 | Video |
| 4 | Transferencia entre zonas conserva rol y misión (si aplica) | N1, N6 | Prueba y video |
| 5 | Decisión aprobada por el dueño | — | `docs/decisiones.md` |

## 7. Verificación en Studio

Recorrido largo por la 1 en emulador de gama baja con las dos arquitecturas; Developer Console
(memoria por categoría) y MicroProfiler; si hay zonas, publicar un lugar de prueba con 2 lugares
(requiere cuenta del dueño).

## 8. Guía de celular

Recorre 5 estaciones seguidas y anota si la ciudad tarda en aparecer o si el juego se traba.

## 9. Decisiones del dueño

Lugar único o por zonas. Recomendación previa (sin medir): **lugar único con streaming e interés de
red**, más simple para misiones y conductor; pasar a zonas solo si la gama baja no alcanza o hay
temblor numérico.

## 10. Informe de cierre

Tabla comparativa, decisión y consecuencias para R04–R10.
