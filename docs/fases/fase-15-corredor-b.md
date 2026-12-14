# Fase 15 — Corredor B en Ecatepec

**Rama:** `fase/15-corredor-b` · **Depende de:** 11 y 12 · **Bloque:** ciudad

## 1. Objetivo

Probar la generación de ciudad densa de periferia con datos incompletos, sin juego. Mide el
pipeline donde OSM suele estar más pobre y Microsoft llena huecos.

## 1.1 Experiencia de juego

Con la cámara libre (menú de pruebas → «Ir a corredor Línea B · Ecatepec»), el jugador recorre:

- la Av. Central Carlos Hank González, ancha y con camellón, con la vía de la Línea B en
  superficie al centro y tráfico denso;
- manzanas bajas densas con comercio en planta baja;
- el volumen comercial grande junto a Olímpica;
- las estaciones Múzquiz, Ecatepec y Olímpica como volúmenes simples con los colores verde y gris
  de la Línea B;
- trenes de paso de la Línea B, opcionales y solo visuales.

## 2. Alcance

**Dentro:** traza, vía y estaciones en volumen simple; ciudad por capas con la fuente ganadora;
tráfico; horizonte.

**Fuera:** juego y NPC.

## 3. Requisitos

1. **Traza y vía** de LB-17 a LB-19 con `GeneradorVia`, en superficie, con malla.
2. **Estaciones en volumen simple** con la familia B simple, `#B1B3B3` y `#00843D`, y rótulo
   PROVISIONAL (H-03).
3. **Ciudad** con la fuente que gane en la comparación de la Fase 11 para esta zona.
   - Huellas gigantes de Microsoft subdivididas como manzana (sección 9.2).
   - Conteo de defectos.
4. **Tráfico** en la Av. Central.
5. **Mediciones:** instancias, triángulos y texturas por bloque; cuadros por segundo con el
   emulador de gama baja en el bloque más denso.

## 4. Contratos

Reutiliza los de las Fases 11 y 12.

## 5. Datos y Config

Sin cambios, salvo ajustes de densidad.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Corredor generado sin edición manual | N3 | `.rbxl` |
| 2 | Capturas comparadas con referencias de la zona | N4, N6 | PNG |
| 3 | Bloque más denso medido | N3, N6 | Tabla |
| 4 | Defectos de fuente contados | N2 | `comparacion.md` |

## 7. Verificación en Studio

Recorrido con cámara libre, capturas y cuadros por segundo en el emulador de gama baja.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

Fuente ganadora para la periferia.

## 10. Informe de cierre

Costo por kilómetro en periferia densa, contra la Línea A.
