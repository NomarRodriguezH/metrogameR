#!/usr/bin/env python3
"""Fase 16 §3.6 · Genera src/shared/Audio/Ids.luau desde assets/audio/catalogo.json y
assets/audio/ids.json (los rbxassetid que pone la sesión de Studio al subir los archivos).

ids.json: { "<clave>": "<id numérico>" }. Si no existe, se crea con todas las claves vacías; las
claves nuevas se agregan vacías sin tocar las que ya tienen id.

Uso: python3 tools/audio/ids_luau.py
"""
from __future__ import annotations

import json
import subprocess
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
CATALOGO = RAIZ / "assets" / "audio" / "catalogo.json"
IDS = RAIZ / "assets" / "audio" / "ids.json"
SALIDA = RAIZ / "src" / "shared" / "Audio" / "Ids.luau"


def texto(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    catalogo = json.loads(CATALOGO.read_text(encoding="utf-8"))
    ids = json.loads(IDS.read_text(encoding="utf-8")) if IDS.exists() else {}
    for c in catalogo:
        ids.setdefault(c["clave"], "")
    IDS.write_text(json.dumps(dict(sorted(ids.items())), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    subidos = sum(1 for v in ids.values() if v)
    L = ["--!strict",
         "-- GENERADO por tools/audio/ids_luau.py desde assets/audio/catalogo.json e ids.json: no editar.",
         f"-- {len(catalogo)} sonidos; {subidos} con id de asset (los sube la sesión de Studio).",
         "-- Sonidos: clave → { id, grupo, bucle, duracion }. Voz: texto del anuncio → clave (respaldo",
         "-- con archivos cuando Config.VozAnuncios.modo = \"archivos\").",
         "",
         "export type Sonido = { id: string, grupo: string, bucle: boolean, duracion: number }",
         "",
         "local Ids: { Sonidos: { [string]: Sonido }, Voz: { [string]: string } } = {",
         "    Sonidos = {"]
    for c in catalogo:
        L.append(f"        [{texto(c['clave'])}] = {{ id = {texto(ids.get(c['clave'], ''))}, grupo = {texto(c['grupo'])}, "
                 f"bucle = {'true' if c['bucle'] else 'false'}, duracion = {c['duracion']} }},")
    L += ["    },", "    Voz = {"]
    for c in catalogo:
        if c.get("texto"):
            L.append(f"        [{texto(c['texto'])}] = {texto(c['clave'])},")
    L += ["    },", "}", "", "return Ids", ""]
    SALIDA.parent.mkdir(parents=True, exist_ok=True)
    SALIDA.write_text("\n".join(L), encoding="utf-8")
    try:
        subprocess.run(["stylua", str(SALIDA)], check=False, cwd=RAIZ)
    except FileNotFoundError:
        pass
    print(f"[audio] {SALIDA.relative_to(RAIZ)}: {len(catalogo)} sonidos, {subidos} subidos")


if __name__ == "__main__":
    main()
