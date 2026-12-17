# Estado del proyecto

Lo mantiene el chat maestro. Última actualización: 2026-12-16.

## Modo de trabajo

Desde el 2026-12-16, por decisión del dueño, la nube trabaja en **modo autónomo**:

- Toma las decisiones técnicas sin preguntar y las anota en `docs/decisiones.md` con su motivo.
- Pasa a la siguiente fase en cuanto la anterior está completa y entregada (pruebas en verde,
  evidencia, `ENTREGA-NN.md` y paquete).
- Solo escala al dueño lo que no es técnico (cuentas, dinero, marca, revisión legal) y sigue con
  lo demás.
- Una tarea programada («Metro CDMX: continuar el plan de fases», cada hora) reactiva la sesión
  tras el límite de uso.

## Fase en curso

- **Fase 00 — Herramientas:** entregada (entrega 04). Espera la verificación en Studio y la CI.
- **Fase 01 — Datos v2:** entregada (entrega 05). Espera aprobación.
- **Fase 02 — Núcleo compartido:** entregada (entrega 06). Espera la verificación en Studio
  (`entregas/ENTREGA-06.md`).
- **Fase 03 — Escala en gris:** entregada (entrega 07). Decisión del dueño registrada: F = 2,
  hipótesis A, 9 carros. Espera la verificación en Studio.
- **Fase 04 — Motor de tren:** entregada (entrega 08). Espera la verificación en Studio (dos
  clientes con 150 ms) y la decisión del dueño sobre la sensación a bordo.
- **Fase 05 — Servicio automático:** entregada (entrega 09). Espera la verificación en Studio y
  la decisión del dueño sobre la duración del día (recomendado: 40 minutos).
  Decisión del dueño: día de 40 minutos.
- **Fase 06 — Estaciones A y 9:** entregada (entrega 10). Espera la verificación en Studio, las
  fotos de referencia y la opinión del dueño sobre el reconocimiento visual.
  Decisión del dueño: vía de servicio central en Pantitlán 9.
- **Fase 07 — Pasajero:** entregada (entrega 11). Espera la verificación en Studio. Decisión del
  dueño: hora límite con la espera del tren incluida.
- **Fase 08 — NPC:** entregada (entrega 12). Espera la verificación en Studio y la opinión del
  dueño sobre el estilo de los NPC. El relieve (H-47) quedó agregado al plan.
- **Fase 09 — Conductor:** entregada (entrega 13). Espera la verificación en Studio (turnos en PC,
  celular y control; dos clientes) y la opinión del dueño sobre la sensación de conducción.
  Decisión del dueño: arillo de hombre muerto activo por defecto en el modo juego.
- **Fase 09B — Modo capacitación:** entregada (entrega 14), antes de la Fase 10 por pedido del
  dueño (con versiones mínimas de lluvia, objeto e inundación por tren). Espera la verificación en
  Studio (C1, C3, C7, C10; instructor con 2 clientes).
- **Fase 10 — Eventos:** entregada (entrega 15). Espera la verificación en Studio. Decisión del
  dueño: lluvia en 1 de cada 3 sesiones de 20 minutos.
- **Fase 11 — Pipeline de ciudad:** entregada (entrega 16, con `ciudad-assets-16.tar.gz`). Espera
  la importación del bloque de muestra en Studio y, sin bloquear, la opinión del dueño sobre la
  fuente por zona y los renders. Decisión técnica: mallas por el Importador 3D (H-36).
- **Fase 12 — Ciudad integrada en Línea A y Pantitlán L9:** entregada (entrega 17, con
  `ciudad-assets-17.tar.gz`). Espera la importación de los paquetes glTF y los cielos en Studio,
  los viajes grabados y las mediciones de cuadros por segundo; y la opinión del dueño (¿se reconoce
  la zona?).
- **Fase 13 — Arquetipo Jamaica Línea 4:** entregada (entrega 18, con `ciudad-assets-18.tar.gz`).
  Espera la verificación en Studio (recorrido, tren de paso, capturas al poniente con calidad 1, 5 y
  10 a las 13:00 y 20:00, comparación con foto) y la opinión del dueño (¿se reconoce como elevada de
  la Línea 4? ¿convence el horizonte?).
- **Fase 14 — Arquetipo Auditorio Línea 7:** entregada (entrega 19). Espera la verificación en
  Studio (recorrido calle → andén grabado y cronometrado, tren de paso, capturas comparadas con
  prensa y Commons) y la opinión del dueño (¿se reconoce como estación profunda de la Línea 7?).
- **Fase 15 — Corredor B en Ecatepec:** entregada (entrega 20, con `ciudad-assets-20.tar.gz`).
  Espera la importación de los paquetes (ahora con LB) y el recorrido con cámara libre en Studio,
  y la decisión del dueño sobre la fuente ganadora en la periferia (recomendada: fusión).
