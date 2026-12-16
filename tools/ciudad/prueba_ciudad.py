#!/usr/bin/env python3
"""Fase 11 · Prueba N2 del pipeline de ciudad (criterios 1 y 3).

1. Reproducible: genera cada corredor y el horizonte dos veces en carpetas temporales distintas y
   compara archivo por archivo el sha256 de los manifiestos (y que el conjunto de archivos sea el
   mismo).
2. Límites: ninguna malla pasa de TriangulosMaxMalla (H-35) y ningún bloque de corredor pasa de
   PresupuestoTriangulosPorBloque. Reporta el presupuesto por bloque.

Requiere bpy (venv de Blender). Escribe evidencia/fase-11/reproducibilidad.json y copia los
manifiestos a assets/ciudad/<corredor>/manifiesto.json (el contrato versionado con la Fase 12).

Uso: python tools/ciudad/prueba_ciudad.py [--corredor LA ...] [--sin-horizonte]
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402

AQUI = Path(__file__).resolve().parent
EVIDENCIA = C.RAIZ / "evidencia" / "fase-11" / "reproducibilidad.json"


def config(nombre: str) -> float:
    t = (C.RAIZ / "src" / "shared" / "Config.luau").read_text(encoding="utf-8")
    m = re.search(r'nombre = "' + nombre + r'",.*?valor = ([0-9.]+),', t, re.S)
    return float(m.group(1))


def correr(nombre: str, salida: Path) -> dict:
    if nombre == "horizonte":
        cmd = [sys.executable, str(AQUI / "horizonte.py"), "--salida", str(salida)]
    else:
        cmd = [sys.executable, str(AQUI / "generar.py"), "--corredor", nombre, "--salida", str(salida)]
    subprocess.run(cmd, check=True, capture_output=True)
    return json.loads((salida / nombre / "manifiesto.json").read_text(encoding="utf-8"))


def hashes(man: dict) -> dict:
    return {a["archivo"]: a["sha256"] for b in man["bloques"] for a in b["archivos"]}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--corredor", action="append")
    ap.add_argument("--sin-horizonte", action="store_true")
    a = ap.parse_args()
    nombres = a.corredor or list(C.CORREDORES)
    if not a.sin_horizonte:
        nombres.append("horizonte")
    max_malla = int(config("TriangulosMaxMalla"))
    max_bloque = int(config("PresupuestoTriangulosPorBloque"))
    informe = {"triangulos_max_malla": max_malla, "presupuesto_por_bloque": max_bloque, "resultados": {}}
    fallas = []
    for nombre in nombres:
        with tempfile.TemporaryDirectory() as d1, tempfile.TemporaryDirectory() as d2:
            m1, m2 = correr(nombre, Path(d1)), correr(nombre, Path(d2))
            h1, h2 = hashes(m1), hashes(m2)
            distintos = sorted(k for k in set(h1) | set(h2) if h1.get(k) != h2.get(k))
            peor_malla = max((x["triangulos"], x["archivo"]) for b in m1["bloques"] for x in b["archivos"])
            bloques = sorted(((b["triangulos"], b["bloque"]) for b in m1["bloques"]), reverse=True)
            r = {
                "archivos": len(h1),
                "reproducible": not distintos,
                "distintos": distintos[:10],
                "malla_mas_pesada": {"archivo": peor_malla[1], "triangulos": peor_malla[0]},
                "bloque_mas_pesado": {"bloque": bloques[0][1], "triangulos": bloques[0][0]},
                "triangulos_total": sum(t for t, _ in bloques),
                "presupuesto_por_bloque": {b: t for t, b in sorted(bloques, key=lambda x: x[1])},
            }
            informe["resultados"][nombre] = r
            if distintos:
                fallas.append(f"{nombre}: {len(distintos)} archivos cambian entre corridas")
            if peor_malla[0] > max_malla:
                fallas.append(f"{nombre}: {peor_malla[1]} tiene {peor_malla[0]} triángulos")
            if nombre != "horizonte" and bloques[0][0] > max_bloque:
                fallas.append(f"{nombre}: bloque {bloques[0][1]} con {bloques[0][0]} triángulos")
            destino = C.RAIZ / "assets" / "ciudad" / nombre / "manifiesto.json"
            destino.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(Path(d1) / nombre / "manifiesto.json", destino)
            print(f"[prueba] {nombre}: {len(h1)} archivos, reproducible={not distintos}, "
                  f"malla máx {peor_malla[0]}, bloque máx {bloques[0][0]}")
    informe["fallas"] = fallas
    EVIDENCIA.write_text(json.dumps(informe, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    if fallas:
        print("\n".join(fallas))
        sys.exit(1)
    print("[prueba] todo bien")


if __name__ == "__main__":
    main()
