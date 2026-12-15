#!/usr/bin/env bash
# Reconstruye el repositorio desde un paquete de vuelta o de entrega (docs/flujo-de-trabajo.md §10).
# Uso: tools/nube/retomar.sh ruta/al/paquete.bundle [directorio_destino]
set -euo pipefail
PAQUETE="${1:?Uso: retomar.sh paquete.bundle [destino]}"
DESTINO="${2:-$HOME/metrogame}"
git bundle verify "$PAQUETE"
if [ -d "$DESTINO/.git" ]; then
  git -C "$DESTINO" fetch "$PAQUETE" '+refs/heads/*:refs/remotes/paquete/*'
  echo "Ramas del paquete disponibles como paquete/*; revisa y avanza las locales."
else
  git clone -q "$PAQUETE" "$DESTINO"
  for rama in $(git -C "$DESTINO" for-each-ref --format='%(refname:lstrip=3)' refs/remotes/origin); do
    [ "$rama" = "HEAD" ] && continue
    git -C "$DESTINO" branch -q --track "$rama" "origin/$rama" 2>/dev/null || true
  done
fi
echo "Repositorio en $DESTINO. Lee CLAUDE.md y docs/estado.md para saber la fase en curso."
