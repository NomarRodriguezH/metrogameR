#!/usr/bin/env python3
"""Fase 09B (evidencia N4): informes de capacitación dibujados desde los datos del informe.

Lee evidencia/fase-09b/informes.json (lune run tools/escena/informe09b) y escribe
evidencia/fase-09b/informes.svg: por escenario, veredicto, gráfica de velocidad real contra
objetivo y límite, pasos del procedimiento y faltas con su momento y su código. Es el mismo
contenido que muestra Informe.client; el aspecto del juego se verifica en Studio.
Paleta: slots 1 y 2 validados (dataviz) más gris neutro para el límite.
Uso: python3 -I tools/evidencia/informe09b.py
"""
import json
from html import escape
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DATOS = json.loads((RAIZ / "evidencia/fase-09b/informes.json").read_text())
REAL, OBJETIVO, LIMITE = "#257de0", "#f47230", "#9c9c9c"
TEXTO, TEXTO2, REJILLA = "#191919", "#666666", "#e6e6e6"
VERDE, ROJO = "#0a7a1f", "#c62828"
W, H = 1100, 330


def panel(o, y0, inf):
    tx = inf["textos"]
    color = VERDE if inf["aprobado"] else ROJO
    o.append(f'<text x="20" y="{y0 + 22}" font-size="17" font-weight="700" fill="{TEXTO}">{escape(tx["titulo"])}</text>')
    o.append(f'<text x="20" y="{y0 + 44}" font-size="14" font-weight="700" fill="{color}">{escape(tx["veredicto"])} · {escape(tx["motivo"])}</text>')
    o.append(f'<text x="20" y="{y0 + 62}" font-size="11" fill="{TEXTO2}">{escape(tx["aviso"])}</text>')
    # Gráfica.
    gx, gy, gw, gh = 60, y0 + 80, 600, 200
    m = inf["muestras"]
    tmax = max(x[0] for x in m) or 1
    vmax = max(20, max(max(x[1], x[2], x[3]) for x in m))
    vmax = (int(vmax / 10) + 1) * 10
    X = lambda t: gx + t / tmax * gw
    Y = lambda v: gy + gh - v / vmax * gh
    for v in range(0, vmax + 1, 20):
        o.append(f'<line x1="{gx}" x2="{gx + gw}" y1="{Y(v):.1f}" y2="{Y(v):.1f}" stroke="{REJILLA}"/>')
        o.append(f'<text x="{gx - 6}" y="{Y(v) + 4:.1f}" font-size="11" text-anchor="end" fill="{TEXTO2}">{v}</text>')
    for t in range(0, int(tmax) + 1, 50):
        o.append(f'<text x="{X(t):.1f}" y="{gy + gh + 15}" font-size="11" text-anchor="middle" fill="{TEXTO2}">{t}</text>')
    o.append(f'<text x="{gx + gw / 2}" y="{gy + gh + 30}" font-size="11" text-anchor="middle" fill="{TEXTO2}">tiempo del escenario (s) · km/h</text>')
    for k, color, ancho, guion in ((3, LIMITE, 1.5, ' stroke-dasharray="4 4"'), (2, OBJETIVO, 2, ""), (1, REAL, 2, "")):
        d = " ".join(f"{'M' if i == 0 else 'L'}{X(x[0]):.1f},{Y(x[k]):.1f}" for i, x in enumerate(m))
        o.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{ancho}"{guion}/>')
    for f in inf["faltas"]:
        o.append(f'<line x1="{X(f["t"]):.1f}" x2="{X(f["t"]):.1f}" y1="{gy}" y2="{gy + gh}" stroke="{ROJO}" stroke-width="1"/>')
    ly = gy + 6
    for nombre, color in (("real", REAL), ("objetivo (VISUCAB)", OBJETIVO), ("límite", LIMITE)):
        o.append(f'<line x1="{gx + gw - 150}" x2="{gx + gw - 130}" y1="{ly}" y2="{ly}" stroke="{color}" stroke-width="3"/>')
        o.append(f'<text x="{gx + gw - 125}" y="{ly + 4}" font-size="11" fill="{TEXTO}">{nombre}</text>')
        ly += 16
    # Pasos y faltas.
    x0, y = 700, y0 + 90
    o.append(f'<text x="{x0}" y="{y}" font-size="13" font-weight="700" fill="{TEXTO}">Procedimiento</text>')
    for p in inf["pasos"]:
        y += 18
        marca, color = ("✓", VERDE) if p["cumplido"] else ("✗", ROJO)
        o.append(f'<text x="{x0}" y="{y}" font-size="12" fill="{color}">{marca} {escape(tx["pasos"].get(p["id"], p["id"]))}</text>')
    y += 26
    o.append(f'<text x="{x0}" y="{y}" font-size="13" font-weight="700" fill="{TEXTO}">Faltas</text>')
    if not inf["faltas"]:
        y += 18
        o.append(f'<text x="{x0}" y="{y}" font-size="12" fill="{TEXTO2}">ninguna</text>')
    for f in inf["faltas"]:
        y += 18
        dam = " (DAM)" if f["dam"] else ""
        o.append(f'<text x="{x0}" y="{y}" font-size="12" fill="{ROJO}">{f["t"]:.1f} s · {escape(tx["faltas"].get(f["codigo"], f["codigo"]))}{dam}</text>')


def main():
    orden = ["c03", "c07", "c08"]
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H * len(orden) + 10}" '
         'font-family="Helvetica, Arial, sans-serif"><rect width="100%" height="100%" fill="#ffffff"/>']
    for i, k in enumerate(orden):
        panel(o, i * H + 5, DATOS[k])
        if i:
            o.append(f'<line x1="10" x2="{W - 10}" y1="{i * H}" y2="{i * H}" stroke="{REJILLA}" stroke-width="2"/>')
    o.append("</svg>")
    (RAIZ / "evidencia/fase-09b/informes.svg").write_text("\n".join(o), encoding="utf-8")
    print("evidencia/fase-09b/informes.svg")


if __name__ == "__main__":
    main()
