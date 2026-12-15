#!/usr/bin/env python3
"""Fase 01 · Vialidades de los corredores y referencias visuales de la rebanada.

1. Vialidades (vista-ciudad §4.1): vías highway primary, secondary, tertiary, trunk y sus
   _link dentro de RADIO_VIALIDADES_M de los tramos visibles de la rebanada, con carriles,
   sentido, velocidad y nombre, más los semáforos. Si falta lanes, se infiere por tipo de vía y
   queda marcado. Sale en datos/vialidades/<corredor>.geojson.
2. Referencias visuales (vista-ciudad §5): busca por nombre en OSM cada referencia de la lista,
   toma su posición y altura (height, building:levels × 3 m o un valor por tipo) y calcula la
   línea de visión desde el punto de vista de la rebanada más cercano contra los edificios de
   OSM. El relieve todavía no entra (DEM en la Fase 11), así que el valle se toma plano.
   Sale en datos/referencias_visuales.csv.

Uso: python3 -I tools/datos/corredores.py ruta/MexicoCity.osm.pbf
"""
from __future__ import annotations

import collections
import json
import math
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import osmium  # noqa: E402

from geo import DATOS, Plano, Polilinea, escribir_csv, leer_csv, trazas_sgirpc  # noqa: E402

RADIO_VIALIDADES_M = 600.0
TIPOS_VIA = {"motorway", "trunk", "primary", "secondary", "tertiary", "motorway_link", "trunk_link", "primary_link", "secondary_link"}
CARRILES_POR_TIPO = {"motorway": 3, "trunk": 3, "primary": 3, "secondary": 2, "tertiary": 2}
VELOCIDAD_POR_TIPO = {"motorway": 80, "trunk": 70, "primary": 50, "secondary": 40, "tertiary": 30}
ALTURA_NIVEL_M = 3.0
ALTURA_DEFECTO_M = 6.0
CELDA_M = 50.0

# Corredores visibles de la rebanada: (nombre, línea, desde_m, hasta_m) sobre la traza SGIRPC.
CORREDORES = [
    ("linea-a", "A", 1000.0, 4600.0),  # desde la salida del túnel hasta pasar Tepalcates (portal)
    ("linea-9", "9", 0.0, 1800.0),  # Pantitlán L9 elevado hasta pasar Puebla (portal)
    ("jamaica", "4", 400.0, 1400.0),  # Jamaica L4 elevada
    ("linea-b-ecatepec", "B", 15800.0, 19300.0),  # Múzquiz–Olímpica
]
# Referencias (vista-ciudad §5): id, patrón de nombre, punto de vista (id de estación), altura de ojo sobre la calle.
REFERENCIAS = [
    ("palacio-deportes", r"^Palacio de los Deportes$", "L9-01", 9 + 1.1 + 1.7),
    ("ciudad-deportiva", r"^Ciudad Deportiva", "L9-01", 9 + 1.1 + 1.7),
    ("velodromo", r"^Vel[oó]dromo Ol[ií]mpico", "L9-01", 9 + 1.1 + 1.7),
    ("autodromo", r"^Aut[oó]dromo Hermanos Rodr[ií]guez", "L9-01", 9 + 1.1 + 1.7),
    ("estadio-gnp", r"^(Estadio GNP|Foro Sol)", "L9-01", 9 + 1.1 + 1.7),
    ("cetram-pantitlan", r"^CETRAM Pantitl[aá]n", "L9-01", 9 + 1.1 + 1.7),
    ("deportivo-leandro-valle", r"^Deportivo Leandro Valle", "LA-02", 1.1 + 1.7),
    ("mercado-jamaica", r"^Mercado (de )?Jamaica", "L4-02", 9 + 1.1 + 1.7),
    ("torre-latinoamericana", r"^Torre Latinoamericana", "L4-02", 9 + 1.1 + 1.7),
    ("palacio-legislativo", r"^Palacio Legislativo", "L4-02", 9 + 1.1 + 1.7),
    ("penon-del-marques", r"^(Cerro del )?Pe[nñ][oó]n del Marqu[eé]s", "LA-03", 1.1 + 1.7),
]
ALTURA_POR_TIPO = {"stadium": 30.0, "sports_centre": 12.0, "marketplace": 9.0}
COTA_VALLE_M = 2240.0  # cota media del fondo del valle para alturas de cerros
EXCLUIR_NOMBRE = re.compile(r"^(Metro|Estacionamiento|Parada|Acceso|Entrada|Salida|Paradero)\b", re.I)
EXCLUIR_ETIQUETAS = {"railway", "parking", "bus"}
RADIO_IGNORAR_OJO_M = 40.0  # la propia estación no tapa la vista


