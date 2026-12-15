#!/usr/bin/env python3
"""Fase 01 · Enriquecimiento de la base (idempotente).

- Estaciones: nivel_riel_m (vista-ciudad §3), vista_desde_anden (vista-ciudad §2), tipo de
  segmento OSM en el punto de la estación, y coordenadas de andén cuando OSM las da (H-24).
- Líneas: color_hex_secundario desde la ficha de Wikipedia guardada en crudos/ (H-25).
- ADN (H-26): los campos ADN viven en datos/adn/<id>.json y se aplican sobre estaciones.csv y
  estaciones.json. construir_base.py los regenera en null; después hay que correr este script.

Uso: python3 -I tools/datos/enriquecer.py [--migrar-adn]
     --migrar-adn: crea datos/adn/<id>.json desde los registros con ADN (se usa una sola vez).
"""
from __future__ import annotations

import csv
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import DATOS, Plano, Polilinea, trazas_sgirpc  # noqa: E402

CAMPOS_ADN = ["tipo_anden", "paleta_muros", "materiales", "cubierta", "arte_rasgos", "referencias_foto", "estado_adn"]
NIVEL_POR_CONSTRUCCION = {
    "Túnel Profundo": -25.0, "Túnel profundo": -25.0, "Subterráneo y Túnel profundo": -18.0,
    "Subterránea": -6.0, "Subterráneo": -6.0, "Superficie": 0.0, "Superficial": 0.0,
    "Elevada": 9.0, "Elevado": 9.0, "Sobre-Elevada": 15.0,
}
# Vista desde el andén con valor propio (ADN) para las estaciones de la rebanada.
VISTA_ADN = {
    "LA-01": ("cerrada", "ADN: nave subterránea con lucernario"),
    "LA-02": ("hibrida", "ADN: bóveda abierta por los costados"),
    "LA-03": ("hibrida", "ADN: bóveda abierta por los costados"),
    "L9-01": ("abierta", "ADN: costados abiertos a la ciudad"),
    "L4-02": ("hibrida", "ADN (provisional de familia): paneles bajos y lucernarios"),
    "L7-08": ("cerrada", "ADN: túnel profundo"),
}
NUEVOS_ESTACION = ["nivel_riel_m", "fuente_nivel", "vista_desde_anden", "fuente_vista", "segmento_osm",
                   "x_anden_m", "y_anden_m", "fuente_anden"]
# Andenes de OSM identificados en Pantitlán (tools/datos: inspección del extracto, 2026-12-15).
ANDENES_OSM = {
    "LA-01": ((6327 + 6315) / 2, (-1928 - 1904) / 2, "OSM: centro de los dos andenes laterales (w1105005092, w1105005093)"),
}


def leer(nombre: str) -> tuple[list[dict], list[str]]:
    with open(DATOS / nombre, encoding="utf-8") as f:
        r = csv.DictReader(f)
        return list(r), list(r.fieldnames or [])


def escribir(nombre: str, filas: list[dict], campos: list[str]) -> None:
    with open(DATOS / nombre, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=campos)
        w.writeheader()
        w.writerows(filas)


def vista_por_defecto(e: dict, segmento: str) -> tuple[str, str]:
    if e["id"] in VISTA_ADN:
        return VISTA_ADN[e["id"]]
    if e["tipo_estacion"] == "subterránea":
        return "cerrada", "por defecto: subterránea"
    if segmento == "trinchera":
        return "trinchera", "por defecto: segmento OSM en trinchera"
    if segmento == "cubierta":
        # En OSM covered=yes sobre la vía suele ser el techo de la estación: vista híbrida.
        return "hibrida", "por defecto: segmento OSM cubierto (techo de estación); por confirmar con foto"
    return "hibrida", "por defecto de familia (por confirmar con foto)"


def segmento_en(segmentos: list[dict], linea: str, s: float) -> str:
    for g in segmentos:
        if g["linea"] == linea and float(g["desde_m"]) <= s < float(g["hasta_m"]):
            return g["tipo"]
    return ""


