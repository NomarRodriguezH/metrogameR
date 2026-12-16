#!/usr/bin/env python3
"""Fase 11 · Renders de la ciudad generada (Blender sin interfaz).

Arma la escena desde generar.construir (las mismas mallas que se exportan), un piso, la vía de
referencia y las cámaras, y renderiza con Cycles en CPU (pocas muestras) o Workbench.

Uso: python tools/ciudad/render.py --corredor LA --camara agricola [--motor CYCLES|WORKBENCH]
     python tools/ciudad/render.py --todas   (las cámaras de la evidencia de la Fase 11)
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402
import generar as Gen  # noqa: E402
import geometria as G  # noqa: E402
import mapeo as M  # noqa: E402

MPS = M.MPS
SALIDA = C.RAIZ / "evidencia" / "fase-11"

# Cámaras: (corredor, estación, metros sobre el cadenamiento, lateral m, altura m, rumbo relativo
# a la vía en grados, campo de visión).
CAMARAS = {
    "agricola-cabina": ("LA", "LA-02", 40, 1.2, 3.0, 0, 70),
    "canal-cabina": ("LA", "LA-03", 40, 1.2, 3.0, 0, 70),
    "l9-anden": ("L9", "L9-01", 0, -7.0, 11.0, "palacio", 60),
    "la-aerea": ("LA", "LA-02", -250, -180, 120, 25, 60),
    "lb-aerea": ("LB", "LB-18", -250, -180, 120, 25, 60),
    "jam-aerea": ("JAM", "L9-06", -250, -180, 120, 25, 60),
    # Referencias (§3.4): ("ref", corredor, objetivo, distancia m, altura m, azimut°, campo de visión).
    "ref-palacio": ("ref", "L9", "palacio", 230, 70, 200, 55),
    "ref-arboleda": ("ref", "L9", "deportiva", 520, 160, 230, 60),
    "ref-cetram": ("ref", "L9", "cetram", 220, 80, 160, 60),
    "ref-mercado": ("ref", "JAM", "jamaica", 200, 70, 300, 55),
    "ref-puente-periferico": ("ref", "LA", "periferico", 160, 45, 120, 60),
}


OBJETIVOS = {"palacio": (19.405275, -99.099804), "periferico": (19.398067, -99.058351),
             "reforma": (19.4246, -99.1743), "latinoamericana": (19.433866, -99.140611), "mercado": (19.408603, -99.122704)}


def _objetivo(clave):
    """(lat, lon) de un objetivo: fijo, o el centroide de un área de referencias.py."""
    if clave in OBJETIVOS:
        return OBJETIVOS[clave]
    import referencias as R

    pts = R._osm()["areas"][clave]
    return sum(q[1] for q in pts) / len(pts), sum(q[0] for q in pts) / len(pts)


def camara_ref(bpy, mp: M.Mapeo, objetivo: str, dist: float, alto: float, azimut: float, fov: float):
    """Cámara oblicua que mira a una referencia desde `dist` m y `alto` m, con azimut en el plano."""
    la, lo = _objetivo(objetivo)
    x, y = mp.plano.xy(lo, la)
    s, l, tg = mp.sl(x, y)
    X, Z = mp.mundo_centro(s, l, tg)
    a = math.radians(azimut)
    cx, cz = X + math.cos(a) * dist / MPS, Z + math.sin(a) * dist / MPS
    cam = bpy.data.cameras.new("Camara")
    cam.angle = math.radians(fov)
    cam.clip_end = 20000
    ob = bpy.data.objects.new("Camara", cam)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = (cx, -cz, alto / MPS)
    dx, dy = X - cx, -Z + cz
    incl = 90 - math.degrees(math.atan2(alto - 8, dist))
    ob.rotation_euler = (math.radians(incl), 0, math.atan2(dy, dx) - math.pi / 2)
    bpy.context.scene.camera = ob
    return ob


def escena(bpy, corredor: str):
    acu, stats, meta = Gen.construir(corredor)
    for (bloque, material) in sorted(acu.mallas):
        for k, malla in enumerate(acu.mallas[(bloque, material)]):
            if malla.t:
                Gen.objeto(bpy, f"{bloque}_{material}_{k}", malla, material)
    mp = M.Mapeo(corredor)
    # Piso y vías (las de la referencia, a nivel del suelo; en túnel no se dibujan).
    piso = G.Malla()
    G.cinta(piso, [(-1e5, 0), (1e5, 0)], 2e5, -0.05)
    Gen.objeto(bpy, "Piso", piso, "piso_9a9483")
    via = G.Malla()
    eje = mp.eje
    s = 0.0
    linea = []
    while s <= eje.longitud:
        x, y = mp.punto(s)
        linea.append((x / M.F / MPS, -y / M.F / MPS))
        s += 20
    for lado in (-1, 1):
        G.cinta(via, G.desplazar(linea, lado * 2.0 / MPS), 2.6 / MPS, 0.03, 0.25 / MPS)
    Gen.objeto(bpy, "Via", via, "via_5a5148")
    return mp, stats


def camara(bpy, mp: M.Mapeo, estacion: str, ds: float, lat: float, alto: float, rumbo: float, fov: float):
    est = C.estaciones()
    la, lo = est[estacion]
    x, y = mp.plano.xy(lo, la)
    s, _, tg = mp.sl(x, y)
    X, Z = mp.mundo_centro(s + ds, lat, tg)
    if isinstance(rumbo, str):
        # Mirar hacia una referencia (lat, lon) mapeada con la hipótesis A.
        lat_r, lon_r = OBJETIVOS[rumbo]
        xr, yr = mp.plano.xy(lon_r, lat_r)
        sr, lr, tgr = mp.sl(xr, yr)
        Xr, Zr = mp.mundo_centro(sr, lr, tgr)
        ang = math.atan2(Zr - Z, Xr - X)
    else:
        ang = math.atan2(-tg[1], tg[0]) + math.radians(rumbo)  # rumbo en el plano XZ del juego
    cam = bpy.data.cameras.new("Camara")
    cam.angle = math.radians(fov)
    cam.clip_end = 20000
    ob = bpy.data.objects.new("Camara", cam)
    bpy.context.scene.collection.objects.link(ob)
    # Juego (X, Y, Z) → Blender (X, −Z, Y). Mirar a lo largo de (cos ang, 0, sin ang) del juego.
    ob.location = (X, -Z, alto / MPS)
    inclinacion = 90.0 if alto < 20 else 70.0
    ob.rotation_euler = (math.radians(inclinacion), 0, math.atan2(-math.sin(ang), math.cos(ang)) - math.pi / 2)
    bpy.context.scene.camera = ob
    return ob


def preparar(bpy, motor: str):
    sc = bpy.context.scene
    sc.render.engine = motor
    sc.render.resolution_x, sc.render.resolution_y = 1280, 720
    if motor == "CYCLES":
        sc.cycles.samples = 24
        sc.cycles.device = "CPU"
        sc.cycles.use_denoising = False
    else:
        sc.display.shading.light = "STUDIO"
        sc.display.shading.color_type = "MATERIAL"
        sc.display.shading.show_backface_culling = True
    mundo = bpy.data.worlds.new("Cielo")
    mundo.use_nodes = True
    fondo = mundo.node_tree.nodes.get("Background")
    fondo.inputs[0].default_value = (0.62, 0.74, 0.88, 1)
    fondo.inputs[1].default_value = 0.9
    sc.world = mundo
    sol = bpy.data.lights.new("Sol", "SUN")
    sol.energy = 3.5
    so = bpy.data.objects.new("Sol", sol)
    so.rotation_euler = (math.radians(50), 0, math.radians(35))
    sc.collection.objects.link(so)


def main():
    import bpy

    ap = argparse.ArgumentParser()
    ap.add_argument("--camara", action="append")
    ap.add_argument("--todas", action="store_true")
    ap.add_argument("--motor", default="CYCLES")
    a = ap.parse_args()
    nombres = list(CAMARAS) if a.todas else (a.camara or ["agricola-cabina"])
    SALIDA.mkdir(parents=True, exist_ok=True)
    por = {}
    for n in nombres:
        por.setdefault(CAMARAS[n][1] if CAMARAS[n][0] == "ref" else CAMARAS[n][0], []).append(n)
    for corredor, lista in por.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        preparar(bpy, a.motor)
        mp, _ = escena(bpy, corredor)
        for n in lista:
            if CAMARAS[n][0] == "ref":
                _, _, obj, dist, alto, azi, fov = CAMARAS[n]
                ob = camara_ref(bpy, mp, obj, dist, alto, azi, fov)
            else:
                _, est, ds, lat, alto, rumbo, fov = CAMARAS[n]
                ob = camara(bpy, mp, est, ds, lat, alto, rumbo, fov)
            bpy.context.scene.render.filepath = str(SALIDA / f"fase11-{n}.png")
            bpy.ops.render.render(write_still=True)
            bpy.data.objects.remove(ob)
            print(f"[render] {n}")


if __name__ == "__main__":
    main()