- **Fase 16 — Audio:** entregada (entrega 21, con `audio-21.tar.gz`). Espera la subida de las
  hojas de audio y el recorrido con sonido en Studio, y dos decisiones del dueño: la voz (motor
  `102` recomendada) y el camino de subida (recomendado: la sesión de Studio sube 2 hojas).
- **Fase 17 — HUD final:** entregada (entrega 22). Espera las capturas del emulador de Studio en
  las 4 resoluciones, la prueba con un jugador nuevo (criterio 3, N7) y la opinión del dueño
  sobre el estilo visual (capturas en `evidencia/fase-17/`).

- **Fase 18 — Rendimiento y endurecimiento:** entregada (entrega 23). Espera el guion de medición
  en Studio (emulador de gama baja, MicroProfiler, memoria, servidor local con varios clientes),
  la tabla de celulares reales del dueño y su decisión sobre los objetivos.

- **Fase 19 — Cierre de la rebanada:** entregada (entrega 24). Reporte final en
  `docs/reporte-rebanada.md` (7 preguntas, decisiones §16, checklist §15, costo de la red, plan
  R01–R10). Espera la partida completa con 2 clientes en Studio y la aprobación del dueño de la
  rebanada y del plan de la red completa.

## Siguiente

**El plan de fases de la rebanada (00–19) está completo.** Lo que sigue:

1. Verificar en Studio y celular las Fases 00–19 (`entregas/ENTREGA-04.md` a `ENTREGA-24.md`).
2. Que el dueño apruebe la rebanada y el plan R01–R10 de `docs/reporte-rebanada.md` §6.
3. **R01 a R10 ya tienen especificación** (propuestas): `docs/fases/fase-R01-*.md` a
   `fase-R10-*.md`, resumidas en `docs/plan-de-fases.md`. Tras la aprobación, la siguiente IA
   implementa R01 en `fase/R01-red-de-vias` (sale de `main`); puede afinar cada especificación
   antes de empezarla, registrando el cambio en `docs/decisiones.md`.

## Cómo continuar (traspaso)

Guía completa para otra IA o persona: `docs/guia-para-ia.md`; mapa del código:
`docs/arquitectura.md`.

- **Repositorio en GitHub (desde 2026-12-17):** https://github.com/NomarRodriguezH/metrogameR
  (público), con todas las ramas. Una sesión nueva en la nube lo abre con el repositorio
  seleccionado y trabaja en `fase/19-...` a partir de `fase/18-rendimiento`. Los paquetes ya no
  hacen falta, salvo los de recursos (ciudad y audio), que no van al repositorio.
- **Último paquete:** `entrega-23.bundle` (todas las ramas, `fase/00-herramientas` a
  `fase/18-rendimiento`). Cada rama de fase sale de la anterior; la más nueva contiene todo.
- **Reconstruir en otra sesión en la nube:** subir el paquete y correr
  `git clone entrega-23.bundle metrogame && cd metrogame && git checkout fase/18-rendimiento`.
  Leer `CLAUDE.md`, este archivo y `docs/fases/fase-19-*.md`.
- **Herramientas de la nube:** Rojo 7.7.1, Lune 0.11.2, Selene, StyLua y luau-lsp (binarios en el
  `PATH`); Python con numpy, pillow, shapely, osmium y bpy (Blender) para la ciudad; espeak-ng
  para la voz de respaldo. Comprobaciones: `stylua --check src tests tools/escena`,
  `selene --config selene-nube.toml src tests`, `lune run tests/correr`,
  `python3 -m pytest -q tests/datos`, `rojo build default.project.json -o build/juego.rbxl`.
- **Entregar:** `bash tools/nube/entregar.sh NN <carpeta>` arma `entrega-NN.bundle` (falla si hay
  cambios sin commit).
- **Paquetes de recursos que no van al repositorio:** `ciudad-assets-20.tar.gz` (mallas glTF y
  cielos) y `audio-21.tar.gz` (WAV y hojas); se regeneran con `tools/ciudad` y `tools/audio`.
- **Modo de trabajo:** autónomo en lo técnico (anotar en `docs/decisiones.md`); al dueño solo lo
  no técnico. Una tarea programada horaria («Metro CDMX: continuar el plan de fases») reactivaba
  la sesión; quedó desactivada al pausar.

## Esperando al dueño

