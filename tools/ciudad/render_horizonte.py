#!/usr/bin/env python3
"""Fase 11 §5c y §5e · Renders del horizonte y del relieve, y cielos de respaldo.

La escena es la de horizonte.construir (bandas 2 y 3, compresión uniforme con F incluida la
altura): desde un punto comprimido, lo lejano se ve con el mismo ángulo que en la realidad
(vista-ciudad §6.2.5). Las bandas 0 y 1 (corredor) no entran aquí: van en render.py.

- Vistas N4 (§5e y criterio 7): Canal de San Juan → Marqués y Estrella, Martín Carrera → Tepeyac,
  Universidad → Ajusco, Jamaica (L4 elevada) → Reforma.
- Cielos de respaldo (§5c): seis caras de 90° por franja (día, atardecer, noche) desde varias
  posiciones de la red; se mide la diferencia entre posiciones y se elige el número mínimo de
  variantes (agrupación voraz con un umbral de diferencia media por píxel).

La bruma es perspectiva aérea en el material: mezcla hacia el color del cielo con
1 − exp(−d / D), d la distancia real (studs × F × MetrosPorStud). Así el render no depende del
volumen de Cycles (lento) y se parece a Atmosphere de Roblox.

Uso: python tools/ciudad/render_horizonte.py [--vistas] [--cielos] [--lado 512]
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano  # noqa: E402

import corredores as C  # noqa: E402
import generar as Gen  # noqa: E402
import horizonte as H  # noqa: E402
import mapeo as M  # noqa: E402

MPS, F = M.MPS, M.F
SALIDA = C.RAIZ / "evidencia" / "fase-11"
CIELOS = C.RAIZ / "build" / "ciudad" / "cielos"

# Objetivos (lat, lon). Cimas de OSM (natural=peak); el Ajusco se toma del máximo del DEM.
OBJETIVOS = {
    "marques": (19.3784585, -99.0299945),
    "estrella": (19.3438439, -99.0904569),
    "tepeyac": "dem:19.4869825,-99.1157121,0.0008",  # cima de OSM sin cota en el DEM: máximo a ±600 m
    "ajusco": "dem:19.21,-99.26,0.0025",
    "reforma": (19.4246, -99.1743),  # Torre Reforma (datos/rascacielos.csv)
}

# Vistas: estación, altura de los ojos sobre el suelo (m reales), objetivo, campo de visión.
VISTAS = {
    "relieve-canal-marques": ("LA-03", 3.0, "marques", 50),
    "relieve-canal-estrella": ("LA-03", 3.0, "estrella", 50),
    "relieve-martin-tepeyac": ("L4-10", 3.0, "tepeyac", 60),
    "relieve-universidad-ajusco": ("L3-21", 3.0, "ajusco", 45),
    "horizonte-jamaica-reforma": ("L4-02", 12.0, "reforma", 40),
}

# Posiciones de referencia para los cielos (estaciones repartidas por la red).
POSICIONES_CIELO = ["LA-03", "L9-01", "L4-02", "LB-18", "L3-21", "L4-10", "L1-01", "L7-01"]

FRANJAS = {
    # cielo cenit, cielo horizonte, color de bruma, D de bruma (m reales), sol (elev°, azimut°, energía, color)
    "dia": ((0.30, 0.48, 0.78), (0.78, 0.83, 0.88), (0.76, 0.80, 0.85), 14000, (55, 200, 3.5, (1.0, 0.97, 0.92))),
    "atardecer": ((0.22, 0.27, 0.48), (0.98, 0.62, 0.36), (0.85, 0.62, 0.48), 11000, (6, 280, 2.5, (1.0, 0.62, 0.35))),
    "noche": ((0.008, 0.010, 0.025), (0.05, 0.045, 0.06), (0.06, 0.05, 0.06), 9000, (-20, 0, 0.0, (0.5, 0.6, 1.0))),
}


def _objetivo(dem, clave):
    v = OBJETIVOS[clave]
    if isinstance(v, str):
        la0, lo0, paso = (float(t) for t in v[4:].split(","))
        mejor = None
        for i in range(-20, 21):
            for j in range(-20, 21):
                la, lo = la0 + i * paso, lo0 + j * paso
                h = dem.altura(lo, la)
                if mejor is None or h > mejor[0]:
                    mejor = (h, la, lo)
        return mejor[1], mejor[2]
    return v


def _material_bruma(bpy, m, bruma, D, noche):
    """Reemplaza el árbol de nodos: color base (o emisión nocturna) mezclado hacia la bruma."""
    nt = m.node_tree
    base = tuple(m.diffuse_color)
    nt.nodes.clear()
    salida = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfDiffuse")
    bsdf.inputs["Color"].default_value = base
    superficie = bsdf.outputs[0]
    if m.name.startswith("alfombra_"):
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(str(C.RAIZ / "assets" / "ciudad" / "atlas" / "alfombra.png"), check_existing=True)
        tex.extension = "EXTEND"
        if m.name.startswith("alfombra_ladera"):
            mez = nt.nodes.new("ShaderNodeMix")
            mez.data_type = "RGBA"
            mez.inputs["Factor"].default_value = 0.5
            nt.links.new(tex.outputs["Color"], mez.inputs["A"])
            mez.inputs["B"].default_value = base
            nt.links.new(mez.outputs["Result"], bsdf.inputs["Color"])
        else:
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Color"])
        if noche:
            # Mar de luces: la densidad de techos (luminancia de la textura) por puntos de Voronoi.
            coord = nt.nodes.new("ShaderNodeTexCoord")
            vor = nt.nodes.new("ShaderNodeTexVoronoi")
            vor.inputs["Scale"].default_value = 1.0 / (45.0 / F / MPS)
            nt.links.new(coord.outputs["Object"], vor.inputs["Vector"])
            rampa = nt.nodes.new("ShaderNodeValToRGB")
            rampa.color_ramp.elements[0].color = (1.0, 0.72, 0.38, 1)
            rampa.color_ramp.elements[1].position = 0.14
            rampa.color_ramp.elements[1].color = (0, 0, 0, 1)
            nt.links.new(vor.outputs["Distance"], rampa.inputs["Fac"])
            dens = nt.nodes.new("ShaderNodeMix")
            dens.data_type = "RGBA"
            dens.blend_type = "MULTIPLY"
            nt.links.new(rampa.outputs["Color"], dens.inputs["A"])
            nt.links.new(tex.outputs["Color"], dens.inputs["B"])
            # Sin luces a menos de ~1.5 km reales: ahí dibuja la ciudad cercana, y un punto de
            # Voronoi junto a la cámara saldría como una mancha enorme.
            cam_d = nt.nodes.new("ShaderNodeCameraData")
            lejos = nt.nodes.new("ShaderNodeMapRange")
            lejos.inputs["From Min"].default_value = 1500.0 / F / MPS
            lejos.inputs["From Max"].default_value = 3000.0 / F / MPS
            nt.links.new(cam_d.outputs["View Distance"], lejos.inputs["Value"])
            apaga = nt.nodes.new("ShaderNodeMix")
            apaga.data_type = "RGBA"
            nt.links.new(lejos.outputs["Result"], apaga.inputs["Factor"])
            apaga.inputs["A"].default_value = (0, 0, 0, 1)
            nt.links.new(dens.outputs["Result"], apaga.inputs["B"])
            em = nt.nodes.new("ShaderNodeEmission")
            em.inputs["Strength"].default_value = 4.0
            nt.links.new(apaga.outputs["Result"], em.inputs["Color"])
            suma = nt.nodes.new("ShaderNodeAddShader")
            nt.links.new(bsdf.outputs[0], suma.inputs[0])
            nt.links.new(em.outputs[0], suma.inputs[1])
            superficie = suma.outputs[0]
    if noche:
        luz = None
        if m.name == "horizonte_fachada" or m.name.startswith("fachada"):
            img = bpy.data.images.load(str(C.RAIZ / "assets" / "ciudad" / "atlas" / "ventanas_noche.png"), check_existing=True)
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = img
            tex.interpolation = "Closest"
            luz = tex.outputs["Color"]
        if luz is not None:
            em = nt.nodes.new("ShaderNodeEmission")
            em.inputs["Strength"].default_value = 2.0
            nt.links.new(luz, em.inputs["Color"])
            suma = nt.nodes.new("ShaderNodeAddShader")
            nt.links.new(bsdf.outputs[0], suma.inputs[0])
            nt.links.new(em.outputs[0], suma.inputs[1])
            superficie = suma.outputs[0]
    cam = nt.nodes.new("ShaderNodeCameraData")
    escala = nt.nodes.new("ShaderNodeMath")
    escala.operation = "MULTIPLY"
    escala.inputs[1].default_value = -F * MPS / D
    nt.links.new(cam.outputs["View Distance"], escala.inputs[0])
    exp = nt.nodes.new("ShaderNodeMath")
    exp.operation = "EXPONENT"
    nt.links.new(escala.outputs[0], exp.inputs[0])
    fac = nt.nodes.new("ShaderNodeMath")
    fac.operation = "SUBTRACT"
    fac.inputs[0].default_value = 1.0
    nt.links.new(exp.outputs[0], fac.inputs[1])
    niebla = nt.nodes.new("ShaderNodeEmission")
    niebla.inputs["Color"].default_value = (*bruma, 1)
    mezcla = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(fac.outputs[0], mezcla.inputs[0])
    nt.links.new(superficie, mezcla.inputs[1])
    nt.links.new(niebla.outputs[0], mezcla.inputs[2])
    nt.links.new(mezcla.outputs[0], salida.inputs[0])


def _cielo(bpy, cenit, horizonte):
    mundo = bpy.data.worlds.new("Cielo")
    mundo.use_nodes = True
    nt = mundo.node_tree
    fondo = nt.nodes.get("Background")
    coord = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(coord.outputs["Generated"], sep.inputs[0])
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].position = 0.0
    rampa.color_ramp.elements[0].color = (*horizonte, 1)
    rampa.color_ramp.elements[1].position = 0.45
    rampa.color_ramp.elements[1].color = (*cenit, 1)
    nt.links.new(sep.outputs["Z"], rampa.inputs["Fac"])
    nt.links.new(rampa.outputs["Color"], fondo.inputs[0])
    fondo.inputs[1].default_value = 1.0
    bpy.context.scene.world = mundo


def escena(bpy, franja: str, lado: int, acu):
    cenit, horiz, bruma, D, (elev, azi, energia, color) = FRANJAS[franja]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 24
    sc.cycles.device = "CPU"
    sc.cycles.use_denoising = True  # OpenImageDenoise en CPU
    sc.view_settings.view_transform = "Standard"
    _cielo(bpy, cenit, horiz)
    if energia > 0:
        sol = bpy.data.lights.new("Sol", "SUN")
        sol.energy = energia
        sol.color = color
        so = bpy.data.objects.new("Sol", sol)
        so.rotation_euler = (math.radians(90 - elev), 0, math.radians(azi))
        sc.collection.objects.link(so)
    for (bloque, material) in sorted(acu.mallas):
        for k, malla in enumerate(acu.mallas[(bloque, material)]):
            if malla.t:
                Gen.objeto(bpy, f"{bloque}_{material}_{k}", malla, material)
    for m in bpy.data.materials:
        _material_bruma(bpy, m, bruma, D, franja == "noche")
    return sc


def _camara(bpy, pos, rot, fov, ancho, alto):
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = ancho, alto
    cam = bpy.data.cameras.new("Camara")
    cam.angle = math.radians(fov)
    cam.clip_start = 0.5
    cam.clip_end = 300000
    ob = bpy.data.objects.new("Camara", cam)
    sc.collection.objects.link(ob)
    ob.location = pos
    ob.rotation_euler = rot
    sc.camera = ob
    return ob


def _posicion(plano, dem, estacion, ojos):
    la, lo = C.estaciones()[estacion]
    X, _, Z = H.mundo(plano, lo, la)
    suelo = dem.relativa(lo, la)
    return (X, -Z, (suelo + ojos) / F / MPS), (la, lo)


def vistas(bpy, acu, plano, dem):
    sc = escena(bpy, "dia", 0, acu)
    hechas = []
    for nombre, (estacion, ojos, objetivo, fov) in VISTAS.items():
        pos, (la, lo) = _posicion(plano, dem, estacion, ojos)
        lat_o, lon_o = _objetivo(dem, objetivo)
        Xo, _, Zo = H.mundo(plano, lon_o, lat_o)
        dx, dy = Xo - pos[0], -Zo - pos[1]
        dist_real = math.hypot(dx, dy) * F * MPS
        h_obj = dem.relativa(lon_o, lat_o)
        # Inclinación: el horizonte un poco abajo del centro (o la cima, si sube más).
        ang_cima = math.degrees(math.atan2(h_obj - ojos, dist_real))
        vfov = math.degrees(2 * math.atan(math.tan(math.radians(fov) / 2) * 720 / 1280))
        incl = 90 + min(max(ang_cima * 0.6, vfov * 0.22), vfov * 0.4)  # horizonte en el tercio bajo
        rot = (math.radians(incl), 0, math.atan2(dy, dx) - math.pi / 2)
        ob = _camara(bpy, pos, rot, fov, 1280, 720)
        sc.render.filepath = str(SALIDA / f"fase11-{nombre}.png")
        bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(ob)
        hechas.append({"vista": nombre, "estacion": estacion, "objetivo": objetivo, "distancia_m": round(dist_real),
                       "altura_objetivo_sobre_valle_m": round(h_obj), "angulo_cima_grados": round(ang_cima, 2)})
        print(f"[horizonte] {nombre}: {dist_real:,.0f} m, cima {h_obj:.0f} m sobre el valle, {ang_cima:.2f}°")
    return hechas


CARAS = {  # Sky de Roblox: Ft (−Z del juego… se nombra por eje de Blender aquí) → rotaciones de cámara.
    "Ft": (90, 0, 0), "Bk": (90, 0, 180), "Lf": (90, 0, 90), "Rt": (90, 0, -90), "Up": (180, 0, 0), "Dn": (0, 0, 0),
}


def cielos(bpy, acu, plano, dem, lado: int, solo_variantes: bool = False):
    from PIL import Image
    import numpy as np

    CIELOS.mkdir(parents=True, exist_ok=True)
    resultado = {}
    elegidas = {}
    if solo_variantes:
        # Solo las variantes elegidas en la Fase 11 (cielos.json), para subirlas a Roblox.
        previo = json.loads((SALIDA / "cielos.json").read_text(encoding="utf-8"))
        elegidas = {f: [v["base"] for v in r["variantes"]] for f, r in previo["franjas"].items()}
    destino = CIELOS if not solo_variantes else CIELOS.parent / f"cielos-{lado}"
    for franja in FRANJAS:
        sc = escena(bpy, franja, lado, acu)
        mapas = {}
        for est in POSICIONES_CIELO:
            if est not in C.estaciones() or (solo_variantes and est not in elegidas.get(franja, [])):
                continue
            pos, _ = _posicion(plano, dem, est, 3.0)
            caras = []
            for cara, (rx, ry, rz) in CARAS.items():
                ob = _camara(bpy, pos, tuple(math.radians(v) for v in (rx, ry, rz)), 90, lado, lado)
                ruta = destino / franja / est / f"{cara}.png"
                ruta.parent.mkdir(parents=True, exist_ok=True)
                sc.render.filepath = str(ruta)
                bpy.ops.render.render(write_still=True)
                bpy.data.objects.remove(ob)
                if cara not in ("Up", "Dn"):
                    caras.append(np.asarray(Image.open(ruta).convert("RGB"), dtype=np.float32))
            mapas[est] = np.concatenate(caras, axis=1)
            print(f"[cielo] {franja} {est}")
        if not solo_variantes:
            resultado[franja] = _agrupar(mapas)
    return resultado


UMBRAL_DIFERENCIA = 6.0  # diferencia media por canal (0–255) en las cuatro caras laterales


def _agrupar(mapas):
    """Agrupación voraz: una posición nueva se une a la primera variante a menos del umbral."""
    import numpy as np

    variantes: list[dict] = []
    matriz = {}
    for est, img in mapas.items():
        matriz[est] = {o: round(float(np.abs(img - mapas[o]).mean()), 2) for o in mapas}
        for v in variantes:
            if matriz[est][v["base"]] < UMBRAL_DIFERENCIA:
                v["posiciones"].append(est)
                break
        else:
            variantes.append({"base": est, "posiciones": [est]})
    return {"variantes": variantes, "diferencias": matriz, "umbral": UMBRAL_DIFERENCIA}


def main():
    import bpy

    ap = argparse.ArgumentParser()
    ap.add_argument("--vistas", action="store_true")
    ap.add_argument("--cielos", action="store_true")
    ap.add_argument("--lado", type=int, default=256)
    ap.add_argument("--solo-variantes", action="store_true", help="solo las variantes de cielos.json (para subir)")
    a = ap.parse_args()
    Gen.COLORES.update(H.COLORES_HORIZONTE)
    acu, stats = H.construir()
    plano, dem = Plano(), H.DEM()
    informe = {"estadisticas": stats}
    if a.vistas:
        informe["vistas"] = vistas(bpy, acu, plano, dem)
        (SALIDA / "horizonte-vistas.json").write_text(json.dumps(informe, ensure_ascii=False, indent=1))
    if a.cielos:
        r = cielos(bpy, acu, plano, dem, a.lado, a.solo_variantes)
        if not a.solo_variantes:
            (SALIDA / "cielos.json").write_text(json.dumps({"lado": a.lado, "franjas": r}, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
