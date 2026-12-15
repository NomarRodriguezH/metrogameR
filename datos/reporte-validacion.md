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

---

# Validación v2 — Fase 01 (2026-12-15)

Generada con `tools/datos/` sobre el extracto OSM de BBBike (`crudos/osm/FUENTE.md`). Pruebas:
`tests/datos/test_fase01.py` (12 pruebas N2 en verde).

## Segmentación túnel / superficie / elevado (`segmentos.csv`, H-22)

- 825 vías `railway=subway` en el extracto; 333 asignadas a una línea.
- Conciliación con la base, tramo por tramo entre estaciones:
  - Donde OSM no tiene datos, manda el tipo de estación.
  - Donde OSM contradice la cifra oficial y el tipo de las estaciones, manda la base y se anota.
- Cada segmento declara su fuente y su confianza.

**Comparación por proporción** (% de la longitud de la línea). El STC suma la longitud de
operación, con vías de maniobra; la traza mide la de servicio entre terminales.

| Línea | Subterráneo OSM / STC | Superficie OSM / STC | Elevado OSM / STC | km desde la base |
|---|---|---|---|---:|
| 1 | 100.0 / 94.8 | 0.0 / 5.2 | 0 / 0 | 8.93 |
| 2 | 57.0 / 57.0 | 43.0 / 43.0 | 0 / 0 | 5.24 |
| 3 | 87.0 / 80.3 | 13.0 / 19.7 | 0 / 0 | 2.85 |
| 4 | 0 / 0 | 0.0 / 12.2 | 100.0 / 87.8 | 0.00 |
| 5 | 34.1 / 31.6 | 65.9 / 68.4 | 0 / 0 | 0.61 |
| 6 | 100.0 / 91.2 | 0.0 / 8.8 | 0 / 0 | 0.44 |
| 7 | 100.0 / 96.5 | 0.0 / 3.5 | 0 / 0 | 1.18 |
| 8 | 76.6 / 73.8 | 23.4 / 26.2 | 0 / 0 | 4.16 |
| 9 | 67.1 / 66.0 | 0 / 0 | 32.9 / 34.0 | 2.42 |
| A | 7.5 / 11.9 | 92.5 / 88.1 | 0 / 0 | 1.46 |
| B | 21.9 / 24.2 | 56.7 / 57.0 | 21.4 / 18.8 | 0.14 |
| 12 | 41.7 / 46.3 | 8.7 / 6.9 | 49.6 / 46.8 | 6.50 |

Tolerancia de la prueba: ±10 puntos.

**Discrepancias explicadas:**

- **Línea 4 (excepción):** OSM mapea toda la línea como elevada (`layer=1`). La base y el STC dan
  1.31 km a nivel de calle (Candelaria y Martín Carrera). No afecta a Jamaica, que es elevada. Por
  confirmar con foto.
- **Líneas 2, 3 y 8:** OSM marcaba como elevados o en túnel tramos que el STC da a nivel de calle:
  la Calz. de Tlalpan (L2), el norte de la L3 (Indios Verdes y Potrero, que Wikipedia confirma a
  nivel de calle) y Coyuya–Aculco (L8). Se usa la base; los tramos quedan con confianza baja.
- **Línea 1:** OSM tiene la línea mapeada solo en parte (8.9 km sin vía asignada). Se usa la base
  (subterránea).
- **Líneas A, 12 y B:** la Paz, Tláhuac y Ciudad Azteca quedan fuera del extracto y se usa la
  base.

**Hallazgos para la rebanada:**

- **Línea A:** túnel desde Pantitlán hasta **1 120 m**, trinchera 1 120–1 260 m y superficie
  después. El portal queda al **72 %** del tramo LA-01-02. Sustituye a `FraccionPortalTunelLA0102`
  (0.5 provisional).
- **Línea 9:** elevada hasta **~4 090 m** (entre Velódromo, en 3 740 m, y Mixiuhca, en 4 770 m)
  y en túnel después.

## Estaciones (`estaciones.csv`, `estaciones.json`)

| Campo nuevo | Valores |
|---|---|
| `nivel_riel_m` | Provisional por tipo de construcción (vista-ciudad §3) |
| `vista_desde_anden` | 115 cerradas, 79 híbridas, 1 abierta (L9-01). Las 6 de la rebanada con valor de ADN; el resto por defecto de familia, por confirmar con foto |
| `segmento_osm` | Tipo del segmento en el punto de la estación |
| `x_anden_m`, `y_anden_m` | LA-01 desde los dos andenes subterráneos de OSM (`layer=-1`) |