| # | Qué | Desde |
|---|---|---|
| 1 | Verificaciones en Studio de las Fases 00, 02 a 19 y 09B desde GitHub (`metrogameR`, rama `fase/19-cierre`); la 12, 13 y 15 incluyen importar la ciudad con `ciudad-assets-20.tar.gz` y la 16, subir las hojas de `audio-21.tar.gz` | 2026-12-16 |
| 2 | Resuelto el 2026-12-17: el repositorio vive en GitHub como `NomarRodriguezH/metrogameR` (público); falta decidir qué pasa con el repositorio anterior `metrogame` | 2026-12-15 |
| 3 | Sensación de conducción del FM-86 (tras probar un turno) | 2026-12-15 |
| 4 | Opinión sobre la ciudad: fuente por zona (también la periferia de la Fase 15), si «se siente CDMX» y si se reconoce el tramo (renders de `evidencia/fase-11/` y `evidencia/fase-12/`) | 2026-12-16 |
| 5 | INCADE (si se busca colaboración y cuándo) y registros nominales (requiere revisión legal) | 2026-12-15 |
| 6 | Fase 16: elegir la voz de los anuncios (recomendada la voz del motor `102`, tras oírla en Studio) y el camino de subida del audio (recomendado: la sesión de Studio sube las 2 hojas de efectos) | 2026-12-16 |
| 7 | Fase 17: estilo visual del HUD (capturas de `evidencia/fase-17/`) y dar el juego a alguien que no lo conozca (anotar dónde se atora) | 2026-12-16 |
| 8 | Fase 18: aceptar o cambiar los objetivos de rendimiento tras la primera medición, y medir en un celular de gama media y uno de gama baja (guía en `ENTREGA-23.md`) | 2026-12-16 |
| 9 | Fase 19: aprobar la rebanada y el plan de la red completa R01–R10 (`docs/reporte-rebanada.md` §6); jugar 15 minutos libres y decir si dan ganas de seguir | 2026-12-17 |

## Cola de verificación en Studio

Vacía.

## Entregas

| Entrega | Fecha | Ramas | Estado |
|---|---|---|---|
| 01 | 2026-12-14 | `main` (original de Muse), `revision/plan-v2` | Enviada; reemplazada por la 02 |
| 02 | 2026-12-14 | `main`, `revision/plan-v2` | Enviada; reemplazada por la 03 |
| 03 | 2026-12-15 | `main`, `revision/plan-v2` | Enviada: conducción y capacitación, investigación |
| 04 | 2026-12-15 | más `fase/00-herramientas` | Enviada: Fase 00 |
| 05 | 2026-12-15 | más `fase/01-datos-v2` | Enviada: Fase 01 |
| 06 | 2026-12-15 | más `fase/02-nucleo` | Enviada: Fase 02 |
| 07 | 2026-12-15 | más `fase/03-escala-gris` | Enviada: Fase 03 |
| 08 | 2026-12-15 | más `fase/04-motor-tren` | Enviada: Fase 04 |
| 09 | 2026-12-15 | más `fase/05-servicio-automatico` | Enviada: Fase 05 |
| 10 | 2026-12-15 | más `fase/06-estaciones-a-y-9` | Enviada: Fase 06 |
| 11 | 2026-12-15 | más `fase/07-pasajero` | Enviada: Fase 07 |
| 12 | 2026-12-15 | más `fase/08-npc` | Enviada: Fase 08 |
| 13 | 2026-12-15 | más `fase/09-conductor` | Enviada: Fase 09 |
| 14 | 2026-12-15 | más `fase/09b-capacitacion` | Enviada: Fase 09B |
| 15 | 2026-12-16 | más `fase/10-eventos` | Enviada: Fase 10 |
| 16 | 2026-12-16 | más `fase/11-pipeline-ciudad` | Enviada: Fase 11 (más `ciudad-assets-16.tar.gz`) |
| 17 | 2026-12-16 | más `fase/12-ciudad-la` | Enviada: Fase 12 (más `ciudad-assets-17.tar.gz`) |
| 18 | 2026-12-16 | más `fase/13-jamaica-l4` | Enviada: Fase 13 (más `ciudad-assets-18.tar.gz`) |
| 19 | 2026-12-16 | más `fase/14-auditorio-l7` | Enviada: Fase 14 |
| 20 | 2026-12-16 | más `fase/15-corredor-b` | Enviada: Fase 15 (más `ciudad-assets-20.tar.gz`) |
| 21 | 2026-12-16 | más `fase/16-audio` | Enviada: Fase 16 (más `audio-21.tar.gz`) |
| 22 | 2026-12-16 | más `fase/17-hud` | Enviada: Fase 17 |
| 23 | 2026-12-16 | más `fase/18-rendimiento` | Enviada: Fase 18 |
| 24 | 2026-12-17 | más `fase/19-cierre` (en GitHub, sin paquete) | Subida: Fase 19 y documentación de traspaso |

Última vuelta recibida: ninguna.

## Bloqueos

Ninguno.
