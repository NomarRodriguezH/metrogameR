#!/usr/bin/env python3
"""Fase 12 · Módulos Luau generados desde los assets de ciudad (no se editan a mano).

- src/shared/DatosCiudadMallas.luau: por corredor de la Fase 12 (LA, L9) y el horizonte, cada
  malla con su nombre de objeto (`<bloque>__<material>_<k>`, el del paquete .glb), bloque, capa,
  material, color, centro y tamaño en studs y triángulos. ServicioCiudad coloca con esto las
  MeshParts importadas.
- src/shared/DatosCarriles.luau: carriles, cruces con semáforo, rutas peatonales, paraderos y
  andenes del CETRAM (studs del mundo, hipótesis A, F = 2) para Trafico y Personas.

No necesita Blender. Uso: python3 tools/ciudad/datos_luau.py
"""
from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
ASSETS = RAIZ / "assets" / "ciudad"
CORREDORES = ["LA", "L9", "JAM", "LB"]  # JAM desde la Fase 13
MALLAS = RAIZ / "src" / "shared" / "DatosCiudadMallas.luau"
CARRILES = RAIZ / "src" / "shared" / "DatosCarriles.luau"
CIELOS = RAIZ / "src" / "shared" / "DatosCielos.luau"
F, MPS = 2.0, 0.28


def n(v: float) -> str:
    r = round(float(v), 2)
    return str(int(r)) if r == int(r) else repr(r)


