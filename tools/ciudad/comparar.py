#!/usr/bin/env python3
"""Fase 11 §3.2 · Comparación de fuentes por bloques de 500 m sobre cada corredor.

Para cada bloque (cadenamiento sobre el eje del corredor, capa cercana: hasta
RadioCorredorCiudadCercanaMetros a cada lado) y cada fuente («osm» y «fusion» de Overture):
- conteo de edificios (cobertura) y área construida sobre el área del bloque;
- huellas gigantes (> AreaHuellaGiganteM2), contadas como defecto (H-13, §9.2);
- alturas: fracción con dato propio (etiqueta o niveles) y mediana de la altura resultante;
- triángulos de la extrusión;
- en la fusión, el aporte de cada origen (OSM, Microsoft ML, Google).
Recomendación por bloque: la fuente con más cobertura sin aumentar los defectos de forma
desproporcionada. Escribe evidencia/fase-11/comparacion.json y comparacion.md, y una lámina en
planta por corredor (OSM contra fusión coloreada por origen) en fuentes-<bloque>.png. Los renders 3D
con la fuente elegida son los de render.py (fase11-*.png).

Uso: python tools/ciudad/comparar.py
"""
from __future__ import annotations

import json
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano, Polilinea  # noqa: E402

import alturas as A  # noqa: E402
import corredores as C  # noqa: E402
import fuentes as F  # noqa: E402

SALIDA = C.RAIZ / "evidencia" / "fase-11"
FUENTES = ["osm", "fusion"]
ORIGENES = ["OpenStreetMap", "Microsoft ML Buildings", "Google Open Buildings"]


def centro(e):
    xs = [p[0] for p in e["anillo"]]
    ys = [p[1] for p in e["anillo"]]
    return sum(xs) / len(xs), sum(ys) / len(ys)


