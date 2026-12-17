#!/usr/bin/env python3
"""Plano de diseño de la red: las 12 líneas en su traza real, al estilo del mapa del Metro.

Genera un SVG desde la base de datos del proyecto (sin escribir valores a mano):
- trazas de `datos/crudos/sgirpc_metro_lineas.geojson`
- estaciones, colores, terminales y correspondencias de `datos/*.csv`
- estado de construcción por línea (datos, ADN y estaciones generadas en el juego)

Uso:
    python3 tools/evidencia/mapa_red.py --salida evidencia/mapa/red.svg
    python3 tools/evidencia/mapa_red.py --salida evidencia/mapa/rebanada.svg --recorte rebanada

Después, `node tools/evidencia/svg_a_png.js <svg> <png>` lo convierte a imagen.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from datetime import date
from pathlib import Path
from xml.sax.saxutils import escape

RAIZ = Path(__file__).resolve().parents[2]
DATOS = RAIZ / "datos"
R_TIERRA = 6_371_008.8
METROS_POR_STUD = 0.28  # docs/resolucion-huecos.md H-06
F_ACTIVA = 2.0  # escala candidata activa, H-07 (se leerá de Config en la Fase 02)
ORDEN_LINEAS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]
# Estaciones alrededor de las cuales hay ciudad de mallas generada (tools/ciudad/corredores.py).
CIUDAD_GENERADA = {"LA": ["LA-01", "LA-02", "LA-03"], "L9": ["L9-01"], "JAM": ["L9-06", "L4-02"], "LB": ["LB-17", "LB-18", "LB-19"]}
REBANADA = {"LA-01", "LA-02", "LA-03", "L9-01", "L7-08", "L4-02", "LB-17", "LB-18", "LB-19"}
RECORTES = {
    # nombre: (x_min, y_min, x_max, y_max) en metros del plano local
    "rebanada": (4200.0, -4700.0, 8900.0, -900.0),
}


def leer_csv(nombre: str) -> list[dict]:
    with open(DATOS / nombre, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def cargar() -> tuple[list[dict], dict, dict, list[dict]]:
    estaciones = leer_csv("estaciones.csv")
    lineas = {l["linea"]: l for l in leer_csv("lineas.csv")}
    origen = next(e for e in estaciones if e["id"] == "L2-13")  # Zócalo/Tenochtitlan
    lat0, lon0 = float(origen["lat"]), float(origen["lon"])

    def xy(lon: float, lat: float) -> tuple[float, float]:
        return (
            R_TIERRA * math.cos(math.radians(lat0)) * math.radians(lon - lon0),
            R_TIERRA * math.radians(lat - lat0),
        )

    with open(DATOS / "crudos" / "sgirpc_metro_lineas.geojson", encoding="utf-8") as f:
        geo = json.load(f)
    trazas = {}
    for feat in geo["features"]:
        coords = feat["geometry"]["coordinates"]
        trazas[str(feat["properties"]["linea"])] = [xy(c[0], c[1]) for c in coords]
    corr = leer_csv("correspondencias.csv")
    return estaciones, lineas, trazas, corr


def estado_construccion(estaciones: list[dict]) -> dict[str, dict[str, int]]:
    """Avance por línea. 'generadas' se leerá del reporte de generación cuando exista (Fase 03+)."""
    reporte = RAIZ / "evidencia" / "generacion" / "estaciones_generadas.json"
    generadas = set(json.loads(reporte.read_text(encoding="utf-8"))) if reporte.exists() else set()
    avance: dict[str, dict[str, int]] = {}
    for e in estaciones:
        a = avance.setdefault(e["linea"], {"total": 0, "adn": 0, "generadas": 0})
        a["total"] += 1
        if e["estado_adn"] in ("completo_rebanada", "parcial_rebanada", "completo"):
            a["adn"] += 1
        if e["id"] in generadas:
            a["generadas"] += 1
    return avance


def cadenas(puntos: list[tuple[float, float]]) -> list[float]:
    acum = [0.0]
    for (x0, y0), (x1, y1) in zip(puntos, puntos[1:]):
        acum.append(acum[-1] + math.hypot(x1 - x0, y1 - y0))
    return acum


def proyectar(puntos, acum, x: float, y: float) -> float:
    """Distancia sobre la polilínea del punto más cercano a (x, y)."""
    mejor, mejor_s = float("inf"), 0.0
    for i, ((ax, ay), (bx, by)) in enumerate(zip(puntos, puntos[1:])):
        dx, dy = bx - ax, by - ay
        L2 = dx * dx + dy * dy or 1e-9
        t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / L2))
        px, py = ax + t * dx, ay + t * dy
        d = (px - x) ** 2 + (py - y) ** 2
        if d < mejor:
            mejor, mejor_s = d, acum[i] + t * math.sqrt(L2)
    return mejor_s


def tramo(puntos, acum, s0: float, s1: float) -> list[tuple[float, float]]:
    """Sub-polilínea entre dos distancias sobre la traza."""
    if s0 > s1:
        s0, s1 = s1, s0

    def punto(sv: float) -> tuple[float, float]:
        for i in range(len(acum) - 1):
            if acum[i] <= sv <= acum[i + 1]:
                t = (sv - acum[i]) / ((acum[i + 1] - acum[i]) or 1e-9)
                (ax, ay), (bx, by) = puntos[i], puntos[i + 1]
                return (ax + t * (bx - ax), ay + t * (by - ay))
        return puntos[-1]

    return [punto(s0)] + [p for p, a in zip(puntos, acum) if s0 < a < s1] + [punto(s1)]


def tramos_por_tipo(ln: str, estaciones: list[dict], traza) -> list[tuple[str, list]]:
    """Usa datos/segmentos.csv (Fase 01) si existe; si no, la aproximación por tipo de estación."""
    ruta = DATOS / "segmentos.csv"
    if ruta.exists():
        acum = cadenas(traza)
        clase = {"tunel": "subterraneo", "superficie": "superficie", "cubierta": "superficie",
                 "trinchera": "transicion", "elevado": "elevado"}
        res = []
        for g in leer_csv("segmentos.csv"):
            if g["linea"] == ln:
                res.append((clase[g["tipo"]], tramo(traza, acum, float(g["desde_m"]), float(g["hasta_m"]))))
        if res:
            return res
    return tramos_por_tipo_aprox(ln, estaciones, traza)


def tramos_por_tipo_aprox(ln: str, estaciones: list[dict], traza) -> list[tuple[str, list]]:
    """Clasifica cada tramo entre estaciones por la vista de ciudad que permite.

    Aproximación desde el tipo de estación de la base (la segmentación fina por OSM llega en la
    Fase 01): elevado si ambos extremos son elevados; superficie si ninguno es subterráneo;
    transición si solo uno lo es; subterráneo si ambos lo son.
    """
    acum = cadenas(traza)
    es = sorted((e for e in estaciones if e["linea"] == ln), key=lambda e: int(e["orden"]))
    res = []
    for a, b in zip(es, es[1:]):
        ta, tb = a["tipo_estacion"], b["tipo_estacion"]
        if ta == tb == "elevada":
            clase = "elevado"
        elif "subterránea" not in (ta, tb):
            clase = "superficie"
        elif ta == tb == "subterránea":
            clase = "subterraneo"
        else:
            clase = "transicion"
        s0 = proyectar(traza, acum, float(a["x_m"]), float(a["y_m"]))
        s1 = proyectar(traza, acum, float(b["x_m"]), float(b["y_m"]))
        res.append((clase, tramo(traza, acum, s0, s1)))
    return res


class Lienzo:
    def __init__(self, x0: float, y0: float, x1: float, y1: float, ancho_px: float, margen: float):
        self.x0, self.y1 = x0, y1
        self.s = (ancho_px - 2 * margen) / (x1 - x0)
        self.margen = margen
        self.ancho = ancho_px
        self.alto = (y1 - y0) * self.s + 2 * margen

    def p(self, x: float, y: float) -> tuple[float, float]:
        return (self.margen + (x - self.x0) * self.s, self.margen + (self.y1 - y) * self.s)


def caja_texto(x: float, y: float, texto: str, tam: float, ancla: str) -> tuple[float, float, float, float]:
    ancho = 0.56 * tam * len(texto)
    if ancla == "start":
        return (x, y - tam * 0.8, x + ancho, y + tam * 0.25)
    if ancla == "end":
        return (x - ancho, y - tam * 0.8, x, y + tam * 0.25)
    return (x - ancho / 2, y - tam * 0.8, x + ancho / 2, y + tam * 0.25)


def choca(a, b) -> bool:
    return not (a[2] < b[0] or b[2] < a[0] or a[3] < b[1] or b[3] < a[1])


def generar(salida: Path, recorte: str | None, capa: str = "red") -> None:
    estaciones, lineas, trazas, corr = cargar()
    todos = [pt for t in trazas.values() for pt in t]
    if recorte:
        x0, y0, x1, y1 = RECORTES[recorte]
        ancho_px, tam_est, grosor = 2600.0, 26.0, 26.0
    else:
        x0 = min(p[0] for p in todos) - 600
        x1 = max(p[0] for p in todos) + 600
        y0 = min(p[1] for p in todos) - 600
        y1 = max(p[1] for p in todos) + 600
        ancho_px, tam_est, grosor = 4200.0, 15.0, 13.0
    L = Lienzo(x0, y0, x1, y1, ancho_px, 90.0)
    cab = 260.0  # cabecera
    W, H = L.ancho, L.alto + cab + 40
    o = []
    o.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W:.0f}" height="{H:.0f}" '
             f'viewBox="0 0 {W:.0f} {H:.0f}" font-family="DejaVu Sans, Liberation Sans, sans-serif">')
    o.append(f'<rect width="{W:.0f}" height="{H:.0f}" fill="#ffffff"/>')
    o.append(f'<rect x="20" y="20" width="{W-40:.0f}" height="{H-40:.0f}" fill="none" stroke="#222" stroke-width="3"/>')
    titulo = "Metro CDMX: Hora Pico — Plano de diseño de la red"
    sub = ("12 líneas · 195 estaciones · traza real SGIRPC · "
           f"escala de juego candidata F = {F_ACTIVA:g} (1 stud = {METROS_POR_STUD} m)")
    if capa == "vista":
        titulo = "Dónde se ve la ciudad — tramos elevados y de superficie"
        sub = ("Segmentación de OSM conciliada con la base (datos/segmentos.csv) · ★ referencias visibles · "
               f"F = {F_ACTIVA:g}")
    if recorte == "rebanada":
        titulo = "Rebanada de prueba — Pantitlán, Línea A y Línea 9"
        sub = "Tramo jugable Pantitlán – Agrícola Oriental – Canal de San Juan y andén de Línea 9"
    o.append(f'<text x="60" y="110" font-size="64" font-weight="bold" fill="#111">{escape(titulo)}</text>')
    o.append(f'<text x="62" y="165" font-size="30" fill="#333">{escape(sub)}</text>')
    o.append(f'<text x="62" y="210" font-size="24" fill="#666">Generado {date.today().isoformat()} desde datos/ · '
             'plano geográfico (no esquemático) · sin logotipos oficiales</text>')
    o.append(f'<line x1="40" y1="{cab-20:.0f}" x2="{W-40:.0f}" y2="{cab-20:.0f}" stroke="#222" stroke-width="2"/>')
    o.append(f'<g transform="translate(0,{cab:.0f})">')
    o.append('<defs><clipPath id="marco"><rect x="0" y="0" '
             f'width="{L.ancho:.0f}" height="{L.alto:.0f}"/></clipPath></defs><g clip-path="url(#marco)">')

    # Rejilla de 2 km
    paso = 2000.0
    gx = math.floor(x0 / paso) * paso
    while gx <= x1:
        a, _ = L.p(gx, y0)
        o.append(f'<line x1="{a:.1f}" y1="0" x2="{a:.1f}" y2="{L.alto:.0f}" stroke="#eef1f4" stroke-width="2"/>')
        gx += paso
    gy = math.floor(y0 / paso) * paso
    while gy <= y1:
        _, b = L.p(x0, gy)
        o.append(f'<line x1="0" y1="{b:.1f}" x2="{L.ancho:.0f}" y2="{b:.1f}" stroke="#eef1f4" stroke-width="2"/>')
        gy += paso

    def polilinea(puntos, color, ancho, extra=""):
        d = " ".join(f"{L.p(*p)[0]:.1f},{L.p(*p)[1]:.1f}" for p in puntos)
        return (f'<polyline points="{d}" fill="none" stroke="{color}" stroke-width="{ancho:.1f}" '
                f'stroke-linecap="round" stroke-linejoin="round" {extra}/>')

    # Líneas: contorno blanco para separar cruces, luego color
    for ln in ORDEN_LINEAS:
        o.append(polilinea(trazas[ln], "#ffffff", grosor + 8))
    for ln in ORDEN_LINEAS:
        color = lineas[ln]["color_hex"]
        if capa == "vista":
            c = "#00843D" if ln == "B" else color
            for clase, pts in tramos_por_tipo(ln, estaciones, trazas[ln]):
                if clase == "subterraneo":
                    o.append(polilinea(pts, c, grosor * 0.35, 'stroke-opacity="0.35"'))
                elif clase == "transicion":
                    o.append(polilinea(pts, c, grosor * 1.2, f'stroke-dasharray="{grosor*1.2:.0f},{grosor*0.9:.0f}" stroke-linecap="butt"'))
                elif clase == "elevado":
                    o.append(polilinea(pts, "#111", grosor * 2.1))
                    o.append(polilinea(pts, c, grosor * 1.3))
                else:
                    o.append(polilinea(pts, c, grosor * 1.6))
        elif ln == "B":  # verde y gris (verde de la ficha, H-25)
            o.append(polilinea(trazas[ln], "#00843D", grosor))
            o.append(polilinea(trazas[ln], color, grosor * 0.45, f'stroke-dasharray="{grosor*1.6:.0f},{grosor*1.6:.0f}"'))
        else:
            o.append(polilinea(trazas[ln], color, grosor))

    # Fase 19: zonas con ciudad generada (corredores de tools/ciudad, radio de la capa media).
    if capa != "vista":
        for corredor, ids in CIUDAD_GENERADA.items():
            for i in ids:
                e = next((x for x in estaciones if x["id"] == i), None)
                if e:
                    cx, cy = L.p(float(e["x_m"]), float(e["y_m"]))
                    r = 1500.0 * L.s
                    o.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="#E87722" fill-opacity="0.12" '
                             'stroke="#E87722" stroke-opacity="0.5" stroke-width="2"/>')

    # Conectores de correspondencia entre puntos de andén de la misma estación física
    por_id = {e["id"]: e for e in estaciones}
    etiquetadas: set[str] = set()
    centros_corr: dict[str, tuple[float, float]] = {}
    for c in corr:
        ids = c["ids_estacion_linea"].split(";")
        pts = [L.p(float(por_id[i]["x_m"]), float(por_id[i]["y_m"])) for i in ids]
        for i in range(len(pts)):
            for j in range(i + 1, len(pts)):
                o.append(f'<line x1="{pts[i][0]:.1f}" y1="{pts[i][1]:.1f}" x2="{pts[j][0]:.1f}" y2="{pts[j][1]:.1f}" '
                         f'stroke="#222" stroke-width="{tam_est*0.9:.1f}" stroke-linecap="round"/>')
                o.append(f'<line x1="{pts[i][0]:.1f}" y1="{pts[i][1]:.1f}" x2="{pts[j][0]:.1f}" y2="{pts[j][1]:.1f}" '
                         f'stroke="#fff" stroke-width="{tam_est*0.45:.1f}" stroke-linecap="round"/>')
        centros_corr[c["slug"]] = (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))

    # Estaciones
    cajas: list[tuple[float, float, float, float]] = []
    etiquetas = []
    for e in estaciones:
        px, py = L.p(float(e["x_m"]), float(e["y_m"]))
        corr_e = e["es_correspondencia"] == "True"
        term = e["es_terminal"] == "True"
        r = tam_est * (0.75 if corr_e else 0.5)
        if e["id"] in REBANADA:
            o.append(f'<circle cx="{px:.1f}" cy="{py:.1f}" r="{r + tam_est*0.7:.1f}" fill="#FFD100" fill-opacity="0.55" '
                     f'stroke="#B8860B" stroke-width="3"/>')
        trazo = "#222" if corr_e else lineas[e["linea"]]["color_hex"]
        o.append(f'<circle cx="{px:.1f}" cy="{py:.1f}" r="{r:.1f}" fill="#fff" stroke="{trazo}" '
                 f'stroke-width="{tam_est*0.22:.1f}"/>')
        cajas.append((px - r, py - r, px + r, py + r))
        if corr_e:
            if e["slug"] in etiquetadas:
                continue
            etiquetadas.add(e["slug"])
            px, py = next(v for k, v in centros_corr.items() if k == e["slug"])
        etiquetas.append((px, py, e["nombre"], term or corr_e, e["linea"], term))

    # Etiquetas con evitación simple de choques
    tam_txt = tam_est * 1.05
    for px, py, nombre, negrita, ln, term in sorted(etiquetas, key=lambda t: not t[3]):
        tam = tam_txt * (1.15 if negrita else 1.0)
        d = tam_est * 1.3
        candidatos = [(px + d, py + tam * 0.35, "start"), (px - d, py + tam * 0.35, "end"),
                      (px, py - d, "middle"), (px, py + d + tam * 0.8, "middle"),
                      (px + d, py - d * 0.6, "start"), (px - d, py - d * 0.6, "end"),
                      (px + d, py + d + tam * 0.5, "start"), (px - d, py + d + tam * 0.5, "end")]
        elegido = None
        for cx, cy, ancla in candidatos:
            caja = caja_texto(cx, cy, nombre, tam, ancla)
            if not any(choca(caja, k) for k in cajas):
                elegido = (cx, cy, ancla, caja)
                break
        if elegido is None:
            cx, cy, ancla = candidatos[0]
            elegido = (cx, cy, ancla, caja_texto(cx, cy, nombre, tam, ancla))
        cx, cy, ancla, caja = elegido
        cajas.append(caja)
        peso = ' font-weight="bold"' if negrita else ""
        o.append(f'<text x="{cx:.1f}" y="{cy:.1f}" font-size="{tam:.1f}" text-anchor="{ancla}"{peso} fill="#111" '
                 f'stroke="#fff" stroke-width="{tam*0.28:.1f}" paint-order="stroke" stroke-linejoin="round">'
                 f'{escape(nombre)}</text>')

    # Distintivos de línea en terminales
    for ln in ORDEN_LINEAS:
        for extremo in (trazas[ln][0], trazas[ln][-1]):
            px, py = L.p(*extremo)
            rr = tam_est * 1.6
            color = "#00843D" if ln == "B" else lineas[ln]["color_hex"]
            o.append(f'<circle cx="{px:.1f}" cy="{py - rr*2.1:.1f}" r="{rr:.1f}" fill="{color}" stroke="#fff" stroke-width="3"/>')
            o.append(f'<text x="{px:.1f}" y="{py - rr*2.1 + rr*0.42:.1f}" font-size="{rr*1.15:.1f}" font-weight="bold" '
                     f'text-anchor="middle" fill="#fff">{escape(ln)}</text>')
    if capa == "vista" and (DATOS / "referencias_visuales.csv").exists():
        for r in leer_csv("referencias_visuales.csv"):
            if r["visible"] == "sí" and r["x_m"]:
                px, py = L.p(float(r["x_m"]), float(r["y_m"]))
                tam = tam_est * 2.2
                pts = " ".join(f"{px + tam * math.cos(math.pi / 2 + k * math.pi / 5) * (1 if k % 2 == 0 else 0.45):.1f},"
                               f"{py - tam * math.sin(math.pi / 2 + k * math.pi / 5) * (1 if k % 2 == 0 else 0.45):.1f}" for k in range(10))
                o.append(f'<polygon points="{pts}" fill="#E87722" stroke="#222" stroke-width="2"/>')
                o.append(f'<text x="{px + tam * 1.1:.1f}" y="{py + tam * 0.35:.1f}" font-size="{tam_est * 1.3:.1f}" font-weight="bold" '
                         f'fill="#7a3d00" stroke="#fff" stroke-width="{tam_est * 0.35:.1f}" paint-order="stroke">{escape(r["nombre"])}</text>')
    o.append("</g>")

    # Norte y escala
    nx, ny = L.ancho - 150, 150
    o.append(f'<g transform="translate({nx},{ny})"><circle r="62" fill="#fff" stroke="#222" stroke-width="3"/>'
             '<polygon points="0,-52 16,10 0,0 -16,10" fill="#E87722" stroke="#222" stroke-width="2"/>'
             '<polygon points="0,52 16,-10 0,0 -16,-10" fill="#fff" stroke="#222" stroke-width="2"/>'
             '<text y="-70" font-size="40" font-weight="bold" text-anchor="middle">N</text></g>')
    km = 1000.0 if recorte else 2000.0
    sx0, sy0 = 120.0, L.alto - 90
    largo = km * L.s
    studs = km / F_ACTIVA / METROS_POR_STUD
    o.append(f'<rect x="{sx0:.0f}" y="{sy0:.0f}" width="{largo/2:.1f}" height="14" fill="#222"/>'
             f'<rect x="{sx0+largo/2:.1f}" y="{sy0:.0f}" width="{largo/2:.1f}" height="14" fill="#fff" stroke="#222" stroke-width="2"/>'
             f'<text x="{sx0:.0f}" y="{sy0-14:.0f}" font-size="26">0</text>'
             f'<text x="{sx0+largo:.0f}" y="{sy0-14:.0f}" font-size="26" text-anchor="middle">{km/1000:g} km reales</text>'
             f'<text x="{sx0:.0f}" y="{sy0+50:.0f}" font-size="24" fill="#444">= {studs:,.0f} studs en el juego con F = {F_ACTIVA:g}</text>')

    if capa == "vista" and not recorte:
        km = {ln: (float(lineas[ln]["km_superficial_oficial"] or 0), float(lineas[ln]["km_elevado_oficial"] or 0),
                   float(lineas[ln]["km_subterraneo_oficial"] or 0)) for ln in ORDEN_LINEAS}
        filas = len(ORDEN_LINEAS)
        alto_ley = filas * 46 + 330
        lx, ly = L.ancho - 960.0, L.alto - alto_ley - 230.0
        o.append(f'<rect x="{lx-20}" y="{ly-50}" width="910" height="{alto_ley}" fill="#fff" fill-opacity="0.95" '
                 'stroke="#222" stroke-width="2"/>')
        o.append(f'<text x="{lx}" y="{ly}" font-size="28" font-weight="bold">Línea · km oficiales</text>'
                 f'<text x="{lx+400}" y="{ly}" font-size="22" font-weight="bold">Superf.</text>'
                 f'<text x="{lx+520}" y="{ly}" font-size="22" font-weight="bold">Elevado</text>'
                 f'<text x="{lx+640}" y="{ly}" font-size="22" font-weight="bold">Subterr.</text>'
                 f'<text x="{lx+760}" y="{ly}" font-size="22" font-weight="bold">% vista</text>')
        tot = [0.0, 0.0, 0.0]
        for i, ln in enumerate(ORDEN_LINEAS):
            y = ly + 46 * (i + 1)
            sup, ele, sub_ = km[ln]
            tot = [tot[0] + sup, tot[1] + ele, tot[2] + sub_]
            pct = 100 * (sup + ele) / ((sup + ele + sub_) or 1)
            color = "#00843D" if ln == "B" else lineas[ln]["color_hex"]
            o.append(f'<rect x="{lx}" y="{y-24}" width="60" height="30" rx="6" fill="{color}"/>'
                     f'<text x="{lx+30}" y="{y-1}" font-size="24" font-weight="bold" fill="#fff" text-anchor="middle">{ln}</text>')
            for j, v in enumerate((sup, ele, sub_)):
                o.append(f'<text x="{lx+440+120*j}" y="{y}" font-size="22" text-anchor="middle">{v:.1f}</text>')
            o.append(f'<text x="{lx+800}" y="{y}" font-size="22" text-anchor="middle" font-weight="bold">{pct:.0f}%</text>')
        y = ly + 46 * (filas + 1)
        pct = 100 * (tot[0] + tot[1]) / sum(tot)
        o.append(f'<text x="{lx}" y="{y}" font-size="24" font-weight="bold">Red</text>')
        for j, v in enumerate(tot):
            o.append(f'<text x="{lx+440+120*j}" y="{y}" font-size="22" font-weight="bold" text-anchor="middle">{v:.1f}</text>')
        o.append(f'<text x="{lx+800}" y="{y}" font-size="22" text-anchor="middle" font-weight="bold">{pct:.0f}%</text>')
        muestras = [("Superficie: se ve la ciudad", "sup"), ("Elevado: se ve la ciudad desde arriba", "ele"),
                    ("Trinchera: vista limitada por muros", "tra"), ("Subterráneo: sin ciudad", "sub")]
        for k, (txt, cl) in enumerate(muestras):
            y2 = y + 50 + 42 * k
            x_a, x_b = lx, lx + 90
            if cl == "sup":
                o.append(f'<line x1="{x_a}" y1="{y2-8}" x2="{x_b}" y2="{y2-8}" stroke="#981D97" stroke-width="{grosor*1.6:.0f}"/>')
            elif cl == "ele":
                o.append(f'<line x1="{x_a}" y1="{y2-8}" x2="{x_b}" y2="{y2-8}" stroke="#111" stroke-width="{grosor*2.1:.0f}"/>'
                         f'<line x1="{x_a}" y1="{y2-8}" x2="{x_b}" y2="{y2-8}" stroke="#981D97" stroke-width="{grosor*1.3:.0f}"/>')
            elif cl == "tra":
                o.append(f'<line x1="{x_a}" y1="{y2-8}" x2="{x_b}" y2="{y2-8}" stroke="#981D97" stroke-width="{grosor*1.2:.0f}" '
                         f'stroke-dasharray="{grosor*1.2:.0f},{grosor*0.9:.0f}"/>')
            else:
                o.append(f'<line x1="{x_a}" y1="{y2-8}" x2="{x_b}" y2="{y2-8}" stroke="#981D97" stroke-width="{grosor*0.35:.0f}" stroke-opacity="0.35"/>')
            o.append(f'<text x="{x_b+20}" y="{y2}" font-size="22">{txt}</text>')
    if not recorte and capa != "vista":
        # Leyenda de líneas con avance de construcción
        avance = estado_construccion(estaciones)
        filas = len(ORDEN_LINEAS)
        alto_ley = filas * 46 + 236
        lx, ly = L.ancho - 960.0, L.alto - alto_ley - 230.0
        o.append(f'<rect x="{lx-20}" y="{ly-50}" width="910" height="{alto_ley}" fill="#fff" fill-opacity="0.93" '
                 'stroke="#222" stroke-width="2"/>')
        o.append(f'<text x="{lx}" y="{ly}" font-size="30" font-weight="bold">Línea · terminales</text>')
        o.append(f'<text x="{lx+590}" y="{ly}" font-size="24" font-weight="bold">Est.</text>'
                 f'<text x="{lx+670}" y="{ly}" font-size="24" font-weight="bold">ADN</text>'
                 f'<text x="{lx+750}" y="{ly}" font-size="24" font-weight="bold">En juego</text>')
        for i, ln in enumerate(ORDEN_LINEAS):
            y = ly + 46 * (i + 1)
            color = "#00843D" if ln == "B" else lineas[ln]["color_hex"]
            o.append(f'<rect x="{lx}" y="{y-24}" width="60" height="30" rx="6" fill="{color}"/>'
                     f'<text x="{lx+30}" y="{y-1}" font-size="24" font-weight="bold" fill="#fff" text-anchor="middle">{ln}</text>')
            ter = f'{lineas[ln]["terminal_a"]} – {lineas[ln]["terminal_b"]}'
            o.append(f'<text x="{lx+75}" y="{y}" font-size="22">{escape(ter)}</text>')
            a = avance[ln]
            o.append(f'<text x="{lx+610}" y="{y}" font-size="22" text-anchor="middle">{a["total"]}</text>'
                     f'<text x="{lx+690}" y="{y}" font-size="22" text-anchor="middle">{a["adn"]}</text>'
                     f'<text x="{lx+795}" y="{y}" font-size="22" text-anchor="middle">{a["generadas"]}</text>')
        tot = {k: sum(a[k] for a in avance.values()) for k in ("total", "adn", "generadas")}
        y = ly + 46 * (filas + 1)
        o.append(f'<text x="{lx}" y="{y}" font-size="24" font-weight="bold">Total red</text>'
                 f'<text x="{lx+610}" y="{y}" font-size="24" font-weight="bold" text-anchor="middle">{tot["total"]}</text>'
                 f'<text x="{lx+690}" y="{y}" font-size="24" font-weight="bold" text-anchor="middle">{tot["adn"]}</text>'
                 f'<text x="{lx+795}" y="{y}" font-size="24" font-weight="bold" text-anchor="middle">{tot["generadas"]}</text>')
        y += 50
        o.append(f'<circle cx="{lx+15}" cy="{y-8}" r="16" fill="#FFD100" fill-opacity="0.55" stroke="#B8860B" stroke-width="3"/>'
                 f'<text x="{lx+45}" y="{y}" font-size="22">Estación de la rebanada de prueba</text>')
        o.append(f'<circle cx="{lx+460}" cy="{y-8}" r="11" fill="#fff" stroke="#222" stroke-width="3"/>'
                 f'<text x="{lx+480}" y="{y}" font-size="22">Correspondencia</text>')
        y += 46
        o.append(f'<circle cx="{lx+15}" cy="{y-8}" r="16" fill="#E87722" fill-opacity="0.2" stroke="#E87722" stroke-width="2"/>'
                 f'<text x="{lx+45}" y="{y}" font-size="22">Zona con ciudad generada (1.5 km)</text>')
    o.append("</g></svg>")
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text("\n".join(o), encoding="utf-8")
    print(f"SVG: {salida} ({W:.0f}×{H:.0f} px)")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--salida", type=Path, required=True)
    ap.add_argument("--recorte", choices=sorted(RECORTES), default=None)
    ap.add_argument("--capa", choices=["red", "vista"], default="red")
    args = ap.parse_args()
    generar(args.salida, args.recorte, args.capa)
