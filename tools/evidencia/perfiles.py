#!/usr/bin/env python3
"""Perfil vertical de las 12 líneas: a qué altura va el tren en cada tramo.

Altura de cada estación por su tipo de construcción (valores provisionales, ver
docs/vista-ciudad-por-linea.md §3) y rampas entre niveles con pendiente máxima por tipo de
rodadura. La distancia horizontal es `distancia_acumulada_m` de la base (sobre la traza real).

Uso: python3 tools/evidencia/perfiles.py --salida evidencia/mapa/perfiles.svg
"""
from __future__ import annotations

import argparse
import csv
from pathlib import Path
from xml.sax.saxutils import escape

RAIZ = Path(__file__).resolve().parents[2]
ORDEN = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]

# Altura del riel respecto a la calle, en metros (provisional hasta la Fase 01).
NIVEL_POR_CONSTRUCCION = {
    "Túnel Profundo": -25.0,
    "Túnel profundo": -25.0,
    "Subterráneo y Túnel profundo": -18.0,
    "Subterránea": -6.0,
    "Subterráneo": -6.0,
    "Superficie": 0.0,
    "Superficial": 0.0,
    "Elevada": 9.0,
    "Elevado": 9.0,
    "Sobre-Elevada": 15.0,
}
# Pendiente máxima de rampa (provisional): rodadura neumática sube más que la férrea.
PENDIENTE_MAX = {"neumática": 0.07, "férrea": 0.04}
MEDIA_ANDEN_M = 75.0  # el andén (150 m) va plano


