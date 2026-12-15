#!/usr/bin/env python3
"""Fase 01 · Segmentación túnel/superficie/elevado de las 12 líneas desde OpenStreetMap (H-22).

Entrada:
- extracto OSM en formato PBF (BBBike MexicoCity, ODbL), pasado como argumento;
- trazas oficiales SGIRPC y estaciones de datos/.

Método:
1. Toma las vías OSM railway=subway con sus etiquetas tunnel, bridge, layer, covered, cutting y
   embankment.
2. Asigna cada vía a la línea cuya traza SGIRPC queda más cerca (mediana menor a
   UMBRAL_ASIGNACION_M) y más paralela.
3. Proyecta la vía sobre el cadenamiento de esa línea y vota el tipo en tramos de PASO_M.
4. Une los tramos en segmentos homogéneos, absorbe los cortos y marca «sin_datos» donde el
   extracto no cubre.

Salida:
- datos/segmentos.csv
- datos/crudos/osm/vias_metro.geojson (las vías usadas, para auditoría)
- la tabla de validación por línea contra los kilómetros oficiales de lineas.csv (en pantalla
  y en datos/crudos/osm/validacion_segmentos.json)

Uso: python3 -I tools/datos/segmentar.py ruta/MexicoCity.osm.pbf
"""
from __future__ import annotations

import collections
import json
import math
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import osmium  # noqa: E402

from geo import DATOS, Plano, Polilinea, escribir_csv, leer_csv, trazas_sgirpc  # noqa: E402

PASO_M = 10.0
UMBRAL_ASIGNACION_M = 45.0
SEGMENTO_MINIMO_M = 60.0
PRIORIDAD = {"tunel": 5, "elevado": 4, "trinchera": 3, "cubierta": 2, "superficie": 1}


def capa(t: dict) -> int:
    try:
        return int(str(t.get("layer", "0")).split(";")[0])
    except ValueError:
        return 0


def tipo_de(t: dict) -> str:
    l = capa(t)
    if t.get("tunnel") in ("yes", "building_passage", "culvert") or l < 0:
        return "tunel"
    if t.get("bridge") in ("yes", "viaduct") or l >= 1:
        return "elevado"
    if t.get("cutting") == "yes":
        return "trinchera"
    if t.get("covered") in ("yes", "roof"):
        return "cubierta"
    return "superficie"


# Sistema de control por línea (conduccion-y-capacitacion.md §1; reporte de investigación).
SISTEMA_CONTROL = {"1": ("CBTC_SIEMENS", "A"), "12": ("CBTC_ALSTOM", "A"), "A": ("SACEM", "A"),
                   "B": ("SACEM", "M"), "8": ("SACEM", "M"),
                   **{ln: ("PA135", "A") for ln in ("2", "3", "4", "5", "6", "7", "9")}}
CATEGORIA = {"tunel": "subterraneo", "superficie": "superficial", "trinchera": "superficial", "cubierta": "superficial", "elevado": "elevado"}
TIPO_BASE = {"subterránea": "tunel", "superficie": "superficie", "elevada": "elevado"}
FUENTES = {
    "osm": ("OSM (BBBike MexicoCity, ODbL)", "media", ""),
    "base": ("base: tipo de las estaciones del tramo", "baja", "OSM sin datos en el tramo"),
    "osm>base": ("base: tipo de las estaciones del tramo", "baja", "OSM contradice la cifra oficial y el tipo de las estaciones; se usa la base"),
}


