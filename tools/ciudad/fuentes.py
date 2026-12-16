"""Fase 11 · Huellas de edificios por fuente, en el plano local (metros) de la base.

Fuentes:
- "osm": OpenStreetMap del extracto BBBike (build/osm/MexicoCity.osm.pbf), `building=*`;
- "fusion": Overture (OSM + Microsoft ML + Google Open Buildings, deduplicado por Overture), con la
  procedencia de cada huella en "origen" ("OpenStreetMap", "Microsoft ML Buildings",
  "Google Open Buildings").

Cada huella: {id, fuente, origen, anillo [(x, y)…] (m, sin cerrar), area, altura (m o None),
niveles (o None), tipo}.
"""
from __future__ import annotations

import gzip
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano  # noqa: E402

import corredores as C  # noqa: E402

PBF = C.RAIZ / "build" / "osm" / "MexicoCity.osm.pbf"
OVERTURE = C.DATOS / "crudos" / "ciudad" / "overture-edificios.json.gz"


def area(anillo) -> float:
    s = 0.0
    for (x0, y0), (x1, y1) in zip(anillo, anillo[1:] + anillo[:1]):
        s += x0 * y1 - x1 * y0
    return abs(s) / 2


def _limpiar(anillo):
    if len(anillo) > 1 and anillo[0] == anillo[-1]:
        anillo = anillo[:-1]
    # Sentido antihorario (normales hacia afuera al extruir).
    s = 0.0
    for (x0, y0), (x1, y1) in zip(anillo, anillo[1:] + anillo[:1]):
        s += x0 * y1 - x1 * y0
    return anillo if s > 0 else anillo[::-1]


def _numero(v):
    try:
        x = float(str(v).replace("m", "").replace(",", ".").strip())
        return x if math.isfinite(x) and x > 0 else None
    except (TypeError, ValueError):
        return None


_cache: dict = {}


def osm(caja) -> list[dict]:
    """Edificios de OSM cuyo centroide cae en la caja (lon_min, lat_min, lon_max, lat_max)."""
    import osmium

    clave = ("osm", tuple(round(c, 5) for c in caja))
    if clave in _cache:
        return _cache[clave]
    plano = Plano()
    x0, y0, x1, y1 = caja

    class H(osmium.SimpleHandler):
        def __init__(self):
            super().__init__()
            self.r = []

        def area(self, a):
            if "building" not in a.tags:
                return
            for ext in a.outer_rings():
                pts = [(n.lon, n.lat) for n in ext]
                if len(pts) < 4:
                    continue
                cx = sum(p[0] for p in pts) / len(pts)
                cy = sum(p[1] for p in pts) / len(pts)
                if not (x0 <= cx <= x1 and y0 <= cy <= y1):
                    continue
                anillo = _limpiar([plano.xy(lon, lat) for lon, lat in pts])
                ident = ("w" if a.from_way() else "r") + str(a.orig_id())
                self.r.append({
                    "id": ident,
                    "fuente": "osm",
                    "origen": "OpenStreetMap",
                    "anillo": anillo,
                    "area": area(anillo),
                    "altura": _numero(a.tags.get("height")),
                    "niveles": _numero(a.tags.get("building:levels")),
                    "tipo": a.tags.get("building"),
                    "nombre": a.tags.get("name"),
                })
                break

    h = H()
    h.apply_file(str(PBF), locations=True)
    h.r.sort(key=lambda e: e["id"])
    _cache[clave] = h.r
    return h.r


def fusion(caja) -> list[dict]:
    """Edificios de Overture (fusión) cuyo centroide cae en la caja."""
    clave = ("fusion", tuple(round(c, 5) for c in caja))
    if clave in _cache:
        return _cache[clave]
    if "overture" not in _cache:
        _cache["overture"] = json.load(gzip.open(OVERTURE))["edificios"]
    plano = Plano()
    x0, y0, x1, y1 = caja
    r = []
    for e in _cache["overture"]:
        pts = e["a"]
        cx = sum(p[0] for p in pts) / len(pts)
        cy = sum(p[1] for p in pts) / len(pts)
        if not (x0 <= cx <= x1 and y0 <= cy <= y1):
            continue
        anillo = _limpiar([plano.xy(lon, lat) for lon, lat in pts])
        if len(anillo) < 3:
            continue
        r.append({
            "id": e["id"],
            "fuente": "fusion",
            "origen": (e["f"] or ["?"])[0],
            "anillo": anillo,
            "area": area(anillo),
            "altura": e["h"],
            "niveles": e["n"],
            "tipo": e["c"],
            "nombre": e.get("nom"),
        })
    _cache[clave] = r
    return r


def huellas(fuente: str, caja) -> list[dict]:
    return osm(caja) if fuente == "osm" else fusion(caja)
