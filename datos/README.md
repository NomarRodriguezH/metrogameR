# Base de datos de estaciones — Metro CDMX: Hora Pico

195 registros estación-línea de las 12 líneas del Metro de la Ciudad de México,
con coordenadas, orden, correspondencias, tipo de construcción, distancias
entre estaciones sobre la traza real y campos ADN de la fase visual
(llenados en las seis estaciones de la rebanada de prueba).

Generada el 2026-12-14. Regenerar: `python3 scripts/construir_base.py`
(agregar `--descargar` para volver a bajar SGIRPC y Wikipedia) y después
`python3 -I tools/datos/enriquecer.py` para reaplicar el ADN (desde `adn/`) y los
campos de la Fase 01; el constructor regenera el ADN en `null`.
Verificar: `python3 scripts/verificar_base.py`.

## Archivos

| Archivo | Contenido |
|---|---|
| `estaciones.csv` / `estaciones.json` | 195 registros, uno por estación en cada línea. Una correspondencia aparece una vez por línea que pasa por ella. |
| `lineas.csv` / `lineas.json` | 12 líneas: color, terminales, estaciones, longitudes oficiales, rodadura, tren de referencia. |
| `tramos.csv` | 183 tramos entre estaciones consecutivas con distancia sobre traza, geodésica e interestación oficial STC. |
| `correspondencias.csv` | 28 estaciones físicas de transbordo con las líneas que conectan. |
| `reporte-validacion.md` | Conteos contra lo oficial, chequeos, anomalías y diferencias entre fuentes. |
| `crudos/` | Fuentes descargadas o transcritas, con procedencia. |
| `scripts/construir_base.py` | Constructor reproducible desde `crudos/`. |
| `scripts/llenar_adn_rebanada.py` | Aplica el ADN visual de las seis estaciones de la rebanada con sus fuentes. Se corre después de `construir_base.py`. |
| `scripts/verificar_base.py` | Chequeo independiente de los archivos de salida. |

## Diccionario de datos — estaciones

| Campo | Significado |
|---|---|
| `id` | Identificador único estación-línea, ej. `L1-01`, `LA-02`, `L12-20`. |
| `linea` | `1`–`9`, `A`, `B`, `12`. |
| `orden` | Posición en la línea según el campo `est` de la capa SGIRPC. El sentido de cada línea está en `lineas.csv` (`sentido_orden_datos`); no todas van en el mismo sentido geográfico. |
| `nombre` | Nombre oficial actual, con correcciones ortográficas documentadas en `notas` y en el reporte. |
| `slug` | Nombre en minúsculas sin acentos, separado por guiones. |
| `es_terminal`, `es_correspondencia` | Booleanos. Correspondencia = el mismo nombre aparece en más de una línea; coincide con el tipo Transbordo de la fuente. |
| `lineas_correspondencia` | Otras líneas que pasan por la estación (lista en JSON, separadas por `;` en CSV). |
| `lat`, `lon` | Coordenadas del punto de estación en la capa SGIRPC. En correspondencias cada línea tiene su propio punto (centro de andén de esa línea), por eso los puntos de una misma estación física pueden distar decenas o cientos de metros: ver `separacion_maxima_puntos_m` en `correspondencias.csv`. |
| `x_m`, `y_m` | Plano local en metros con origen en Zócalo/Tenochtitlan (L2-13). Proyección equirectangular local: `x = R·cos(lat0)·Δlon`, `y = R·Δlat`, con R = 6 371 008.8 m y ángulos en radianes. x crece al oriente, y al norte. |
| `tipo_estacion` | `subterránea` / `elevada` / `superficie`, normalizado desde la construcción de la tabla de estaciones de Wikipedia. Conteo total 115 / 25 / 55, igual a la cifra citada para la red. |
| `construccion_fuente` | Valor original de la fuente: Cajón subterráneo, Túnel profundo, Viaducto elevado, Sobre-elevada, etc. Útil para la familia constructiva del ADN. |
| `tipo_anden` | Lleno solo en las seis estaciones de la rebanada (LA-01, LA-02, LA-03, L9-01, L7-08, L4-02) desde referencias fotográficas y descriptivas citadas en `referencias_foto`; el de L4-02 es provisional de familia. `null` en los otros 189 registros, sin inventar. |
| `alcaldia_municipio` | Alcaldía o municipio según la capa SGIRPC; puede traer dos valores cuando la estación está en límite. |
| `color_hex` | Color de línea de la ficha de Wikipedia. En Línea B es el gris; el verde es su segundo color distintivo. |
| `distancia_desde_anterior_m` | Distancia a la estación anterior medida sobre la traza (polilínea) de la línea SGIRPC, proyectando el punto de cada estación sobre la traza (cadenamiento). Es distancia centro a centro siguiendo la vía, no línea recta. La primera estación de cada línea lleva 0. |
| `distancia_acumulada_m` | Suma de tramos desde la primera estación en el sentido de `orden`. |
| `anio_inauguracion`, `cve_est_fuente` | Año y clave de la capa SGIRPC. |
| `fuente_coordenadas`, `confianza`, `notas` | Procedencia y advertencias por registro. |
| `paleta_muros`, `materiales`, `cubierta`, `arte_rasgos`, `referencias_foto` | Campos ADN de la fase visual, llenos en las seis estaciones de la rebanada. Los hex de paleta son estimaciones visuales desde fotografía, no mediciones oficiales; `referencias_foto` cita URL, qué muestra cada fuente y licencia si es foto. `null` en el resto = pendiente, sin inventar. Ficha completa en `../adn-rebanada.md`. |
| `estado_adn` | `completo_rebanada` en LA-02, LA-03, L9-01 y L7-08; `parcial_rebanada` en LA-01 (paleta sin foto directa del andén) y L4-02 (andén/paleta de familia Línea 4, sin foto directa); `pendiente` en los otros 189 registros. |

