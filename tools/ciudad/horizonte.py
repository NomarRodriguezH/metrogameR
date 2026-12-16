#!/usr/bin/env python3
"""Fase 11 §5b, §5d, §5e · Horizonte urbano global (banda 2) y relieve (banda 3).

Banda 2, mosaicos de 2 km × 2 km de toda la ciudad (vista-ciudad §6.2):
- edificios de AlturaMinimaHorizonteMetros (35 m) o más, de OSM y de datos/rascacielos.csv;
  los íconos con silueta propia (40–150 triángulos), el resto prismas de su huella simplificada
  (12–30 triángulos); fachadas con UV por nivel para el atlas de ventanas nocturnas;
- alfombra urbana sobre el DEM (malla de 250 m; 125 m donde hay cerros), con material por tipo:
  ciudad o ladera;
- compresión uniforme con F de distancia **y altura** (§6.2.5): mismo ángulo que en la realidad.
Banda 3: sierras y volcanes del DEM del valle (malla de ~600 m) fuera de la ciudad.
El relieve va con la altura sobre el fondo del valle (COTA_VALLE): el suelo de la ciudad queda
plano y los cerros se levantan de él (H-47).

Salida: <salida>/horizonte/<bloque>/<material>_<k>.obj y manifiesto.json con triángulos por
bloque y totales (costo medido, §5d). Bloques de exportación: 5 × 5 mosaicos (10 km) en la banda 2
y 3 × 3 mosaicos de 10 km (30 km) en la banda 3. También el atlas de ventanas assets/ciudad/atlas/.

Uso: python tools/ciudad/horizonte.py [--salida build/ciudad]
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano  # noqa: E402

import alturas as A  # noqa: E402
import corredores as C  # noqa: E402
import geometria as G  # noqa: E402
import mapeo as M  # noqa: E402

MPS, F = M.MPS, M.F
CIUDAD = (-99.35, 19.20, -98.90, 19.65)  # lon/lat: CAJA_METRO del importador
MOSAICO = 2000.0  # m
ALTURA_MIN = 35.0  # Config.AlturaMinimaHorizonteMetros
COTA_VALLE = 2236.0  # m: fondo del valle (percentil bajo del DEM en la ciudad)
BAJO_SUELO = 0.5  # studs
UMBRAL_CERRO = 25.0  # m sobre el valle: por debajo, el suelo se queda plano (ondulaciones y restos del DSM)


class DEM:
    def __init__(self):
        from PIL import Image

        meta = json.load(open(C.DATOS / "crudos" / "ciudad" / "dem-valle-150m.json"))
        img = Image.open(C.DATOS / "crudos" / "ciudad" / "dem-valle-150m.png")
        self.ancho, self.alto = img.size
        self.datos = list(img.getdata())
        self.lon0, self.lat0, self.lon1, self.lat1 = meta["caja"]
        self.minimo, self.escala = meta["altura_minima_m"], meta["escala_m"]

    def altura(self, lon: float, lat: float) -> float:
        fx = (lon - self.lon0) / (self.lon1 - self.lon0) * self.ancho - 0.5
        fy = (self.lat1 - lat) / (self.lat1 - self.lat0) * self.alto - 0.5
        x0, y0 = int(math.floor(fx)), int(math.floor(fy))
        tx, ty = fx - x0, fy - y0

        def v(x, y):
            x = min(max(x, 0), self.ancho - 1)
            y = min(max(y, 0), self.alto - 1)
            return self.minimo + self.datos[y * self.ancho + x] * self.escala

        a = v(x0, y0) * (1 - tx) + v(x0 + 1, y0) * tx
        b = v(x0, y0 + 1) * (1 - tx) + v(x0 + 1, y0 + 1) * tx
        return a * (1 - ty) + b * ty

    def relativa(self, lon: float, lat: float) -> float:
        h = self.altura(lon, lat) - COTA_VALLE
        if h < UMBRAL_CERRO:
            return 0.0
        return h - UMBRAL_CERRO * math.exp(-(h - UMBRAL_CERRO) / 200)  # rampa suave al pie


def mundo(plano: Plano, lon: float, lat: float, h: float = 0.0):
    """Compresión uniforme con F (bandas 2 y 3): (X, Y, Z) en studs."""
    x, y = plano.xy(lon, lat)
    return (x / F / MPS, h / F / MPS, -y / F / MPS)


def _inverso(plano: Plano, x: float, y: float):
    return plano.lon0 + x / plano.kx, plano.lat0 + y / plano.ky


def terreno(acu: G.Acumulador, clave: str, plano: Plano, dem: DEM, x0, y0, lado, n, material_fn, uv_fn=None):
    """Malla de terreno n × n celdas del cuadrado (x0, y0, lado) del plano; material por celda.

    uv_fn(x, y) da la UV en la textura global de la alfombra; sin ella, UV local del mosaico."""
    pts = [[None] * (n + 1) for _ in range(n + 1)]
    hs = [[0.0] * (n + 1) for _ in range(n + 1)]
    uvs = [[(0.0, 0.0)] * (n + 1) for _ in range(n + 1)]
    for i in range(n + 1):
        for j in range(n + 1):
            x, y = x0 + lado * i / n, y0 + lado * j / n
            lon, lat = _inverso(plano, x, y)
            h = dem.relativa(lon, lat)
            hs[i][j] = h
            # La alfombra va BAJO_SUELO studs abajo: el suelo de la escena (losas grises y calles de
            # los corredores) está en Y = 0 y dos caras coplanares parpadean.
            pts[i][j] = (x / F / MPS, h / F / MPS - BAJO_SUELO, -y / F / MPS)
            uvs[i][j] = uv_fn(x, y) if uv_fn else (i / n, j / n)
    for i in range(n):
        for j in range(n):
            hmax = max(hs[i][j], hs[i + 1][j], hs[i][j + 1], hs[i + 1][j + 1])
            m = acu.malla(clave, material_fn(hmax), 2)
            a = m.vertice(pts[i][j], uvs[i][j])
            b = m.vertice(pts[i + 1][j], uvs[i + 1][j])
            c = m.vertice(pts[i + 1][j + 1], uvs[i + 1][j + 1])
            d = m.vertice(pts[i][j + 1], uvs[i][j + 1])
            # Y arriba y Z = −y: el orden (a, c, b) deja la normal hacia arriba.
            m.tri(a, c, b)
            m.tri(a, d, c)


def icono(acu, clave, plano, ic):
    """Ícono con silueta propia: fuste de 8 lados más corona según `silueta` (40–150 triángulos)."""
    X, _, Z = mundo(plano, ic["lon"], ic["lat"])
    h = ic["altura"] / F / MPS
    r = 22.0 / F / MPS
    m = acu.malla(clave, "horizonte_icono", 150)
    sil = ic["silueta"]
    if sil == "cilindro":
        G.cilindro(m, (X, 0, Z), r, h * 0.92, 10)
        G.cilindro(m, (X, h * 0.92, Z), r * 0.5, h * 0.08, 6)
    elif sil == "afilada":
        G.cilindro(m, (X, 0, Z), r, h * 0.75, 8)
        G.cilindro(m, (X, h * 0.75, Z), r * 0.7, h * 0.15, 8)
        G.cilindro(m, (X, h * 0.9, Z), r * 0.35, h * 0.1, 6)
    elif sil == "antena":
        G.cilindro(m, (X, 0, Z), r * 0.9, h * 0.8, 4)
        G.cilindro(m, (X, h * 0.8, Z), r * 0.6, h * 0.08, 4)
        G.cilindro(m, (X, h * 0.88, Z), r * 0.08, h * 0.12, 4)
    elif sil == "trapecio":
        G.extrusion(m, [(X - r, Z - r * 0.6), (X + r, Z - r * 0.6), (X + r * 0.7, Z + r * 0.6), (X - r * 0.7, Z + r * 0.6)], 0, h)
    elif sil == "piramide":
        G.cilindro(m, (X, 0, Z), r * 0.8, h * 0.7, 4)
        G.cilindro(m, (X, h * 0.7, Z), r * 0.5, h * 0.2, 4)
        G.cilindro(m, (X, h * 0.9, Z), r * 0.2, h * 0.1, 4)
    elif sil == "curva":
        G.cilindro(m, (X, 0, Z), r, h * 0.85, 10)
        G.cilindro(m, (X, h * 0.85, Z), r * 0.8, h * 0.15, 10)
    else:  # prisma con remate
        G.cilindro(m, (X, 0, Z), r, h * 0.9, 4)
        G.cilindro(m, (X, h * 0.9, Z), r * 0.6, h * 0.1, 4)


GRUPO = 5  # mosaicos de 2 km por lado de cada archivo de la banda 2 (10 km)
GRUPO_LEJANO = 3  # mosaicos de 10 km por lado en la banda 3 (30 km)


def grupo(i: int, j: int) -> str:
    """Bloque de exportación de un mosaico de 2 km. El mosaico sigue siendo la unidad de cálculo
    (§6.2.6), pero un mosaico pesa ~200 triángulos: exportar cada uno daba ~1 000 archivos para
    importar a mano. Juntos de 5 × 5 siguen muy por debajo de 20 000 triángulos por malla."""
    return f"H{i // GRUPO:02d}-{j // GRUPO:02d}"


def construir():
    import generar as Gen  # noqa: F401  (materiales comparten nombres)

    plano = Plano()
    dem = DEM()
    acu = G.Acumulador()
    stats = {"edificios": 0, "iconos": 0, "mosaicos": 0, "relieve_lejano": 0}
    # Íconos.
    iconos = []
    for r in csv.DictReader(open(C.DATOS / "rascacielos.csv", encoding="utf-8")):
        iconos.append({"id": r["id"], "lat": float(r["lat"]), "lon": float(r["lon"]), "altura": float(r["altura_m"]), "silueta": r["silueta"]})
    # Edificios altos de OSM (sin los que caen a menos de 60 m de un ícono).
    altos = _altos_osm()
    x0c, y0c = plano.xy(CIUDAD[0], CIUDAD[1])
    x1c, y1c = plano.xy(CIUDAD[2], CIUDAD[3])
    nx = int(math.ceil((x1c - x0c) / MOSAICO))
    ny = int(math.ceil((y1c - y0c) / MOSAICO))

    def clave_de(x, y):
        i = int((x - x0c) // MOSAICO)
        j = int((y - y0c) // MOSAICO)
        return grupo(i, j), i, j

    # Bandas 0 y 1 de los corredores de la rebanada: ahí los edificios ya están en las capas
    # cercana y media; el horizonte empieza a RADIO_MEDIA del eje (vista-ciudad §6.1).
    from geo import Polilinea

    ejes = [Polilinea([plano.xy(lo, la) for la, lo in C.puntos(k)]) for k in C.CORREDORES]
    stats["fuera_por_corredor"] = 0
    for e in altos:
        lon = sum(p[0] for p in e["pts"]) / len(e["pts"])
        lat = sum(p[1] for p in e["pts"]) / len(e["pts"])
        x, y = plano.xy(lon, lat)
        if any(math.hypot(*(a - b for a, b in zip(plano.xy(ic["lon"], ic["lat"]), (x, y)))) < 60 for ic in iconos):
            continue
        if any(eje.proyectar(x, y)[1] < C.RADIO_MEDIA for eje in ejes):
            stats["fuera_por_corredor"] += 1
            continue
        clave, i, j = clave_de(x, y)
        if not (0 <= i < nx and 0 <= j < ny):
            continue
        anillo = [plano.xy(lo, la) for lo, la in e["pts"]][:-1]
        if len(anillo) > 8:
            from shapely.geometry import Polygon

            anillo = list(Polygon(anillo).minimum_rotated_rectangle.exterior.coords)[:-1]
        pts = [(px / F / MPS, -py / F / MPS) for px, py in anillo]
        base = dem.relativa(lon, lat) / F / MPS
        G.extrusion(acu.malla(clave, "horizonte_fachada", 2 * len(pts)), pts, base, base + e["altura"] / F / MPS,
                    acu.malla(clave, "horizonte_azotea", len(pts)))
        stats["edificios"] += 1
    for ic in iconos:
        x, y = plano.xy(ic["lon"], ic["lat"])
        clave, i, j = clave_de(x, y)
        icono(acu, clave, plano, ic)
        stats["iconos"] += 1
    # Alfombra urbana por mosaico.
    for i in range(nx):
        for j in range(ny):
            clave = grupo(i, j)
            x, y = x0c + i * MOSAICO, y0c + j * MOSAICO
            # Malla más fina si hay cerro en el mosaico.
            hmax = max(dem.relativa(*_inverso(plano, x + MOSAICO * a / 4, y + MOSAICO * b / 4)) for a in range(5) for b in range(5))
            # Sin relieve el valle es plano (2 triángulos); con cerro, malla de 250 m (167 m si es alto).
            n = 1 if hmax <= 0 else (12 if hmax > 400 else 8)
            terreno(acu, clave, plano, dem, x, y, MOSAICO, n, lambda h: "alfombra_ladera" if h > 120 else "alfombra_ciudad",
                    lambda px, py: ((px - x0c) / (nx * MOSAICO), (py - y0c) / (ny * MOSAICO)))
            stats["mosaicos"] += 1
    # Banda 3: sierras y volcanes fuera de la ciudad, mosaicos de 10 km con malla de ~600 m.
    lx0, ly0 = plano.xy(dem.lon0, dem.lat0)
    lx1, ly1 = plano.xy(dem.lon1, dem.lat1)
    paso = 10000.0
    i = 0
    x = lx0
    while x < lx1:
        j = 0
        y = ly0
        while y < ly1:
            dentro = x >= x0c and x + paso <= x1c and y >= y0c and y + paso <= y1c
            if not dentro:
                terreno(acu, f"L{i // GRUPO_LEJANO:02d}-{j // GRUPO_LEJANO:02d}", plano, dem, x, y, paso, 16,
                        lambda h: "sierra_alta" if h > 1800 else ("sierra" if h > 0 else "valle_lejano"))
                stats["relieve_lejano"] += 1
            y += paso
            j += 1
        x += paso
        i += 1
    return acu, stats


def _altos_osm():
    import osmium

    import fuentes as Fu

    def num(v):
        try:
            return float(str(v).replace("m", "").replace(",", ".").strip())
        except (TypeError, ValueError):
            return None

    class H(osmium.SimpleHandler):
        def __init__(self):
            super().__init__()
            self.r = []

        def area(self, a):
            if "building" not in a.tags:
                return
            h = num(a.tags.get("height"))
            n = num(a.tags.get("building:levels"))
            alt = h or (n * 3.2 if n else None)
            if not alt or alt < ALTURA_MIN:
                return
            for ext in a.outer_rings():
                self.r.append({"id": ("w" if a.from_way() else "r") + str(a.orig_id()), "altura": alt,
                               "pts": [(x.lon, x.lat) for x in ext]})
                break

    h = H()
    h.apply_file(str(Fu.PBF), locations=True)
    return sorted(h.r, key=lambda e: e["id"])


LADO_ALFOMBRA = 1024  # px: límite seguro de textura en Roblox; ~48 m por píxel sobre la ciudad
SOBREMUESTREO = 4


def textura_alfombra(salida: Path, plano: Plano | None = None):
    """Textura global de la alfombra urbana (§6.2.3), generada desde OSM.

    Las huellas de edificios de OSM son completas solo en algunas alcaldías; la red de calles sí
    lo es. Por eso la trama urbana sale de las calles: se dibujan a 4096 px (~12 m), se reducen a
    1024 px (~48 m) con promedio de caja (fracción de calle por píxel) y un difuminado de ~150 m da
    la mancha urbana. Dentro de ella, color de azotea con las calles más oscuras (patrón de
    manzanas) y las huellas que haya suman techo; fuera, terreno abierto. Parques en verde y agua
    en azul grisáceo. Fuera del extracto de OSM (su caja es menor que la de los mosaicos) va el
    color urbano medio: la zona metropolitana es ciudad casi continua. Fila 0 = norte."""
    import numpy as np
    import osmium
    from PIL import Image, ImageDraw, ImageFilter

    import fuentes as Fu

    plano = plano or Plano()
    x0c, y0c = plano.xy(CIUDAD[0], CIUDAD[1])
    x1c, y1c = plano.xy(CIUDAD[2], CIUDAD[3])
    W = math.ceil((x1c - x0c) / MOSAICO) * MOSAICO
    Hh = math.ceil((y1c - y0c) / MOSAICO) * MOSAICO
    n = LADO_ALFOMBRA * SOBREMUESTREO
    capas = {k: Image.new("L", (n, n), 0) for k in ("techo", "verde", "agua", "calle", "extracto")}
    lapiz = {k: ImageDraw.Draw(v) for k, v in capas.items()}

    def px(lon, lat):
        x, y = plano.xy(lon, lat)
        return ((x - x0c) / W * n, (1 - (y - y0c) / Hh) * n)

    verdes = {("leisure", "park"), ("landuse", "grass"), ("landuse", "forest"), ("natural", "wood"), ("landuse", "recreation_ground"),
              ("leisure", "golf_course"), ("landuse", "cemetery"), ("natural", "scrub"), ("landuse", "meadow"), ("leisure", "pitch")}
    calles = {"motorway", "trunk", "primary", "secondary", "tertiary", "unclassified", "residential", "living_street",
              "motorway_link", "trunk_link", "primary_link", "secondary_link", "tertiary_link"}

    class Hd(osmium.SimpleHandler):
        def way(self, w):
            if w.tags.get("highway") in calles:
                pts = [px(q.lon, q.lat) for q in w.nodes if q.location.valid()]
                if len(pts) >= 2:
                    lapiz["calle"].line(pts, fill=255, width=1)

        def area(self, a):
            t = a.tags
            if "building" in t:
                capa = "techo"
            elif t.get("natural") == "water" or t.get("landuse") == "reservoir":
                capa = "agua"
            elif any((k, t.get(k)) in verdes for k in ("leisure", "landuse", "natural")):
                capa = "verde"
            else:
                return
            for ext in a.outer_rings():
                pts = [px(q.lon, q.lat) for q in ext]
                if len(pts) >= 3:
                    lapiz[capa].polygon(pts, fill=255)

    Hd().apply_file(str(Fu.PBF), locations=True)
    with osmium.io.Reader(str(Fu.PBF), osmium.osm.osm_entity_bits.NOTHING) as r:
        caja = r.header().box()
    a0, a1 = px(caja.bottom_left.lon, caja.bottom_left.lat), px(caja.top_right.lon, caja.top_right.lat)
    lapiz["extracto"].rectangle([a0[0], a1[1], a1[0], a0[1]], fill=255)

    def red(k):
        return np.asarray(capas[k].resize((LADO_ALFOMBRA, LADO_ALFOMBRA), Image.Resampling.BOX), dtype=np.float32) / 255

    calle_f = red("calle")
    mancha = np.asarray(Image.fromarray((np.clip(calle_f * 4, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3)),
                        dtype=np.float32) / 255
    urbano = np.clip(mancha * 3.0, 0, 1)[..., None]
    techo = np.clip(red("techo")[..., None] * 1.4, 0, 1)
    verde_f, agua_f, dentro = red("verde")[..., None], red("agua")[..., None], red("extracto")[..., None]
    C_CALLE, C_AZOTEA = np.array((118, 114, 108.0)), np.array((186, 172, 150.0))
    C_ABIERTO, C_VERDE, C_AGUA = np.array((160, 150, 122.0)), np.array((112, 134, 88.0)), np.array((104, 128, 140.0))
    trama = C_AZOTEA + (C_CALLE - C_AZOTEA) * np.clip(calle_f[..., None] * 3.0, 0, 1)
    trama = trama + (C_AZOTEA - trama) * techo * 0.5
    color = C_ABIERTO + (trama - C_ABIERTO) * urbano
    color = color + (C_VERDE - color) * verde_f * (1 - techo)
    color = color + (C_AGUA - color) * agua_f
    medio = C_AZOTEA + (C_CALLE - C_AZOTEA) * 0.45
    color = medio + (color - medio) * dentro
    salida.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(np.round(color), 0, 255).astype(np.uint8)).save(salida / "alfombra.png", optimize=True)


def atlas(salida: Path):
    """Atlas de ventanas: fachada de día y ventanas emisivas de noche (256 × 256, 4 × 4 niveles)."""
    from PIL import Image

    salida.mkdir(parents=True, exist_ok=True)
    dia = Image.new("RGB", (256, 256), (150, 150, 145))
    noche = Image.new("RGB", (256, 256), (8, 8, 12))
    pd, pn = dia.load(), noche.load()
    for fila in range(4):
        for col in range(4):
            encendida = A.azar(fila, col, "ventana") < 0.55
            for y in range(fila * 64 + 18, fila * 64 + 50):
                for x in range(col * 64 + 10, col * 64 + 54):
                    pd[x, y] = (70, 85, 100)
                    pn[x, y] = (255, 214, 140) if encendida else (20, 22, 30)
    dia.save(salida / "ventanas_dia.png", optimize=True)
    noche.save(salida / "ventanas_noche.png", optimize=True)


COLORES_HORIZONTE = {"horizonte_fachada": "a7aab0", "horizonte_azotea": "7e8187", "horizonte_icono": "9aa3ad",
                     "alfombra_ciudad": "b9ad98", "alfombra_ladera": "7d8460", "sierra": "6f7658", "sierra_alta": "8a8f84",
                     "valle_lejano": "a29a86"}


def main():
    import generar as Gen

    ap = argparse.ArgumentParser()
    ap.add_argument("--salida", default=str(C.RAIZ / "build" / "ciudad"))
    ap.add_argument("--alfombra", action="store_true", help="rehacer la textura de la alfombra (lee todo el PBF)")
    a = ap.parse_args()
    Gen.COLORES.update(COLORES_HORIZONTE)
    acu, stats = construir()
    man = Gen.exportar(acu, "horizonte", Path(a.salida), {"estadisticas": stats, "mosaico_m": MOSAICO, "cota_valle_m": COTA_VALLE,
                                                          "bloque_banda2_m": MOSAICO * GRUPO, "bloque_banda3_m": 10000.0 * GRUPO_LEJANO,
                                                          "compresion": "uniforme con F en distancia y altura (bandas 2 y 3)"})
    atlas(C.RAIZ / "assets" / "ciudad" / "atlas")
    if a.alfombra or not (C.RAIZ / "assets" / "ciudad" / "atlas" / "alfombra.png").exists():
        textura_alfombra(C.RAIZ / "assets" / "ciudad" / "atlas")
    tri = sum(b["triangulos"] for b in man["bloques"])
    por = sorted(((b["bloque"], b["triangulos"]) for b in man["bloques"]), key=lambda x: -x[1])
    archivos = sum(len(b["archivos"]) for b in man["bloques"])
    print(f"[horizonte] {len(man['bloques'])} bloques, {archivos} archivos, {tri:,} triángulos; más pesado {por[0]} · {stats}")


if __name__ == "__main__":
    main()
