#!/usr/bin/env python3
"""Fase 03 · Ciudad de cajas de la rebanada: huellas de OSM más manzanas sintéticas.

OSM casi no tiene edificios en el oriente de la ciudad (unos 2 800 en 17 km²), así que la ciudad
de cajas mezcla:
- huellas de OSM (`building=*`) donde existen, con altura de `height`, `building:levels` o el tipo;
- manzanas sintéticas deterministas en el resto: lotes en la capa cercana y medias manzanas en
  la capa media, alineadas a la vía de referencia, sin pisar calles, vías, parques ni huellas.

Cada edificio se guarda relativo a su vía de referencia (A o 9): cadenamiento s sobre la traza
SGIRPC, distancia lateral l (positiva a la derecha del sentido creciente) y ángulo respecto a la
tangente. Así `MapeoCiudad` aplica la hipótesis A (s/F, l real) o la B (uniforme) sin proyectar
nada en el juego. También guarda las vialidades del corredor con su (s, l) por punto.

Salidas:
- datos/ciudad/rebanada.json (versionado; trazable y con estadísticas)
- src/shared/DatosCiudad.luau (generado; no se edita a mano)

Uso: python3 -I tools/datos/ciudad.py [ruta.osm.pbf]   (por defecto build/osm/MexicoCity.osm.pbf)
"""
from __future__ import annotations

import hashlib
import json
import math
import subprocess
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import osmium  # noqa: E402

from geo import DATOS, RAIZ, Plano, Polilinea, leer_csv, trazas_sgirpc  # noqa: E402

PBF = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "build" / "osm" / "MexicoCity.osm.pbf"
SALIDA_JSON = DATOS / "ciudad" / "rebanada.json"
SALIDA_LUAU = RAIZ / "src" / "shared" / "DatosCiudad.luau"

# Radios de Config (vista-ciudad §6.1); se repiten aquí y una prueba verifica que coinciden.
R_CERCANA = 300.0
R_MEDIA = 1500.0
# Rebanada por vía de referencia: desde la terminal (con cola) hasta el portal más lo visible.
COLA_M = 300.0
PORTAL_M = 400.0  # DistanciaPortalLimiteMetros
MAS_ALLA_M = 800.0
REFERENCIAS = {"A": ("LA-01", "LA-03"), "9": ("L9-01", "L9-01")}

# Manzana sintética (m reales). Patrón típico del oriente: manzanas alargadas de dos filas de lotes.
CORREDOR_VIA_M = 16.0
LARGO_MANZANA = 96.0
CALLE = 12.0
FONDO_LOTE = 22.0
PASO_FILA = 2 * FONDO_LOTE + CALLE
RADIO_PARADERO = 140.0  # CETRAM Pantitlán: explanada y paraderos, sin manzanas
ALTURA_PUENTE_M = 7.0
MEDIA_AREA_MIN = 600.0  # m²: en la capa media solo huellas grandes o altas de OSM
ANCHO_CARRIL_M = 3.2

TIPOS_SIN_EDIFICIO = {"park", "grass", "recreation_ground", "cemetery", "pitch", "stadium", "garden",
                      "railway", "greenfield", "construction"}
NIVELES_POR_TIPO = {"house": 2, "residential": 3, "apartments": 5, "school": 2, "retail": 2,
                    "commercial": 3, "industrial": 2, "warehouse": 2, "church": 3, "hospital": 4,
                    "office": 4, "university": 3}


def azar(*claves) -> float:
    """Número en [0, 1) determinista a partir de claves (sin estado global)."""
    h = hashlib.blake2b(repr(claves).encode(), digest_size=8).digest()
    return int.from_bytes(h, "big") / 2**64


def elegir(r: float, pesos: list[tuple[int, float]]) -> int:
    acum = 0.0
    for valor, p in pesos:
        acum += p
        if r < acum:
            return valor
    return pesos[-1][0]