def migrar_adn(estaciones: list[dict]) -> None:
    destino = DATOS / "adn"
    destino.mkdir(exist_ok=True)
    for e in estaciones:
        if e.get("estado_adn") and e["estado_adn"] != "pendiente":
            ficha = {"id": e["id"], "nombre": e["nombre"], "linea": e["linea"]}
            ficha.update({k: e.get(k) or None for k in CAMPOS_ADN})
            (destino / f"{e['id']}.json").write_text(json.dumps(ficha, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            print("ADN migrado:", e["id"])


def aplicar_adn(estaciones: list[dict]) -> int:
    n = 0
    for archivo in sorted((DATOS / "adn").glob("*.json")):
        if archivo.name == "esquema.json":
            continue
        ficha = json.loads(archivo.read_text(encoding="utf-8"))
        for e in estaciones:
            if e["id"] == ficha["id"]:
                for k in CAMPOS_ADN:
                    e[k] = ficha.get(k) or ""
                n += 1
    return n


def color_secundario(linea: str) -> str:
    ruta = DATOS / "crudos" / f"wikipedia_linea_{linea}.wikitext.txt"
    if not ruta.exists():
        return ""
    texto = ruta.read_text(encoding="utf-8")
    titulo = re.search(r"color_título\s*=\s*(#[0-9A-Fa-f]{6})", texto)
    fondo = re.search(r"color_fondo\s*=\s*(#[0-9A-Fa-f]{6})", texto)
    if titulo and fondo and titulo.group(1).upper() != fondo.group(1).upper():
        return titulo.group(1).upper()
    return ""


def main() -> None:
    estaciones, campos = leer("estaciones.csv")
    if "--migrar-adn" in sys.argv:
        migrar_adn(estaciones)
    segmentos, _ = leer("segmentos.csv")
    plano = Plano()
    trazas = {ln: Polilinea(p) for ln, p in trazas_sgirpc(plano).items()}
    for e in estaciones:
        s, _, _ = trazas[e["linea"]].proyectar(float(e["x_m"]), float(e["y_m"]))
        seg = segmento_en(segmentos, e["linea"], s)
        e["segmento_osm"] = seg
        e["nivel_riel_m"] = f"{NIVEL_POR_CONSTRUCCION[e['construccion_fuente']]:.1f}"
        e["fuente_nivel"] = "provisional por tipo de construcción (vista-ciudad §3)"
        e["vista_desde_anden"], e["fuente_vista"] = vista_por_defecto(e, seg)
        if e["id"] in ANDENES_OSM:
            x, y, f = ANDENES_OSM[e["id"]]
            e["x_anden_m"], e["y_anden_m"], e["fuente_anden"] = f"{x:.1f}", f"{y:.1f}", f
        else:
            e.setdefault("x_anden_m", "")
            e.setdefault("y_anden_m", "")
            e.setdefault("fuente_anden", "")
    n = aplicar_adn(estaciones)
    for c in NUEVOS_ESTACION:
        if c not in campos:
            campos.append(c)
    escribir("estaciones.csv", estaciones, campos)

    # estaciones.json: mismos campos, con tipos de la versión anterior.
    js = json.loads((DATOS / "estaciones.json").read_text(encoding="utf-8"))
    por_id = {e["id"]: e for e in estaciones}
    for r in js:
        e = por_id[r["id"]]
        for k in NUEVOS_ESTACION + CAMPOS_ADN:
            v = e.get(k, "")
            if k == "nivel_riel_m":
                r[k] = float(v)
            elif k in ("x_anden_m", "y_anden_m"):
                r[k] = float(v) if v else None
            else:
                r[k] = v if v != "" else None
    (DATOS / "estaciones.json").write_text(json.dumps(js, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    lineas, campos_l = leer("lineas.csv")
    for l in lineas:
        l["color_hex_secundario"] = color_secundario(l["linea"])
    if "color_hex_secundario" not in campos_l:
        campos_l.insert(campos_l.index("color_hex") + 1, "color_hex_secundario")
    escribir("lineas.csv", lineas, campos_l)
    jl = json.loads((DATOS / "lineas.json").read_text(encoding="utf-8"))
    for r in jl:
        r["color_hex_secundario"] = next(l["color_hex_secundario"] for l in lineas if l["linea"] == r["linea"]) or None
    (DATOS / "lineas.json").write_text(json.dumps(jl, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Estaciones enriquecidas: {len(estaciones)}; ADN aplicado: {n}; "
          f"color secundario: {[l['linea'] for l in lineas if l['color_hex_secundario']]}")


if __name__ == "__main__":
    main()
