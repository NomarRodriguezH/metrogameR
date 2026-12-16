#!/usr/bin/env python3
"""Fase 12 §3.7 · Presupuestos por bloque de la ciudad integrada (criterio 6, N3).

Lee los manifiestos versionados (assets/ciudad/<corredor>/manifiesto.json) de LA, L9 y el
horizonte y los compara con Config (PresupuestoTriangulosPorBloque, PresupuestoInstanciasPorBloque,
TriangulosMaxMalla). Escribe evidencia/fase-12/presupuestos.md. La misma revisión corre en Luau
(CiudadMallas.presupuestos, prueba tests/escena/ciudad12) al importar.

Uso: python3 tools/ciudad/presupuestos.py
"""
from __future__ import annotations

import json
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]


def config(nombre: str) -> float:
    t = (RAIZ / "src" / "shared" / "Config.luau").read_text(encoding="utf-8")
    return float(re.search(r'nombre = "' + nombre + r'",.*?valor = ([0-9.]+),', t, re.S).group(1))


def main():
    max_tri, max_piezas, max_malla = (config(n) for n in ("PresupuestoTriangulosPorBloque", "PresupuestoInstanciasPorBloque",
                                                         "TriangulosMaxMalla"))
    L = ["# Presupuestos por bloque de la ciudad integrada (Fase 12 §3.7)", "",
         "Generado por `tools/ciudad/presupuestos.py` desde los manifiestos versionados. Límites de `Config`:",
         f"{max_tri:,.0f} triángulos y {max_piezas:,.0f} piezas por bloque; {max_malla:,.0f} triángulos por malla (H-35).".replace(",", " "),
         "Una pieza es una MeshPart (una malla de un material). El tráfico y las personas no cuentan: son",
         "reservas fijas del cliente (`CantidadTraficoVisible` × 2 piezas, `CantidadPersonasVisibles` × 3).", ""]
    resumen = []
    for corredor in ("LA", "L9", "JAM", "LB", "horizonte"):
        man = json.loads((RAIZ / "assets" / "ciudad" / corredor / "manifiesto.json").read_text(encoding="utf-8"))
        bloques = man["bloques"]
        L += [f"## {corredor}", "", "| Bloque | Capa | Triángulos | Piezas | Malla mayor | Dentro |", "|---|---|---:|---:|---:|---|"]
        for b in bloques:
            mayor = max(a["triangulos"] for a in b["archivos"])
            dentro = b["triangulos"] <= max_tri and len(b["archivos"]) <= max_piezas and mayor <= max_malla
            L.append(f"| {b['bloque']} | {b['capa']} | {b['triangulos']:,} | {len(b['archivos'])} | {mayor:,} | "
                     f"{'sí' if dentro else '**NO**'} |".replace(",", " "))
        denso = max(bloques, key=lambda b: b["triangulos"])
        total = sum(b["triangulos"] for b in bloques)
        piezas = sum(len(b["archivos"]) for b in bloques)
        resumen.append((corredor, len(bloques), total, piezas, denso["bloque"], denso["triangulos"]))
        L += ["", f"Total: {total:,} triángulos en {piezas} piezas. Bloque más denso: **{denso['bloque']}** "
              f"({denso['triangulos']:,} triángulos, {denso['triangulos'] / max_tri:.0%} del presupuesto).".replace(",", " "), ""]
    L += ["## Resumen", "", "| Corredor | Bloques | Triángulos | Piezas | Bloque más denso |", "|---|---:|---:|---:|---|"]
    for c, nb, t, p, d, dt in resumen:
        L.append(f"| {c} | {nb} | {t:,} | {p} | {d} ({dt:,}) |".replace(",", " "))
    L.append("")
    salida = RAIZ / "evidencia" / "fase-12" / "presupuestos.md"
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text("\n".join(L), encoding="utf-8")
    for r in resumen:
        print("[presupuestos]", r)


if __name__ == "__main__":
    main()