## Pasillos (`pasillos.csv`, H-24)

Pantitlán A–9 y Jamaica 4–9 quedan **provisionales**: la red peatonal de OSM no modela los
pasillos interiores. En Pantitlán dio 61 m sin escaleras entre un andén subterráneo y uno elevado,
lo cual no es creíble, y se descartó.

OSM sí confirma que los puntos de andén de la A y de la 9 están a unos 30–40 m en planta, y que
los andenes de la A son subterráneos. El transbordo es sobre todo vertical. **Pregunta abierta
para el dueño.**

## Vialidades (`vialidades/*.geojson`)

| Corredor | Vías | Semáforos | `lanes` inferido |
|---|---:|---:|---:|
| Línea A | 214 | 25 | 2 |
| Línea 9 | 153 | 34 | 2 |
| Jamaica | 141 | 56 | 0 |
| Línea B en Ecatepec | 124 | 0 | 11 |

## Referencias visuales (`referencias_visuales.csv`)

Línea de visión contra los edificios de OSM, sin relieve (el DEM entra en la Fase 11).

| Referencia | Desde | Distancia | Visible |
|---|---|---:|---|
| Palacio de los Deportes | L9-01 | 3.1 km | **sí** |
| Ciudad Deportiva Magdalena Mixhuca | L9-01 | 2.3 km | sí |
| Velódromo Olímpico | L9-01 | 3.3 km | sí |
| Autódromo Hermanos Rodríguez | L9-01 | 2.2 km | sí |
| CETRAM Pantitlán | L9-01 | 0.2 km | sí |
| Deportivo Leandro Valle | LA-02 | 0.7 km | sí |
| Mercado de Jamaica | L4-02 | 0.3 km | sí |
| Torre Latinoamericana | L4-02 | 3.2 km | sí |
| Estadio GNP Seguros | L9-01 | 2.7 km | no: tapado por edificios bajos; queda P |

Sin dato en OSM: Palacio Legislativo (no encontrado por nombre) y Peñón del Marqués (el cerro no
tiene nombre en el extracto).

## Terminales (`terminales.json`, H-19)

- **Pantitlán A:** OSM tiene un cruce subterráneo a 76–101 m, justo después del andén, más
  cambios de vía y vías de servicio. Confirma la plantilla «cruce delantero» (confianza media).
- **Pantitlán L9:** haz de vías elevadas con cambios a 93–172 m. La vía de servicio sigue
  provisional.

## Hechos recientes (H-27)

| Hecho | Resultado | Fuentes |
|---|---|---|
| Reapertura de Auditorio | **Confirmada** el 18 de mayo de 2026, con la remodelación al 80 % e inconclusa días después | [Publimetro](https://www.publimetro.com.mx/noticias/2026/05/18/asi-luce-la-renovada-estacion-auditorio-del-metro-con-vitrales-y-nueva-iluminacion/), [UnoTV](https://www.unotv.com/estados/ciudad-de-mexico/remodelacion-de-metro-auditorio-sigue-inconclusa-a-dias-del-mundial-2026/), [Chilango](https://www.chilango.com/noticias/abre-metro-auditorio-linea-7-fotos/) |
| Método «INEGI» de modelo 3D | **Confirmado con corrección:** es el trabajo de TU Delft (K. Arroyo Ohori y J. Stoter), modelos 3D de ciudades mexicanas con datos abiertos de INEGI. ISPRS, enero de 2026; blog de agosto de 2026. No es «noviembre de 2026» | [ISPRS](https://isprs-archives.copernicus.org/articles/XLVIII-3-W4-2025/3/2026/), [TU Delft](https://3d.bk.tudelft.nl/ken/en/2026/08/12/open-3d-city-models-mexico.html) |
| Flota por línea | Ver `docs/investigacion/conduccion-y-material-rodante.md` | — |
| Pantitlán de la Línea 1 | Sigue «subterránea» según la base; por confirmar | — |
| SACEM en las Líneas B y 8 en 2026 | Por confirmar | — |

## Color secundario (H-25)

`lineas.csv` y `lineas.json`: `color_hex_secundario` = `#00843D` en la Línea B (color del título
en la ficha de Wikipedia guardada).

## ADN en archivos (H-26)

- Las seis fichas quedan en `adn/<id>.json`, validadas contra `adn/esquema.json`.
- `tools/datos/enriquecer.py` las aplica sobre la base.
- `scripts/llenar_adn_rebanada.py` se retiró tras la migración.
- La prueba simula una regeneración con el ADN vacío y comprueba que se restaura.
