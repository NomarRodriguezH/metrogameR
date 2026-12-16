# Referencias visuales de la rebanada (Fase 11 §3.4, criterio 4)

Generadas por `tools/ciudad/referencias.py` dentro de `generar.py`; triángulos medidos en el
manifiesto de cada corredor (`estadisticas.triangulos_referencias`). Renders con
`tools/ciudad/render.py --todas` (Cycles, 24 muestras).

| Referencia | Fuente (OSM) | Cómo se modela | Triángulos | Render |
|---|---|---|---:|---|
| Puente vehicular del Periférico sobre Zaragoza (Canal de San Juan) | w27572971 (trunk, layer 2) | Tablero extruido sobre la traza, 6.8 m × 2 por estar en segundo nivel, pilas cada 25 m | parte de 1 140 (9 puentes de LA) | `fase11-ref-puente-periferico.png`, `fase11-canal-cabina.png` |
| Puentes peatonales | `highway=footway` + `bridge` | Tablero de 2.6 m a 5.6 m, barandal y torres de escalera en los extremos | 2 980 (LA, 38), 2 110 (L9, 14), 1 120 (JAM, 18), 3 600 (LB, 37) | `fase11-la-aerea.png`, `fase11-lb-aerea.png` |
| CETRAM Pantitlán | w43705661 | 16 andenes con cubierta larga paralela al eje mayor; columnas cada 20 m; colocado como pieza rígida (centro con la hipótesis A, tamaño × F^−0.5) | 1 760 | `fase11-ref-cetram.png` |
| Palacio de los Deportes | r20951534 | Cúpula de cobre de 16 × 4 segmentos sobre tambor de concreto; radio 66 m en la capa cercana, 66/√F fuera de ella | 174 | `fase11-ref-palacio.png`, `fase11-l9-anden.png` |
| Arboleda de la Ciudad Deportiva | w346399050 | Hasta 1 600 árboles de copa simple (8 triángulos) en retícula de 38 m con desplazamiento pseudoaleatorio fijo dentro del polígono; caben 1 029 | 8 232 | `fase11-ref-arboleda.png` |
| Mercado de Jamaica | w1164605686 | Muro perimetral de 6 m y 13 naves con bóveda de 6 segmentos | 166 | `fase11-ref-mercado.png`, `fase11-jam-aerea.png` |

## Equilibrio silueta / triángulos

- **Palacio de los Deportes.** Con 16 × 4 segmentos se lee como cúpula desde el andén de L9
  (`fase11-l9-anden.png`) y cuesta 174 triángulos. No se probaron variantes con menos segmentos;
  a esa distancia la silueta ocupa pocos píxeles y más segmentos no aportan.
- **Mercado de Jamaica.** Lo reconocible es la serie de bóvedas; 6 segmentos por bóveda bastan.
  Las naves van a lo ancho del rectángulo mínimo del polígono.
- **CETRAM.** Las columnas cada 10 m costaban 3 200 triángulos sin cambio visible desde la vía;
  cada 20 m quedan en 1 760.
- **Arboleda.** Es lo más caro (8 232) pero va en su propia malla de material `copa`, bajo el
  límite de 20 000 por malla. Si la Fase 18 lo pide, la mitad de los árboles con la misma
  silueta de masa verde: el raleo es un parámetro.

## Correcciones hechas al revisar los renders

- El CETRAM está en la punta del eje de L9: mapear cada fila por separado las abría en abanico y
  las cubiertas se encimaban (en Cycles salían franjas negras; en Roblox parpadearían). Ahora es
  una pieza rígida.
- En los cruces las banquetas y camellones atravesaban la calle transversal y dos calles quedaban
  coplanares. Ahora se cortan a la distancia del medio ancho mayor que llega al cruce más 2.5 m, y
  el asfalto lleva una altura por jerarquía (diferencias de 4 mm).

## Pendiente para la Fase 12

Comparar cada referencia con fotografía con licencia (las fichas de `datos/estaciones.csv`
citan Wikimedia Commons) y decidir con el dueño la escala de las piezas rígidas.
