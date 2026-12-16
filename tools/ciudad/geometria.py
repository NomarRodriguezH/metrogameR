"""Fase 11 · Geometría low poly de la ciudad, en coordenadas del mundo del juego (studs, Y arriba).

Pura (sin Blender): listas de vértices, UV y triángulos por bloque y material. Cada malla se
parte al llegar a TriangulosMaxMalla (H-35). La UV de las fachadas repite el atlas de ventanas
por nivel (u = metros de perímetro / 3, v = metros de altura / 3).
"""
from __future__ import annotations

import math

import corredores as C

MPS = 0.28


class Malla:
    def __init__(self):
        self.v: list[tuple[float, float, float]] = []
        self.uv: list[tuple[float, float]] = []
        self.t: list[tuple[int, int, int]] = []

    def vertice(self, p, uv=(0.0, 0.0)) -> int:
        self.v.append((round(p[0], 3), round(p[1], 3), round(p[2], 3)))
        self.uv.append((round(uv[0], 4), round(uv[1], 4)))
        return len(self.v) - 1

    def tri(self, a, b, c):
        self.t.append((a, b, c))


class Acumulador:
    """Mallas por (bloque, material), partidas a TRIANGULOS_MAX."""

    def __init__(self):
        self.mallas: dict[tuple[str, str], list[Malla]] = {}

    def malla(self, bloque: str, material: str, triangulos: int) -> Malla:
        lista = self.mallas.setdefault((bloque, material), [Malla()])
        if len(lista[-1].t) + triangulos > C.TRIANGULOS_MAX:
            lista.append(Malla())
        return lista[-1]


def _area2(pts) -> float:
    s = 0.0
    for (x0, z0), (x1, z1) in zip(pts, pts[1:] + pts[:1]):
        s += x0 * z1 - x1 * z0
    return s


def triangular(pts) -> list[tuple[int, int, int]]:
    """Recorte de orejas para un polígono simple (sin agujeros)."""
    n = len(pts)
    if n < 3:
        return []
    idx = list(range(n))
    if _area2(pts) < 0:
        idx.reverse()

    def convexo(a, b, c):
        (ax, az), (bx, bz), (cx, cz) = pts[a], pts[b], pts[c]
        return (bx - ax) * (cz - az) - (bz - az) * (cx - ax) > 1e-9

    def dentro(p, a, b, c):
        (px, pz), (ax, az), (bx, bz), (cx, cz) = pts[p], pts[a], pts[b], pts[c]
        d1 = (px - bx) * (az - bz) - (ax - bx) * (pz - bz)
        d2 = (px - cx) * (bz - cz) - (bx - cx) * (pz - cz)
        d3 = (px - ax) * (cz - az) - (cx - ax) * (pz - az)
        return not ((d1 < 0 or d2 < 0 or d3 < 0) and (d1 > 0 or d2 > 0 or d3 > 0))

    tris = []
    guardia = 0
    while len(idx) > 3 and guardia < 10 * n:
        guardia += 1
        for k in range(len(idx)):
            a, b, c = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]
            if convexo(a, b, c) and not any(dentro(p, a, b, c) for p in idx if p not in (a, b, c)):
                tris.append((a, b, c))
                idx.pop(k)
                break
        else:
            break
    if len(idx) == 3:
        tris.append((idx[0], idx[1], idx[2]))
    elif len(idx) > 3:  # polígono degenerado: abanico
        for k in range(1, len(idx) - 1):
            tris.append((idx[0], idx[k], idx[k + 1]))
    return tris


