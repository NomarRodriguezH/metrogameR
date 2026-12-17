#!/usr/bin/env python3
"""Fase 19 §3.3 · Costo medido por kilómetro y por estación, y estimación de la red completa.

Fuentes (todas versionadas y regenerables):
- ciudad por corredor: assets/ciudad/<corredor>/manifiesto.json (tools/ciudad);
- horizonte global: assets/ciudad/horizonte/manifiesto.json;
- estaciones y vía en el juego: evidencia/fase-18/presupuestos.json (tools/rendimiento/presupuestos);
- familia de cada estación: datos/adn/juego/*.json;
- kilómetros por tipo de segmento: datos/segmentos.csv.

Salida: evidencia/fase-19/costos.json y costos.md.
Uso: python3 tools/evidencia/costos19.py
"""
from __future__ import annotations

import csv
import json
import math
import sys
from collections import defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "tools" / "ciudad"))
import corredores  # noqa: E402

SALIDA = RAIZ / "evidencia" / "fase-19"
TOTAL_KM = 226.0  # longitud de servicio de la red (requerimientos §1)
TOTAL_ESTACIONES = 195


def largo_km(corredor: str) -> float:
    pts = corredores.puntos(corredor)
    total = 0.0
    for (a, b), (c, d) in zip(pts, pts[1:]):
        dy = (c - a) * 111_000
        dx = (d - b) * 111_000 * math.cos(math.radians((a + c) / 2))
        total += math.hypot(dx, dy)
    return total / 1000


