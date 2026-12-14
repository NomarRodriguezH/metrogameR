# Reporte de validación — Base de estaciones Metro CDMX

Generado el 2026-12-14 por `scripts/construir_base.py` desde `crudos/`.

## Conteos por línea contra lo oficial

| Línea | Registros | Oficial STC | Resultado |
|---|---:|---:|---|
| 1 | 20 | 20 | OK |
| 2 | 24 | 24 | OK |
| 3 | 21 | 21 | OK |
| 4 | 10 | 10 | OK |
| 5 | 13 | 13 | OK |
| 6 | 11 | 11 | OK |
| 7 | 14 | 14 | OK |
| 8 | 19 | 19 | OK |
| 9 | 12 | 12 | OK |
| A | 10 | 10 | OK |
| B | 21 | 21 | OK |
| 12 | 20 | 20 | OK |
| **Total** | **195** | **195** | OK |

## Chequeos automáticos

- Órdenes 1..N sin huecos por línea: OK
- Ids únicos: 195 de 195
- Coordenadas dentro del área metropolitana (lat 19.20–19.65, lon −99.35–−98.90): 195 de 195
- Correspondencias simétricas: OK
- Estaciones físicas de correspondencia: 28 (60 registros estación-línea)
- Tramos entre estaciones consecutivas: 183 (esperados 183)
- Tipo de estación localizado: 195 de 195; sin tipo: ninguna
- Conteo por tipo (construcción Wikipedia normalizada): {'subterránea': 115, 'superficie': 55, 'elevada': 25}, que coincide con la cifra citada para la red: 115 subterráneas / 55 superficiales / 25 elevadas.

## Longitudes: traza vs oficial STC

| Línea | Suma tramos traza (m) | Servicio oficial STC (m) | Interestaciones+estaciones (m) |
|---|---:|---:|---:|
| 1 | 16669 | 16654 | 16804 |
| 2 | 20788 | 20713 | 20863 |
| 3 | 21341 | 21278 | 21428 |
| 4 | 9402 | 9363 | 9513 |
| 5 | 14477 | 14435 | 14585 |
| 6 | 11398 | 11434 | 11584 |
| 7 | 17082 | 17011 | 17161 |
| 8 | 17748 | 17679 | 17829 |
| 9 | 12935 | 13033 | 13183 |
| A | 14886 | 14893 | 15043 |
| B | 20300 | 20278 | 20426 |
| 12 | 24026 | 24110 | 24113 |

## Anomalías y diferencias entre fuentes

- Ningún tramo supera 250 m de diferencia entre traza e interestación oficial+150.
- La página STC de interestaciones trae totales con errores de transcripción propios: Línea 2 total de interestaciones impreso como 172,636 (la suma real es 17,263) y Línea 5 gran total impreso 9,513 (copia del de Línea 4). Se usan los valores por tramo, no esos totales.
- Longitud en servicio de Línea 12: la tabla de longitudes STC dice 24.110 km, la ficha de la línea dice 23.9 km y la suma de interestaciones+estaciones da 23.963 km. Se guarda el valor de la tabla de longitudes y la suma de tramos por separado.
- Longitud total de Línea 9: tabla de longitudes 15.375 km vs ficha de línea 15.679 km.
- Nombres corregidos ortográficamente desde la capa SGIRPC: Gomez Farías→Gómez Farías, Isabel La Católica→Isabel la Católica, Periferico Oriente→Periférico Oriente, San Andres Tomatlán→San Andrés Tomatlán, San Pedro de Los Pinos→San Pedro de los Pinos, Mixhiuca→Mixiuhca.
- La estación de Línea 9 aparece como Mixhiuca en la capa SGIRPC y como Mixiuhca en STC/Wikipedia; se usa Mixiuhca.
- Candelaria en Línea 4 aparece en Wikipedia como Candelaria/Palacio Legislativo; en la capa y en señalización de la línea es Candelaria.
- Etiopía/Plaza de la Transparencia aparece con errata 'Trasparencia' en la tabla de Wikipedia.

## Errores

Sin errores bloqueantes.
