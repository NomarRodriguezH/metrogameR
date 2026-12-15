"""Geometría compartida de las herramientas de datos: plano local, cadenamiento y proyección.

El plano local es el de la base (datos/README.md): origen en Zócalo/Tenochtitlan (L2-13),
x = R·cos(lat0)·Δlon, y = R·Δlat, en metros.
"""
from __future__ import annotations

import csv
import json
import math
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DATOS = RAIZ / "datos"
R_TIERRA = 6_371_008.8


def leer_csv(nombre: str) -> list[dict]:
    with open(DATOS / nombre, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def escribir_csv(nombre: str, filas: list[dict], campos: list[str]) -> None:
    with open(DATOS / nombre, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=campos)
        w.writeheader()
        w.writerows(filas)


def origen() -> tuple[float, float]:
    z = next(e for e in leer_csv("estaciones.csv") if e["id"] == "L2-13")
    return float(z["lat"]), float(z["lon"])


class Plano:
    def __init__(self) -> None:
        self.lat0, self.lon0 = origen()
        self.kx = R_TIERRA * math.cos(math.radians(self.lat0)) * math.pi / 180
        self.ky = R_TIERRA * math.pi / 180

    def xy(self, lon: float, lat: float) -> tuple[float, float]:
        return ((lon - self.lon0) * self.kx, (lat - self.lat0) * self.ky)


def trazas_sgirpc(plano: Plano) -> dict[str, list[tuple[float, float]]]:
    with open(DATOS / "crudos" / "sgirpc_metro_lineas.geojson", encoding="utf-8") as f:
        geo = json.load(f)
    return {str(ft["properties"]["linea"]): [plano.xy(c[0], c[1]) for c in ft["geometry"]["coordinates"]]
            for ft in geo["features"]}


class Polilinea:
    """Polilínea con cadenamiento y proyección de puntos."""

    def __init__(self, puntos: list[tuple[float, float]]) -> None:
        self.p = puntos
        self.acum = [0.0]
        for (x0, y0), (x1, y1) in zip(puntos, puntos[1:]):
            self.acum.append(self.acum[-1] + math.hypot(x1 - x0, y1 - y0))
        xs = [q[0] for q in puntos]
        ys = [q[1] for q in puntos]
        self.caja = (min(xs), min(ys), max(xs), max(ys))

    @property
    def longitud(self) -> float:
        return self.acum[-1]

    def proyectar(self, x: float, y: float) -> tuple[float, float, tuple[float, float]]:
        """Devuelve (s, distancia, dirección unitaria del tramo) del punto más cercano."""
        mejor = (float("inf"), 0.0, (1.0, 0.0))
        for i, ((ax, ay), (bx, by)) in enumerate(zip(self.p, self.p[1:])):
            dx, dy = bx - ax, by - ay
            l2 = dx * dx + dy * dy or 1e-9
            t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / l2))
            px, py = ax + t * dx, ay + t * dy
            d = math.hypot(px - x, py - y)
            if d < mejor[0]:
                l = math.sqrt(l2)
                mejor = (d, self.acum[i] + t * l, (dx / l, dy / l))
        return mejor[1], mejor[0], mejor[2]

    def cerca_de_caja(self, x: float, y: float, margen: float) -> bool:
        x0, y0, x1, y1 = self.caja
        return x0 - margen <= x <= x1 + margen and y0 - margen <= y <= y1 + margen
