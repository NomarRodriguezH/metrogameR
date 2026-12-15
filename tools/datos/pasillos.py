#!/usr/bin/env python3
"""Fase 01 · Pasillos de correspondencia de la rebanada desde la red peatonal de OSM (H-24).

Construye el grafo peatonal (highway=footway, steps, corridor, path, pedestrian, elevator) en un
radio de las estaciones y calcula el camino más corto entre los andenes de cada par de líneas.

Resultado: datos/pasillos.csv. Si el grafo no conecta o el resultado no es plausible, queda el
provisional de H-24, marcado como tal.

Uso: python3 -I tools/datos/pasillos.py ruta/MexicoCity.osm.pbf
"""
from __future__ import annotations

import heapq
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import osmium  # noqa: E402

from geo import Plano, escribir_csv, leer_csv  # noqa: E402

RADIO_M = 700.0
PEATONAL = {"footway", "steps", "corridor", "path", "pedestrian", "elevator", "living_street"}
# Pares de la rebanada: (estación, id origen, id destino, provisional_m, nota del provisional)
PARES = [
    ("Pantitlán", "LA-01", "L9-01", 316.7, "separación máxima entre puntos de Pantitlán en correspondencias.csv (H-24)"),
    ("Jamaica", "L4-02", "L9-06", 211.3, "separación máxima entre puntos de Jamaica en correspondencias.csv"),
]
DESNIVEL_POR_ESCALON_M = 0.17
# Datos aportados por el dueño (testimonio), que mandan sobre OSM y el provisional.
VELOCIDAD_CAMINATA_MS = 1.25  # paso normal con escaleras y escaleras eléctricas
DATOS_DUENO = {
    ("LA-01", "L9-01"): (5 * 60 * VELOCIDAD_CAMINATA_MS,
                         "dueño (testimonio, 2026-12-15): unos 5 minutos caminando; convertido a 1.25 m/s"),
}


class Grafo(osmium.SimpleHandler):
    def __init__(self, plano: Plano, centros: list[tuple[float, float]]) -> None:
        super().__init__()
        self.plano = plano
        self.centros = centros
        self.nodos: dict[int, tuple[float, float]] = {}
        self.aristas: dict[int, list[tuple[int, float, bool]]] = {}

    def cerca(self, x: float, y: float) -> bool:
        return any(math.hypot(x - cx, y - cy) < RADIO_M for cx, cy in self.centros)

    def way(self, w) -> None:
        t = dict(w.tags)
        if t.get("highway") not in PEATONAL:
            return
        try:
            ref = [(n.ref, self.plano.xy(n.location.lon, n.location.lat)) for n in w.nodes]
        except osmium.InvalidLocationError:
            return
        if not any(self.cerca(x, y) for _, (x, y) in ref):
            return
        escalera = t.get("highway") == "steps"
        for (a, pa), (b, pb) in zip(ref, ref[1:]):
            self.nodos[a], self.nodos[b] = pa, pb
            d = math.hypot(pb[0] - pa[0], pb[1] - pa[1])
            self.aristas.setdefault(a, []).append((b, d, escalera))
            self.aristas.setdefault(b, []).append((a, d, escalera))


def mas_cercano(nodos: dict[int, tuple[float, float]], x: float, y: float) -> tuple[int, float]:
    mejor = min(nodos.items(), key=lambda kv: math.hypot(kv[1][0] - x, kv[1][1] - y))
    return mejor[0], math.hypot(mejor[1][0] - x, mejor[1][1] - y)


def dijkstra(g: Grafo, a: int, b: int) -> tuple[float, float] | None:
    dist = {a: 0.0}
    esc = {a: 0.0}
    cola = [(0.0, a)]
    while cola:
        d, u = heapq.heappop(cola)
        if u == b:
            return d, esc[u]
        if d > dist.get(u, math.inf):
            continue
        for v, w, es in g.aristas.get(u, []):
            nd = d + w
            if nd < dist.get(v, math.inf):
                dist[v] = nd
                esc[v] = esc[u] + (w if es else 0.0)
                heapq.heappush(cola, (nd, v))
    return None


def main() -> None:
    plano = Plano()
    est = {e["id"]: e for e in leer_csv("estaciones.csv")}
    centros = [(float(est[o]["x_m"]), float(est[o]["y_m"])) for _, o, _, _, _ in PARES]
    g = Grafo(plano, centros)
    g.apply_file(sys.argv[1], locations=True)
    filas = []
    for nombre, o, d, provisional, nota in PARES:
        xo, yo = float(est[o]["x_m"]), float(est[o]["y_m"])
        xd, yd = float(est[d]["x_m"]), float(est[d]["y_m"])
        directa = math.hypot(xd - xo, yd - yo)
        fila = {"estacion": nombre, "desde_id": o, "hasta_id": d, "distancia_directa_m": f"{directa:.1f}"}
        resultado = None
        if g.nodos:
            na, da = mas_cercano(g.nodos, xo, yo)
            nb, db = mas_cercano(g.nodos, xd, yd)
            r = dijkstra(g, na, nb) if da < 120 and db < 120 else None
            if r:
                largo = r[0] + da + db
                # Plausible: no menos que la distancia directa ni más de 6 veces.
                distinto_nivel = est[o]["tipo_estacion"] != est[d]["tipo_estacion"]
                # Entre niveles distintos el camino debe tener escaleras; si no, es red de calle.
                if directa * 0.9 <= largo <= max(6 * directa, 600) and (r[1] > 0 or not distinto_nivel):
                    resultado = (largo, r[1], da, db)
                else:
                    nota = nota + f"; OSM dio {largo:.0f} m con {r[1]:.0f} m de escaleras entre niveles distintos (red de calle, no el pasillo interior)"
        if (o, d) in DATOS_DUENO:
            largo, fuente = DATOS_DUENO[(o, d)]
            fila.update({"longitud_recorrido_m": f"{largo:.0f}", "tramo_escaleras_m": "",
                         "fuente": fuente, "confianza": "media",
                         "notas": "OSM no modela el pasillo interior; los andenes están a 30–40 m en planta, así que el recorrido incluye el desnivel subterráneo → elevado"})
        elif resultado:
            largo, en_escalera, da, db = resultado
            fila.update({"longitud_recorrido_m": f"{largo:.0f}", "tramo_escaleras_m": f"{en_escalera:.0f}",
                         "fuente": "OSM: camino más corto en la red peatonal (BBBike MexicoCity, ODbL)",
                         "confianza": "baja" if (da > 40 or db > 40) else "media",
                         "notas": f"punto de andén → red peatonal: {da:.0f} m y {db:.0f} m"})
        else:
            fila.update({"longitud_recorrido_m": f"{provisional:.0f}", "tramo_escaleras_m": "",
                         "fuente": "provisional", "confianza": "baja",
                         "notas": f"PROVISIONAL: {nota}; la red peatonal de OSM no conecta los andenes"})
        filas.append(fila)
        print(fila)
    escribir_csv("pasillos.csv", filas, ["estacion", "desde_id", "hasta_id", "distancia_directa_m", "longitud_recorrido_m",
                                         "tramo_escaleras_m", "fuente", "confianza", "notas"])


if __name__ == "__main__":
    main()
