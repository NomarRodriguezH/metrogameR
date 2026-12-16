"""Fase 11 · Alturas, tipos y colores de edificios (H-13; vista-ciudad §2).

Casi ninguna fuente trae altura en el oriente de la ciudad (Overture: 50 de 100 325 con altura y
908 con niveles). Regla, en orden:
1. altura etiquetada;
2. niveles × AlturaNivelMetros;
3. reparto determinista por zona y tamaño de huella (hash del id): vivienda de 1 a 4 niveles,
   bodegas y comercio grande de 1 a 2 niveles altos.
La exageración de altura (FactorExageracionAlturaEdificios) solo se aplica en la capa media.
"""
from __future__ import annotations

import hashlib

import corredores as C

# Reparto de niveles por zona para huellas de vivienda (< 400 m²): (niveles, peso).
NIVELES_ZONA = {
    "LA": [(1, 0.15), (2, 0.45), (3, 0.30), (4, 0.10)],
    "L9": [(1, 0.10), (2, 0.40), (3, 0.35), (4, 0.15)],
    "JAM": [(2, 0.25), (3, 0.40), (4, 0.25), (5, 0.10)],
    "LB": [(1, 0.20), (2, 0.50), (3, 0.25), (4, 0.05)],
}

# Paletas de fachada por zona (vista-ciudad §2): colores populares del oriente y del norte.
PALETAS = {
    "LA": ["d9c7a3", "c97b5a", "e8dcc2", "8fa3a6", "d6a24e", "b5594a", "e3e0d8", "a9b98a"],
    "L9": ["d4c19c", "b8644c", "e6e1d3", "7f98a3", "cfa34f", "9f4f45", "dedad0", "9fb380"],
    "JAM": ["cdb48f", "a85f4a", "ddd6c6", "6f8a96", "c49548", "8e4c44", "d8d3c8", "90a575"],
    "LB": ["dbc9a5", "c3805e", "ebe4d2", "93a8aa", "d9ab5a", "b4634f", "e6e2d9", "afbe8f"],
}


def azar(*claves) -> float:
    h = hashlib.sha256("|".join(str(c) for c in claves).encode()).digest()
    return int.from_bytes(h[:8], "big") / 2**64


def _elegir(r: float, pesos) -> int:
    total = sum(p for _, p in pesos)
    acum = 0.0
    for v, p in pesos:
        acum += p / total
        if r <= acum:
            return v
    return pesos[-1][0]


def altura(e: dict, zona: str) -> tuple[float, str]:
    """(altura en m, cómo se obtuvo: «etiqueta», «niveles» o «regla»)."""
    if e.get("altura"):
        return float(e["altura"]), "etiqueta"
    if e.get("niveles"):
        return float(e["niveles"]) * C.ALTURA_NIVEL, "niveles"
    a = e["area"]
    r = azar(e["id"], "niveles")
    if a >= 1500:
        n = _elegir(r, [(1, 0.6), (2, 0.4)])
        return n * 4.5, "regla"  # bodega o comercio grande: plantas altas
    if a >= 400:
        n = _elegir(r, [(2, 0.35), (3, 0.40), (4, 0.25)])
        return n * C.ALTURA_NIVEL, "regla"
    return _elegir(r, NIVELES_ZONA.get(zona, NIVELES_ZONA["LA"])) * C.ALTURA_NIVEL, "regla"


def color(e: dict, zona: str) -> str:
    paleta = PALETAS.get(zona, PALETAS["LA"])
    return paleta[int(azar(e["id"], "color") * len(paleta)) % len(paleta)]


def triangulos_extrusion(e: dict) -> int:
    """Triángulos de una extrusión simple: muros (2 por arista) y techo (n − 2)."""
    n = len(e["anillo"])
    return 2 * n + max(n - 2, 1)
