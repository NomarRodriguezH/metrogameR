#!/usr/bin/env python3
"""Fase 12 §3.1 · Paquetes de importación para Studio (glTF binario, .glb).

El Importador 3D de Roblox solo toma una malla por archivo OBJ; con glTF importa muchas mallas de
un archivo como MeshParts de un Model (https://create.roblox.com/docs/art/modeling/3d-importer).
Este script junta los OBJ de cada corredor por capa en un .glb, con cada objeto nombrado
`<bloque>__<material>_<k>` (el nombre con el que ServicioCiudad lo encuentra), en su posición
del mundo. ServicioCiudad recoloca y redimensiona cada pieza con `centro_studs` y `tamano_studs`
del manifiesto, así que la posición o escala con que lo inserte el importador no importa.

Paquetes: <corredor>-cercana.glb, <corredor>-media.glb (LA y L9), horizonte-banda2.glb,
horizonte-banda3.glb y vehiculos.glb. Salida: build/ciudad/paquetes/ e indice.json.

Uso: python tools/ciudad/paquetes.py [--entrada build/ciudad]
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402

CORREDORES_F12 = ["LA", "L9", "JAM", "LB"]  # Fase 12: Línea A y Pantitlán L9 (Jamaica y LB van en las 13 y 15)


def nombre_objeto(archivo: str) -> str:
    """`LA-03-cercana/calle_0.obj` → `LA-03-cercana__calle_0`."""
    bloque, resto = archivo.split("/")
    return f"{bloque}__{resto.removesuffix('.obj')}"


def _importar(bpy, ruta: Path, nombre: str, centro):
    antes = set(bpy.data.objects)
    bpy.ops.wm.obj_import(filepath=str(ruta), forward_axis="NEGATIVE_Z", up_axis="Y")
    nuevos = [o for o in bpy.data.objects if o not in antes]
    assert nuevos, ruta
    if len(nuevos) > 1:  # vehículos: carrocería, vidrios y ruedas en una sola malla con varios materiales
        for o in bpy.data.objects:
            o.select_set(o in nuevos)
        bpy.context.view_layer.objects.active = nuevos[0]
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active if len(nuevos) > 1 else nuevos[0]
    ob.name = nombre
    ob.data.name = nombre
    # Juego (X, Y, Z) → Blender (X, −Z, Y), igual que generar.objeto.
    ob.location = (centro[0], -centro[2], centro[1])
    return ob


def _exportar(bpy, ruta: Path):
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=False, export_apply=False,
                              export_yup=True, export_materials="EXPORT", export_texcoords=True, export_normals=True)


def main():
    import bpy

    ap = argparse.ArgumentParser()
    ap.add_argument("--entrada", default=str(C.RAIZ / "build" / "ciudad"))
    a = ap.parse_args()
    entrada = Path(a.entrada)
    salida = entrada / "paquetes"
    salida.mkdir(parents=True, exist_ok=True)
    grupos: dict[str, list] = {}
    for corredor in CORREDORES_F12 + ["horizonte"]:
        man = json.loads((entrada / corredor / "manifiesto.json").read_text(encoding="utf-8"))
        for b in man["bloques"]:
            if corredor == "horizonte":
                clave = "horizonte-banda2" if b["capa"] == "horizonte" else "horizonte-banda3"
            else:
                clave = f"{corredor}-{b['capa']}"
            for x in b["archivos"]:
                grupos.setdefault(clave, []).append((entrada / corredor / x["archivo"], nombre_objeto(x["archivo"]),
                                                     x["centro_studs"], x["triangulos"]))
    vehiculos = C.RAIZ / "assets" / "ciudad" / "vehiculos"
    grupos["vehiculos"] = [(r, f"vehiculo__{r.stem}", (0.0, 0.0, 0.0), None) for r in sorted(vehiculos.glob("*.obj"))]
    indice = {}
    for clave, lista in sorted(grupos.items()):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        for ruta, nombre, centro, _ in lista:
            _importar(bpy, ruta, nombre, centro)
        destino = salida / f"{clave}.glb"
        _exportar(bpy, destino)
        indice[clave] = {"archivo": destino.name, "objetos": len(lista),
                         "triangulos": sum(t or 0 for *_, t in lista), "bytes": destino.stat().st_size}
        print(f"[paquetes] {clave}: {len(lista)} objetos, {destino.stat().st_size / 1e6:.1f} MB")
    (salida / "indice.json").write_text(json.dumps(indice, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
