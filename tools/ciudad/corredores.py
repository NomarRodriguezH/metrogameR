"""Fase 11 · Corredores con vista de la rebanada y sus cajas geográficas.

Un corredor es una lista de estaciones (más prolongaciones hasta el portal) y un radio: la capa
cercana usa RadioCorredorCiudadCercanaMetros y la media RadioCorredorCiudadMediaMetros
(vista-ciudad §6.1). Las cajas se usan para descargar y recortar fuentes.
"""
from __future__ import annotations

import csv
import math
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DATOS = RAIZ / "datos"

RADIO_CERCANA = 300.0   # m · Config.RadioCorredorCiudadCercanaMetros
RADIO_MEDIA = 1500.0    # m · Config.RadioCorredorCiudadMediaMetros
AREA_GIGANTE = 3000.0   # m² · Config.AreaHuellaGiganteM2
ALTURA_NIVEL = 3.0      # m · Config.AlturaNivelMetros
TRIANGULOS_MAX = 20000  # Config.TriangulosMaxMalla (H-35)
EXAGERACION = 1.3       # Config.FactorExageracionAlturaEdificios
BLOQUE = 500.0          # m · bloques de comparación sobre el corredor

# Estaciones de cada corredor (vista de la rebanada) y prolongación al portal en metros, en la
# dirección de la última estación.
CORREDORES = {
    "LA": {"estaciones": ["LA-01", "LA-02", "LA-03"], "prolongacion": 1200.0, "nombre": "Línea A Pantitlán – portal"},
    "L9": {"estaciones": ["L9-01"], "prolongacion": 1200.0, "nombre": "Línea 9 Pantitlán – portal", "rumbo_de": "L9-02"},
    "JAM": {"estaciones": ["L9-06", "L4-02"], "prolongacion": 0.0, "nombre": "Jamaica (L9 y L4)"},
    "LB": {"estaciones": ["LB-17", "LB-18", "LB-19"], "prolongacion": 0.0, "nombre": "Línea B Múzquiz – Olímpica"},
}


def estaciones() -> dict[str, tuple[float, float]]:
    r = {}
    for e in csv.DictReader(open(DATOS / "estaciones.csv", encoding="utf-8")):
        r[e["id"]] = (float(e["lat"]), float(e["lon"]))
    return r


def puntos(corredor: str) -> list[tuple[float, float]]:
    """Puntos (lat, lon) del eje del corredor, con la prolongación al portal."""
    est = estaciones()
    c = CORREDORES[corredor]
    pts = [est[i] for i in c["estaciones"]]
    if c["prolongacion"] > 0:
        if len(pts) > 1:
            a, b = pts[-2], pts[-1]
        else:
            # a → b apunta de la estación de rumbo a la del corredor; con signo −1, hacia el rumbo.
            a, b = est[c["rumbo_de"]], pts[-1]
        # Con una sola estación, hacia la estación de rumbo (el portal queda de ese lado).
        signo = 1 if len(pts) > 1 else -1
        dlat, dlon = (b[0] - a[0]) * signo, (b[1] - a[1]) * signo
        largo = math.hypot(dlat * 111_000, dlon * 111_000 * math.cos(math.radians(b[0])))
        k = c["prolongacion"] / max(largo, 1)
        pts.append((b[0] + dlat * k, b[1] + dlon * k))
    return pts


def caja(corredor: str, radio: float = RADIO_MEDIA) -> tuple[float, float, float, float]:
    """(lon_min, lat_min, lon_max, lat_max) del corredor más el radio."""
    pts = puntos(corredor)
    lat0 = sum(p[0] for p in pts) / len(pts)
    dlat = radio / 111_000
    dlon = radio / (111_000 * math.cos(math.radians(lat0)))
    return (min(p[1] for p in pts) - dlon, min(p[0] for p in pts) - dlat,
            max(p[1] for p in pts) + dlon, max(p[0] for p in pts) + dlat)


_ejes = None


def dueno(x: float, y: float) -> str:
    """Corredor dueño de un punto del plano local: el de eje (estaciones y prolongación) más cercano.
    Evita que la zona de Pantitlán salga dos veces (LA y L9)."""
    global _ejes
    if _ejes is None:
        sys_path_geo()
        from geo import Plano, Polilinea

        plano = Plano()
        _ejes = {k: Polilinea([plano.xy(lon, lat) for lat, lon in puntos(k)]) for k in CORREDORES}
    return min(_ejes, key=lambda k: (_ejes[k].proyectar(x, y)[1], k))


def sys_path_geo():
    import sys

    ruta = str(RAIZ / "tools" / "datos")
    if ruta not in sys.path:
        sys.path.insert(0, ruta)
