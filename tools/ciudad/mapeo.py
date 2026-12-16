"""Fase 11 · Hipótesis A en Python: del plano local (m reales) al mundo del juego (studs).

Reproduce MapeoCiudad.luau (H-13) para que las mallas salgan ya en coordenadas del mundo:
- la traza de referencia del juego es la de SGIRPC comprimida uniformemente por F (Traza.luau,
  sin el suavizado, que mueve la traza unos metros);
- capa cercana (|l| ≤ RADIO_CERCANA): posición (s/F sobre la traza, l real); el frente (lo que
  va a lo largo de la vía) se escala por F^−ExponenteFrenteCercano;
- capa media: lateral comprimida a partir del borde de la cercana (r + (|l| − r)/F), forma
  escalada por 1/F y altura × FactorExageracionAlturaEdificios;
- despeje de vías (12 m más el radio del edificio) y raleo de la cercana por prioridad.
Mundo: X = x/F/mps (+ lateral), Y = altura/mps, Z = −y/F/mps (+ lateral), como Traza.posicion.
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano, Polilinea, trazas_sgirpc  # noqa: E402

import corredores as C  # noqa: E402

F = 2.0  # Config.EscalaCandidataActiva (decisión del dueño, Fase 03)
MPS = 0.28  # Config.MetrosPorStud
EXPONENTE_FRENTE = 0.5  # Config.ExponenteFrenteCercano
LIBRE_VIA_M = 12.0

# Vía de referencia de cada corredor (traza SGIRPC).
# JAM va sobre la Línea 4 desde la Fase 13: la escena de Jamaica se arma sobre el viaducto de la
# L4 (Escena13) y con la hipótesis A las calles se alinean con la vía de referencia.
REFERENCIA = {"LA": "A", "L9": "9", "JAM": "4", "LB": "B"}


class Mapeo:
    def __init__(self, corredor: str):
        self.plano = Plano()
        trazas = trazas_sgirpc(self.plano)
        self.trazas = trazas
        self.ref = REFERENCIA[corredor]
        self.eje = Polilinea(trazas[self.ref])
        self.frente = F ** -EXPONENTE_FRENTE

    # Cadenamiento y lateral (+ a la derecha) de un punto del plano.
    def sl(self, x: float, y: float) -> tuple[float, float, tuple[float, float]]:
        s, d, (dx, dy) = self.eje.proyectar(x, y)
        px, py = self.punto(s)
        # Lado: producto cruz de la tangente con el vector al punto (derecha = negativo).
        lado = -1.0 if dx * (y - py) - dy * (x - px) > 0 else 1.0
        return s, d * lado, (dx, dy)

    def punto(self, s: float) -> tuple[float, float]:
        e = self.eje
        s = max(0.0, min(s, e.longitud))
        for i in range(len(e.acum) - 1):
            if e.acum[i + 1] >= s:
                (ax, ay), (bx, by) = e.p[i], e.p[i + 1]
                l = (e.acum[i + 1] - e.acum[i]) or 1e-9
                t = (s - e.acum[i]) / l
                return ax + t * (bx - ax), ay + t * (by - ay)
        return e.p[-1]

    @staticmethod
    def lateral_juego(l: float) -> float:
        a = abs(l)
        if a <= C.RADIO_CERCANA:
            return l
        return math.copysign(C.RADIO_CERCANA + (a - C.RADIO_CERCANA) / F, l)

    def mundo_centro(self, s: float, l: float, tangente) -> tuple[float, float]:
        """(X, Z) del mundo en studs del punto (s, l) en hipótesis A."""
        px, py = self.punto(s)
        dx, dy = tangente
        lj = self.lateral_juego(l)
        return (px / F + lj * dy) / MPS, (-py / F + lj * dx) / MPS

    def edificio(self, anillo, cercana: bool):
        """Anillo del plano → (anillo del mundo [(X, Z)…] en studs, s, l)."""
        cx = sum(p[0] for p in anillo) / len(anillo)
        cy = sum(p[1] for p in anillo) / len(anillo)
        s, l, (dx, dy) = self.sl(cx, cy)
        X0, Z0 = self.mundo_centro(s, l, (dx, dy))
        fu = self.frente if cercana else 1 / F
        fw = 1.0 if cercana else 1 / F
        res = []
        for x, y in anillo:
            ox, oy = x - cx, y - cy
            u = (ox * dx + oy * dy) * fu  # a lo largo de la vía
            w = (ox * dy - oy * dx) * fw  # a la derecha
            # u sobre la tangente del mundo (dx, −dy), w sobre la derecha (dy, dx).
            res.append((X0 + (u * dx + w * dy) / MPS, Z0 + (-u * dy + w * dx) / MPS))
        return res, s, l

    def vias_mundo(self, lineas: list[str]) -> list[tuple[float, float]]:
        """Puntos (X, Z) de las vías de las líneas dadas cada 8 m (para el despeje)."""
        pts = []
        for ln in lineas:
            if ln not in self.trazas:
                continue
            eje = Polilinea(self.trazas[ln])
            s = 0.0
            while s <= eje.longitud:
                # Punto del eje y su tangente con la misma compresión que la referencia.
                q = _punto(eje, s)
                pts.append((q[0] / F / MPS, -q[1] / F / MPS))
                s += 8.0
        return pts


def _punto(e: Polilinea, s: float):
    for i in range(len(e.acum) - 1):
        if e.acum[i + 1] >= s:
            (ax, ay), (bx, by) = e.p[i], e.p[i + 1]
            l = (e.acum[i + 1] - e.acum[i]) or 1e-9
            t = (s - e.acum[i]) / l
            return ax + t * (bx - ax), ay + t * (by - ay)
    return e.p[-1]


class Rejilla:
    def __init__(self, celda: float):
        self.celda = celda
        self.c: dict[tuple[int, int], list] = {}

    def agregar(self, x0, z0, x1, z1, obj):
        for i in range(int(math.floor(x0 / self.celda)), int(math.floor(x1 / self.celda)) + 1):
            for j in range(int(math.floor(z0 / self.celda)), int(math.floor(z1 / self.celda)) + 1):
                self.c.setdefault((i, j), []).append(obj)

    def cerca(self, x0, z0, x1, z1):
        vistos = set()
        for i in range(int(math.floor(x0 / self.celda)), int(math.floor(x1 / self.celda)) + 1):
            for j in range(int(math.floor(z0 / self.celda)), int(math.floor(z1 / self.celda)) + 1):
                for o in self.c.get((i, j), ()):
                    if id(o) not in vistos:
                        vistos.add(id(o))
                        yield o


def despejar(edificios: list[dict], vias: list[tuple[float, float]]) -> list[dict]:
    """Quita los que caen sobre una vía (LIBRE_VIA_M más su radio)."""
    rej = Rejilla(64.0)
    for p in vias:
        rej.agregar(p[0], p[1], p[0], p[1], p)
    libre = LIBRE_VIA_M / MPS
    quedan = []
    for e in edificios:
        xs = [p[0] for p in e["mundo"]]
        zs = [p[1] for p in e["mundo"]]
        cx, cz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
        r = libre + math.hypot(max(xs) - min(xs), max(zs) - min(zs)) / 2
        choca = any(math.hypot(q[0] - cx, q[1] - cz) < r for q in rej.cerca(cx - r, cz - r, cx + r, cz + r))
        if not choca:
            quedan.append(e)
    return quedan


def ralear(edificios: list[dict]) -> list[dict]:
    """Raleo de la capa cercana (H-13): por prioridad y altura; fuera lo que se traslapa."""
    from shapely import affinity
    from shapely.geometry import Polygon

    orden = sorted(range(len(edificios)), key=lambda i: (-edificios[i]["prio"], -edificios[i]["altura"], edificios[i]["id"]))
    rej = Rejilla(40.0)
    aceptados = []
    for i in orden:
        e = edificios[i]
        xs = [p[0] for p in e["mundo"]]
        zs = [p[1] for p in e["mundo"]]
        cx, cz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
        mx, mz = (max(xs) - min(xs)) / 2 * 0.92, (max(zs) - min(zs)) / 2 * 0.92
        caja = (cx - mx, cz - mz, cx + mx, cz + mz)
        # Polígono real reducido al 92 % (no su caja alineada a los ejes: con manzanas en diagonal
        # a la vía, la caja daba traslapes que no existen y vaciaba la colonia).
        poli = affinity.scale(Polygon(e["mundo"]), 0.92, 0.92) if e["capa"] == "cercana" else None
        choca = poli is not None and any(
            caja[0] < o[0][2] and caja[2] > o[0][0] and caja[1] < o[0][3] and caja[3] > o[0][1]
            and poli.intersection(o[1]).area > 0.05 * min(poli.area, o[1].area)
            for o in rej.cerca(*caja)
        )
        if not choca:
            aceptados.append(e)
            if poli is not None:
                rej.agregar(*caja, (caja, poli))
    aceptados.sort(key=lambda e: e["id"])
    return aceptados
