#!/usr/bin/env python3
"""Fase 09 (criterio 8): gráfica velocidad–tiempo del FM-86 y del FE-07 (SVG estático).

Lee evidencia/fase-09/vt.json (lune run tools/escena/vt09) y escribe evidencia/fase-09/vt.svg.
A: arranque en T5 y frenado en F6, simulación contra la curva de la ficha.
B: turno de ida Pantitlán → Canal de San Juan con el conductor automático.
Paleta categórica validada (slots 1 y 2 de la referencia de dataviz), tintas de texto neutras.
Uso: python3 -I tools/evidencia/vt09.py
"""
import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DATOS = json.loads((RAIZ / "evidencia/fase-09/vt.json").read_text())
COLOR = {"fm-86": "#257de0", "fe-07": "#f47230"}
NOMBRE = {"fm-86": "FM-86", "fe-07": "FE-07 (provisional)"}
TEXTO, TEXTO2, REJILLA = "#191919", "#666666", "#e6e6e6"
W, H = 960, 380


def panel(o, y0, titulo, series, tmax, vmax, notas):
    x0, ancho, alto = 70, W - 230, H - 110
    def X(t): return x0 + t / tmax * ancho
    def Y(v): return y0 + alto - v / vmax * alto
    o.append(f'<text x="{x0}" y="{y0 - 22}" font-size="16" font-weight="700" fill="{TEXTO}">{titulo}</text>')
    o.append(f'<text x="{x0}" y="{y0 - 6}" font-size="12" fill="{TEXTO2}">{notas}</text>')
    for v in range(0, int(vmax) + 1, 20):
        o.append(f'<line x1="{x0}" x2="{x0 + ancho}" y1="{Y(v):.1f}" y2="{Y(v):.1f}" stroke="{REJILLA}" stroke-width="1"/>')
        o.append(f'<text x="{x0 - 8}" y="{Y(v) + 4:.1f}" font-size="12" text-anchor="end" fill="{TEXTO2}">{v}</text>')
    paso = 20 if tmax > 100 else 10
    for t in range(0, int(tmax) + 1, paso):
        o.append(f'<text x="{X(t):.1f}" y="{y0 + alto + 18}" font-size="12" text-anchor="middle" fill="{TEXTO2}">{t}</text>')
    o.append(f'<line x1="{x0}" x2="{x0 + ancho}" y1="{Y(0):.1f}" y2="{Y(0):.1f}" stroke="#999999" stroke-width="1"/>')
    o.append(f'<text x="{x0 + ancho / 2}" y="{y0 + alto + 36}" font-size="12" text-anchor="middle" fill="{TEXTO2}">tiempo (s)</text>')
    o.append(f'<text x="{x0 - 48}" y="{y0 + alto / 2}" font-size="12" text-anchor="middle" fill="{TEXTO2}" '
             f'transform="rotate(-90 {x0 - 48} {y0 + alto / 2})">velocidad (km/h)</text>')
    etiquetas = []
    for clave, puntos, discontinua in series:
        d = " ".join(f"{'M' if i == 0 else 'L'}{X(t):.1f},{Y(v):.1f}" for i, (t, v) in enumerate(puntos))
        extra = ' stroke-dasharray="6 5" stroke-opacity="0.75"' if discontinua else ""
        o.append(f'<path d="{d}" fill="none" stroke="{COLOR[clave]}" stroke-width="2" stroke-linejoin="round"{extra}/>')
        if not discontinua:
            tp, vp = max(puntos, key=lambda p: p[1])
            etiquetas.append((clave, tp, vp))
    # Etiquetas directas en el pico de cada serie, separadas si chocan.
    usados = []
    for clave, tp, vp in sorted(etiquetas, key=lambda e: -e[2]):
        y = Y(vp) - 10
        while any(abs(y - u) < 16 for u in usados):
            y += 16
        usados.append(y)
        o.append(f'<text x="{X(tp) + 6:.1f}" y="{y:.1f}" font-size="12" font-weight="700" fill="{TEXTO}">'
                 f'{NOMBRE[clave]} · {vp:.0f} km/h</text>')
    # Leyenda.
    ly = y0 + 10
    for clave in ("fm-86", "fe-07"):
        o.append(f'<line x1="{W - 150}" x2="{W - 126}" y1="{ly}" y2="{ly}" stroke="{COLOR[clave]}" stroke-width="3"/>')
        o.append(f'<text x="{W - 120}" y="{ly + 4}" font-size="12" fill="{TEXTO}">{NOMBRE[clave]}</text>')
        ly += 20
    return Y


def main():
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{2 * H + 20}" '
         f'font-family="Helvetica, Arial, sans-serif"><rect width="100%" height="100%" fill="#ffffff"/>']
    a = DATOS["arranque"]
    series = []
    tmax = 0
    for clave in ("fm-86", "fe-07"):
        series.append((clave, a[clave]["ficha"], True))
        series.append((clave, a[clave]["sim"], False))
        tmax = max(tmax, a[clave]["sim"][-1][0], a[clave]["ficha"][-1][0])
    panel(o, 60, "A · Arranque en T5 (40 s) y frenado en F6, vía plana, 3/4 de carga",
          series, round(tmax / 10 + 0.5) * 10, 100,
          "Continua: simulación (DinamicaTren, con jerk y resistencias). Discontinua: curva de la ficha.")
    t = DATOS["turno"]
    series = [(c, t[c]["puntos"], False) for c in ("fm-86", "fe-07")]
    tmax = max(t[c]["puntos"][-1][0] for c in t)
    panel(o, H + 80, "B · Turno de ida Pantitlán → Canal de San Juan en CMC (conductor automático)",
          series, round(tmax / 20 + 0.5) * 20, 80,
          f"Calificación: FM-86 {t['fm-86']['total']} · FE-07 {t['fe-07']['total']}. "
          "El FE-07 usa datos provisionales (M/NC).")
    o.append("</svg>")
    (RAIZ / "evidencia/fase-09/vt.svg").write_text("\n".join(o), encoding="utf-8")
    print("evidencia/fase-09/vt.svg")


if __name__ == "__main__":
    main()