def extrusion(m: Malla, pts, y0: float, y1: float, techo: Malla | None = None):
    """Prisma de planta `pts` [(X, Z)…] de y0 a y1 (studs): muros en m, techo en `techo` (o m)."""
    if _area2(pts) > 0:  # en el mundo (Z hacia el sur) el antihorario del plano se invierte
        pts = pts[::-1]
    per = 0.0
    alto_m = (y1 - y0) * MPS
    n = len(pts)
    for i in range(n):
        (x0, z0), (x1, z1) = pts[i], pts[(i + 1) % n]
        largo_m = math.hypot(x1 - x0, z1 - z0) * MPS
        u0, u1 = per / 3, (per + largo_m) / 3
        a = m.vertice((x0, y0, z0), (u0, 0))
        b = m.vertice((x1, y0, z1), (u1, 0))
        c = m.vertice((x1, y1, z1), (u1, alto_m / 3))
        d = m.vertice((x0, y1, z0), (u0, alto_m / 3))
        m.tri(a, b, c)
        m.tri(a, c, d)
        per += largo_m
    t = techo or m
    base = len(t.v)
    for x, z in pts:
        t.vertice((x, y1, z), (x * MPS / 3, z * MPS / 3))
    for a, b, c in triangular(pts):
        t.tri(base + c, base + b, base + a)


def caja(m: Malla, centro, tam, rumbo: float = 0.0):
    """Caja de tamaño (sx, sy, sz) con la base en centro (X, Y, Z), girada `rumbo` en Y."""
    cx, cy, cz = centro
    sx, sy, sz = tam
    c, s = math.cos(rumbo), math.sin(rumbo)
    pts = []
    for dx, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x, z = dx * sx / 2, dz * sz / 2
        pts.append((cx + x * c - z * s, cz + x * s + z * c))
    extrusion(m, pts, cy, cy + sy)


def cilindro(m: Malla, centro, radio: float, alto: float, lados: int = 8):
    cx, cy, cz = centro
    pts = [(cx + radio * math.cos(2 * math.pi * k / lados), cz + radio * math.sin(2 * math.pi * k / lados)) for k in range(lados)]
    extrusion(m, pts, cy, cy + alto)


def copa(m: Malla, centro, radio: float, alto: float):
    """Copa de árbol: octaedro estirado (8 triángulos)."""
    cx, cy, cz = centro
    arriba = m.vertice((cx, cy + alto, cz))
    abajo = m.vertice((cx, cy, cz))
    medio = cy + alto * 0.45
    anillo = [m.vertice((cx + radio * math.cos(a), medio, cz + radio * math.sin(a))) for a in (0, math.pi / 2, math.pi, 3 * math.pi / 2)]
    for k in range(4):
        a, b = anillo[k], anillo[(k + 1) % 4]
        m.tri(arriba, b, a)
        m.tri(abajo, a, b)


def cinta(m: Malla, linea, ancho: float, y: float, alto: float = 0.0):
    """Cinta (calle, banqueta, camellón) de `ancho` studs sobre una polilínea [(X, Z)…]."""
    for (x0, z0), (x1, z1) in zip(linea, linea[1:]):
        dx, dz = x1 - x0, z1 - z0
        largo = math.hypot(dx, dz)
        if largo < 1e-6:
            continue
        nx, nz = -dz / largo * ancho / 2, dx / largo * ancho / 2
        pts = [(x0 + nx, z0 + nz), (x1 + nx, z1 + nz), (x1 - nx, z1 - nz), (x0 - nx, z0 - nz)]
        if alto > 0:
            extrusion(m, pts, y, y + alto)
        else:
            base = len(m.v)
            for x, z in pts:
                m.vertice((x, y, z), (x * MPS / 4, z * MPS / 4))
            m.tri(base, base + 2, base + 1)
            m.tri(base, base + 3, base + 2)


def desplazar(linea, d: float):
    """Polilínea paralela a `d` studs (positivo a la izquierda del avance)."""
    r = []
    for i, (x, z) in enumerate(linea):
        a = linea[max(i - 1, 0)]
        b = linea[min(i + 1, len(linea) - 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        largo = math.hypot(dx, dz) or 1.0
        r.append((x - dz / largo * d, z + dx / largo * d))
    return r


def muestrear(linea, paso: float):
    """Puntos y rumbo cada `paso` studs sobre la polilínea."""
    r = []
    resto = 0.0
    for (x0, z0), (x1, z1) in zip(linea, linea[1:]):
        dx, dz = x1 - x0, z1 - z0
        largo = math.hypot(dx, dz)
        t = resto
        while t < largo:
            k = t / largo
            r.append((x0 + dx * k, z0 + dz * k, math.atan2(dz, dx)))
            t += paso
        resto = t - largo
    return r
