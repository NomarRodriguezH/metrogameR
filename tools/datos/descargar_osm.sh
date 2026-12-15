#!/usr/bin/env bash
# Descarga el extracto OSM de la CDMX de BBBike y verifica su MD5 contra el CHECKSUM publicado.
# Uso: tools/datos/descargar_osm.sh [directorio]   (por defecto: build/osm)
# El .pbf no se versiona (pesa ~19 MB); se regenera con este script. Licencia: ODbL.
set -euo pipefail
DIR="${1:-build/osm}"
mkdir -p "$DIR"
BASE=https://download.bbbike.org/osm/bbbike/MexicoCity
for f in MexicoCity.osm.pbf MexicoCity.poly CHECKSUM.txt; do
  curl -sSf -m 600 -o "$DIR/$f" "$BASE/$f"
done
esperado=$(grep 'MexicoCity.osm.pbf' "$DIR/CHECKSUM.txt" | awk '{print $1}' | head -1)
real=$(md5sum "$DIR/MexicoCity.osm.pbf" | awk '{print $1}')
if [ "$esperado" != "$real" ]; then
  echo "MD5 no coincide: esperado $esperado, obtenido $real" >&2
  exit 1
fi
echo "OK $DIR/MexicoCity.osm.pbf ($real). Siguiente: python3 -I tools/datos/segmentar.py $DIR/MexicoCity.osm.pbf"
