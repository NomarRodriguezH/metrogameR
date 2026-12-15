#!/usr/bin/env python3
"""Pruebas N5 en el motor real con Open Cloud Luau Execution (docs/pruebas-en-la-nube.md).

INACTIVO hasta que existan: el lugar de pruebas (ROBLOX_UNIVERSE_ID, ROBLOX_PLACE_ID) y la clave
ROBLOX_API_KEY guardada como secreto del entorno (nunca en el repositorio), y el host
apis.roblox.com permitido.

Flujo: publicar build/metrogame.rbxl como nueva versión del lugar, lanzar una tarea de Luau
Execution con el script de pruebas y esperar el resultado.
Documentación: https://create.roblox.com/docs/cloud/reference/features/luau-execution
"""
from __future__ import annotations

import json
import os
import sys
import time
import urllib.request

API = "https://apis.roblox.com"


def _peticion(metodo: str, url: str, cuerpo: bytes | None, tipo: str, clave: str) -> dict:
    req = urllib.request.Request(url, data=cuerpo, method=metodo)
    req.add_header("x-api-key", clave)
    if cuerpo is not None:
        req.add_header("Content-Type", tipo)
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read().decode() or "{}")


def main() -> int:
    clave = os.environ.get("ROBLOX_API_KEY")
    universo = os.environ.get("ROBLOX_UNIVERSE_ID")
    lugar = os.environ.get("ROBLOX_PLACE_ID")
    if not (clave and universo and lugar):
        print("N5 inactivo: faltan ROBLOX_API_KEY, ROBLOX_UNIVERSE_ID o ROBLOX_PLACE_ID.")
        return 0
    rbxl = sys.argv[1] if len(sys.argv) > 1 else "build/metrogame.rbxl"
    script = open(sys.argv[2] if len(sys.argv) > 2 else "tests/nube/n5.luau", encoding="utf-8").read()
    with open(rbxl, "rb") as f:
        pub = _peticion("POST", f"{API}/universes/v1/{universo}/places/{lugar}/versions?versionType=Saved",
                        f.read(), "application/octet-stream", clave)
    version = pub["versionNumber"]
    tarea = _peticion("POST",
                      f"{API}/cloud/v2/universes/{universo}/places/{lugar}/versions/{version}/luau-execution-session-tasks",
                      json.dumps({"script": script}).encode(), "application/json", clave)
    ruta = tarea["path"]
    while True:
        time.sleep(3)
        estado = _peticion("GET", f"{API}/cloud/v2/{ruta}", None, "", clave)
        if estado.get("state") in ("COMPLETE", "FAILED", "CANCELLED"):
            print(json.dumps(estado, indent=2, ensure_ascii=False))
            return 0 if estado["state"] == "COMPLETE" else 1


if __name__ == "__main__":
    sys.exit(main())
