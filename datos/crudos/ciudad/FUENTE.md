# Fuentes de la ciudad (Fase 11)

Descargadas con `tools/ciudad/descargar.py` el 2026-12-16.

| Archivo | Fuente | Licencia | Notas |
|---|---|---|---|
| `overture-edificios.json.gz` | Overture Maps Foundation, release 2026-11-18.0, tema `buildings` (s3://overturemaps-us-west-2) | ODbL 1.0 | 100 325 huellas en las cajas de los corredores (LA, L9, JAM, LB) con su procedencia: Microsoft ML Buildings 43 268, Google Open Buildings 34 342, OpenStreetMap 22 715. Overture deduplica: cada huella viene de una sola fuente. Casi sin alturas (50 con altura, 908 con niveles) |
| `dem-valle-150m.png` / `.json` | Copernicus DEM GLO-30 (s3://copernicus-dem-30m), teselas N19 W100 y N19 W099; apertura morfológica de 90 m sobre la malla de 30 m (quita edificios y árboles) y máximo por celda de 150 m | © DLR e.V. 2010-2014 y © Airbus Defence and Space GmbH 2014-2018, provisto bajo COPERNICUS por la UE y la ESA; uso libre con atribución | Valle de México y sierras: lon −99.80 a −98.55, lat 19.00 a 19.80; 1 838–5 389 m. El original es un modelo de superficie; la apertura deja el terreno (`tools/ciudad/descargar.py --dem`) |
| `build/osm/MexicoCity.osm.pbf` (no se versiona) | OpenStreetMap, extracto BBBike MexicoCity (mismo MD5 que la Fase 01) | ODbL 1.0 | `tools/datos/descargar_osm.sh` |

**No disponible:** INEGI (modelos DSM y DTM). Su servidor no está en la red de la nube; se usa
el DEM de Copernicus para el relieve y reglas por zona para las alturas. Si el dueño quiere
probarlo, la sesión de Windows puede descargarlo.
