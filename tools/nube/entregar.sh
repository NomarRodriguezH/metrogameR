#!/usr/bin/env bash
# Prepara una entrega por paquete (docs/flujo-de-trabajo.md §10).
# Uso: tools/nube/entregar.sh NN [directorio_salida]
# Corre todas las pruebas, regenera la evidencia, crea entrega-NN.bundle y, si no existe,
# entregas/ENTREGA-NN.md con la plantilla. Falla si alguna prueba falla.
set -euo pipefail
NN="${1:?Uso: entregar.sh NN [salida]}"
SALIDA="${2:-${METROGAME_ENTREGAS:-/tmp}}"
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$RAIZ"

echo "== Pruebas"
stylua --check src tests tools/escena
if [ -f roblox.yml ]; then selene src tests; else selene --config selene-nube.toml src tests; fi
lune run tests/correr
python3 -m pytest -q tests/datos
rojo build default.project.json --output build/metrogame.rbxl

echo "== Evidencia"
python3 tools/evidencia/todo.py

if [ -n "$(git status --porcelain)" ]; then
  echo "Hay cambios sin commit; haz commit antes de entregar." >&2
  exit 1
fi

PLANTILLA="entregas/ENTREGA-$NN.md"
if [ ! -f "$PLANTILLA" ]; then
  {
    echo "# Entrega $NN"
    echo
    echo "**Fecha:** $(date +%F) · **Paquete:** \`entrega-$NN.bundle\` (todas las ramas)"
    echo
    echo "## Ramas"
    echo
    git for-each-ref --format='- `%(refname:short)` — %(objectname:short) %(subject)' refs/heads
    echo
    echo "## Verificación en Studio pendiente"
    echo
    echo "(llenar desde la especificación de la fase)"
  } > "$PLANTILLA"
  echo "Plantilla creada: $PLANTILLA (complétala y haz commit, luego vuelve a correr)"
  exit 1
fi

git bundle create "$SALIDA/entrega-$NN.bundle" --all
git bundle verify "$SALIDA/entrega-$NN.bundle"
echo "Entrega lista: $SALIDA/entrega-$NN.bundle"