def conciliar(ln: str, pl: "Polilinea", tipos: list, fuentes: list, oficial: dict, estaciones: list) -> None:
    """Concilia OSM con la base, tramo por tramo entre estaciones (H-22).

    - Sin datos de OSM: tipo de las estaciones del tramo (la rampa a la mitad si difieren).
    - OSM asigna un tipo cuya categoría oficial en la línea es 0 km, o asigna túnel/elevado
      contra dos estaciones del mismo tipo distinto: manda la base y se anota.
    """
    km_of = {"subterraneo": float(oficial["km_subterraneo_oficial"] or 0), "superficial": float(oficial["km_superficial_oficial"] or 0),
             "elevado": float(oficial["km_elevado_oficial"] or 0)}
    est = sorted((e for e in estaciones if e["linea"] == ln), key=lambda e: int(e["orden"]))
    puntos = sorted((pl.proyectar(float(e["x_m"]), float(e["y_m"]))[0], TIPO_BASE[e["tipo_estacion"]]) for e in est)
    nb = len(tipos)
    for (s0, t0), (s1, t1) in zip(puntos, puntos[1:]):
        k0, k1 = int(s0 // PASO_M), min(int(s1 // PASO_M), nb - 1)
        medio = (k0 + k1) // 2
        for k in range(k0, k1 + 1):
            esperado = t0 if (t0 == t1 or k <= medio) else t1
            t = tipos[k]
            if t == "sin_datos":
                tipos[k], fuentes[k] = esperado, "base"
            elif km_of[CATEGORIA[t]] == 0 and t != esperado:
                tipos[k], fuentes[k] = esperado, "osm>base"
            elif t0 == t1 and t0 != "tunel" and t == "tunel":
                tipos[k], fuentes[k] = esperado, "osm>base"
            elif t0 == t1 == "tunel" and t == "elevado":
                tipos[k], fuentes[k] = esperado, "osm>base"
    # Extremos fuera de las estaciones (colas de maniobra): tipo de la estación terminal.
    for k in range(0, int(puntos[0][0] // PASO_M)):
        if tipos[k] == "sin_datos":
            tipos[k], fuentes[k] = puntos[0][1], "base"
    for k in range(int(puntos[-1][0] // PASO_M) + 1, nb):
        if tipos[k] == "sin_datos":
            tipos[k], fuentes[k] = puntos[-1][1], "base"


class Vias(osmium.SimpleHandler):
    def __init__(self, plano: Plano) -> None:
        super().__init__()
        self.plano = plano
        self.vias: list[dict] = []

    def way(self, w) -> None:
        t = dict(w.tags)
        if t.get("railway") != "subway":
            return
        try:
            pts = [self.plano.xy(n.location.lon, n.location.lat) for n in w.nodes]
            lonlat = [(n.location.lon, n.location.lat) for n in w.nodes]
        except osmium.InvalidLocationError:
            return
        if len(pts) >= 2:
            self.vias.append({"id": w.id, "tags": t, "pts": pts, "lonlat": lonlat})


def asignar(via: dict, lineas: dict[str, Polilinea]):
    """Devuelve (linea, [(s, d) por vértice]) o None."""
    mejor = None
    for ln, pl in lineas.items():
        if not any(pl.cerca_de_caja(x, y, UMBRAL_ASIGNACION_M * 2) for x, y in via["pts"]):
            continue
        proy = [pl.proyectar(x, y) for x, y in via["pts"]]
        dmed = statistics.median(p[1] for p in proy)
        if dmed > UMBRAL_ASIGNACION_M:
            continue
        # Paralelismo: dirección de la vía contra la de la traza en el punto medio.
        (x0, y0), (x1, y1) = via["pts"][0], via["pts"][-1]
        lv = math.hypot(x1 - x0, y1 - y0)
        par = 1.0
        if lv > 5:
            ux, uy = (x1 - x0) / lv, (y1 - y0) / lv
            dx, dy = proy[len(proy) // 2][2]
            par = abs(ux * dx + uy * dy)
        if par < 0.6:
            continue
        clave = dmed / max(par, 0.1)
        if mejor is None or clave < mejor[0]:
            mejor = (clave, ln, [(p[0], p[1]) for p in proy])
    return None if mejor is None else (mejor[1], mejor[2])


def main() -> None:
    pbf = sys.argv[1]
    plano = Plano()
    lineas = {ln: Polilinea(pts) for ln, pts in trazas_sgirpc(plano).items()}
    h = Vias(plano)
    h.apply_file(pbf, locations=True)

    votos: dict[str, dict[int, collections.Counter]] = {ln: collections.defaultdict(collections.Counter) for ln in lineas}
    capas: dict[str, dict[int, collections.Counter]] = {ln: collections.defaultdict(collections.Counter) for ln in lineas}
    usadas = []
    for via in h.vias:
        r = asignar(via, lineas)
        if not r:
            continue
        ln, proy = r
        tp = tipo_de(via["tags"])
        usadas.append({"type": "Feature", "properties": {"osm_id": via["id"], "linea": ln, "tipo": tp,
                                                         **{k: via["tags"][k] for k in ("tunnel", "bridge", "layer", "covered", "cutting", "embankment", "name") if k in via["tags"]}},
                       "geometry": {"type": "LineString", "coordinates": via["lonlat"]}})
        for (s0, d0), (s1, d1) in zip(proy, proy[1:]):
            if d0 > UMBRAL_ASIGNACION_M or d1 > UMBRAL_ASIGNACION_M:
                continue
            a, b = sorted((s0, s1))
            for k in range(int(a // PASO_M), int(b // PASO_M) + 1):
                votos[ln][k][tp] += 1
                capas[ln][k][capa(via["tags"])] += 1

    filas = []
    validacion = {}
    lin_csv = {l["linea"]: l for l in leer_csv("lineas.csv")}
    estaciones = leer_csv("estaciones.csv")
    for ln, pl in lineas.items():
        nb = int(pl.longitud // PASO_M) + 1
        tipos = []
        for k in range(nb):
            c = votos[ln].get(k)
            tipos.append(max(c, key=lambda t: (c[t], PRIORIDAD[t])) if c else "sin_datos")
        # Rellena huecos internos cortos (< 200 m) con el tipo vecino si ambos lados coinciden.
        i = 0
        while i < nb:
            if tipos[i] == "sin_datos":
                j = i
                while j < nb and tipos[j] == "sin_datos":
                    j += 1
                if 0 < i and j < nb and (j - i) * PASO_M < 200 and tipos[i - 1] == tipos[j]:
                    for k in range(i, j):
                        tipos[k] = tipos[i - 1]
                i = j
            else:
                i += 1
        fuentes = ["osm" if t != "sin_datos" else "sin_datos" for t in tipos]
        conciliar(ln, pl, tipos, fuentes, lin_csv[ln], estaciones)
        # Une en segmentos (tipo y fuente) y absorbe los cortos en el vecino más largo.
        segs = []
        for k, t in enumerate(tipos):
            if segs and segs[-1][2] == t and segs[-1][3] == fuentes[k]:
                segs[-1][1] = (k + 1) * PASO_M
            else:
                segs.append([k * PASO_M, (k + 1) * PASO_M, t, fuentes[k]])
        cambio = True
        while cambio:
            cambio = False
            for i, sg in enumerate(segs):
                if sg[1] - sg[0] < SEGMENTO_MINIMO_M and len(segs) > 1 and sg[2] != "sin_datos":
                    vecinos = [j for j in (i - 1, i + 1) if 0 <= j < len(segs) and segs[j][2] != "sin_datos"]
                    if not vecinos:
                        continue
                    j = max(vecinos, key=lambda j: segs[j][1] - segs[j][0])
                    segs[j][0], segs[j][1] = min(segs[j][0], sg[0]), max(segs[j][1], sg[1])
                    del segs[i]
                    cambio = True
                    break
            # fusiona vecinos iguales
            k = 0
            while k < len(segs) - 1:
                if segs[k][2] == segs[k + 1][2] and segs[k][3] == segs[k + 1][3]:
                    segs[k][1] = segs[k + 1][1]
                    del segs[k + 1]
                else:
                    k += 1
        segs[-1][1] = min(segs[-1][1], pl.longitud)
        km = collections.Counter()
        km_base = 0.0
        for a, b, t, fu in segs:
            capa_moda = collections.Counter()
            for k in range(int(a // PASO_M), int(b // PASO_M)):
                capa_moda.update(capas[ln].get(k, {}))
            filas.append({"linea": ln, "desde_m": f"{a:.0f}", "hasta_m": f"{b:.0f}", "tipo": t,
                          "layer_osm": capa_moda.most_common(1)[0][0] if capa_moda else "",
                          "fuente": FUENTES[fu][0], "confianza": FUENTES[fu][1], "notas": FUENTES[fu][2],
                          "sistema_control": SISTEMA_CONTROL[ln][0], "confianza_sistema": SISTEMA_CONTROL[ln][1]})
            km[t] += (b - a) / 1000
            if fu != "osm":
                km_base += (b - a) / 1000
        of = lin_csv[ln]
        oficial = {"subterraneo": float(of["km_subterraneo_oficial"] or 0), "superficial": float(of["km_superficial_oficial"] or 0),
                   "elevado": float(of["km_elevado_oficial"] or 0)}
        validacion[ln] = {"osm_km": {k: round(v, 3) for k, v in km.items()}, "oficial_km": oficial,
                          "traza_km": round(pl.longitud / 1000, 3), "km_base": round(km_base, 3)}

    escribir_csv("segmentos.csv", filas, ["linea", "desde_m", "hasta_m", "tipo", "layer_osm", "fuente", "confianza", "notas",
                                          "sistema_control", "confianza_sistema"])
    out = DATOS / "crudos" / "osm"
    out.mkdir(parents=True, exist_ok=True)
    (out / "vias_metro.geojson").write_text(json.dumps({"type": "FeatureCollection", "features": usadas}, ensure_ascii=False), encoding="utf-8")
    (out / "validacion_segmentos.json").write_text(json.dumps(validacion, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"Vías subway: {len(h.vias)}; asignadas: {len(usadas)}; segmentos: {len(filas)}")
    print("Línea | OSM tún / sup / trinch / cub / elev / sin datos | Oficial sub / sup / elev")
    for ln in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]:
        v = validacion[ln]["osm_km"]
        o = validacion[ln]["oficial_km"]
        print(f"{ln:>3} | {v.get('tunel',0):5.2f} {v.get('superficie',0):5.2f} {v.get('trinchera',0):5.2f} {v.get('cubierta',0):5.2f} "
              f"{v.get('elevado',0):5.2f} {v.get('sin_datos',0):5.2f} | {o['subterraneo']:5.2f} {o['superficial']:5.2f} {o['elevado']:5.2f}"
              f" | base {validacion[ln]['km_base']:5.2f}")


if __name__ == "__main__":
    main()