## Archivos agregados en la Fase 01 (2026-12-15)

| Archivo | Contenido |
|---|---|
| `segmentos.csv` | Segmentos homogéneos por línea sobre el cadenamiento de la traza SGIRPC: `linea`, `desde_m`, `hasta_m`, `tipo` (tunel, superficie, trinchera, cubierta o elevado), `layer_osm`, `fuente`, `confianza` y `notas`. Generado por `tools/datos/segmentar.py`. |
| `pasillos.csv` | Pasillos de correspondencia de la rebanada: longitud de recorrido, tramo en escaleras, fuente y confianza. `tools/datos/pasillos.py`. |
| `vialidades/<corredor>.geojson` | Vías de los corredores visibles con `lanes`, `oneway`, `maxspeed` (con bandera si son inferidos), más los semáforos. `tools/datos/corredores.py`. |
| `referencias_visuales.csv` | Referencias reconocibles con posición, altura, punto de vista, distancia y línea de visión. `tools/datos/corredores.py`. |
| `terminales.json` | Plantillas de vías de las terminales de la rebanada. |
| `adn/<id>.json` y `adn/esquema.json` | Fichas ADN por estación; las aplica `tools/datos/enriquecer.py`. |
| `trenes/*.json` y `trenes/esquema.json` | Fichas de tren: dinámica, manipulador, puertas y sonidos, con fuente y confianza por dato. |
| `control/*.json` y `control/esquema.json` | Sistemas de control (SACEM y PA 135): modos, indicaciones y sanciones. |
| `crudos/osm/` | Procedencia del extracto OSM (`FUENTE.md`), vías asignadas y validación. El `.pbf` no se versiona: se baja con `tools/datos/descargar_osm.sh`. |

Columnas nuevas en `estaciones.*`: `nivel_riel_m`, `fuente_nivel`, `vista_desde_anden`,
`fuente_vista`, `segmento_osm`, `x_anden_m`, `y_anden_m` y `fuente_anden`. En `lineas.*`:
`color_hex_secundario`.

**Orden de regeneración:**

1. `scripts/construir_base.py`
2. `tools/datos/descargar_osm.sh`
3. `tools/datos/segmentar.py <pbf>`
4. `tools/datos/pasillos.py <pbf>`
5. `tools/datos/corredores.py <pbf>`
6. `tools/datos/enriquecer.py`, que aplica el ADN y los campos nuevos

## Diccionario — tramos

`distancia_traza_m` es la distancia de juego recomendada (sobre la traza real).
`distancia_geodesica_m` es la recta entre puntos, solo para comparación.
`longitud_interestacion_oficial_stc_m` es la interestación publicada por el STC;
sumada a los 150 m de longitud de estación aproxima la distancia centro a centro
(`interestacion_mas_estacion_m`), y `diferencia_traza_vs_oficial_m` compara ambas.
Ningún tramo difiere más de 250 m entre traza e interestación oficial + 150.

## Fuentes

Acceso a todas: 2026-12-14.

1. **SGIRPC CDMX — Atlas de Riesgos, servicio ArcGIS `Movilidad_Integrada_CDMX`**
   (Gobierno de la Ciudad de México). Capa 0 Metro Estaciones y capa 1 Metro Líneas,
   consulta GeoJSON:
   `https://serviciosatlas.sgirpc.cdmx.gob.mx/arcgis/rest/services/AtlasCapasPublicas/Movilidad_Integrada_CDMX/FeatureServer/0/query`
   y `.../1/query`. De aquí salen orden, nombres, tipo terminal/transbordo,
   alcaldía, coordenadas y traza de cada línea. Guardado en
   `crudos/sgirpc_metro_estaciones.geojson` y `crudos/sgirpc_metro_lineas.geojson`.
   Es la capa geográfica oficial de la ciudad; sus nombres ya traen las
   denominaciones actuales (Zócalo/Tenochtitlan, Niños Héroes/Poder Judicial CDMX,
   Etiopía/Plaza de la Transparencia, Viveros/Derechos Humanos).
2. **STC Metro — sitio oficial.** Longitud de interestaciones por tramo:
   `https://metro.cdmx.gob.mx/longitud-de-estacion` y longitudes por línea:
   `https://metro.cdmx.gob.mx/longitud-lineas`. Transcritas a
   `crudos/stc_interestaciones.csv` y `crudos/stc_longitudes_lineas.csv`
   porque el sitio no responde a descarga directa desde este entorno;
   la transcripción se hizo desde el texto publicado, con URL y fecha en cada fila.