def altura(t: dict) -> tuple[float, str]:
    for k in ("height", "building:height"):
        if k in t:
            try:
                return float(re.findall(r"[\d.]+", t[k])[0]), k
            except (IndexError, ValueError):
                pass
    if "building:levels" in t:
        try:
            return float(t["building:levels"]) * ALTURA_NIVEL_M, "building:levels"
        except ValueError:
            pass
    for k in ("leisure", "amenity", "natural", "building"):
        if t.get(k) in ALTURA_POR_TIPO:
            return ALTURA_POR_TIPO[t[k]], f"por tipo ({t[k]})"
    if t.get("natural") in ("peak", "hill") and "ele" in t:
        try:
            return max(float(re.findall(r"[\d.]+", t["ele"])[0]) - COTA_VALLE_M, 0.0), "ele − cota del valle"
        except (IndexError, ValueError):
            pass
    return ALTURA_DEFECTO_M, "defecto"


class Lector(osmium.SimpleHandler):
    def __init__(self, plano: Plano, tramos: dict[str, tuple[Polilinea, float, float]]) -> None:
        super().__init__()
        self.plano = plano
        self.tramos = tramos
        self.vias: dict[str, list] = collections.defaultdict(list)
        self.semaforos: dict[str, list] = collections.defaultdict(list)
        self.edificios: dict[tuple[int, int], list] = collections.defaultdict(list)
        self.refs: dict[str, list] = collections.defaultdict(list)

    def corredor_de(self, x: float, y: float) -> str | None:
        for nombre, (pl, a, b) in self.tramos.items():
            if not pl.cerca_de_caja(x, y, RADIO_VIALIDADES_M):
                continue
            s, d, _ = pl.proyectar(x, y)
            if d <= RADIO_VIALIDADES_M and a - RADIO_VIALIDADES_M <= s <= b + RADIO_VIALIDADES_M:
                return nombre
        return None

    def buscar_ref(self, tipo: str, oid: int, t: dict, pts: list) -> None:
        nombre = t.get("name", "")
        if not nombre or EXCLUIR_NOMBRE.search(nombre) or EXCLUIR_ETIQUETAS & set(t) or t.get("amenity") == "parking":
            return
        if t.get("highway") not in (None, "raceway"):
            return
        if "public_transport" in t and t.get("amenity") != "bus_station":
            return
        for rid, patron, _, _ in REFERENCIAS:
            if re.search(patron, nombre, re.I):
                cx = sum(p[0] for p in pts) / len(pts)
                cy = sum(p[1] for p in pts) / len(pts)
                h, fh = altura(t)
                self.refs[rid].append({"osm": f"{tipo}{oid}", "nombre": nombre, "x": cx, "y": cy, "h": h, "fuente_h": fh,
                                       "lon": t.get("_lon"), "lat": t.get("_lat")})

    def node(self, n) -> None:
        t = dict(n.tags)
        if not t:
            return
        x, y = self.plano.xy(n.location.lon, n.location.lat)
        if t.get("highway") == "traffic_signals":
            c = self.corredor_de(x, y)
            if c:
                self.semaforos[c].append((n.location.lon, n.location.lat))
        t["_lon"], t["_lat"] = n.location.lon, n.location.lat
        self.buscar_ref("n", n.id, t, [(x, y)])

    def area(self, a) -> None:
        if not a.from_way():
            t = dict(a.tags)
            if not t.get("name"):
                return
            try:
                anillo = next(iter(a.outer_rings()))
                lonlat = [(n.lon, n.lat) for n in anillo]
            except (StopIteration, osmium.InvalidLocationError):
                return
            pts = [self.plano.xy(lo, la) for lo, la in lonlat]
            t["_lon"] = sum(p[0] for p in lonlat) / len(lonlat)
            t["_lat"] = sum(p[1] for p in lonlat) / len(lonlat)
            self.buscar_ref("r", a.orig_id(), t, pts)

    def way(self, w) -> None:
        t = dict(w.tags)
        if not t:
            return
        try:
            lonlat = [(n.location.lon, n.location.lat) for n in w.nodes]
        except osmium.InvalidLocationError:
            return
        pts = [self.plano.xy(lo, la) for lo, la in lonlat]
        if "building" in t and len(pts) >= 3:
            cx = sum(p[0] for p in pts) / len(pts)
            cy = sum(p[1] for p in pts) / len(pts)
            r = max(math.hypot(p[0] - cx, p[1] - cy) for p in pts)
            h, _ = altura(t)
            self.edificios[(int(cx // CELDA_M), int(cy // CELDA_M))].append((cx, cy, r, h))
        if t.get("highway") in TIPOS_VIA:
            corredores = {self.corredor_de(x, y) for x, y in pts[:: max(1, len(pts) // 6)]} - {None}
            for c in corredores:
                tipo = t["highway"].replace("_link", "")
                lanes = t.get("lanes")
                props = {"osm_id": w.id, "highway": t["highway"], "name": t.get("name", ""),
                         "lanes": int(lanes) if (lanes or "").isdigit() else CARRILES_POR_TIPO.get(tipo, 2),
                         "lanes_inferido": not (lanes or "").isdigit(),
                         "oneway": t.get("oneway", "no"),
                         "maxspeed": t.get("maxspeed") or str(VELOCIDAD_POR_TIPO.get(tipo, 30)),
                         "maxspeed_inferido": "maxspeed" not in t,
                         "bridge": t.get("bridge", ""), "layer": t.get("layer", "")}
                self.vias[c].append({"type": "Feature", "properties": props,
                                     "geometry": {"type": "LineString", "coordinates": lonlat}})
        if t.get("name"):
            ll = lonlat if len(lonlat) < 2 or lonlat[0] != lonlat[-1] else lonlat[:-1]
            t["_lon"] = sum(p[0] for p in ll) / len(ll)
            t["_lat"] = sum(p[1] for p in ll) / len(ll)
            self.buscar_ref("w", w.id, t, pts)


def linea_de_vision(edificios, ox, oy, oh, tx, ty, th, radio_objetivo) -> tuple[bool, str]:  # noqa: PLR0913
    """True si ningún edificio tapa la línea entre el ojo y la cima del objetivo."""
    dist = math.hypot(tx - ox, ty - oy)
    if dist < 1:
        return True, ""
    pasos = int(dist // 10)
    vistos = set()
    for i in range(1, pasos):
        f = i / pasos
        x, y = ox + (tx - ox) * f, oy + (ty - oy) * f
        if math.hypot(tx - x, ty - y) < radio_objetivo:
            break  # ya dentro del objetivo
        hl = oh + (th - oh) * f
        cx, cy = int(x // CELDA_M), int(y // CELDA_M)
        for gx in (cx - 1, cx, cx + 1):
            for gy in (cy - 1, cy, cy + 1):
                for e in edificios.get((gx, gy), ()):
                    if id(e) in vistos:
                        continue
                    if math.hypot(e[0] - ox, e[1] - oy) < RADIO_IGNORAR_OJO_M + e[2]:
                        vistos.add(id(e))
                        continue
                    if math.hypot(e[0] - x, e[1] - y) <= e[2] and e[3] > hl:
                        return False, f"tapa un edificio de {e[3]:.0f} m a {dist * f:.0f} m del ojo"
                    vistos.add(id(e))
    return True, ""


def main() -> None:
    plano = Plano()
    trazas = trazas_sgirpc(plano)
    tramos = {n: (Polilinea(trazas[ln]), a, b) for n, ln, a, b in CORREDORES}
    lector = Lector(plano, tramos)
    lector.apply_file(sys.argv[1], locations=True)

    salida = DATOS / "vialidades"
    salida.mkdir(exist_ok=True)
    for nombre, *_ in CORREDORES:
        feats = lector.vias.get(nombre, [])
        feats += [{"type": "Feature", "properties": {"highway": "traffic_signals"}, "geometry": {"type": "Point", "coordinates": list(p)}}
                  for p in lector.semaforos.get(nombre, [])]
        (salida / f"{nombre}.geojson").write_text(json.dumps({"type": "FeatureCollection", "features": feats}, ensure_ascii=False), encoding="utf-8")
        vias = [f for f in feats if f["geometry"]["type"] == "LineString"]
        print(f"vialidades {nombre}: {len(vias)} vías, {len(feats) - len(vias)} semáforos, "
              f"lanes inferido en {sum(f['properties']['lanes_inferido'] for f in vias)}")

    est = {e["id"]: e for e in leer_csv("estaciones.csv")}
    filas = []
    for rid, patron, vista, ojo in REFERENCIAS:
        cands = lector.refs.get(rid, [])
        ox, oy = float(est[vista]["x_m"]), float(est[vista]["y_m"])
        if not cands:
            filas.append({"id": rid, "nombre": patron, "osm": "", "lat": "", "lon": "", "x_m": "", "y_m": "", "altura_m": "",
                          "fuente_altura": "", "punto_de_vista": vista, "distancia_m": "", "visible": "",
                          "confianza": "P", "notas": "no se encontró en OSM por nombre"})
            continue
        # El candidato más grande y cercano: preferir vías (áreas) sobre nodos.
        c = min(cands, key=lambda k: (k["osm"][0] == "n", math.hypot(k["x"] - ox, k["y"] - oy)))
        dist = math.hypot(c["x"] - ox, c["y"] - oy)
        visible, motivo = linea_de_vision(lector.edificios, ox, oy, ojo, c["x"], c["y"], max(c["h"], 1.0), 60.0)
        filas.append({"id": rid, "nombre": c["nombre"], "osm": c["osm"], "lat": f"{c['lat']:.6f}" if c["lat"] else "",
                      "lon": f"{c['lon']:.6f}" if c["lon"] else "", "x_m": f"{c['x']:.1f}", "y_m": f"{c['y']:.1f}",
                      "altura_m": f"{c['h']:.0f}", "fuente_altura": c["fuente_h"], "punto_de_vista": vista,
                      "distancia_m": f"{dist:.0f}", "visible": "sí" if visible else "no",
                      "confianza": "C" if visible else "P",
                      "notas": ("línea de visión contra edificios de OSM, sin relieve" + (f"; {motivo}" if motivo else ""))})
        print(rid, c["nombre"], f"{dist:.0f} m", "visible" if visible else f"NO ({motivo})")
    escribir_csv("referencias_visuales.csv", filas, ["id", "nombre", "osm", "lat", "lon", "x_m", "y_m", "altura_m", "fuente_altura",
                                                     "punto_de_vista", "distancia_m", "visible", "confianza", "notas"])


if __name__ == "__main__":
    main()
