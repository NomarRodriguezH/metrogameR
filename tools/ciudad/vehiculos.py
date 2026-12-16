#!/usr/bin/env python3
"""Fase 11 §3.5–3.6 · Juego de vehículos y personas low poly, y splines de carril y peatonales.

Vehículos (vista-ciudad §4.1): cascarones sin interior, sin logotipos, color por material, pivote
al centro del eje trasero (para seguir splines), dentro del presupuesto de triángulos:
compacto y sedán ≤ 150, taxi ≤ 150 (rosa y blanco genéricos), microbús ≤ 250 (verde y blanco),
autobús ≤ 300, camión de carga ≤ 250, motocicleta ≤ 80. Personas (§4.2): silueta de 6 piezas.

Carriles: assets/ciudad/<corredor>/carriles.json, una spline por carril y sentido de las
avenidas visibles (primary, secondary, trunk, motorway y sus enlaces), en studs del mundo
(hipótesis A), con velocidad (studs/s) y cruces con ciclo de semáforo; más las rutas peatonales de
OSM (footway, crossing) en el mismo formato.

Uso: python tools/ciudad/vehiculos.py [--corredor LA …]   (sin corredor: todos)
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402
import geometria as G  # noqa: E402
import mapeo as M  # noqa: E402

MPS = M.MPS
SALIDA = C.RAIZ / "assets" / "ciudad"
TIPOS_AVENIDA = {"primary", "secondary", "trunk", "motorway", "primary_link", "secondary_link", "trunk_link", "motorway_link"}
CICLO_SEMAFORO_S = 60.0
PRESUPUESTO = {"compacto": 150, "sedan": 150, "taxi": 150, "microbus": 250, "autobus": 300, "carga": 250, "moto": 80, "persona": 60}


def _caja(m, x0, x1, y0, y1, z0, z1):
    G.extrusion(m, [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], y0, y1)


def _ruedas(m, ejes, ancho, radio):
    for x in ejes:
        for z in (-ancho / 2, ancho / 2):
            # rueda: prisma de 6 lados acostado (12 triángulos de costado + 8 de tapas)
            pts = [(x + radio * math.cos(a), radio + radio * math.sin(a)) for a in (k * math.pi / 3 for k in range(6))]
            base = len(m.v)
            for px, py in pts:
                m.vertice((px, py, z - 0.12))
            for px, py in pts:
                m.vertice((px, py, z + 0.12))
            for k in range(6):
                a, b = base + k, base + (k + 1) % 6
                c, d = base + 6 + (k + 1) % 6, base + 6 + k
                m.tri(a, b, c)
                m.tri(a, c, d)
            for k in range(1, 5):
                m.tri(base, base + k + 1, base + k)
                m.tri(base + 6, base + 6 + k, base + 6 + k + 1)


def vehiculo(tipo: str) -> dict[str, G.Malla]:
    """Mallas por material en metros, X hacia adelante, pivote en el eje trasero (y = 0 piso)."""
    carro, vidrio, ruedas, franja = G.Malla(), G.Malla(), G.Malla(), G.Malla()
    if tipo in ("compacto", "sedan", "taxi"):
        largo = 3.9 if tipo == "compacto" else 4.6
        ancho, ej = 1.7, 2.5 if tipo == "compacto" else 2.7
        x0 = -0.75
        _caja(carro, x0, x0 + largo, 0.35, 1.0, -ancho / 2, ancho / 2)
        _caja(vidrio, x0 + 0.9, x0 + largo - 1.1, 1.0, 1.45, -ancho / 2 + 0.1, ancho / 2 - 0.1)
        _ruedas(ruedas, (0.0, ej), ancho - 0.2, 0.32)
        if tipo == "taxi":
            _caja(franja, x0 - 0.01, x0 + largo + 0.01, 0.55, 0.75, -ancho / 2 - 0.01, ancho / 2 + 0.01)
    elif tipo == "microbus":
        largo, ancho, ej = 7.5, 2.2, 4.3
        _caja(carro, -1.6, largo - 1.6, 0.45, 2.6, -ancho / 2, ancho / 2)
        _caja(vidrio, -1.5, largo - 1.7, 1.7, 2.4, -ancho / 2 - 0.01, ancho / 2 + 0.01)
        _caja(franja, -1.61, largo - 1.59, 0.9, 1.2, -ancho / 2 - 0.02, ancho / 2 + 0.02)
        _ruedas(ruedas, (0.0, ej), ancho - 0.2, 0.42)
    elif tipo == "autobus":
        largo, ancho, ej = 12.0, 2.5, 6.0
        _caja(carro, -3.0, largo - 3.0, 0.4, 3.1, -ancho / 2, ancho / 2)
        _caja(vidrio, -2.9, largo - 3.1, 1.6, 2.8, -ancho / 2 - 0.01, ancho / 2 + 0.01)
        _ruedas(ruedas, (0.0, ej), ancho - 0.2, 0.5)
    elif tipo == "carga":
        _caja(carro, -1.0, 5.5, 0.5, 3.2, -1.2, 1.2)  # caja
        _caja(franja, 5.5, 7.4, 0.5, 2.6, -1.15, 1.15)  # cabina
        _caja(vidrio, 6.6, 7.41, 1.7, 2.4, -1.05, 1.05)
        _ruedas(ruedas, (0.0, 4.8), 2.2, 0.5)
    elif tipo == "moto":
        _caja(carro, -0.2, 1.6, 0.4, 0.9, -0.15, 0.15)
        _caja(vidrio, 0.5, 1.1, 0.9, 1.6, -0.2, 0.2)  # conductor
        for x in (0.0, 1.4):
            _caja(ruedas, x - 0.3, x + 0.3, 0.0, 0.6, -0.06, 0.06)
    elif tipo == "persona":
        _caja(carro, -0.18, 0.18, 0.9, 1.5, -0.12, 0.12)  # torso
        _caja(vidrio, -0.1, 0.1, 1.5, 1.72, -0.1, 0.1)  # cabeza
        _caja(ruedas, -0.12, 0.12, 0.0, 0.9, -0.1, 0.1)  # piernas
    return {"carroceria": carro, "vidrio": vidrio, "ruedas": ruedas, "franja": franja}


def juego(salida: Path) -> dict:
    """Exporta el juego de vehículos y personas (OBJ por tipo) y su conteo."""
    import bpy

    import generar as Gen

    colores = {"carroceria": "b8bcc2", "vidrio": "2b3440", "ruedas": "1c1c1c", "franja": "e86a9a"}
    especiales = {"taxi": {"carroceria": "f2f2f2", "franja": "e86a9a"}, "microbus": {"carroceria": "f0f0ea", "franja": "3f8f4a"},
                  "carga": {"carroceria": "d9d4c8", "franja": "c0392b"}, "persona": {"carroceria": "3d5a80", "vidrio": "a8775a", "ruedas": "2f2f38"}}
    conteo = {}
    (salida / "vehiculos").mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for tipo in PRESUPUESTO:
        mallas = vehiculo(tipo)
        total = 0
        objetos = []
        for parte, m in mallas.items():
            if not m.t:
                continue
            # metros → studs; X adelante, Y arriba, Z al costado (juego)
            ms = G.Malla()
            ms.v = [(x / MPS, y / MPS, z / MPS) for x, y, z in m.v]
            ms.uv, ms.t = m.uv, m.t
            color = especiales.get(tipo, {}).get(parte, colores[parte])
            objetos.append(Gen.objeto(bpy, f"{tipo}_{parte}", ms, f"{tipo}_{parte}_{color}"))
            total += len(m.t)
        for o in bpy.context.scene.objects:
            o.select_set(o in objetos)
        ruta = salida / "vehiculos" / f"{tipo}.obj"
        bpy.ops.wm.obj_export(filepath=str(ruta), export_selected_objects=True, forward_axis="NEGATIVE_Z", up_axis="Y",
                              export_materials=True, export_uv=True, export_normals=True)
        for o in objetos:
            bpy.data.objects.remove(o)
        conteo[tipo] = {"triangulos": total, "presupuesto": PRESUPUESTO[tipo], "dentro": total <= PRESUPUESTO[tipo]}
    (salida / "vehiculos" / "conteo.json").write_text(json.dumps(conteo, ensure_ascii=False, indent=1) + "\n")
    return conteo


def _velocidad(pr) -> float:
    try:
        v = float(pr.get("maxspeed") or 50)
    except ValueError:
        v = 50.0
    return round(v / 3.6 * 0.8 / MPS, 2)  # 80 % del límite, en studs/s


def carriles(corredor: str) -> dict:
    import generar as Gen

    mp = M.Mapeo(corredor)
    est = C.estaciones()
    est_s = [mp.sl(*mp.plano.xy(est[i][1], est[i][0]))[0] for i in C.CORREDORES[corredor]["estaciones"]]
    vias = json.load(open(C.DATOS / "vialidades" / f"{Gen.VIALIDADES[corredor]}.geojson", encoding="utf-8"))
    lista = []
    puntos_cruce: dict[tuple, int] = {}
    for ft in sorted((f for f in vias["features"] if f["geometry"]["type"] == "LineString"),
                     key=lambda f: (f["properties"].get("osm_id") or 0, f["geometry"]["coordinates"][0])):
        pr = ft["properties"]
        if pr.get("highway") not in TIPOS_AVENIDA:
            continue
        eje = []
        for lon, lat in ft["geometry"]["coordinates"]:
            x, y = mp.plano.xy(lon, lat)
            s, l, tg = mp.sl(x, y)
            if abs(l) > C.RADIO_CERCANA or C.dueno(x, y) != corredor:
                continue
            libre = max(int(pr.get("lanes") or 2), 1) * 3.2 / 2 + 7.0
            if abs(l) < libre and not pr.get("bridge"):
                l = math.copysign(libre, l if l != 0 else 1.0)
            X, Z = mp.mundo_centro(s, l, tg)
            eje.append((round(X, 2), round(Z, 2)))
        if len(eje) < 2:
            continue
        n = max(int(pr.get("lanes") or 2), 1)
        sentidos = [1] if pr.get("oneway") == "yes" else [1, -1]
        por_sentido = max(1, n // len(sentidos))
        # Mismo alto que el tablero de referencias.py: 6.8 m, el doble en segundo nivel (layer 2,
        # el Periférico sobre Zaragoza en Canal de San Juan).
        y = (6.8 * (2 if str(pr.get("layer")) == "2" else 1) if pr.get("bridge") else 0.0) / MPS
        for sentido in sentidos:
            base = eje if sentido == 1 else eje[::-1]
            for k in range(por_sentido):
                # carriles a la derecha del sentido de avance (circulación por la derecha)
                d = -(k + 0.5) * 3.2 / MPS if len(sentidos) == 2 else ((k + 0.5) - por_sentido / 2) * 3.2 / MPS
                pts = G.desplazar(base, d)
                lista.append({"id": f"{pr.get('osm_id')}-{sentido}-{k}", "tipo": pr.get("highway"), "nombre": pr.get("name") or "",
                              "velocidad": _velocidad(pr), "puntos": [[round(px, 2), round(y, 2), round(pz, 2)] for px, pz in pts]})
        for p in (eje[0], eje[-1]):
            clave = (round(p[0] / 8), round(p[1] / 8))
            puntos_cruce[clave] = puntos_cruce.get(clave, 0) + 1
    # Cruces: extremos compartidos por 3 o más ejes, con ciclo de semáforo y fase alterna.
    cruces = []
    for i, (clave, n) in enumerate(sorted(puntos_cruce.items())):
        if n >= 3:
            cruces.append({"punto": [clave[0] * 8, 0, clave[1] * 8], "ciclo": CICLO_SEMAFORO_S, "fase": (i % 2) * CICLO_SEMAFORO_S / 2})
    peatonales = _peatonales(mp, corredor)
    datos = {"corredor": corredor, "version": 1, "unidades": "studs del mundo (hipótesis A, F = 2)", "carriles": lista,
             "cruces": cruces, "peatonales": peatonales,
             "nota": "velocidad en studs/s (80 % del límite); los peatonales usan el mismo formato con velocidad de 1.3 m/s"}
    destino = SALIDA / corredor
    destino.mkdir(parents=True, exist_ok=True)
    (destino / "carriles.json").write_text(json.dumps(datos, ensure_ascii=False, separators=(",", ":")) + "\n")
    return {"carriles": len(lista), "cruces": len(cruces), "peatonales": len(peatonales)}


def _peatonales(mp, corredor):
    import osmium

    import fuentes as Fu

    caja = C.caja(corredor, C.RADIO_CERCANA + 100)

    class H(osmium.SimpleHandler):
        def __init__(self):
            super().__init__()
            self.r = []

        def way(self, w):
            if w.tags.get("highway") != "footway" and w.tags.get("footway") != "crossing":
                return
            try:
                pts = [(n.lon, n.lat) for n in w.nodes]
            except Exception:
                return
            if not any(caja[0] <= lo <= caja[2] and caja[1] <= la <= caja[3] for lo, la in pts):
                return
            self.r.append((w.id, w.tags.get("footway") == "crossing", w.tags.get("bridge") == "yes", pts))

    h = H()
    h.apply_file(str(Fu.PBF), locations=True)
    r = []
    for ident, cruce, puente, pts in sorted(h.r):
        linea = []
        for lon, lat in pts:
            x, y = mp.plano.xy(lon, lat)
            s, l, tg = mp.sl(x, y)
            if abs(l) > C.RADIO_CERCANA or C.dueno(x, y) != corredor:
                continue
            X, Z = mp.mundo_centro(s, l, tg)
            linea.append([round(X, 2), round((5.6 if puente else 0.15) / MPS, 2), round(Z, 2)])
        if len(linea) >= 2:
            r.append({"id": f"w{ident}", "tipo": "crossing" if cruce else ("puente" if puente else "footway"),
                      "velocidad": round(1.3 / MPS, 2), "puntos": linea})
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--corredor", action="append")
    a = ap.parse_args()
    conteo = juego(SALIDA)
    print("[vehiculos]", {k: v["triangulos"] for k, v in conteo.items()})
    for c in a.corredor or list(C.CORREDORES):
        print(f"[carriles] {c}:", carriles(c))


if __name__ == "__main__":
    main()