class Referencia:
    """Vía de referencia: subpolilínea de la rebanada con cadenamiento de la traza completa."""

    def __init__(self, nombre: str, traza: Polilinea, s0: float, s1: float) -> None:
        self.nombre, self.traza, self.s0, self.s1 = nombre, traza, s0, s1
        # Subconjunto de puntos para proyectar rápido.
        i0 = max(0, next(i for i, a in enumerate(traza.acum) if a >= s0 - R_MEDIA) - 1)
        i1 = min(len(traza.p), next((i for i, a in enumerate(traza.acum) if a > s1 + R_MEDIA), len(traza.p)) + 1)
        self.i0 = i0
        self.sub = Polilinea(traza.p[i0:i1])
        self.off = traza.acum[i0]

    def proyectar(self, x: float, y: float) -> tuple[float, float]:
        """(s, l): cadenamiento en la traza completa y distancia lateral con signo (+ derecha)."""
        s, _, (dx, dy) = self.sub.proyectar(x, y)
        px, py = self.punto(s + self.off)
        l = (x - px) * dy - (y - py) * dx
        return s + self.off, l

    def punto(self, s: float) -> tuple[float, float]:
        p, acum = self.traza.p, self.traza.acum
        s = max(0.0, min(acum[-1], s))
        lo, hi = 0, len(acum) - 1
        while hi - lo > 1:
            m = (lo + hi) // 2
            if acum[m] <= s:
                lo = m
            else:
                hi = m
        l = acum[hi] - acum[lo] or 1e-9
        t = (s - acum[lo]) / l
        return p[lo][0] + t * (p[hi][0] - p[lo][0]), p[lo][1] + t * (p[hi][1] - p[lo][1])

    def tangente(self, s: float) -> tuple[float, float]:
        a = self.punto(s - 5)
        b = self.punto(s + 5)
        n = math.hypot(b[0] - a[0], b[1] - a[1]) or 1e-9
        return (b[0] - a[0]) / n, (b[1] - a[1]) / n

    def aplano(self, s: float, l: float) -> tuple[float, float]:
        x, y = self.punto(s)
        dx, dy = self.tangente(s)
        return x + l * dy, y - l * dx

    def dentro(self, s: float) -> bool:
        return self.s0 <= s <= self.s1


class Indice:
    """Índice de rejilla para cajas y segmentos (consultas de cercanía)."""

    def __init__(self, celda: float = 50.0) -> None:
        self.celda = celda
        self.cubetas: dict[tuple[int, int], list] = {}

    def _celdas(self, x0, y0, x1, y1):
        c = self.celda
        for i in range(math.floor(x0 / c), math.floor(x1 / c) + 1):
            for j in range(math.floor(y0 / c), math.floor(y1 / c) + 1):
                yield i, j

    def agregar(self, caja, objeto) -> None:
        for k in self._celdas(*caja):
            self.cubetas.setdefault(k, []).append(objeto)

    def cerca(self, x: float, y: float, r: float):
        vistos = set()
        for k in self._celdas(x - r, y - r, x + r, y + r):
            for o in self.cubetas.get(k, ()):
                if id(o) not in vistos:
                    vistos.add(id(o))
                    yield o


def dist_segmento(x, y, ax, ay, bx, by) -> float:
    dx, dy = bx - ax, by - ay
    l2 = dx * dx + dy * dy or 1e-9
    t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / l2))
    return math.hypot(ax + t * dx - x, ay + t * dy - y)


def en_poligono(x, y, anillo) -> bool:
    dentro = False
    n = len(anillo)
    for i in range(n):
        x0, y0 = anillo[i]
        x1, y1 = anillo[(i + 1) % n]
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / ((y1 - y0) or 1e-12) + x0:
            dentro = not dentro
    return dentro


class LectorOSM(osmium.SimpleHandler):
    def __init__(self, plano: Plano, caja) -> None:
        super().__init__()
        self.plano, self.caja = plano, caja
        self.edificios: list[dict] = []
        self.zonas: list[dict] = []

    def area(self, a) -> None:  # noqa: D401 (API de osmium)
        t = a.tags
        es_edificio = "building" in t and t["building"] not in ("roof", "no", "construction")
        uso = t.get("landuse") or t.get("leisure") or t.get("amenity")
        if not es_edificio and uso not in TIPOS_SIN_EDIFICIO and t.get("amenity") != "bus_station":
            return
        try:
            anillo = next(iter(a.outer_rings()))
            pts = [self.plano.xy(n.lon, n.lat) for n in anillo]
        except (osmium.InvalidLocationError, StopIteration, RuntimeError):
            return
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        x0, y0, x1, y1 = self.caja
        if max(xs) < x0 or min(xs) > x1 or max(ys) < y0 or min(ys) > y1:
            return
        oid = ("w" if a.from_way() else "r") + str(a.orig_id())
        if es_edificio:
            self.edificios.append({"osm": oid, "pts": pts, "tags": dict(t)})
        else:
            self.zonas.append({"osm": oid, "pts": pts, "uso": uso or "bus_station",
                               "caja": (min(xs), min(ys), max(xs), max(ys))})


