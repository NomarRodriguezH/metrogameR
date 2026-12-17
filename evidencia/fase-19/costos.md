# Costo por kilómetro y por estación (Fase 19 §3.3, generado)

Generado por `tools/evidencia/costos19.py` desde los manifiestos de la ciudad, el reporte de
presupuestos de la Fase 18 y los datos de la red.

## Ciudad por corredor (bandas 0 y 1)

| Corredor | km | Triángulos banda 0 | Triángulos banda 1 | Piezas | Triángulos/km | Piezas/km |
|---|---:|---:|---:|---:|---:|---:|
| LA | 3.66 | 109,200 | 6,522 | 217 | 31,654 | 59.4 |
| L9 | 1.2 | 43,681 | 7,578 | 112 | 42,715 | 93.3 |
| JAM | 0.21 | 57,501 | 2,760 | 84 | 285,723 | 398.3 |
| LB | 2.39 | 95,634 | 6,700 | 193 | 42,900 | 80.9 |

Horizonte global (una sola vez para toda la red): 136,852 triángulos en 44 bloques.

## Estaciones por familia (en el juego)

| Estación | Familia | Instancias | Partes | Triángulos | Luces |
|---|---|---:|---:|---:|---:|
| L4-02 | cuatro_elevada | 281 | 202 | 2,936 | 38 |
| L7-08 | siete_profunda | 580 | 525 | 6,812 | 24 |
| L9-01 | nueve_elevada_terminal | 470 | 379 | 5,060 | 38 |
| LA-01 | A_subterranea_terminal | 673 | 254 | 3,560 | 14 |
| LA-02 | A_superficie | 412 | 372 | 7,600 | 7 |
| LA-03 | A_superficie | 282 | 242 | 6,040 | 7 |
| LB-17 | b_simple | 128 | 91 | 1,092 | 14 |
| LB-18 | b_simple | 128 | 91 | 1,092 | 14 |
| LB-19 | b_simple | 128 | 91 | 1,092 | 14 |

Vía: 705 instancias por km (Línea A, rieles, durmientes, catenaria, portales).

Tiempo de generación en Lune por escena (s): Escena03 0.99, Escena13 0.07, Escena14 0.09, Escena15 0.18.

## Estimación para la red completa

Kilómetros por tipo medidos en `datos/segmentos.csv` (201 km con tipo): cubierta 4.4, elevado 29.9, superficie 46.8, trinchera 1.6, tunel 118.3. Son la longitud de servicio; los 226 km de la red incluyen maniobras y talleres. Visibles desde el tren (superficie, elevado, trinchera): 78.3 km. La vía se estima sobre 226 km.

Promedio de los corredores lineales (LA, L9, LB; JAM es puntual): 39,090 triángulos/km y 78 piezas/km.

| Concepto | Estimación |
|---|---:|
| Ciudad (bandas 0 y 1) en tramos visibles | 3,060,408 triángulos · 6,096 piezas de malla |
| Horizonte global | 136,852 triángulos (ya hecho) |
| Vía | 159,244 instancias |
| Estaciones | 66,777 instancias · 764,487 triángulos |
| Generación de estaciones en el servidor | ~28.8 s (en Lune; repartir por streaming o pregenerar) |

Con streaming solo se cargan los bloques cercanos: el presupuesto que importa es por bloque
(60 000 triángulos, 2 000 instancias), no el total. El total importa para el tamaño del lugar y
para el trabajo de importación de mallas (piezas).
