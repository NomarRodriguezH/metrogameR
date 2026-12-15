# Extracto de OpenStreetMap usado en la Fase 01

- **Fuente:** BBBike, extracto «MexicoCity»: https://download.bbbike.org/osm/bbbike/MexicoCity/
- **Descarga:** 2026-12-15, con `tools/datos/descargar_osm.sh`.
- **Archivo:** `MexicoCity.osm.pbf`, 19 398 616 bytes.
  - MD5 `afe410ec6ebb39b10881b80bfa2c5827` (coincide con el CHECKSUM publicado).
  - SHA-256 `29e67af6341fb701ee52f3cdf092aed86a4260609dd55947d3f578513767746e`.
- **Cobertura** (`MexicoCity.poly`): longitud −99.27 a −98.97, latitud 19.31 a 19.53.
  - Quedan **fuera** las puntas de la red: La Paz (A), Tláhuac (12) y Ciudad Azteca (B). En esos
    tramos `segmentos.csv` usa la base (tipo de estación) y lo marca.
  - Para la red completa, pedir un extracto mayor (extract.bbbike.org o Geofabrik México).
- **Licencia:** © colaboradores de OpenStreetMap, ODbL 1.0. Ver `docs/atribuciones.md`.
- **No se versiona el `.pbf`.** Se versionan sus derivados:
  - `vias_metro.geojson` (vías asignadas a cada línea);
  - `validacion_segmentos.json`;
  - `../../segmentos.csv`, `../../pasillos.csv`, `../../vialidades/` y
    `../../referencias_visuales.csv`.

  Los derivados también son ODbL.
