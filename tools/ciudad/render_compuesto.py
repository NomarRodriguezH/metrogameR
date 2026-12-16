#!/usr/bin/env python3
"""Fase 12 · Renders N4 de la ciudad integrada (criterio 1): bandas 0 a 3 juntas.

Junta en una escena lo que la Fase 12 pone en el juego para F = 2 e hipótesis A:
- capas cercana y media del corredor (generar.construir) y la vía;
- horizonte y relieve (horizonte.construir), con la bruma por distancia de render_horizonte;
- una instantánea del tráfico: vehículos de assets/ciudad/vehiculos sobre los carriles cercanos
  (cada 22–45 m, tipo al azar fijo), para ver la calle viva;
- luz de día o de noche (ventanas y mar de luces).

Vistas: cabina saliendo de Agrícola Oriental y llegando a Canal de San Juan (Línea A) y andén
elevado de Pantitlán L9 mirando al poniente. Salida: evidencia/fase-12/fase12-<vista>-<franja>.png.

Uso: python tools/ciudad/render_compuesto.py [--vista agricola-cabina ...] [--franja dia|noche]
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import alturas as A  # noqa: E402
import corredores as C  # noqa: E402
import generar as Gen  # noqa: E402
import geometria as G  # noqa: E402
import horizonte as H  # noqa: E402
import mapeo as M  # noqa: E402
import render as R  # noqa: E402
import render_horizonte as RH  # noqa: E402

SALIDA = C.RAIZ / "evidencia" / "fase-12"
VEHICULOS = C.RAIZ / "assets" / "ciudad" / "vehiculos"

# Vista: (corredor, estación, metros sobre el cadenamiento, lateral, altura, rumbo, campo de visión)
VISTAS = {
    "agricola-cabina": ("LA", "LA-02", 40, 1.2, 3.0, 0, 70),
    "canal-cabina": ("LA", "LA-03", -120, 1.2, 3.0, 0, 70),
    "l9-anden-poniente": ("L9", "L9-01", 0, -7.0, 11.0, "poniente", 60),
    # Fase 13: andén elevado de Jamaica L4 (lateral poniente). Ojos a 13 m: riel a ~10 m sobre
    # Congreso de la Unión, andén 1.1 m sobre el riel y 1.6 m de la persona.
    "jamaica-anden-reforma": ("JAM", "L4-02", 0, -6.0, 13.0, "reforma", 45),
    "jamaica-anden-centro": ("JAM", "L4-02", -50, -6.0, 13.0, "latinoamericana", 55),
    "jamaica-anden-mercado": ("JAM", "L4-02", 0, 6.0, 13.0, "mercado", 70),
    # Fase 15: corredor B (Av. Central Carlos Hank González), a la altura de la cabina y desde la
    # banqueta, y Olímpica con el volumen comercial.
    "lb-avenida": ("LB", "LB-18", 60, 1.2, 3.0, 0, 70),
    "lb-banqueta": ("LB", "LB-18", 30, 24.0, 1.7, 25, 75),
    "lb-olimpica": ("LB", "LB-19", -200, -120, 60, 15, 65),
}
MEZCLA = [("compacto", 0.24), ("sedan", 0.22), ("taxi", 0.16), ("microbus", 0.12), ("autobus", 0.06), ("carga", 0.12),
          ("moto", 0.08)]


def _tipo(semilla) -> str:
    r = A.azar(*semilla)
    acum = 0.0
    for t, p in MEZCLA:
        acum += p
        if r <= acum:
            return t
    return MEZCLA[0][0]


def trafico(bpy, corredor: str, centro, radio: float, franja: str):
    """Coloca vehículos sobre los carriles a menos de `radio` studs de `centro` (X, Z)."""
    datos = json.loads((C.RAIZ / "assets" / "ciudad" / corredor / "carriles.json").read_text(encoding="utf-8"))
    base = {}
    for f in VEHICULOS.glob("*.obj"):
        antes = set(bpy.data.objects)
        bpy.ops.wm.obj_import(filepath=str(f), forward_axis="NEGATIVE_Z", up_axis="Y")
        nuevos = [o for o in bpy.data.objects if o not in antes]
        for o in bpy.data.objects:
            o.select_set(o in nuevos)
        bpy.context.view_layer.objects.active = nuevos[0]
        if len(nuevos) > 1:
            bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        # El importador deja la conversión de ejes como rotación del objeto: se aplica a la malla
        # para poder girar el vehículo solo en Z.
        for o in bpy.data.objects:
            o.select_set(o is ob)
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        ob.hide_render = True
        base[f.stem] = ob
    n = 0
    mps = M.MPS
    for k in datos["carriles"]:
        pts = [(p[0], p[1], p[2]) for p in k["puntos"]]
        s = A.azar(k["id"], "fase") * 30 / mps
        largo_total = sum(math.dist(a, b) for a, b in zip(pts, pts[1:]))
        while s < largo_total:
            acum = 0.0
            for a, b in zip(pts, pts[1:]):
                seg = math.dist(a, b)
                if acum + seg >= s and seg > 0:
                    u = (s - acum) / seg
                    x, y, z = (a[i] + (b[i] - a[i]) * u for i in range(3))
                    if math.hypot(x - centro[0], z - centro[1]) < radio:
                        tipo = _tipo((k["id"], round(s)))
                        ob = base[tipo].copy()
                        bpy.context.scene.collection.objects.link(ob)
                        ob.hide_render = False
                        # Juego (X, Y, Z) → Blender (X, −Z, Y); +X del modelo hacia adelante.
                        ob.location = (x, -z, y)
                        ob.rotation_euler = (0, 0, math.atan2(-(b[2] - a[2]), b[0] - a[0]))
                        n += 1
                    break
                acum += seg
            # En hora pico más juntos; de noche menos.
            s += (22 if franja == "dia" else 40) / mps * (1 + A.azar(k["id"], round(s)))
    return n


def main():
    import bpy

    ap = argparse.ArgumentParser()
    ap.add_argument("--vista", action="append")
    ap.add_argument("--franja", action="append")
    a = ap.parse_args()
    vistas = a.vista or list(VISTAS)
    franjas = a.franja or ["dia", "noche"]
    SALIDA.mkdir(parents=True, exist_ok=True)
    Gen.COLORES.update(H.COLORES_HORIZONTE)
    acu_h, _ = H.construir()
    por = {}
    for v in vistas:
        por.setdefault(VISTAS[v][0], []).append(v)
    for corredor, lista in por.items():
        acu_c, _, _ = Gen.construir(corredor)
        mp = M.Mapeo(corredor)
        acu = G.Acumulador()
        acu.mallas.update(acu_h.mallas)
        acu.mallas.update(acu_c.mallas)
        # Vía de referencia (en túnel no se ve: queda bajo el suelo de la escena del juego).
        via = acu.malla("via", "via_5a5148", 0)
        linea, s = [], 0.0
        while s <= mp.eje.longitud:
            x, y = mp.punto(s)
            linea.append((x / M.F / M.MPS, -y / M.F / M.MPS))
            s += 20
        for lado in (-1, 1):
            G.cinta(via, G.desplazar(linea, lado * 2.0 / M.MPS), 2.6 / M.MPS, 0.03, 0.25 / M.MPS)
        for franja in franjas:
            RH.escena(bpy, franja, 0, acu)
            for v in lista:
                _, est, ds, lat, alto, rumbo, fov = VISTAS[v]
                ob = R.camara(bpy, mp, est, ds, lat, alto, rumbo if rumbo != "poniente" else 0, fov)
                if rumbo == "poniente":
                    # Mirar a −X del juego (poniente): en Blender, hacia −X.
                    ob.rotation_euler = (math.radians(90), 0, math.pi / 2)
                ob.data.clip_end = 300000
                ob.data.clip_start = 0.3
                centro = (ob.location[0], -ob.location[1])
                antes = set(bpy.data.materials)
                n = trafico(bpy, corredor, centro, 900, franja)
                bruma, D = RH.FRANJAS[franja][2], RH.FRANJAS[franja][3]
                for m in bpy.data.materials:
                    if m not in antes and m.use_nodes:
                        RH._material_bruma(bpy, m, bruma, D, franja == "noche")
                sc = bpy.context.scene
                sc.render.resolution_x, sc.render.resolution_y = 1280, 720
                sc.render.filepath = str(SALIDA / f"fase12-{v}-{franja}.png")
                bpy.ops.render.render(write_still=True)
                print(f"[compuesto] {v} {franja}: {n} vehículos")
                bpy.data.objects.remove(ob)


if __name__ == "__main__":
    main()
