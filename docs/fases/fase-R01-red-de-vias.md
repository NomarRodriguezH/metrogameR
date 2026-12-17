# Fase R01 — Grafo de vías y servicio automático de las 12 líneas

**Rama:** `fase/R01-red-de-vias` (sale de `main`) · **Depende de:** rebanada 00–19 y aprobación del
plan de la red (`docs/reporte-rebanada.md` §6) · **Bloque:** juego (núcleo)

**Estado:** propuesta escrita por Claude el 2026-12-17, pendiente de aprobación del dueño junto con
el plan R01–R10.

## 1. Objetivo

Que la simulación de trenes funcione en las 12 líneas completas, de terminal a terminal, sin
portales: el grafo de vías y el horario se **generan desde `DatosRed`** en lugar de estar escritos
para A y 9. Es la base de todas las demás fases de la red (R02 mundo, R05 correspondencias, R07
trenes por línea, R08 eventos, R09 misiones).

Responde para la red completa la pregunta P6 (red viva) y prepara la P7 (rendimiento del servidor
con ~200 trenes).

## 1.1 Experiencia de juego

Con un solo jugador, en las 12 líneas circulan trenes automáticos de terminal a terminal, paran en
cada estación del lado correcto del andén, invierten en las terminales y respetan los intervalos de
cada franja. En esta fase no hay estaciones 3D nuevas: se ve en la escena de marcadores (traza por
línea, Fase 02) y en el menú de pruebas («Ir a la estación…» de cualquier línea).

## 2. Alcance

**Dentro:**

- `GrafoVia` generado desde `DatosRed.Trazas`, `Tramos`, `Estaciones`, `Segmentos` y una plantilla
  de terminal por terminal.
- Plantillas de terminal para las 24 terminales (`datos/terminales.json`), con la de la rebanada
  como base (`cruce_delantero`, `terminal_tres_vias_dos_islas`).
- `Horario.perfil` y `ServicioAutomatico` para todas las líneas, con intervalos por franja y línea.
- Velocidad máxima por tipo de segmento (`Segmentos`) y pendiente desde `Perfil`.
- Cantones (señales) a lo largo de toda la línea.
- Modo de compatibilidad: la rebanada (A y 9 con portales) sigue funcionando igual hasta que R02
  decida el mundo.
- Carga del servidor medida con todos los trenes (extender `tests/arnes/CargaServidor`).

**Fuera:** estaciones 3D (R04, R05), ciudad (R06), trenes distintos del FM-86 y del neumático
clásico (R07), interconexiones entre líneas para mover trenes entre talleres (solo se registran),
eventos nuevos (R08).

## 3. Requisitos

1. **Generador de grafo** `GrafoVia.desdeDatos(F, opciones)`: por cada línea, dos aristas de
   recorrido (vía 1 de terminal A a terminal B, vía 2 de regreso) sobre la `Traza` de la línea con
   su desplazamiento lateral (entreeje de `Config`), más las aristas de maniobra de cada terminal
   según su plantilla. Ninguna línea con portal salvo que `opciones.portales` lo pida (rebanada).
2. **Paradas** sacadas de `DatosRed.Estaciones` en orden, con el lado de puertas por la geometría
   del andén (H-18: andén lateral, central o mixto, de `tipo_anden`). **Hoy solo 6 de 195 tienen
   `tipo_anden`**: para las otras 189 se infiere (laterales por defecto; isla donde la base o
   Wikipedia lo indique) y cada inferencia queda marcada provisional en `evidencia/fase-R01/huecos.md`.
3. **Terminales:** cada una de las 24 terminales tiene plantilla en `datos/terminales.json`
   (`cruce_delantero`, `cruce_trasero`, `cola_de_maniobras`, `tres_vias_dos_islas`). Las que no
   tengan dato confirmado usan `cruce_delantero` y quedan marcadas `provisional`.
4. **Límites de velocidad** por tipo de segmento (`Config.VelocidadMaximaPorTipoKmh`), curvas por
   radio de la traza y pendiente por el perfil; mismos módulos que la rebanada (`Piloto`,
   `Cinematica`).
5. **Horario por línea:** `Horario.perfil(grafo, linea)` para las 12; intervalos por franja y línea
   en `Config.IntervalosPorLinea` (valores públicos del STC donde existan; si no, los de la
   rebanada, marcados provisionales). Número de trenes por línea = `Horario.trenesNecesarios`.
6. **Servicio automático** para las 12 líneas con el mismo `ServicioAutomatico` (sin portal: el
   tren invierte en las dos terminales).