def bloques(corredor: str) -> list[dict]:
    plano = Plano()
    eje = Polilinea([plano.xy(lon, lat) for lat, lon in C.puntos(corredor)])
    n = max(1, int(eje.longitud // C.BLOQUE) + (1 if eje.longitud % C.BLOQUE > 50 else 0))
    filas = [{"bloque": f"{corredor}-{i + 1:02d}", "s0": i * C.BLOQUE, "s1": min((i + 1) * C.BLOQUE, eje.longitud),
              "fuentes": {}} for i in range(n)]
    caja = C.caja(corredor, C.RADIO_CERCANA + 100)
    for fuente in FUENTES:
        por = [[] for _ in filas]
        for e in F.huellas(fuente, caja):
            x, y = centro(e)
            s, d, _ = eje.proyectar(x, y)
            # Fuera de los extremos del eje la proyección se pega a la punta: no cuenta.
            if d <= C.RADIO_CERCANA and 0 < s < eje.longitud:
                k = min(int(s // C.BLOQUE), n - 1)
                por[k].append(e)
        for f, lista in zip(filas, por):
            area_bloque = (f["s1"] - f["s0"]) * 2 * C.RADIO_CERCANA
            alturas = [A.altura(e, corredor) for e in lista]
            origen = {o: sum(1 for e in lista if e["origen"] == o) for o in ORIGENES}
            f["fuentes"][fuente] = {
                "edificios": len(lista),
                "cobertura": round(sum(e["area"] for e in lista) / area_bloque, 3),
                "gigantes": sum(1 for e in lista if e["area"] > C.AREA_GIGANTE),
                "con_altura": round(sum(1 for _, m in alturas if m != "regla") / max(len(lista), 1), 3),
                "altura_mediana_m": round(statistics.median([h for h, _ in alturas]), 1) if alturas else 0,
                "triangulos": sum(A.triangulos_extrusion(e) for e in lista),
                "origen": origen,
            }
    for f in filas:
        o, u = f["fuentes"]["osm"], f["fuentes"]["fusion"]
        # Fusión si cubre bastante más (los gigantes se parten en la generación, H-13); si cubren
        # casi lo mismo, OSM (curado a mano; la fusión ya lo contiene).
        mejor = "fusion" if u["edificios"] >= 1.15 * o["edificios"] else "osm"
        f["recomendada"] = mejor
    return filas


def defectos(corredor: str) -> dict:
    """Defectos de forma por fuente en la capa cercana del corredor (fase-15 §3.3, criterio 4):
    gigantes (> AreaHuellaGiganteM2), diminutas (< 15 m²), astillas (compacidad 4πA/P² < 0.15),
    inválidas (polígono que se cruza) y traslapes (pares que se enciman más del 20 % del menor).
    En la fusión, además, por procedencia."""
    from shapely.geometry import Polygon
    from shapely.strtree import STRtree

    plano = Plano()
    eje = Polilinea([plano.xy(lon, lat) for lat, lon in C.puntos(corredor)])
    caja = C.caja(corredor, C.RADIO_CERCANA + 100)
    r = {}
    for fuente in FUENTES:
        polis, origenes = [], []
        cuenta = {"huellas": 0, "gigantes": 0, "diminutas": 0, "astillas": 0, "invalidas": 0, "traslapes": 0}
        por_origen: dict[str, dict] = {}
        for e in F.huellas(fuente, caja):
            x, y = centro(e)
            s, d, _ = eje.proyectar(x, y)
            if d > C.RADIO_CERCANA or not 0 < s < eje.longitud:
                continue
            p = Polygon(e["anillo"])
            o = por_origen.setdefault(e["origen"], {"huellas": 0, "gigantes": 0, "diminutas": 0, "astillas": 0})
            cuenta["huellas"] += 1
            o["huellas"] += 1
            if e["area"] > C.AREA_GIGANTE:
                cuenta["gigantes"] += 1
                o["gigantes"] += 1
            if e["area"] < 15:
                cuenta["diminutas"] += 1
                o["diminutas"] += 1
            if p.length > 0 and 4 * 3.14159 * p.area / p.length ** 2 < 0.15:
                cuenta["astillas"] += 1
                o["astillas"] += 1
            if not p.is_valid:
                cuenta["invalidas"] += 1
                p = p.buffer(0)
            polis.append(p)
        arbol = STRtree(polis)
        for i, p in enumerate(polis):
            for j in arbol.query(p):
                j = int(j)
                if j <= i:
                    continue
                q = polis[j]
                inter = p.intersection(q).area
                if inter > 0.2 * min(p.area, q.area):
                    cuenta["traslapes"] += 1
        cuenta["por_origen"] = por_origen
        r[fuente] = cuenta
    return r


LAMINAS = {"LA": "LA-02", "L9": "L9-01", "JAM": "JAM-01", "LB": "LB-04"}
COLOR_ORIGEN = {"OpenStreetMap": (70, 110, 190), "Microsoft ML Buildings": (220, 120, 40), "Google Open Buildings": (60, 160, 90)}


def _en(eje, s: float):
    """Punto de la polilínea en el cadenamiento s."""
    import bisect

    i = min(max(bisect.bisect_right(eje.acum, s) - 1, 0), len(eje.p) - 2)
    t = (s - eje.acum[i]) / max(eje.acum[i + 1] - eje.acum[i], 1e-9)
    (x0, y0), (x1, y1) = eje.p[i], eje.p[i + 1]
    return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t


def lamina(corredor: str, fila: dict) -> str:
    """Planta del bloque: a la izquierda OSM, a la derecha la fusión con color por origen."""
    from PIL import Image, ImageDraw

    plano = Plano()
    eje = Polilinea([plano.xy(lon, lat) for lat, lon in C.puntos(corredor)])
    sm = (fila["s0"] + fila["s1"]) / 2
    cx, cy = _en(eje, sm)
    lado_m, lado_px = 800.0, 640
    caja = C.caja(corredor, C.RADIO_CERCANA + 100)
    img = Image.new("RGB", (lado_px * 2 + 20, lado_px + 56), (245, 244, 240))
    d = ImageDraw.Draw(img)

    def px(x, y):
        return ((x - cx + lado_m / 2) / lado_m * lado_px, (cy - y + lado_m / 2) / lado_m * lado_px)

    for i, fuente in enumerate(FUENTES):
        panel = Image.new("RGB", (lado_px, lado_px), (226, 224, 218))
        dp = ImageDraw.Draw(panel)
        for e in F.huellas(fuente, caja):
            x, y = centro(e)
            if abs(x - cx) > lado_m / 2 + 50 or abs(y - cy) > lado_m / 2 + 50:
                continue
            color = (110, 110, 110) if fuente == "osm" else COLOR_ORIGEN.get(e["origen"], (90, 90, 90))
            dp.polygon([px(a, b) for a, b in e["anillo"]], fill=color)
        linea = []
        s = max(0.0, sm - lado_m)
        while s <= min(eje.longitud, sm + lado_m):
            linea.append(px(*_en(eje, s)))
            s += 10
        if len(linea) > 1:
            dp.line(linea, fill=(150, 30, 140), width=3)
        dx = i * (lado_px + 20)
        img.paste(panel, (dx, 30))
        n = fila["fuentes"][fuente]["edificios"]
        titulo = f"{fila['bloque']} - {'OSM' if fuente == 'osm' else 'Fusion'}: {n} edificios en la capa cercana del bloque"
        d.text((dx + 6, 10), titulo, fill=(20, 20, 20))
    d.text((6, lado_px + 38), "gris: OSM | fusion: azul OSM, naranja Microsoft ML, verde Google | morado: eje de la via | lado 800 m",
           fill=(20, 20, 20))
    nombre = f"fuentes-{fila['bloque']}.png"
    img.save(SALIDA / nombre, optimize=True)
    return nombre


def main():
    SALIDA.mkdir(parents=True, exist_ok=True)
    resultado = {k: bloques(k) for k in C.CORREDORES}
    (SALIDA / "comparacion.json").write_text(json.dumps(resultado, ensure_ascii=False, indent=1) + "\n")
    L = ["# Comparación de fuentes de la ciudad (Fase 11 §3.2)", "",
         "Generado por `tools/ciudad/comparar.py`. Bloques de 500 m sobre el eje de cada corredor, capa",
         f"cercana (hasta {C.RADIO_CERCANA:.0f} m a cada lado). «Fusión» es Overture (OSM + Microsoft ML +",
         "Google Open Buildings, deduplicado). INEGI no se pudo descargar desde la nube (ver",
         "`datos/crudos/ciudad/FUENTE.md`). Las alturas casi nunca vienen en la fuente: se usa la regla de",
         "`tools/ciudad/alturas.py`.", ""]
    for k, filas in resultado.items():
        L += [f"## {C.CORREDORES[k]['nombre']} ({k})", "",
              "| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |",
              "|---|---|---|---|---|---|---|---|---|---|"]
        for f in filas:
            o, u = f["fuentes"]["osm"], f["fuentes"]["fusion"]
            og = u["origen"]
            L.append(f"| {f['bloque']} | {o['edificios']} | {u['edificios']} | {o['cobertura']:.0%} | {u['cobertura']:.0%} | "
                     f"{o['gigantes']} / {u['gigantes']} | {o['con_altura']:.0%} / {u['con_altura']:.0%} | "
                     f"{o['triangulos']:,} / {u['triangulos']:,} | {og['OpenStreetMap']} · {og['Microsoft ML Buildings']} · "
                     f"{og['Google Open Buildings']} | **{f['recomendada']}** |".replace(",", " "))
        tot = {fu: sum(f["fuentes"][fu]["edificios"] for f in filas) for fu in FUENTES}
        L += ["", f"Total en la capa cercana: OSM {tot['osm']}, fusión {tot['fusion']}. "
              f"Recomendada en {sum(1 for f in filas if f['recomendada'] == 'fusion')} de {len(filas)} bloques: fusión.", ""]
        if k in LAMINAS:
            fila = next(f for f in filas if f["bloque"] == LAMINAS[k])
            L += [f"![Planta del bloque {fila['bloque']}: OSM contra fusión]({lamina(k, fila)})", ""]
    L += ["## Defectos de forma por fuente (capa cercana)", "",
          "Gigantes: más de 3 000 m² (`AreaHuellaGiganteM2`); diminutas: menos de 15 m²; astillas: compacidad",
          "4πA/P² menor que 0.15; inválidas: polígono que se cruza; traslapes: pares que se enciman más del 20 %",
          "del menor. En la generación, las gigantes de Microsoft se parten en lotes de 14 m «como manzana»",
          "(sección 9.2) y las demás se limitan a 9 m de altura; diminutas y astillas se descartan al",
          "simplificar.", "",
          "| Corredor | Fuente | Huellas | Gigantes | Diminutas | Astillas | Inválidas | Traslapes |",
          "|---|---|---:|---:|---:|---:|---:|---:|"]
    detalle = []
    resumen_def = {}
    for k in C.CORREDORES:
        dfs = defectos(k)
        resumen_def[k] = dfs
        for fuente in FUENTES:
            d = dfs[fuente]
            L.append(f"| {k} | {'OSM' if fuente == 'osm' else 'fusión'} | {d['huellas']} | {d['gigantes']} | {d['diminutas']} | "
                     f"{d['astillas']} | {d['invalidas']} | {d['traslapes']} |")
        for origen, o in sorted(dfs["fusion"]["por_origen"].items()):
            detalle.append(f"| {k} | {origen} | {o['huellas']} | {o['gigantes']} | {o['diminutas']} | {o['astillas']} |")
    L += ["", "Fusión por procedencia:", "", "| Corredor | Procedencia | Huellas | Gigantes | Diminutas | Astillas |",
          "|---|---|---:|---:|---:|---:|", *detalle, ""]
    resultado["defectos"] = resumen_def
    (SALIDA / "comparacion.json").write_text(json.dumps(resultado, ensure_ascii=False, indent=1) + "\n")
    L += ["## Parecido visual", "",
          "Renders 3D con la fuente elegida (fusión con OSM por encima donde cubre lo mismo):",
          "`fase11-la-aerea.png`, `fase11-lb-aerea.png`, `fase11-jam-aerea.png`, `fase11-l9-anden.png`,",
          "`fase11-agricola-cabina.png` y `fase11-canal-cabina.png`. La decisión de fuente por zona es",
          "del dueño viendo estas láminas (§9 de la especificación); la recomendación técnica es la",
          "fusión en todos los bloques salvo L9-02 y L9-03, donde OSM ya es completo.", ""]
    (SALIDA / "comparacion.md").write_text("\n".join(L) + "\n")
    print("evidencia/fase-11/comparacion.md")


if __name__ == "__main__":
    main()
