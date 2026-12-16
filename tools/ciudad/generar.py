#!/usr/bin/env python3
"""Fase 11 §3.3 · Generación de la ciudad de un corredor en Blender sin interfaz (bpy).

Uso: python tools/ciudad/generar.py --corredor LA [--fuente auto] [--salida build/ciudad]
     (con el Python que tiene `bpy` 5.x: pip install bpy en Python 3.11)

Capas (H-13, hipótesis A de la Fase 03, mapeo.py):
- cercana (|l| ≤ 300 m, solo donde la vía va descubierta o junto a una estación): extrusión por
  alturas, azoteas con tinacos y antenas, fachadas con color por zona, avenidas con banquetas,
  camellones y árboles, postes y cableado simplificado, puestos y paraderos junto a las
  estaciones;
- media (300 – 1 500 m): manzanas fusionadas por celda y color, con exageración de altura.
La capa lejana (silueta y cerros) la hace horizonte.py.

Salida, por bloque de 500 m de cadenamiento y capa:
  <salida>/<corredor>/<bloque>/<material>_<k>.obj (vértices relativos a su centro)
  <salida>/<corredor>/manifiesto.json: {bloque, capa, archivos[{archivo, material, triangulos,
  centro_studs, sha256}], triangulos, materiales, centro_studs}
Determinista: el mismo comando da los mismos archivos (prueba N2 en tools/ciudad/prueba_ciudad.py).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import alturas as A  # noqa: E402
import corredores as C  # noqa: E402
import fuentes as Fu  # noqa: E402
import geometria as G  # noqa: E402
import mapeo as M  # noqa: E402
import referencias as R  # noqa: E402

MPS = M.MPS
VIALIDADES = {"LA": "linea-a", "L9": "linea-9", "JAM": "jamaica", "LB": "linea-b-ecatepec"}
LINEAS_VIA = {"LA": ["A", "9"], "L9": ["9", "A"], "JAM": ["4", "9"], "LB": ["B"]}
CELDA_MEDIA = 60.0  # m de juego: manzanas fusionadas de la capa media
COLORES = {
    "azotea": "8c8a84", "tinaco": "1c1c1e", "antena": "9a9ca0", "calle": "3d3f42", "banqueta": "a8a49c",
    "camellon": "6f8a4a", "copa": "4f7a3a", "tronco": "6b4a2f", "poste": "b0aca4", "cable": "202020",
    "puesto": "cfc6b4", "toldo": "c8453a", "paradero": "6d7f8c", "puente": "a7a39b", "barandal": "4a6b8a",
    "escultura_base": "b3271e", "escultura_concreto": "8f8d88", "escultura_tubo": "c62b22",
    "cetram_techo": "d8d4cc", "cetram_columna": "8e9196", "cupula_cobre": "8a5a3c", "concreto": "b4b0a8",
    "mercado_techo": "c46b3c", "mercado_muro": "d9cfb8",
}
MEDIA = ["b9ab92", "a88470", "c9c2b2", "8d9a9a"]


def visible(corredor: str, s: float, estaciones_s: list[float]) -> bool:
    """¿La capa cercana se ve en s? Vía descubierta, o a menos de 250 m de una estación."""
    ref = M.REFERENCIA[corredor]
    for seg in _segmentos().get(ref, []):
        if seg[0] <= s < seg[1]:
            if seg[2] != "tunel":
                return True
            break
    return any(abs(s - e) < 250 for e in estaciones_s)


_seg_cache = None


def _segmentos():
    global _seg_cache
    if _seg_cache is None:
        import csv

        _seg_cache = {}
        for r in csv.DictReader(open(C.DATOS / "segmentos.csv", encoding="utf-8")):
            _seg_cache.setdefault(r["linea"], []).append((float(r["desde_m"]), float(r["hasta_m"]), r["tipo"]))
    return _seg_cache


def simplificar(anillo):
    from shapely.geometry import Polygon

    p = Polygon(anillo)
    if not p.is_valid:
        p = p.buffer(0)
        if p.geom_type != "Polygon":
            return None
    # Defectos de forma (fase-15 §3.3): diminutas (< 15 m²) y astillas (compacidad < 0.15) fuera.
    if p.area < 15 or (p.length > 0 and 4 * math.pi * p.area / p.length ** 2 < 0.15):
        return None
    q = p.simplify(0.6, preserve_topology=True)
    if q.geom_type != "Polygon" or q.is_empty:
        return None
    pts = list(q.exterior.coords)[:-1]
    if len(pts) > 12:
        pts = list(q.minimum_rotated_rectangle.exterior.coords)[:-1]
    return pts if len(pts) >= 3 else None


LOTE_M = 14.0  # lado del lote al subdividir una huella gigante «como manzana» (sección 9.2)


def _subdividir(huellas, cuenta: dict):
    """Huellas gigantes de Microsoft ML partidas en lotes (requerimientos §9.2; fase-15 §3.3).

    El modelo de Microsoft funde hileras de casas adosadas en un solo polígono de miles de m²; con
    una sola altura queda una «nave» que no existe. Se recorta con una retícula de LOTE_M alineada
    al rectángulo mínimo y cada lote (≥ 30 m²) es un edificio con su propia altura y color. Las
    gigantes de OSM y Google se quedan enteras (suelen ser mercados, naves o centros comerciales
    reales) con la altura limitada de siempre."""
    from shapely.geometry import Polygon, box
    from shapely import affinity

    for e in huellas:
        if e["area"] <= C.AREA_GIGANTE or e.get("origen") != "Microsoft ML Buildings":
            yield e
            continue
        poly = Polygon(e["anillo"])
        if not poly.is_valid:
            poly = poly.buffer(0)
        rect = list(poly.minimum_rotated_rectangle.exterior.coords)
        ang = math.degrees(math.atan2(rect[1][1] - rect[0][1], rect[1][0] - rect[0][0]))
        c = poly.centroid
        girado = affinity.rotate(poly, -ang, origin=c)
        x0, y0, x1, y1 = girado.bounds
        cuenta["gigantes"] += 1
        k = 0
        x = x0
        while x < x1:
            y = y0
            while y < y1:
                pieza = girado.intersection(box(x, y, x + LOTE_M, y + LOTE_M))
                y += LOTE_M
                if pieza.is_empty or pieza.area < 30 or pieza.geom_type != "Polygon":
                    continue
                pieza = affinity.rotate(pieza, ang, origin=c)
                k += 1
                yield dict(e, id=f"{e['id']}-{k}", anillo=list(pieza.exterior.coords)[:-1], area=pieza.area,
                           subdividida=True)
            x += LOTE_M
        cuenta["piezas"] += k


def construir(corredor: str) -> tuple[G.Acumulador, dict, dict]:
    mp = M.Mapeo(corredor)
    est = C.estaciones()
    est_s = [mp.sl(*mp.plano.xy(est[i][1], est[i][0]))[0] for i in C.CORREDORES[corredor]["estaciones"]]
    caja = C.caja(corredor, C.RADIO_MEDIA)
    s_min = min(est_s) - 600
    s_max = max(est_s) + C.CORREDORES[corredor]["prolongacion"] + 600
    edificios = []
    subdivididas = {"gigantes": 0, "piezas": 0}
    for e in _subdividir(Fu.huellas("fusion", caja), subdivididas):
        pts = simplificar(e["anillo"])
        if not pts:
            continue
        cx = sum(p[0] for p in pts) / len(pts)
        cy = sum(p[1] for p in pts) / len(pts)
        s, l, _ = mp.sl(cx, cy)
        if not (s_min <= s <= s_max) or abs(l) > C.RADIO_MEDIA or C.dueno(cx, cy) != corredor:
            continue
        cercana = abs(l) <= C.RADIO_CERCANA and visible(corredor, s, est_s)
        if abs(l) <= C.RADIO_CERCANA and not cercana:
            continue  # junto a la vía en túnel: no se ve
        h, como = A.altura(e, corredor)
        if e["area"] > C.AREA_GIGANTE:
            h = min(h, 9.0)  # huella gigante (H-13): nave o mercado bajo, no torre
        mundo, s, l = mp.edificio(pts, cercana)
        edificios.append({
            "id": e["id"], "mundo": mundo, "s": s, "l": l, "capa": "cercana" if cercana else "media",
            "altura": h if cercana else h * C.EXAGERACION, "area": e["area"], "como": como,
            "color": A.color(e, corredor), "prio": 1 if e["origen"] == "OpenStreetMap" else 0,
        })
    edificios = M.despejar(edificios, mp.vias_mundo(LINEAS_VIA[corredor]))
    edificios = M.ralear(edificios)

    acu = G.Acumulador()
    s0 = min(e["s"] for e in edificios) if edificios else 0
    def bloque(s: float, capa: str) -> str:
        return f"{corredor}-{int((s - s0) // C.BLOQUE) + 1:02d}-{capa}"

    stats = {"cercana": 0, "media": 0, "tinacos": 0, "antenas": 0, "arboles": 0, "postes": 0, "puestos": 0}
    stats["gigantes_subdivididas"] = subdivididas["gigantes"]
    stats["piezas_de_gigantes"] = subdivididas["piezas"]
    # Capa cercana: extrusiones con props.
    for e in (x for x in edificios if x["capa"] == "cercana"):
        b = bloque(e["s"], "cercana")
        n = len(e["mundo"])
        y1 = e["altura"] / MPS
        muros = acu.malla(b, "fachada_" + e["color"], 2 * n)
        techo = acu.malla(b, "azotea", n)
        G.extrusion(muros, e["mundo"], 0.0, y1, techo)
        stats["cercana"] += 1
        # Tinacos y antenas en vivienda (determinista por id).
        if e["area"] < 400:
            xs = [p[0] for p in e["mundo"]]
            zs = [p[1] for p in e["mundo"]]
            cx, cz = sum(xs) / n, sum(zs) / n
            ax, az = e["mundo"][0]
            if A.azar(e["id"], "tinaco") < 0.7:
                k = 0.35
                G.cilindro(acu.malla(b, "tinaco", 32), (cx + (ax - cx) * k, y1, cz + (az - cz) * k), 0.55 / MPS, 1.2 / MPS)
                stats["tinacos"] += 1
            if A.azar(e["id"], "antena") < 0.25:
                G.caja(acu.malla(b, "antena", 12), (cx, y1, cz), (0.08 / MPS, 2.2 / MPS, 0.08 / MPS))
                stats["antenas"] += 1
    # Capa media: manzanas fusionadas por celda y color (rectángulo que cubre las huellas).
    celdas: dict[tuple, list] = {}
    for e in (x for x in edificios if x["capa"] == "media"):
        xs = [p[0] for p in e["mundo"]]
        zs = [p[1] for p in e["mundo"]]
        cx, cz = sum(xs) / len(xs), sum(zs) / len(zs)
        clave = (math.floor(cx * MPS / CELDA_MEDIA), math.floor(cz * MPS / CELDA_MEDIA))
        celdas.setdefault(clave, []).append(e)
    for clave in sorted(celdas):
        lista = celdas[clave]
        xs = [p[0] for e in lista for p in e["mundo"]]
        zs = [p[1] for e in lista for p in e["mundo"]]
        x0, x1, z0, z1 = min(xs), max(xs), min(zs), max(zs)
        lado = CELDA_MEDIA / MPS
        # Sin rebasar la celda (las huellas en el borde no la agrandan) y con calle alrededor.
        cx0, cz0 = clave[0] * lado, clave[1] * lado
        x0, x1 = max(x0, cx0 + 0.08 * lado), min(x1, cx0 + 0.92 * lado)
        z0, z1 = max(z0, cz0 + 0.08 * lado), min(z1, cz0 + 0.92 * lado)
        if x1 - x0 < 2 or z1 - z0 < 2:
            continue
        alturas_ = sorted(e["altura"] for e in lista)
        h = alturas_[len(alturas_) // 2]
        s_med = sorted(e["s"] for e in lista)[len(lista) // 2]
        color = MEDIA[int(A.azar(*clave, "media") * len(MEDIA)) % len(MEDIA)]
        b = bloque(s_med, "media")
        G.extrusion(acu.malla(b, "manzana_" + color, 12), [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], 0.0, h / MPS)
        stats["media"] += 1

    # Vialidades de la capa cercana: calle, banquetas, camellón con árboles, postes y cables.
    vias = json.load(open(C.DATOS / "vialidades" / f"{VIALIDADES[corredor]}.geojson", encoding="utf-8"))
    lineas = [f for f in vias["features"] if f["geometry"]["type"] == "LineString"]
    lineas.sort(key=lambda f: (f["properties"].get("osm_id") or 0, f["geometry"]["coordinates"][0]))
    # Cruces: nodos compartidos por dos o más vialidades, con el medio ancho mayor que llega a
    # ellos. Ahí se cortan banquetas y camellones para que no atraviesen la calle transversal.
    cruces: dict[tuple, float] = {}
    usos: dict[tuple, int] = {}
    for ft in lineas:
        if ft["properties"].get("bridge"):
            continue
        medio = _ancho_total(ft["properties"]) / 2
        for q in {tuple(c) for c in ft["geometry"]["coordinates"]}:
            usos[q] = usos.get(q, 0) + 1
            cruces[q] = max(cruces.get(q, 0.0), medio)
    cruces = {q: r for q, r in cruces.items() if usos[q] >= 2}
    for k, ft in enumerate(lineas):
        pr = ft["properties"]
        if pr.get("bridge"):
            continue  # los puentes los modela referencias.py
        coords = ft["geometry"]["coordinates"]
        linea, s_lista, corte = [], [], []
        pr = dict(pr, _orden=k)
        for lon, lat, xy in _densificar(mp, coords, 20.0):
            x, y = xy
            s, l, tg = mp.sl(x, y)
            if abs(l) > C.RADIO_CERCANA or not (s_min <= s <= s_max) or not visible(corredor, s, est_s):
                if len(linea) >= 2:
                    _calle(acu, linea, s_lista, pr, bloque, stats, corredor, corte)
                linea, s_lista, corte = [], [], []
                continue
            # La vía va en el camellón central (Calz. Zaragoza): ninguna calle sobre el corredor de
            # vías; si OSM trae el eje encima, la calle se recorre a un lado.
            libre = max(int(pr.get("lanes") or 2), 1) * 3.2 / 2 + 7.0
            if abs(l) < libre:
                l = math.copysign(libre, l if l != 0 else 1.0)
            linea.append(mp.mundo_centro(s, l, tg))
            s_lista.append(s)
            corte.append(cruces.get((lon, lat), 0.0))
        if len(linea) >= 2:
            _calle(acu, linea, s_lista, pr, bloque, stats, corredor, corte)
    # Puestos y paraderos junto a las estaciones (sobre la banqueta de la vía más cercana).
    for k, sid in enumerate(C.CORREDORES[corredor]["estaciones"]):
        lat, lon = est[sid]
        x, y = mp.plano.xy(lon, lat)
        s, l, tg = mp.sl(x, y)
        for j in range(8):
            lado = 1 if j % 2 == 0 else -1
            sj = s + (j // 2 - 1.5) * 9
            X, Z = mp.mundo_centro(sj, lado * 26.0, tg)
            b = bloque(sj, "cercana")
            if j < 6:
                rumbo = math.atan2(-tg[1], tg[0])
                G.caja(acu.malla(b, "puesto", 12), (X, 0, Z), (2.2 / MPS, 2.0 / MPS, 2.0 / MPS), rumbo)
                G.caja(acu.malla(b, "toldo", 12), (X, 2.0 / MPS, Z), (2.6 / MPS, 0.12 / MPS, 2.6 / MPS), rumbo)
                stats["puestos"] += 1
            else:
                rumbo = math.atan2(-tg[1], tg[0])
                G.caja(acu.malla(b, "paradero", 12), (X, 2.4 / MPS, Z), (4.0 / MPS, 0.15 / MPS, 1.6 / MPS), rumbo)
                # Para las filas de personas de la Fase 12 (vista-ciudad §4.2): posición y rumbo.
                stats.setdefault("paraderos", []).append([round(X, 2), 0.0, round(Z, 2), round(rumbo, 4)])
                for dx in (-1.8, 1.8):
                    G.caja(acu.malla(b, "paradero", 12), (X + dx / MPS * math.cos(rumbo), 0, Z + dx / MPS * math.sin(rumbo)), (0.1 / MPS, 2.4 / MPS, 0.1 / MPS))
    R.agregar(acu, corredor, mp, bloque, stats)
    stats["edificios_fuente"] = len(edificios)
    return acu, stats, {"s0": s0}


def _densificar(mp, coords, paso: float):
    """(lon, lat, (x, y)) cada `paso` m como máximo. OSM deja tramos rectos de cientos de metros
    sin vértices; sin densificar, un solo vértice fuera del tramo visible quitaba la calle entera.
    Los vértices originales conservan su (lon, lat) (los cruces se reconocen por él)."""
    r = []
    previo = None
    for lon, lat in coords:
        xy = mp.plano.xy(lon, lat)
        if previo is not None:
            (x0, y0), (x1, y1) = previo, xy
            n = int(math.hypot(x1 - x0, y1 - y0) // paso)
            for i in range(1, n + 1):
                t = i / (n + 1)
                r.append((None, None, (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t)))
        r.append((lon, lat, xy))
        previo = xy
    return r


JERARQUIA = {"motorway": 5, "trunk": 4, "primary": 3, "secondary": 2, "tertiary": 1}


def _ancho_total(pr) -> float:
    carriles = max(int(pr.get("lanes") or 2), 1)
    avenida = pr.get("highway") in ("trunk", "primary", "secondary", "motorway") and carriles >= 4
    return carriles * 3.2 + (3.0 if avenida else 0.0)


def _recortar(linea, corte, extra: float):
    """Tramos de la polilínea sin los `corte[i] + extra` metros alrededor de cada cruce."""
    tramos, actual = [], []
    for i in range(len(linea) - 1):
        (x0, z0), (x1, z1) = linea[i], linea[i + 1]
        largo = math.hypot(x1 - x0, z1 - z0)
        if largo < 1e-6:
            continue
        r0 = (corte[i] + extra) / MPS if corte[i] else 0.0
        r1 = (corte[i + 1] + extra) / MPS if corte[i + 1] else 0.0
        t0, t1 = r0 / largo, 1 - r1 / largo
        if t0 >= t1:
            if len(actual) >= 2:
                tramos.append(actual)
            actual = []
            continue
        a = (x0 + (x1 - x0) * t0, z0 + (z1 - z0) * t0)
        b = (x0 + (x1 - x0) * t1, z0 + (z1 - z0) * t1)
        if t0 > 0 or not actual:
            if len(actual) >= 2:
                tramos.append(actual)
            actual = [a]
        actual.append(b)
        if t1 < 1:
            tramos.append(actual)
            actual = []
    if len(actual) >= 2:
        tramos.append(actual)
    return tramos


def _calle(acu, linea, s_lista, pr, bloque, stats, corredor, corte=None):
    corte = corte or [0.0] * len(linea)
    carriles = max(int(pr.get("lanes") or 2), 1)
    s_med = s_lista[len(s_lista) // 2]
    b = bloque(s_med, "cercana")
    avenida = pr.get("highway") in ("trunk", "primary", "secondary", "motorway") and carriles >= 4
    camellon = 3.0 if avenida else 0.0
    total = _ancho_total(pr)
    n = len(linea) - 1
    # Altura del asfalto por jerarquía y orden: dos calles que se cruzan nunca quedan coplanares
    # (en Roblox parpadearían). Diferencias de 4 mm, invisibles a la vista.
    y = 0.02 + (JERARQUIA.get(pr.get("highway"), 0) * 4 + pr.get("_orden", 0) % 4) * 0.004 / MPS
    G.cinta(acu.malla(b, "calle", 2 * n), linea, total / MPS, y)
    for lado in (1, -1):
        for tramo in _recortar(G.desplazar(linea, lado * (total / 2 + 1.0) / MPS), corte, 2.5):
            G.cinta(acu.malla(b, "banqueta", 10 * len(tramo)), tramo, 2.0 / MPS, 0.0, 0.15 / MPS)
    if avenida:
        for tramo in _recortar(linea, corte, 2.5):
            G.cinta(acu.malla(b, "camellon", 10 * len(tramo)), tramo, camellon / MPS, 0.0, 0.2 / MPS)
        arboles = [q for tramo in _recortar(linea, corte, 6.0) for q in G.muestrear(tramo, 15 / MPS)]
        for i, (x, z, _) in enumerate(arboles):
            G.caja(acu.malla(b, "tronco", 12), (x, 0.2 / MPS, z), (0.25 / MPS, 2.2 / MPS, 0.25 / MPS))
            G.copa(acu.malla(b, "copa", 8), (x, 1.8 / MPS, z), 1.8 / MPS, 3.6 / MPS)
            stats["arboles"] += 1
    # Postes cada 35 m en un lado y cables simplificados entre ellos.
    postes = G.muestrear(G.desplazar(linea, (total / 2 + 0.5) / MPS), 35 / MPS)
    for i, (x, z, r) in enumerate(postes):
        G.caja(acu.malla(b, "poste", 12), (x, 0, z), (0.25 / MPS, 8.0 / MPS, 0.25 / MPS))
        stats["postes"] += 1
        if i > 0:
            px, pz, _ = postes[i - 1]
            largo = math.hypot(x - px, z - pz)
            G.caja(acu.malla(b, "cable", 12), ((x + px) / 2, 7.4 / MPS, (z + pz) / 2), (largo, 0.05 / MPS, 0.05 / MPS), math.atan2(z - pz, x - px))


# ---------- Blender: materiales, objetos y exportación ----------

def color(material: str) -> str:
    """Color hexadecimal del material: el sufijo de 6 hex (fachada_<hex>) o la tabla COLORES."""
    cola = material.rsplit("_", 1)[-1]
    return cola if len(cola) == 6 and all(c in "0123456789abcdef" for c in cola) else COLORES.get(material, "888888")


def _material(bpy, nombre: str):
    m = bpy.data.materials.get(nombre)
    if m:
        return m
    m = bpy.data.materials.new(nombre)
    hexa = color(nombre)
    r, g, b = (int(hexa[i:i + 2], 16) / 255 for i in (0, 2, 4))
    m.diffuse_color = (r ** 2.2, g ** 2.2, b ** 2.2, 1)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (r ** 2.2, g ** 2.2, b ** 2.2, 1)
        bsdf.inputs["Roughness"].default_value = 0.85
    return m


def objeto(bpy, nombre: str, malla: G.Malla, material: str, centro=(0.0, 0.0, 0.0)):
    """Objeto de Blender desde una Malla en coordenadas del juego (X, Y arriba, Z) → Blender (X, −Z, Y)."""
    cx, cy, cz = centro
    me = bpy.data.meshes.new(nombre)
    me.from_pydata([(x - cx, -(z - cz), y - cy) for x, y, z in malla.v], [], malla.t)
    uv = me.uv_layers.new(name="UV")
    for poly in me.polygons:
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            uv.data[li].uv = malla.uv[vi]
    me.materials.append(_material(bpy, material))
    me.update()
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def exportar(acu: G.Acumulador, corredor: str, salida: Path, meta: dict) -> dict:
    import bpy

    bpy.ops.wm.read_factory_settings(use_empty=True)
    base = salida / corredor
    bloques: dict[str, dict] = {}
    for (bloque, material) in sorted(acu.mallas):
        for k, malla in enumerate(acu.mallas[(bloque, material)]):
            if not malla.t:
                continue
            xs = [v[0] for v in malla.v]
            ys = [v[1] for v in malla.v]
            zs = [v[2] for v in malla.v]
            centro = ((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2)
            centro = tuple(round(c, 3) for c in centro)
            nombre = f"{material}_{k}"
            ob = objeto(bpy, nombre, malla, material, centro)
            for o in bpy.context.scene.objects:
                o.select_set(False)
            ob.select_set(True)
            bpy.context.view_layer.objects.active = ob
            (base / bloque).mkdir(parents=True, exist_ok=True)
            ruta = base / bloque / f"{nombre}.obj"
            bpy.ops.wm.obj_export(
                filepath=str(ruta), export_selected_objects=True, forward_axis="NEGATIVE_Z", up_axis="Y",
                export_materials=True, export_uv=True, export_normals=True, apply_modifiers=False,
            )
            sha = hashlib.sha256(ruta.read_bytes()).hexdigest()
            bpy.data.objects.remove(ob)
            capa = bloque.split("-")[-1] if corredor != "horizonte" else ("horizonte" if bloque.startswith("H") else "lejana")
            b = bloques.setdefault(bloque, {"bloque": bloque, "capa": capa, "archivos": [],
                                             "triangulos": 0, "materiales": [], "centro_studs": None})
            tamano = [round(max(c) - min(c), 3) for c in (xs, ys, zs)]
            b["archivos"].append({"archivo": f"{bloque}/{nombre}.obj", "material": material, "color": color(material),
                                  "triangulos": len(malla.t), "centro_studs": list(centro), "tamano_studs": tamano,
                                  "sha256": sha})
            b["triangulos"] += len(malla.t)
            if material not in b["materiales"]:
                b["materiales"].append(material)
    for b in bloques.values():
        cs = [a["centro_studs"] for a in b["archivos"]]
        b["centro_studs"] = [round(sum(c[i] for c in cs) / len(cs), 3) for i in range(3)]
    manifiesto = {"corredor": corredor, "version": 1, "hipotesis": "A", "F": M.F, "metros_por_stud": MPS,
                  "contrato": "vértices relativos a centro_studs del archivo; mundo en studs (X, Y arriba, Z) como Traza.posicion",
                  "bloques": [bloques[k] for k in sorted(bloques)], **meta}
    (base / "manifiesto.json").write_text(json.dumps(manifiesto, ensure_ascii=False, indent=1) + "\n")
    return manifiesto


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--corredor", required=True, choices=list(C.CORREDORES))
    ap.add_argument("--fuente", default="auto", choices=["auto", "fusion"])
    ap.add_argument("--salida", default=str(C.RAIZ / "build" / "ciudad"))
    a = ap.parse_args()
    t0 = time.time()
    acu, stats, meta = construir(a.corredor)
    t1 = time.time()
    man = exportar(acu, a.corredor, Path(a.salida), {"estadisticas": stats})
    tri = sum(b["triangulos"] for b in man["bloques"])
    archivos = sum(len(b["archivos"]) for b in man["bloques"])
    print(f"[ciudad] {a.corredor}: {len(man['bloques'])} bloques, {archivos} archivos, {tri:,} triángulos; "
          f"construir {t1 - t0:.1f} s, exportar {time.time() - t1:.1f} s · {stats}")


if __name__ == "__main__":
    main()
