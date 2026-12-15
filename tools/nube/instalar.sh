#!/usr/bin/env bash
# Instala las herramientas de metrogame en una sesión de Claude en la nube (Linux).
# Idempotente: si ya están las versiones correctas, no recompila.
# Las descargas de releases de GitHub están bloqueadas en la nube; por eso se compila desde crates.io.
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
DESTINO="${METROGAME_TOOLS:-$HOME/.metrogame-tools}"
mkdir -p "$DESTINO"
export PATH="$DESTINO/bin:$PATH"

declare -A VERSIONES=([lune]=0.11.2 [rojo]=7.7.1 [selene]=0.33.0 [stylua]=2.7.0)
faltan=()
for herramienta in "${!VERSIONES[@]}"; do
  version="${VERSIONES[$herramienta]}"
  if command -v "$herramienta" >/dev/null 2>&1 && "$herramienta" --version 2>/dev/null | grep -q "$version"; then
    echo "ok   $herramienta $version"
  else
    faltan+=("$herramienta@$version")
  fi
done
if [ ${#faltan[@]} -gt 0 ]; then
  echo "compilando: ${faltan[*]} (puede tardar varios minutos)"
  for h in "${faltan[@]}"; do
    if [[ "$h" == stylua@* ]]; then
      # StyLua de crates.io solo trae Lua 5.1 por defecto: hace falta la sintaxis de Luau.
      cargo install "$h" --locked --root "$DESTINO" --features luau
    else
      cargo install "$h" --locked --root "$DESTINO"
    fi
  done
fi
# StyLua debe aceptar Luau; si no, recompilar con la característica luau.
if ! stylua --help 2>/dev/null | grep -q -i luau; then
  cargo install stylua@${VERSIONES[stylua]} --locked --root "$DESTINO" --features luau --force
fi

# Python
python3 -m pip install -q -r "$RAIZ/requirements.txt"

# Visor de evidencia (three.js); Playwright y Chromium ya vienen en el entorno.
(cd "$RAIZ/tools/evidencia" && npm install --silent --no-audit --no-fund)

echo "Herramientas listas en $DESTINO/bin. Agrega a tu PATH: export PATH=\"$DESTINO/bin:\$PATH\""
