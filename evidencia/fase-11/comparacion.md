# Comparación de fuentes de la ciudad (Fase 11 §3.2)

Generado por `tools/ciudad/comparar.py`. Bloques de 500 m sobre el eje de cada corredor, capa
cercana (hasta 300 m a cada lado). «Fusión» es Overture (OSM + Microsoft ML +
Google Open Buildings, deduplicado). INEGI no se pudo descargar desde la nube (ver
`datos/crudos/ciudad/FUENTE.md`). Las alturas casi nunca vienen en la fuente: se usa la regla de
`tools/ciudad/alturas.py`.

## Línea A Pantitlán – portal (LA)

| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |
|---|---|---|---|---|---|---|---|---|---|
| LA-01 | 29 | 483 | 5% | 26% | 0 / 0 | 0% / 0% | 467 / 6 846 | 29 · 270 · 184 | **fusion** |
| LA-02 | 18 | 561 | 3% | 35% | 0 / 0 | 89% / 3% | 282 / 7 785 | 18 · 315 · 228 | **fusion** |
| LA-03 | 20 | 329 | 3% | 33% | 0 / 3 | 0% / 0% | 470 / 5 564 | 20 · 166 · 143 | **fusion** |
| LA-04 | 27 | 409 | 5% | 40% | 0 / 7 | 0% / 0% | 291 / 6 100 | 27 · 170 · 212 | **fusion** |
| LA-05 | 57 | 442 | 17% | 42% | 4 / 7 | 19% / 2% | 1 131 / 6 805 | 57 · 152 · 233 | **fusion** |
| LA-06 | 15 | 517 | 5% | 36% | 1 / 4 | 0% / 0% | 195 / 6 625 | 15 · 123 · 379 | **fusion** |
| LA-07 | 18 | 318 | 8% | 41% | 1 / 7 | 6% / 0% | 327 / 5 049 | 18 · 170 · 130 | **fusion** |
| LA-08 | 9 | 103 | 12% | 41% | 1 / 2 | 0% / 0% | 201 / 1 678 | 9 · 47 · 47 | **fusion** |

Total en la capa cercana: OSM 193, fusión 3162. Recomendada en 8 de 8 bloques: fusión.

![Planta del bloque LA-02: OSM contra fusión](fuentes-LA-02.png)

## Línea 9 Pantitlán – portal (L9)

| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |
|---|---|---|---|---|---|---|---|---|---|
| L9-01 | 220 | 536 | 25% | 40% | 3 / 3 | 0% / 0% | 2 818 / 7 286 | 220 · 173 · 143 | **fusion** |
| L9-02 | 512 | 581 | 39% | 42% | 1 / 1 | 0% / 0% | 5 816 / 6 650 | 512 · 15 · 54 | **osm** |
| L9-03 | 308 | 312 | 51% | 51% | 0 / 0 | 0% / 0% | 3 362 / 3 402 | 308 · 0 · 4 | **osm** |

Total en la capa cercana: OSM 1040, fusión 1429. Recomendada en 1 de 3 bloques: fusión.

![Planta del bloque L9-01: OSM contra fusión](fuentes-L9-01.png)

## Jamaica (L9 y L4) (JAM)

| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |
|---|---|---|---|---|---|---|---|---|---|
| JAM-01 | 4 | 440 | 3% | 38% | 0 / 0 | 100% / 1% | 40 / 5 495 | 4 · 40 · 396 | **fusion** |

Total en la capa cercana: OSM 4, fusión 440. Recomendada en 1 de 1 bloques: fusión.

![Planta del bloque JAM-01: OSM contra fusión](fuentes-JAM-01.png)

## Línea B Múzquiz – Olímpica (LB)

| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |
|---|---|---|---|---|---|---|---|---|---|
| LB-01 | 15 | 345 | 1% | 34% | 0 / 0 | 0% / 0% | 165 / 6 006 | 15 · 269 · 61 | **fusion** |
| LB-02 | 6 | 432 | 2% | 37% | 0 / 5 | 83% / 1% | 90 / 6 891 | 6 · 218 · 208 | **fusion** |
| LB-03 | 31 | 360 | 10% | 28% | 0 / 0 | 16% / 1% | 475 / 4 752 | 31 · 165 · 164 | **fusion** |
| LB-04 | 6 | 526 | 1% | 33% | 0 / 4 | 0% / 0% | 81 / 8 314 | 6 · 362 · 158 | **fusion** |
| LB-05 | 7 | 272 | 1% | 41% | 0 / 9 | 0% / 0% | 91 / 4 691 | 7 · 116 · 149 | **fusion** |

Total en la capa cercana: OSM 65, fusión 1935. Recomendada en 5 de 5 bloques: fusión.

![Planta del bloque LB-04: OSM contra fusión](fuentes-LB-04.png)

## Defectos de forma por fuente (capa cercana)

Gigantes: más de 3 000 m² (`AreaHuellaGiganteM2`); diminutas: menos de 15 m²; astillas: compacidad
4πA/P² menor que 0.15; inválidas: polígono que se cruza; traslapes: pares que se enciman más del 20 %
del menor. En la generación, las gigantes de Microsoft se parten en lotes de 14 m «como manzana»
(sección 9.2) y las demás se limitan a 9 m de altura; diminutas y astillas se descartan al
simplificar.

| Corredor | Fuente | Huellas | Gigantes | Diminutas | Astillas | Inválidas | Traslapes |
|---|---|---:|---:|---:|---:|---:|---:|
| LA | OSM | 193 | 7 | 3 | 1 | 0 | 0 |
| LA | fusión | 3162 | 30 | 169 | 1 | 0 | 15 |
| L9 | OSM | 1040 | 4 | 0 | 1 | 0 | 0 |
| L9 | fusión | 1429 | 4 | 31 | 1 | 0 | 1 |
| JAM | OSM | 4 | 0 | 0 | 0 | 0 | 0 |
| JAM | fusión | 440 | 0 | 16 | 0 | 0 | 5 |
| LB | OSM | 65 | 0 | 7 | 0 | 0 | 0 |
| LB | fusión | 1935 | 18 | 112 | 0 | 0 | 6 |

Fusión por procedencia:

| Corredor | Procedencia | Huellas | Gigantes | Diminutas | Astillas |
|---|---|---:|---:|---:|---:|
| LA | Google Open Buildings | 1556 | 4 | 158 | 0 |
| LA | Microsoft ML Buildings | 1413 | 19 | 8 | 0 |
| LA | OpenStreetMap | 193 | 7 | 3 | 1 |
| L9 | Google Open Buildings | 201 | 0 | 30 | 0 |
| L9 | Microsoft ML Buildings | 188 | 0 | 1 | 0 |
| L9 | OpenStreetMap | 1040 | 4 | 0 | 1 |
| JAM | Google Open Buildings | 396 | 0 | 16 | 0 |
| JAM | Microsoft ML Buildings | 40 | 0 | 0 | 0 |
| JAM | OpenStreetMap | 4 | 0 | 0 | 0 |
| LB | Google Open Buildings | 740 | 4 | 94 | 0 |
| LB | Microsoft ML Buildings | 1130 | 14 | 11 | 0 |
| LB | OpenStreetMap | 65 | 0 | 7 | 0 |

## Parecido visual

Renders 3D con la fuente elegida (fusión con OSM por encima donde cubre lo mismo):
`fase11-la-aerea.png`, `fase11-lb-aerea.png`, `fase11-jam-aerea.png`, `fase11-l9-anden.png`,
`fase11-agricola-cabina.png` y `fase11-canal-cabina.png`. La decisión de fuente por zona es
del dueño viendo estas láminas (§9 de la especificación); la recomendación técnica es la
fusión en todos los bloques salvo L9-02 y L9-03, donde OSM ya es completo.

