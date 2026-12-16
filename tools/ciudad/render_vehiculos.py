#!/usr/bin/env python3
"""Fase 11 §3.5 · Render del juego de vehículos y personas low poly (criterio 5).

Importa los OBJ de assets/ciudad/vehiculos (los mismos que van a Studio), los alinea sobre un
piso con su conteo de triángulos y renderiza una lámina con Cycles.

Uso: python tools/ciudad/render_vehiculos.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402

DIR = C.RAIZ / "assets" / "ciudad" / "vehiculos"
SALIDA = C.RAIZ / "evidencia" / "fase-11" / "fase11-vehiculos.png"
ORDEN = ["compacto", "sedan", "taxi", "microbus", "autobus", "carga", "moto", "persona"]


def main():
    import bpy

    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 32
    sc.cycles.device = "CPU"
    sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = 1600, 420
    mundo = bpy.data.worlds.new("Cielo")
    mundo.use_nodes = True
    mundo.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.8, 0.86, 1)
    sc.world = mundo
    sol = bpy.data.lights.new("Sol", "SUN")
    sol.energy = 3.0
    so = bpy.data.objects.new("Sol", sol)
    so.rotation_euler = (math.radians(45), 0, math.radians(30))
    sc.collection.objects.link(so)
    bpy.ops.mesh.primitive_plane_add(size=4000, location=(0, 0, 0))
    piso = bpy.context.active_object
    mat = bpy.data.materials.new("piso")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.25, 0.25, 0.26, 1)
    piso.data.materials.append(mat)
    conteo = json.load(open(DIR / "conteo.json"))
    x = 0.0
    for nombre in ORDEN:
        antes = set(bpy.data.objects)
        # El OBJ va con Y arriba y −Z adelante (igual que la ciudad).
        bpy.ops.wm.obj_import(filepath=str(DIR / f"{nombre}.obj"), forward_axis="NEGATIVE_Z", up_axis="Y")
        nuevos = [o for o in bpy.data.objects if o not in antes]
        # El pivote va en el eje trasero (para seguir splines): se alinea por la caja envolvente.
        bpy.context.view_layer.update()
        xs = [(o.matrix_world @ v.co).x for o in nuevos for v in o.data.vertices]
        ancho = max(max(xs) - min(xs), 8.0)
        for o in nuevos:
            o.location.x += x - min(xs)
        cuerpo = bpy.data.curves.new(f"t_{nombre}", "FONT")
        cuerpo.body = f"{nombre}\n{conteo[nombre]['triangulos']} tri"
        cuerpo.size = 5.0
        cuerpo.align_x = "CENTER"
        t = bpy.data.objects.new(f"t_{nombre}", cuerpo)
        t.location = (x + ancho / 2, -30, 0.05)
        sc.collection.objects.link(t)
        x += ancho + 10
    cam = bpy.data.cameras.new("Camara")
    cam.type = "ORTHO"  # encuadre exacto de toda la fila, sin depender de la distancia
    cam.ortho_scale = x + 20
    ob = bpy.data.objects.new("Camara", cam)
    sc.collection.objects.link(ob)
    ob.location = (x / 2, -15 - 300 * math.sin(math.radians(60)), 300 * math.cos(math.radians(60)))
    ob.rotation_euler = (math.radians(60), 0, 0)
    sc.camera = ob
    sc.render.filepath = str(SALIDA)
    bpy.ops.render.render(write_still=True)
    print(f"[vehiculos] {SALIDA.relative_to(C.RAIZ)}")


if __name__ == "__main__":
    main()