def altura_osm(tags: dict, osm: str) -> float:
    if "height" in tags:
        try:
            return max(3.0, float(tags["height"].split()[0]))
        except ValueError:
            pass
    if "building:levels" in tags:
        try:
            return max(1.0, float(tags["building:levels"])) * 3.0
        except ValueError:
            pass
    niveles = NIVELES_POR_TIPO.get(tags.get("building", ""))
    if niveles is None:
        niveles = elegir(azar("osm", osm), [(1, 0.2), (2, 0.45), (3, 0.25), (4, 0.1)])
    return niveles * 3.0


def rectangulo(pts) -> tuple[float, float, float, float, float]:
    """Rectángulo orientado por la arista más larga: (cx, cy, ángulo, a, b)."""
    mejor, ang = -1.0, 0.0
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        l = math.hypot(x1 - x0, y1 - y0)
        if l > mejor:
            mejor, ang = l, math.atan2(y1 - y0, x1 - x0)
    ux, uy = math.cos(ang), math.sin(ang)
    us = [x * ux + y * uy for x, y in pts]
    vs = [-x * uy + y * ux for x, y in pts]
    a, b = max(us) - min(us), max(vs) - min(vs)
    cu, cv = (max(us) + min(us)) / 2, (max(vs) + min(vs)) / 2
    return cu * ux - cv * uy, cu * uy + cv * ux, ang, a, b