def leer(nombre: str) -> list[dict]:
    with open(RAIZ / "datos" / nombre, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def cambios_de_nivel(linea: str) -> list[float]:
    """Distancias (sobre la traza) donde la segmentación de la Fase 01 cambia de nivel."""
    ruta = RAIZ / "datos" / "segmentos.csv"
    if not ruta.exists():
        return []
    nivel = {"tunel": -1, "superficie": 0, "cubierta": 0, "trinchera": 0, "elevado": 1}
    seg = [g for g in leer("segmentos.csv") if g["linea"] == linea]
    return [float(b["desde_m"]) for a, b in zip(seg, seg[1:]) if nivel[a["tipo"]] != nivel[b["tipo"]]]


def perfil(estaciones: list[dict], pendiente: float, cambios: list[float] | None = None) -> list[tuple[float, float]]:
    """Puntos (distancia, altura): andenes planos y rampas en el cambio de nivel de la segmentación
    (o centradas entre estaciones si no hay segmentación)."""
    pts: list[tuple[float, float]] = []
    for i, e in enumerate(estaciones):
        s, h = float(e["distancia_acumulada_m"]), NIVEL_POR_CONSTRUCCION[e["construccion_fuente"]]
        if i > 0:
            ant = estaciones[i - 1]
            s0, h0 = float(ant["distancia_acumulada_m"]), NIVEL_POR_CONSTRUCCION[ant["construccion_fuente"]]
            if h != h0:
                largo = abs(h - h0) / pendiente
                libre = (s - MEDIA_ANDEN_M) - (s0 + MEDIA_ANDEN_M)
                largo = min(largo, max(libre, 1.0))
                medio = (s0 + s) / 2
                dentro = [c for c in (cambios or []) if s0 + MEDIA_ANDEN_M < c < s - MEDIA_ANDEN_M]
                if dentro:
                    medio = dentro[0]
                pts += [(medio - largo / 2, h0), (medio + largo / 2, h)]
        pts += [(s - MEDIA_ANDEN_M, h), (s + MEDIA_ANDEN_M, h)]
    return pts


def generar(salida: Path) -> None:
    E = leer("estaciones.csv")
    lineas = {l["linea"]: l for l in leer("lineas.csv")}
    km_max = max(float(e["distancia_acumulada_m"]) for e in E) + 400
    ancho, izq, der = 3600.0, 260.0, 60.0
    alto_fila, cab = 300.0, 200.0
    esc_x = (ancho - izq - der) / km_max
    esc_y = 3.6  # px por metro de altura
    H = cab + alto_fila * len(ORDEN) + 60
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho:.0f}" height="{H:.0f}" '
         f'viewBox="0 0 {ancho:.0f} {H:.0f}" font-family="DejaVu Sans, sans-serif">',
         f'<rect width="{ancho:.0f}" height="{H:.0f}" fill="#fff"/>',
         '<text x="40" y="80" font-size="52" font-weight="bold">Perfil vertical de las 12 líneas</text>',
         '<text x="42" y="130" font-size="26" fill="#444">Altura del riel respecto a la calle por tipo de construcción '
         '(provisional) · rampas en los cambios de nivel de OSM (Fase 01), pendiente máx. 7 % neumática / 4 % férrea · altura ×'
         f'{esc_y / esc_x:.0f} respecto a la distancia</text>',
         '<text x="42" y="170" font-size="22" fill="#666">Arriba de la línea de calle se ve la ciudad; '
         'abajo es túnel. Fuente: datos/estaciones.csv (tipo de construcción y distancias reales).</text>']
    for fila, ln in enumerate(ORDEN):
        y0 = cab + fila * alto_fila + alto_fila * 0.55  # nivel de calle de la fila
        color = "#00843D" if ln == "B" else lineas[ln]["color_hex"]
        es = sorted((e for e in E if e["linea"] == ln), key=lambda e: int(e["orden"]))
        pend = PENDIENTE_MAX[lineas[ln]["rodadura"]] if "rodadura" in lineas[ln] else 0.07
        pts = perfil(es, pend, cambios_de_nivel(ln))
        # suelo
        o.append(f'<rect x="{izq}" y="{y0:.1f}" width="{ancho-izq-der:.0f}" height="{30*esc_y:.0f}" fill="#f1ece4"/>')
        o.append(f'<line x1="{izq}" y1="{y0:.1f}" x2="{ancho-der:.0f}" y2="{y0:.1f}" stroke="#8a7f70" stroke-width="2"/>')
        o.append(f'<rect x="30" y="{y0-60:.1f}" width="70" height="44" rx="8" fill="{color}"/>'
                 f'<text x="65" y="{y0-28:.1f}" font-size="30" font-weight="bold" fill="#fff" text-anchor="middle">{ln}</text>'
                 f'<text x="110" y="{y0-28:.1f}" font-size="20" fill="#333">{escape(lineas[ln]["rodadura"])}</text>')
        d = " ".join(f"{izq + s*esc_x:.1f},{y0 - h*esc_y:.1f}" for s, h in pts)
        o.append(f'<polyline points="{d}" fill="none" stroke="{color}" stroke-width="7" stroke-linejoin="round"/>')
        for k, e in enumerate(es):
            s, h = float(e["distancia_acumulada_m"]), NIVEL_POR_CONSTRUCCION[e["construccion_fuente"]]
            x, y = izq + s * esc_x, y0 - h * esc_y
            o.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="7" fill="#fff" stroke="#222" stroke-width="3"/>')
            ty = y - 16 if h >= 0 else y + 26
            o.append(f'<text x="{x:.1f}" y="{ty:.1f}" font-size="15" text-anchor="start" '
                     f'transform="rotate(-35 {x:.1f} {ty:.1f})" fill="#222">{escape(e["nombre"])}</text>')
    # eje de km
    ye = H - 30
    for km in range(0, int(km_max / 1000) + 1, 2):
        x = izq + km * 1000 * esc_x
        o.append(f'<line x1="{x:.1f}" y1="{cab}" x2="{x:.1f}" y2="{ye-20}" stroke="#eee" stroke-width="1"/>'
                 f'<text x="{x:.1f}" y="{ye:.0f}" font-size="20" text-anchor="middle" fill="#555">{km} km</text>')
    o.append("</svg>")
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text("\n".join(o), encoding="utf-8")
    print(f"SVG: {salida}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--salida", type=Path, required=True)
    generar(ap.parse_args().salida)
