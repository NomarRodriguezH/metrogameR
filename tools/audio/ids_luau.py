#!/usr/bin/env python3
"""Fase 16 §3.6 · Genera src/shared/Audio/Ids.luau desde assets/audio/catalogo.json,
assets/audio/hojas.json (tools/audio/hojas.py) y assets/audio/ids.json (los rbxassetid que pone la
sesión de Studio al subir los archivos).

ids.json: { "<hoja o clave>": "<id numérico>" }. Lo normal es subir solo las hojas
(hoja_efectos_1…); cada sonido se toca con su región dentro de la hoja. Si una clave suelta tiene
id propio (se subió su archivo de build/audio/), gana sobre la hoja y se toca completa (inicio y
fin en 0). Si ids.json no existe, se crea con las hojas vacías; las hojas nuevas se agregan vacías
sin tocar las que ya tienen id.

Uso: python3 tools/audio/ids_luau.py
"""
from __future__ import annotations

import json
import subprocess
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
CATALOGO = RAIZ / "assets" / "audio" / "catalogo.json"
IDS = RAIZ / "assets" / "audio" / "ids.json"
HOJAS = RAIZ / "assets" / "audio" / "hojas.json"
SALIDA = RAIZ / "src" / "shared" / "Audio" / "Ids.luau"


def texto(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    catalogo = json.loads(CATALOGO.read_text(encoding="utf-8"))
    hojas = json.loads(HOJAS.read_text(encoding="utf-8"))
    ids = json.loads(IDS.read_text(encoding="utf-8")) if IDS.exists() else {}
    claves = {c["clave"] for c in catalogo}
    # Solo se conservan las hojas y las claves sueltas que ya tienen id.
    ids = {k: v for k, v in ids.items() if v or k.startswith("hoja_")}
    for h in hojas["hojas"]:
        ids.setdefault(h["nombre"], "")
    IDS.write_text(json.dumps(dict(sorted(ids.items())), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    def ubicar(clave: str) -> tuple[str, float, float]:
        if ids.get(clave):
            return ids[clave], 0.0, 0.0
        r = hojas["sonidos"][clave]
        return ids.get(r["hoja"], ""), r["inicio"], r["fin"]

    subidos = sum(1 for c in claves if ubicar(c)[0])
    L = ["--!strict",
         "-- GENERADO por tools/audio/ids_luau.py desde assets/audio/catalogo.json e ids.json: no editar.",
         f"-- {len(catalogo)} sonidos; {subidos} con id de asset (los sube la sesión de Studio).",
         "-- Sonidos: clave → { id, inicio, fin, grupo, bucle, duracion }; inicio y fin (s) son la región",
         "-- dentro de la hoja subida (0 y 0: archivo completo). Voz: texto del anuncio → clave (respaldo",
         "-- con archivos cuando Config.VozAnuncios.modo = \"archivos\").",
         "",
         "export type Sonido = { id: string, inicio: number, fin: number, grupo: string, bucle: boolean, duracion: number }",
         "",
         "local Ids: { Sonidos: { [string]: Sonido }, Voz: { [string]: string } } = {",
         "    Sonidos = {"]
    for c in catalogo:
        id_, ini, fin = ubicar(c["clave"])
        L.append(f"        [{texto(c['clave'])}] = {{ id = {texto(id_)}, inicio = {ini}, fin = {fin}, grupo = {texto(c['grupo'])}, "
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