def main() -> None:
    plano = Plano()
    trazas = trazas_sgirpc(plano)
    est = {e["id"]: e for e in leer_csv("estaciones.csv")}
    refs: dict[str, Referencia] = {}
    for nombre, (ida, idb) in REFERENCIAS.items():
        traza = Polilinea(trazas[nombre])
        sa = traza.proyectar(float(est[ida]["x_m"]), float(est[ida]["y_m"]))[0]
        sb = traza.proyectar(float(est[idb]["x_m"]), float(est[idb]["y_m"]))[0]
        if nombre == "9":
            # Pantitlán L9 es la terminal oriente: la rebanada va hacia Puebla (L9-02).
            sp = traza.proyectar(float(est["L9-02"]["x_m"]), float(est["L9-02"]["y_m"]))[0]
            sentido = 1 if sp > sa else -1
        else:
            sentido = 1 if sb >= sa else -1
        extremo = sb + sentido * (PORTAL_M + MAS_ALLA_M)
        inicio = sa - sentido * COLA_M
        refs[nombre] = Referencia(nombre, traza, min(inicio, extremo), max(inicio, extremo))

    # Caja de lectura de OSM.
    xs, ys = [], []
    for r in refs.values():
        for s in range(int(r.s0), int(r.s1), 50):
            x, y = r.punto(s)
            xs.append(x)
            ys.append(y)
    caja = (min(xs) - R_MEDIA, min(ys) - R_MEDIA, max(xs) + R_MEDIA, max(ys) + R_MEDIA)

    print(f"Leyendo {PBF} …")
    lector = LectorOSM(plano, caja)
    lector.apply_file(str(PBF), locations=True)
    print(f"OSM: {len(lector.edificios)} edificios y {len(lector.zonas)} zonas en la caja")

    def asignar(x: float, y: float):
        """Vía de referencia más cercana (dentro de su rango) y su (s, l)."""
        mejor = None
        for r in refs.values():
            s, l = r.proyectar(x, y)
            if not r.dentro(s):
                continue
            if mejor is None or abs(l) < abs(mejor[2]):
                mejor = (r.nombre, s, l)
        if mejor is None or abs(mejor[2]) > R_MEDIA:
            return None
        return mejor

    # Vialidades del corredor.
    vias = []
    indice_vias = Indice(50.0)
    for archivo in ("linea-a.geojson", "linea-9.geojson"):
        with open(DATOS / "vialidades" / archivo, encoding="utf-8") as f:
            geo = json.load(f)
        for ft in geo["features"]:
            g = ft["geometry"]
            if g["type"] not in ("LineString", "MultiLineString"):
                continue  # semáforos y cruces (Point): para el modelo de tráfico completo
            partes = g["coordinates"] if g["type"] == "MultiLineString" else [g["coordinates"]]
            p = ft["properties"]
            for parte in partes:
                pts = [plano.xy(c[0], c[1]) for c in parte]
                medio = pts[len(pts) // 2]
                asig = asignar(*medio)
                if asig is None:
                    continue
                ref = refs[asig[0]]
                sl = [ref.proyectar(x, y) for x, y in pts]
                carriles = int(p.get("lanes") or 2)
                via = {
                    "osm": p.get("osm_id"),
                    "nombre": p.get("name") or "",
                    "tipo": p.get("highway"),
                    "carriles": carriles,
                    "sentido": p.get("oneway") or "no",
                    "velocidad": float(p.get("maxspeed") or 40),
                    "puente": bool(p.get("bridge")),
                    "h": ALTURA_PUENTE_M if p.get("bridge") else 0.0,
                    "ref": ref.nombre,
                    "pts": pts,
                    "sl": sl,
                }
                if via["osm"] in {v["osm"] for v in vias if v["ref"] == ref.nombre and v["pts"] == pts}:
                    continue
                vias.append(via)
                ancho = carriles * ANCHO_CARRIL_M / 2 + 2.0
                for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                    seg = (x0, y0, x1, y1, ancho)
                    indice_vias.agregar((min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)), seg)
    print(f"Vialidades del corredor: {len(vias)}")

    # Zonas sin edificios y huellas de OSM.
    indice_zonas = Indice(100.0)
    for z in lector.zonas:
        indice_zonas.agregar(z["caja"], z)
    indice_huellas = Indice(50.0)
    paraderos = [(float(est[i]["x_m"]), float(est[i]["y_m"])) for i in ("LA-01", "L9-01")]
    edificios = []
    for b in lector.edificios:
        cx, cy, ang, a, bb = rectangulo(b["pts"][:-1] if b["pts"][0] == b["pts"][-1] else b["pts"])
        if a * bb < 15:
            continue
        asig = asignar(cx, cy)
        if asig is None:
            continue
        ref = refs[asig[0]]
        tx, ty = ref.tangente(asig[1])
        h = altura_osm(b["tags"], b["osm"])
        if any(math.hypot(cx - px, cy - py) < RADIO_PARADERO for px, py in paraderos) or abs(asig[2]) < CORREDOR_VIA_M:
            continue  # el complejo de Pantitlán y lo que pisa la vía lo construyen los generadores
        if abs(asig[2]) > R_CERCANA and h < 12 and a * bb < MEDIA_AREA_MIN:
            continue  # capa media: las casas sueltas las representa la media manzana sintética
        edificios.append({
            "ref": asig[0], "s": asig[1], "l": asig[2],
            "ang": math.atan2(math.sin(ang - math.atan2(ty, tx)), math.cos(ang - math.atan2(ty, tx))),
            "a": a, "b": bb, "h": h, "origen": "osm", "prio": 2 if h >= 12 else 0, "osm": b["osm"],
        })
        r = math.hypot(a, bb) / 2
        indice_huellas.agregar((cx - r, cy - r, cx + r, cy + r), (cx, cy, r))
    print(f"Huellas OSM usadas: {len(edificios)}")

    # Otras líneas de metro (para no poner manzanas encima).
    otras = []
    indice_metro = Indice(100.0)
    for nombre, pts in trazas.items():
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            if caja[0] <= x0 <= caja[2] and caja[1] <= y0 <= caja[3]:
                seg = (x0, y0, x1, y1, CORREDOR_VIA_M)
                indice_metro.agregar((min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)), seg)
                otras.append(nombre)

    def libre(x: float, y: float, medio: float) -> bool:
        for px, py in paraderos:
            if math.hypot(x - px, y - py) < RADIO_PARADERO:
                return False
        for x0, y0, x1, y1, ancho in indice_vias.cerca(x, y, 40):
            if dist_segmento(x, y, x0, y0, x1, y1) < ancho + medio:
                return False
        for x0, y0, x1, y1, ancho in indice_metro.cerca(x, y, 40):
            if dist_segmento(x, y, x0, y0, x1, y1) < ancho + medio:
                return False
        for cx, cy, r in indice_huellas.cerca(x, y, 40):
            if math.hypot(x - cx, y - cy) < r + medio * 0.6:
                return False
        for z in indice_zonas.cerca(x, y, 1):
            zx0, zy0, zx1, zy1 = z["caja"]
            if zx0 <= x <= zx1 and zy0 <= y <= zy1 and en_poligono(x, y, z["pts"]):
                return False
        return True

    # Manzanas sintéticas en (s, l) de cada vía de referencia.
    sinteticos = 0
    for ref in refs.values():
        fase = azar("fase", ref.nombre) * (LARGO_MANZANA + CALLE)
        for lado in (1, -1):
            fila = 0
            while True:
                l0 = CORREDOR_VIA_M + fila * PASO_FILA
                if l0 > R_MEDIA:
                    break
                cercana = l0 + 2 * FONDO_LOTE <= R_CERCANA + PASO_FILA / 2
                s = ref.s0 - fase
                manzana = 0
                while s < ref.s1:
                    s_ini, s_fin = s, s + LARGO_MANZANA
                    if cercana:
                        # Dos filas de lotes, frente a la calle de cada lado.
                        for sub in (0, 1):
                            lc = lado * (l0 + FONDO_LOTE * (sub + 0.5))
                            sl = s_ini
                            k = 0
                            while sl < s_fin - 6:
                                r = azar(ref.nombre, lado, fila, manzana, sub, k)
                                frente = min(s_fin - sl, 8 + 9 * r)
                                fondo = 14 + 7 * azar("fondo", ref.nombre, lado, fila, manzana, sub, k)
                                sc = sl + frente / 2
                                if ref.dentro(sc):
                                    lcc = lc - lado * (FONDO_LOTE - fondo) / 2 * (1 if sub == 0 else -1)
                                    x, y = ref.aplano(sc, lcc)
                                    if libre(x, y, min(frente, fondo) / 2) and asignar(x, y) and asignar(x, y)[0] == ref.nombre:
                                        pesos = [(1, 0.15), (2, 0.4), (3, 0.3), (4, 0.15)]
                                        if fila == 0 and sub == 0:
                                            pesos = [(2, 0.25), (3, 0.4), (4, 0.25), (5, 0.1)]
                                        niv = elegir(azar("niv", ref.nombre, lado, fila, manzana, sub, k), pesos)
                                        esquina = sl == s_ini or sl + frente >= s_fin - 6
                                        edificios.append({
                                            "ref": ref.nombre, "s": sc, "l": lcc, "ang": 0.0,
                                            "a": frente - 0.4, "b": fondo, "h": niv * 3.0, "origen": "sintetico",
                                            "prio": 2 if niv >= 4 else (1 if esquina else 0),
                                        })
                                        sinteticos += 1
                                sl += frente
                                k += 1
                    else:
                        # Capa media: media manzana por caja.
                        for sub in (0, 1):
                            lc = lado * (l0 + FONDO_LOTE * (sub + 0.5))
                            sc = (s_ini + s_fin) / 2
                            if ref.dentro(sc) and abs(lc) <= R_MEDIA:
                                x, y = ref.aplano(sc, lc)
                                if libre(x, y, FONDO_LOTE / 2) and asignar(x, y) and asignar(x, y)[0] == ref.nombre:
                                    niv = elegir(azar("media", ref.nombre, lado, fila, manzana, sub),
                                                 [(1, 0.15), (2, 0.45), (3, 0.3), (4, 0.1)])
                                    edificios.append({
                                        "ref": ref.nombre, "s": sc, "l": lc, "ang": 0.0,
                                        "a": LARGO_MANZANA - 2, "b": FONDO_LOTE - 1, "h": niv * 3.0,
                                        "origen": "sintetico", "prio": 0,
                                    })
                                    sinteticos += 1
                    s += LARGO_MANZANA + CALLE
                    manzana += 1
                fila += 1
    print(f"Edificios sintéticos: {sinteticos}; total {len(edificios)}")

    edificios.sort(key=lambda e: (e["ref"], round(e["s"], 1), round(e["l"], 1)))
    datos = {
        "version": 1,
        "fecha": date.today().isoformat(),
        "fuente": "OpenStreetMap (ODbL) vía BBBike, más manzanas sintéticas deterministas (tools/datos/ciudad.py)",
        "pbf_md5": hashlib.md5(PBF.read_bytes()).hexdigest(),
        "radios": {"cercana": R_CERCANA, "media": R_MEDIA},
        "referencias": {k: {"s0": round(r.s0, 1), "s1": round(r.s1, 1)} for k, r in refs.items()},
        "estadisticas": {
            "edificios": len(edificios),
            "osm": sum(1 for e in edificios if e["origen"] == "osm"),
            "sinteticos": sinteticos,
            "cercana": sum(1 for e in edificios if abs(e["l"]) <= R_CERCANA),
            "media": sum(1 for e in edificios if abs(e["l"]) > R_CERCANA),
            "vias": len(vias),
        },
        "edificios": [{k: (round(v, 2) if isinstance(v, float) else v) for k, v in e.items()} for e in edificios],
        "vias": [{**{k: v for k, v in via.items() if k not in ("pts", "sl")},
                  "pts": [[round(x, 1), round(y, 1)] for x, y in via["pts"]],
                  "sl": [[round(s, 1), round(l, 1)] for s, l in via["sl"]]} for via in vias],
    }
    SALIDA_JSON.parent.mkdir(parents=True, exist_ok=True)
    texto = json.dumps(datos, ensure_ascii=False, separators=(",", ":"))
    SALIDA_JSON.write_text(texto, encoding="utf-8")
    hash_datos = hashlib.sha256(texto.encode()).hexdigest()[:16]
    escribir_luau(datos, hash_datos)
    print(json.dumps(datos["estadisticas"], ensure_ascii=False))
    print(f"→ {SALIDA_JSON.relative_to(RAIZ)} y {SALIDA_LUAU.relative_to(RAIZ)} (hash {hash_datos})")