def main():
    SALIDA.mkdir(parents=True, exist_ok=True)
    # Ciudad por corredor y banda (0 = cercana, 1 = media).
    ciudad = []
    for c in ("LA", "L9", "JAM", "LB"):
        m = json.loads((RAIZ / "assets" / "ciudad" / c / "manifiesto.json").read_text(encoding="utf-8"))
        tri = defaultdict(int)
        piezas = defaultdict(int)
        for b in m["bloques"]:
            tri[b["capa"]] += b["triangulos"]
            piezas[b["capa"]] += len(b.get("archivos") or [1])
        km = largo_km(c)
        ciudad.append({
            "corredor": c, "km": round(km, 2),
            "triangulos_banda0": tri["cercana"], "triangulos_banda1": tri["media"],
            "piezas": sum(piezas.values()),
            "triangulos_por_km": round((tri["cercana"] + tri["media"]) / km),
            "piezas_por_km": round(sum(piezas.values()) / km, 1),
        })
    h = json.loads((RAIZ / "assets" / "ciudad" / "horizonte" / "manifiesto.json").read_text(encoding="utf-8"))
    horizonte = {"triangulos": sum(b["triangulos"] for b in h["bloques"]), "bloques": len(h["bloques"])}

    # Estaciones por familia y vía por km, del reporte de presupuestos.
    p = json.loads((RAIZ / "evidencia" / "fase-18" / "presupuestos.json").read_text(encoding="utf-8"))
    familia = {f.stem: json.loads(f.read_text(encoding="utf-8")).get("familia")
               for f in (RAIZ / "datos" / "adn" / "juego").glob("*.json")}
    estaciones = []
    via_instancias = 0
    generacion = {}
    for e in p["escenas"]:
        generacion[e["nombre"].split(" · ")[0]] = round(e["generacionSegundos"], 2)
        for b in e["bloques"]:
            if b["bloque"].startswith("estación "):
                i = b["bloque"].split(" ", 1)[1]
                estaciones.append({"estacion": i, "familia": familia.get(i), "instancias": b["instancias"],
                                   "partes": b["partes"], "triangulos": b["triangulos"], "luces": b["luces"]})
            if e["nombre"].startswith("Escena03") and b["bloque"].startswith("Via_A"):
                via_instancias += b["instancias"]
    via_por_km = via_instancias / largo_km("LA")

    # Kilómetros por tipo (lo visible desde el tren: superficie, elevado, trinchera).
    km_tipo = defaultdict(float)
    for r in csv.DictReader(open(RAIZ / "datos" / "segmentos.csv", encoding="utf-8")):
        km_tipo[r["tipo"]] += (float(r["hasta_m"]) - float(r["desde_m"])) / 1000
    km_medidos = sum(km_tipo.values())
    # Los segmentos cubren la longitud de servicio (~201 km); los 226 km incluyen maniobras y
    # talleres, que no se ven desde el tren: la ciudad se estima sobre lo visible en servicio.
    km_visibles = km_tipo["superficie"] + km_tipo["elevado"] + km_tipo["trinchera"]

    # Promedio por km solo con corredores lineales (JAM es un punto: dos estaciones juntas).
    lineales = [c for c in ciudad if c["km"] >= 1]
    tri_km = sum(c["triangulos_por_km"] for c in lineales) / len(lineales)
    piezas_km = sum(c["piezas_por_km"] for c in lineales) / len(lineales)
    inst_est = sum(e["instancias"] for e in estaciones) / len(estaciones)
    tri_est = sum(e["triangulos"] for e in estaciones) / len(estaciones)
    gen_est = sum(generacion.values()) / len(estaciones)
    estimacion = {
        "km_red": TOTAL_KM, "km_visibles_estimados": round(km_visibles, 1), "estaciones": TOTAL_ESTACIONES,
        "ciudad_triangulos": round(tri_km * km_visibles), "ciudad_piezas": round(piezas_km * km_visibles),
        "horizonte_triangulos": horizonte["triangulos"],
        "via_instancias": round(via_por_km * TOTAL_KM),
        "estaciones_instancias": round(inst_est * TOTAL_ESTACIONES),
        "estaciones_triangulos": round(tri_est * TOTAL_ESTACIONES),
        "generacion_estaciones_segundos": round(gen_est * TOTAL_ESTACIONES, 1),
    }
    salida = {"ciudad": ciudad, "horizonte": horizonte, "estaciones": estaciones, "via_instancias_por_km": round(via_por_km),
              "generacion_lune_segundos": generacion, "km_por_tipo": {k: round(v, 1) for k, v in km_tipo.items()},
              "estimacion": estimacion}
    (SALIDA / "costos.json").write_text(json.dumps(salida, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    L = ["# Costo por kilómetro y por estación (Fase 19 §3.3, generado)", "",
         "Generado por `tools/evidencia/costos19.py` desde los manifiestos de la ciudad, el reporte de",
         "presupuestos de la Fase 18 y los datos de la red.", "",
         "## Ciudad por corredor (bandas 0 y 1)", "",
         "| Corredor | km | Triángulos banda 0 | Triángulos banda 1 | Piezas | Triángulos/km | Piezas/km |",
         "|---|---:|---:|---:|---:|---:|---:|"]
    for c in ciudad:
        L.append(f"| {c['corredor']} | {c['km']} | {c['triangulos_banda0']:,} | {c['triangulos_banda1']:,} | {c['piezas']:,} | {c['triangulos_por_km']:,} | {c['piezas_por_km']} |")
    L += ["", f"Horizonte global (una sola vez para toda la red): {horizonte['triangulos']:,} triángulos en {horizonte['bloques']} bloques.", "",
          "## Estaciones por familia (en el juego)", "",
          "| Estación | Familia | Instancias | Partes | Triángulos | Luces |", "|---|---|---:|---:|---:|---:|"]
    for e in sorted(estaciones, key=lambda x: x["estacion"]):
        L.append(f"| {e['estacion']} | {e['familia']} | {e['instancias']} | {e['partes']} | {e['triangulos']:,} | {e['luces']} |")
    L += ["", f"Vía: {round(via_por_km):,} instancias por km (Línea A, rieles, durmientes, catenaria, portales).", "",
          "Tiempo de generación en Lune por escena (s): " + ", ".join(f"{k} {v}" for k, v in generacion.items()) + ".", "",
          "## Estimación para la red completa", "",
          f"Kilómetros por tipo medidos en `datos/segmentos.csv` ({km_medidos:.0f} km con tipo): " +
          ", ".join(f"{k} {v:.1f}" for k, v in sorted(km_tipo.items())) +
          f". Son la longitud de servicio; los {TOTAL_KM:.0f} km de la red incluyen maniobras y talleres. Visibles desde el tren (superficie, elevado, trinchera): {km_visibles:.1f} km. La vía se estima sobre {TOTAL_KM:.0f} km.", "",
          f"Promedio de los corredores lineales (LA, L9, LB; JAM es puntual): {tri_km:,.0f} triángulos/km y {piezas_km:.0f} piezas/km.", "",
          "| Concepto | Estimación |", "|---|---:|",
          f"| Ciudad (bandas 0 y 1) en tramos visibles | {estimacion['ciudad_triangulos']:,} triángulos · {estimacion['ciudad_piezas']:,} piezas de malla |",
          f"| Horizonte global | {horizonte['triangulos']:,} triángulos (ya hecho) |",
          f"| Vía | {estimacion['via_instancias']:,} instancias |",
          f"| Estaciones | {estimacion['estaciones_instancias']:,} instancias · {estimacion['estaciones_triangulos']:,} triángulos |",
          f"| Generación de estaciones en el servidor | ~{estimacion['generacion_estaciones_segundos']} s (en Lune; repartir por streaming o pregenerar) |",
          "", "Con streaming solo se cargan los bloques cercanos: el presupuesto que importa es por bloque",
          "(60 000 triángulos, 2 000 instancias), no el total. El total importa para el tamaño del lugar y",
          "para el trabajo de importación de mallas (piezas)."]
    (SALIDA / "costos.md").write_text("\n".join(L) + "\n", encoding="utf-8")
    print(f"[costos] {SALIDA.relative_to(RAIZ)}/costos.md")


if __name__ == "__main__":
    main()