3. **Wikipedia en español — artículos de cada línea** (licencia CC BY-SA 4.0;
   atribución: Wikipedia y sus editores). Tabla de estaciones para la
   construcción por estación, ficha para color hex, rodadura y flota.
   Guardado en `crudos/wikipedia_linea_*.wikitext.txt` y resumido en
   `crudos/lineas_metadata.json`. Las estaciones futuras que aparecen en
   algunas tablas (p. ej. ampliación de Línea 12) se excluyen al emparejar
   contra la capa SGIRPC: solo entran las 195 en servicio.

## Fuentes intentadas y no usadas

- **Datos Abiertos CDMX (SEMOVI): GTFS estático y capa de líneas y estaciones.**
  El portal no respondió a la descarga directa desde este entorno
  (los sitios del Gobierno CDMX restringen acceso fuera de México).
  Se sustituyó por la capa ArcGIS oficial de la SGIRPC, que trae el mismo
  contenido geográfico. Queda pendiente cruzar contra el GTFS cuando se
  pueda descargar: la capa SHP publicada es de 2021 y la descripción del
  GTFS habla de la versión de 2022, así que tampoco se asumen vigentes
  sin validación contra la lista actual del STC, validación que aquí se
  hizo contra conteos y nombres actuales.
- **OpenStreetMap (Overpass):** la consulta de estaciones subterráneas no
  devolvió datos (errores 502 y respuestas no JSON en los espejos probados).
  No se incorporó ningún dato OSM a esta base, por lo que no aplica
  atribución ODbL en esta entrega. Si en la fase de ciudad exterior se
  usa OSM, la atribución © OpenStreetMap contributors (ODbL) es obligatoria.
- **Google Maps / Google Earth:** prohibido como fuente por sus términos;
  no se usó.

## Método

1. Descargar capa SGIRPC de estaciones y líneas; agrupar por línea y ordenar
   por el campo `est`.
2. Corregir ortografía de nombres contra el uso oficial STC, dejando nota.
3. Derivar correspondencias por nombre normalizado repetido entre líneas y
   verificar simetría y coincidencia con el tipo Transbordo de la fuente.
4. Proyectar coordenadas a plano local en metros con origen en Zócalo/Tenochtitlan.
5. Medir distancias por cadenamiento: proyectar cada punto de estación sobre
   la polilínea de su línea y restar posiciones a lo largo de la traza.
6. Emparejar la construcción de Wikipedia por línea y nombre normalizado,
   con alias documentados en el script; normalizar a
   subterránea/elevada/superficie conservando el valor original.
7. Validar conteos oficiales, órdenes, ids, coordenadas, simetría de
   correspondencias y comparar sumas de tramos contra longitudes STC.

## Limitaciones honestas

- El punto de estación es el de la capa oficial; en correspondencias cada
  línea tiene el suyo y la separación entre puntos llega a 636 m en
  Atlalilco, que refleja la distancia real entre andenes, no un error.
- La traza SGIRPC es la línea de servicio simplificada, no el eje exacto de
  cada vía; la suma de tramos por línea queda a menos de ~100 m de la
  longitud en servicio oficial en la mayoría de líneas (ver reporte).
- `tipo_estacion` viene de Wikipedia (confianza media), no de una tabla
  oficial por estación; el conteo total coincide con la cifra de la red.
- `tipo_anden` y el ADN visual solo están llenos en las seis estaciones de
  la rebanada; los hex de paleta son estimados desde foto y dos registros
  (LA-01, L4-02) quedan parciales por falta de foto directa de su andén.
  Auditorio (L7-08) adopta el estado de su remodelación reabierta el
  2026-05-18; las fotos de 2025 son el estado anterior. Sin datos de
  Google Maps/Street View en las referencias ADN.
- La flota de referencia por línea cambia con la operación diaria; es la
  flota asignada según la ficha consultada, no una garantía de qué tren
  pasa hoy.
- Las longitudes oficiales STC traen inconsistencias internas entre sus
  propias páginas (Línea 9 total, Línea 12 en servicio, totales de
  interestaciones de Líneas 2 y 5); están documentadas en el reporte y
  los valores se guardan por separado sin forzarlos a cuadrar.

## Qué sigue (fase ADN)

La rebanada de prueba (Pantitlán A y 9, Agrícola Oriental, Canal de San
Juan, Auditorio L7, Jamaica L4) ya tiene ADN en la base y ficha en
`../adn-rebanada.md`. Quedan dos provisionales por foto directa de andén:
paleta de LA-01 y andén/paleta de L4-02. Para el resto de la red, por
cada registro: paleta de muros y azulejo, materiales, cubierta, arte y
rasgos propios, referencias fotográficas de andén en ambos sentidos y
tipo de andén, desde fotos con licencia verificada o fotos propias,
extendiendo el patrón de `scripts/llenar_adn_rebanada.py`.