def n(x: float) -> str:
    if float(x).is_integer():
        return str(int(x))
    return f"{x:.2f}".rstrip("0").rstrip(".")


def escribir_luau(datos: dict, hash_datos: str) -> None:
    refs = {"A": 1, "9": 2}
    lineas = [
        "--!strict",
        f"-- GENERADO por tools/datos/ciudad.py el {datos['fecha']}: no editar a mano.",
        f"-- Hash de los datos: {hash_datos}. Fuente: {datos['fuente']}.",
        "-- Edificios: { ref (1 = A, 2 = 9), s, l, ang, a, b, h, origen (1 = OSM, 0 = sintético), prio }",
        "-- s: cadenamiento en la traza SGIRPC (m); l: lateral con signo (+ derecha del sentido creciente);",
        "-- ang: ángulo del eje a respecto a la tangente (rad); a, b, h en metros reales.",
        "-- Vías: puntos en el plano local y sl = { s, l } por punto respecto a su vía de referencia.",
        "",
        "return {",
        "    Meta = {",
        f'        hash = "{hash_datos}",',
        f'        fecha = "{datos["fecha"]}",',
        f"        radioCercanaMetros = {n(datos['radios']['cercana'])},",
        f"        radioMediaMetros = {n(datos['radios']['media'])},",
        f"        edificios = {datos['estadisticas']['edificios']},",
        f"        osm = {datos['estadisticas']['osm']},",
        "    },",
        "    Referencias = {",
    ]
    for k, r in datos["referencias"].items():
        lineas.append(f'        ["{k}"] = {{ s0 = {n(r["s0"])}, s1 = {n(r["s1"])} }},')
    lineas += ["    },", "    Edificios = {"]
    for e in datos["edificios"]:
        valores = [refs[e["ref"]], e["s"], e["l"], e["ang"], e["a"], e["b"], e["h"],
                   1 if e["origen"] == "osm" else 0, e["prio"]]
        lineas.append("        { " + ", ".join(n(v) for v in valores) + " },")
    lineas += ["    },", "    Vias = {"]
    for v in datos["vias"]:
        nombre = v["nombre"].replace("\\", "\\\\").replace('"', '\\"')
        lineas += [
            "        {",
            f'            nombre = "{nombre}",',
            f'            tipo = "{v["tipo"]}",',
            f"            carriles = {v['carriles']},",
            f'            sentido = "{v["sentido"]}",',
            f"            velocidad = {n(v['velocidad'])},",
            f"            puente = {'true' if v['puente'] else 'false'},",
            f"            h = {n(v['h'])},",
            f'            ref = "{v["ref"]}",',
            "            puntos = {",
        ]
        for x, y in v["pts"]:
            lineas.append(f"                {n(x)}, {n(y)},")
        lineas.append("            },")
        lineas.append("            sl = {")
        for s, l in v["sl"]:
            lineas.append(f"                {n(s)}, {n(l)},")
        lineas += ["            },", "        },"]
    lineas += ["    },", "}", ""]
    SALIDA_LUAU.write_text("\n".join(lineas), encoding="utf-8")
    # El formato lo fija StyLua si está a mano (la CI revisa con --check).
    try:
        subprocess.run(["stylua", str(SALIDA_LUAU)], check=False, cwd=RAIZ)
    except FileNotFoundError:
        print("Aviso: StyLua no está en el PATH; formatea DatosCiudad.luau antes de entregar.")


if __name__ == "__main__":
    main()