7. **Compatibilidad:** `GrafoVia.nuevo(F, geo)` de la rebanada se conserva sin cambios de
   comportamiento; todas las pruebas de las Fases 04–18 siguen en verde.
8. **Paquete de red:** `PaqueteTrenes` debe soportar más de 255 trenes o el servidor manda solo
   los trenes cercanos a cada jugador (interés por zona). Medir los bytes con ~200 trenes y elegir;
   objetivo ≤ 4 KB/s por jugador (Fase 18).
9. **Rendimiento del servidor:** paso del motor con todos los trenes medido en Lune (p99) y
   presupuesto propuesto para Studio.

## 4. Contratos

- `GrafoVia.desdeDatos(F: number, opciones: { lineas: { string }?, portales: boolean? }): Grafo`
  con la misma interfaz de `Grafo` que hoy (`aristas`, `arista(nombre)`, `limite`, `marcos`,
  `cantonesEn`, `zonaEn`…). Nombres de arista: `<linea>-v1`, `<linea>-v2`, `<linea>-<terminal>-<maniobra>`.
- `Horario.perfil` y `ServicioAutomatico` sin cambios de firma.
- `PaqueteTrenes`: si cambia el formato, subir la versión del paquete y actualizar `Reconstruccion`
  y `RenderTrenes` en el cliente.

## 5. Datos y Config

- `datos/terminales.json`: plantilla para las 24 terminales (fuente y confianza por terminal).
- `datos/estaciones.csv` → `tipo_anden` revisado para las 195 (lado de puertas).
- `Config` nuevas: `IntervalosPorLinea` (por franja), `VelocidadMaximaPorTipoKmh` ampliada si hace falta, `RadioInteresTrenesStuds` (si se usa interés por zona). Todas con propósito y nota.
- Regenerar `DatosRed.luau` con `tools/datos/importar.py` si cambian los datos.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | El grafo de las 12 líneas se genera sin errores y cada arista sigue su traza | N1 | Prueba: puntos de arista contra `Traza` |
| 2 | Cada estación de las 195 tiene su parada con lado de puertas | N1 | Prueba y lista de inferidos en `evidencia/fase-R01/huecos.md` |
| 3 | Un tren automático recorre cada línea de terminal a terminal y regresa, parando en todas | N1 | Prueba por línea (12) |
| 4 | Servicio de 2 horas de juego en las 12 líneas sin choques ni bloqueos, con intervalos por franja | N1 | Prueba y `evidencia/fase-R01/servicio.md` |
| 5 | La rebanada (A y 9 con portales) sigue igual: todas las pruebas anteriores en verde | N1, N3 | `lune run tests/correr` |
| 6 | Bytes por jugador ≤ 4 KB/s y paso del servidor medido con todos los trenes | N1 | `tools/rendimiento/carga` extendido |
| 7 | Plano de la red con los trenes simulados (posición a una hora dada) | N4 | `evidencia/fase-R01/trenes.png` |

## 7. Verificación en Studio

Con la escena de marcadores (Fase 02) y el menú de pruebas: ir a una estación de cada línea y ver
pasar trenes en los dos sentidos; MicroProfiler del servidor con todos los trenes; anotar el
tiempo del paso del motor.

## 8. Guía de celular

No aplica (no hay escena nueva jugable).

## 9. Decisiones del dueño que puede abrir esta fase

- Intervalos por línea y franja si no hay dato público: recomendación, usar los de la rebanada
  (provisionales) y ajustar con datos del STC cuando existan.
- Si el paquete de trenes pasa el presupuesto: recomendación, interés por zona (solo trenes
  cercanos), que además prepara R02.

## 10. Informe de cierre

Criterios con evidencia, terminales y lados de puertas inferidos (provisionales), medición de
rendimiento con todos los trenes y deuda para R02.

## Notas para la IA que la implemente

- Empieza leyendo `src/shared/GrafoVia.luau` (≈580 líneas): hoy construye A y 9 a mano con
  `GeometriaRebanada` y plantillas de `datos/terminales.json`. Extrae lo común (arista sobre traza
  con lateral, paradas, límites, cantones) a funciones y arma `desdeDatos` encima; no rompas
  `nuevo`.
- `Traza.luau` y `Perfil.luau` ya funcionan para las 12 líneas; `Rutas.luau` ya busca rutas en la
  red completa.
- Las pruebas de referencia: `tests/compartido/fase04.prueba.luau` (motor y grafo) y
  `fase05.prueba.luau` (servicio y horario).
- Mide antes de optimizar; los presupuestos de red y servidor están en `docs/decisiones.md`
  (Fase 18).