def texto(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def _hash(rutas) -> str:
    h = hashlib.sha256()
    for r in rutas:
        h.update(r.read_bytes())
    return h.hexdigest()[:16]


def mallas() -> None:
    rutas = [ASSETS / c / "manifiesto.json" for c in CORREDORES + ["horizonte"]]
    L = ["--!strict",
         "-- GENERADO por tools/ciudad/datos_luau.py: no editar a mano.",
         f"-- Hash de los manifiestos: {_hash(rutas)}.",
         "-- Mallas: { n = nombre, b = bloque, c = capa, m = material, h = color (hex),",
         "--          v = { cx, cy, cz, sx, sy, sz, triangulos } }",
         "-- Centro y tamaño en studs del mundo (hipótesis A, F = 2). El nombre es el del objeto en el",
         "-- paquete .glb que importa la sesión de Studio.",
         "",
         "return {"]
    L.append(f'    Meta = {{ hash = "{_hash(rutas)}", F = 2, metrosPorStud = 0.28, hipotesis = "A" }},')
    L.append("    Corredores = {")
    for c, ruta in zip(CORREDORES + ["horizonte"], rutas):
        man = json.loads(ruta.read_text(encoding="utf-8"))
        L.append(f"        {c if c != 'horizonte' else 'horizonte'} = {{")
        L.append("            Mallas = {")
        for b in man["bloques"]:
            for a in b["archivos"]:
                bloque, resto = a["archivo"].split("/")
                nombre = f"{bloque}__{resto.removesuffix('.obj')}"
                v = [*(n(x) for x in a["centro_studs"]), *(n(x) for x in a["tamano_studs"]), str(a["triangulos"])]
                L.append(f"                {{ n = {texto(nombre)}, b = {texto(bloque)}, c = {texto(b['capa'])}, "
                         f"m = {texto(a['material'])}, h = {texto(a['color'])}, v = {{ {', '.join(v)} }} }},")
        L.append("            },")
        L.append("        },")
    L += ["    },", "}", ""]
    MALLAS.write_text("\n".join(L), encoding="utf-8")


def _puntos(pts) -> str:
    return "{ " + ", ".join(n(v) for p in pts for v in p) + " }"


def carriles() -> None:
    rutas = [ASSETS / c / "carriles.json" for c in CORREDORES] + [ASSETS / c / "manifiesto.json" for c in CORREDORES]
    L = ["--!strict",
         "-- GENERADO por tools/ciudad/datos_luau.py: no editar a mano.",
         f"-- Hash de carriles y manifiestos: {_hash(rutas)}.",
         "-- Studs del mundo (hipótesis A, F = 2). Puntos aplanados: { x1, y1, z1, x2, y2, z2, … }.",
         "-- Carriles: { id, tipo, nombre, velocidad (studs/s), puntos }; un carril por sentido y carril,",
         "-- circulando en el sentido de sus puntos. Cruces: { x, y, z, ciclo (s), fase (s) }.",
         "-- Peatonales: { id, tipo, velocidad, puntos }. Paraderos: { x, y, z, rumbo }.",
         "-- Cetram: andenes del CETRAM como segmento { x0, y0, z0, x1, y1, z1 }.",
         "",
         "return {",
         f'    Meta = {{ hash = "{_hash(rutas)}" }},']
    for c in CORREDORES:
        d = json.loads((ASSETS / c / "carriles.json").read_text(encoding="utf-8"))
        est = json.loads((ASSETS / c / "manifiesto.json").read_text(encoding="utf-8"))["estadisticas"]
        L.append(f"    {c} = {{")
        L.append("        Carriles = {")
        for k in d["carriles"]:
            L.append(f"            {{ id = {texto(k['id'])}, tipo = {texto(k['tipo'] or '')}, nombre = {texto(k['nombre'])}, "
                     f"velocidad = {n(k['velocidad'])}, puntos = {_puntos(k['puntos'])} }},")
        L.append("        },")
        L.append("        Cruces = {")
        for k in d["cruces"]:
            L.append(f"            {{ {', '.join(n(v) for v in k['punto'])}, {n(k['ciclo'])}, {n(k['fase'])} }},")
        L.append("        },")
        L.append("        Peatonales = {")
        for k in d["peatonales"]:
            L.append(f"            {{ id = {texto(k['id'])}, tipo = {texto(k['tipo'])}, velocidad = {n(k['velocidad'])}, "
                     f"puntos = {_puntos(k['puntos'])} }},")
        L.append("        },")
        L.append("        Paraderos = {")
        for p in est.get("paraderos", []):
            L.append("            { " + ", ".join(n(v) for v in p) + " },")
        L.append("        },")
        L.append("        Cetram = {")
        for a, b in est.get("cetram_andenes", []) if isinstance(est.get("cetram_andenes"), list) else []:
            L.append("            { " + ", ".join(n(v) for v in (*a, *b)) + " },")
        L.append("        },")
        L.append("    },")
    # Medidas de los vehículos y la persona (OBJ en studs, X hacia adelante, origen en el eje
    # trasero): largo, alto, ancho y centro de la caja respecto al origen.
    L.append("    Vehiculos = {")
    for f in sorted((ASSETS / "vehiculos").glob("*.obj")):
        vs = [list(map(float, x.split()[1:4])) for x in f.read_text().splitlines() if x.startswith("v ")]
        mn = [min(v[i] for v in vs) for i in range(3)]
        mx = [max(v[i] for v in vs) for i in range(3)]
        tam = [mx[i] - mn[i] for i in range(3)]
        cen = [(mx[i] + mn[i]) / 2 for i in range(3)]
        L.append(f"        {f.stem} = {{ largo = {n(tam[0])}, alto = {n(tam[1])}, ancho = {n(tam[2])}, "
                 f"cx = {n(cen[0])}, cy = {n(cen[1])}, cz = {n(cen[2])} }},")
    L.append("    },")
    L += ["}", ""]
    CARRILES.write_text("\n".join(L), encoding="utf-8")


def cielos() -> None:
    """Variantes de cielo de respaldo (evidencia/fase-11/cielos.json) con la posición en el mundo
    de cada estación de referencia (compresión uniforme, como el horizonte)."""
    import csv

    ruta = RAIZ / "evidencia" / "fase-11" / "cielos.json"
    datos = json.loads(ruta.read_text(encoding="utf-8"))
    est = {r["id"]: (float(r["x_m"]), float(r["y_m"])) for r in csv.DictReader(open(RAIZ / "datos" / "estaciones.csv", encoding="utf-8"))}
    L = ["--!strict",
         "-- GENERADO por tools/ciudad/datos_luau.py desde evidencia/fase-11/cielos.json: no editar a mano.",
         f"-- Hash: {_hash([ruta])}. Por familia de cielo, cada variante (nombrada por su estación base)",
         "-- con las estaciones de referencia que cubre y su posición en el mundo { id, X, Z } (studs).",
         "",
         "return {"]
    for familia, r in datos["franjas"].items():
        L.append(f"    {familia} = {{")
        for v in r["variantes"]:
            pos = ", ".join(f"{{ id = {texto(e)}, x = {n(est[e][0] / F / MPS)}, z = {n(-est[e][1] / F / MPS)} }}" for e in v["posiciones"])
            L.append(f"        {{ base = {texto(v['base'])}, posiciones = {{ {pos} }} }},")
        L.append("    },")
    L += ["}", ""]
    CIELOS.write_text("\n".join(L), encoding="utf-8")


def main():
    mallas()
    carriles()
    cielos()
    for r in (MALLAS, CARRILES, CIELOS):
        try:
            subprocess.run(["stylua", str(r)], check=False, cwd=RAIZ)
        except FileNotFoundError:
            print("Aviso: StyLua no está en el PATH; formatea antes de entregar.")
        print(f"[datos] {r.relative_to(RAIZ)}: {r.stat().st_size / 1e3:.0f} kB")


if __name__ == "__main__":
    main()
