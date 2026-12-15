#!/usr/bin/env python3
"""Fase 06 §3.11 · Lista de pendientes visuales desde el registro de provisionales.

Lee datos/adn/juego/*.json (estaciones construidas) y añade, para las estaciones de la rebanada
que aún no tienen ADN de juego, los provisionales de familia que fija H-03. Escribe
evidencia/fase-06/pendientes-visuales.md con estación, campo, valor usado, categoría y la foto
que lo confirmaría.

Uso: python3 -I tools/datos/pendientes.py
"""
from __future__ import annotations

import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
JUEGO = RAIZ / "datos" / "adn" / "juego"
SALIDA = RAIZ / "evidencia" / "fase-06" / "pendientes-visuales.md"

# H-03: provisionales de familia de las estaciones aún no construidas en la Fase 06.
BASE_H03 = {
    "L4-02": [("tipo_anden", "familia L4 elevada"), ("paleta", "familia L4"), ("cubierta", "familia L4")],
    "L7-08": [("paleta (hex de granito y madera)", "ficha, por confirmar")],
    "LB-17": [("todo el ADN", "familia B superficie")],
    "LB-18": [("todo el ADN", "familia B superficie")],
    "LB-19": [("todo el ADN", "familia B superficie")],
}
POR_CONFIRMAR_H03 = {"L7-08"}  # sus campos usan la ficha: no llevan rótulo


def registro() -> list[dict]:
    filas = []
    for p in sorted(JUEGO.glob("*.json")):
        d = json.loads(p.read_text(encoding="utf-8"))
        for prov in d.get("provisionales", []):
            filas.append({"estacion": d["id"], "campo": prov["campo"], "valor": prov["valor"],
                          "categoria": prov["tipo"], "foto": prov["foto"], "construida": True})
    construidas = {f["estacion"] for f in filas} | {p.stem for p in JUEGO.glob("*.json")}
    for est, campos in BASE_H03.items():
        if est in construidas:
            continue
        for campo, valor in campos:
            filas.append({"estacion": est, "campo": campo, "valor": valor,
                          "categoria": "por_confirmar" if est in POR_CONFIRMAR_H03 else "familia",
                          "foto": "foto libre de la estación que muestre el campo", "construida": False})
    return filas


def main() -> None:
    filas = registro()
    nombres = {"familia": "Provisional de familia (rótulo «PROVISIONAL» en escena)",
               "por_confirmar": "Por confirmar (sin rótulo)"}
    lineas = [
        "# Pendientes visuales de la rebanada",
        "",
        "Generado por `tools/datos/pendientes.py` desde `datos/adn/juego/*.json` y la base de H-03.",
        "No se edita a mano. Cada fila dice qué valor se usó y qué foto lo confirmaría.",
        "",
    ]
    for cat in ("familia", "por_confirmar"):
        lineas += [f"## {nombres[cat]}", "", "| Estación | Construida | Campo | Valor usado | Foto que lo confirmaría |",
                   "|---|---|---|---|---|"]
        for f in filas:
            if f["categoria"] == cat:
                lineas.append(f"| {f['estacion']} | {'sí' if f['construida'] else 'no'} | {f['campo']} | "
                              f"{f['valor']} | {f['foto']} |")
        lineas.append("")
    SALIDA.parent.mkdir(parents=True, exist_ok=True)
    SALIDA.write_text("\n".join(lineas), encoding="utf-8")
    print(f"{len(filas)} pendientes → {SALIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
