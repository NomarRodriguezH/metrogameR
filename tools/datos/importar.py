#!/usr/bin/env python3
"""Fase 02 · Importador: datos/ → módulos Luau generados en src/shared/.

Genera (no se editan a mano):
- src/shared/DatosRed.luau: líneas, 195 estaciones, tramos, correspondencias, segmentos,
  pasillos, terminales, referencias visuales, trazas de las 12 líneas (metros reales del plano
  local) y niveles por tipo de segmento.
- src/shared/DatosTrenes.luau: fichas de tren y de sistema de control.
- src/shared/DatosEscenarios.luau: escenarios de capacitación y códigos de falta (Fase 09B).
- src/shared/DatosVialidades.luau: vialidades de los corredores (plano local en metros).
- tests/datos/textos_esperados.json: textos exactos de la sección 11 de los requerimientos.

Valida antes de escribir; un error detiene la generación con «registro: campo: motivo».
Las coordenadas van en metros reales: la conversión a studs es de Escala (nunca aquí).

Uso: python3 -I tools/datos/importar.py
"""
from __future__ import annotations

import hashlib
import json
import math
import re
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import DATOS, RAIZ, Plano, Polilinea, leer_csv, trazas_sgirpc  # noqa: E402

SALIDA = RAIZ / "src" / "shared"
VERSION_ESQUEMA = 1
REBANADA = ["LA-01", "LA-02", "LA-03", "L9-01", "L7-08", "L4-02", "LB-17", "LB-18", "LB-19"]
LINEAS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]
CAJA_METRO = (19.20, 19.65, -99.35, -98.90)  # lat min, lat max, lon min, lon max
NIVEL_POR_TIPO_SEGMENTO = {"tunel": -6.0, "superficie": 0.0, "cubierta": 0.0, "trinchera": -3.0, "elevado": 9.0}
ENTEROS = {"orden", "anio_inauguracion", "num_estaciones", "num_lineas"}
BOOLEANOS = {"es_terminal", "es_correspondencia"}
LISTAS_PUNTO_Y_COMA = {"lineas_correspondencia", "lineas", "ids_estacion_linea"}


class ErrorValidacion(Exception):
    pass


def fallar(registro: str, campo: str, motivo: str) -> None:
    raise ErrorValidacion(f"{registro}: {campo}: {motivo}")


# ---------- serialización a Luau ----------
IDENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
RESERVADAS = {"and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local", "nil", "not",
              "or", "repeat", "return", "then", "true", "until", "while", "continue", "export", "type"}


def cadena(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "") + '"'


def numero(x: float) -> str:
    if isinstance(x, bool):
        return "true" if x else "false"
    if isinstance(x, int) or (isinstance(x, float) and x.is_integer() and abs(x) < 1e15):
        return str(int(x))
    return f"{x:.4f}".rstrip("0").rstrip(".")


def luau(v, sangria: int = 0) -> str:
    esp = "\t" * (sangria + 1)
    fin = "\t" * sangria
    if v is None:
        return "nil"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return numero(v)
    if isinstance(v, str):
        return cadena(v)
    if isinstance(v, list):
        if all(isinstance(x, (int, float)) and not isinstance(x, bool) for x in v):
            # listas numéricas en una línea (trazas)
            return "{ " + ", ".join(numero(x) for x in v) + " }" if v else "{}"
        if not v:
            return "{}"
        return "{\n" + "".join(f"{esp}{luau(x, sangria + 1)},\n" for x in v) + fin + "}"
    if isinstance(v, dict):
        items = [(k, x) for k, x in v.items() if x is not None]
        if not items:
            return "{}"
        partes = []
        for k, x in items:
            clave = k if (isinstance(k, str) and IDENT.match(k) and k not in RESERVADAS) else f"[{cadena(str(k))}]"
            partes.append(f"{esp}{clave} = {luau(x, sangria + 1)},\n")
        return "{\n" + "".join(partes) + fin + "}"
    raise TypeError(type(v))


def convertir(fila: dict) -> dict:
    """Convierte una fila de CSV a tipos; los vacíos quedan como None y se listan en `ausentes`."""
    r, ausentes = {}, []
    for k, v in fila.items():
        if v is None or v == "":
            r[k] = None
            ausentes.append(k)
        elif k in BOOLEANOS:
            r[k] = v == "True"
        elif k in ENTEROS:
            r[k] = int(float(v))
        elif k in LISTAS_PUNTO_Y_COMA:
            r[k] = [x for x in v.split(";") if x]
        else:
            try:
                r[k] = float(v) if re.fullmatch(r"-?\d+(\.\d+)?", v) else v
            except ValueError:
                r[k] = v
    if ausentes:
        r["ausentes"] = ausentes
    return r


# ---------- validaciones ----------
def validar(estaciones, tramos, correspondencias, segmentos, trazas_pl) -> None:
    ids = {e["id"] for e in estaciones}
    for i in REBANADA:
        if i not in ids:
            fallar(i, "id", "falta un id de la rebanada")
    for ln in LINEAS:
        es = sorted((e for e in estaciones if e["linea"] == ln), key=lambda e: int(e["orden"]))
        for n, e in enumerate(es, start=1):
            if int(e["orden"]) != n:
                fallar(e["id"], "orden", f"se esperaba {n}")
    for t in tramos:
        if float(t["distancia_traza_m"]) <= 0:
            fallar(t["id_tramo"], "distancia_traza_m", "no es positiva")
    for e in estaciones:
        lat, lon = float(e["lat"]), float(e["lon"])
        if not (CAJA_METRO[0] <= lat <= CAJA_METRO[1] and CAJA_METRO[2] <= lon <= CAJA_METRO[3]):
            fallar(e["id"], "lat/lon", "fuera del área metropolitana")
    por_id = {e["id"]: e for e in estaciones}
    for e in estaciones:
        for otra in [x for x in e["lineas_correspondencia"].split(";") if x]:
            pares = [x for x in estaciones if x["linea"] == otra and x["slug"] == e["slug"]]
            if not pares or e["linea"] not in pares[0]["lineas_correspondencia"].split(";"):
                fallar(e["id"], "lineas_correspondencia", f"correspondencia con {otra} no es simétrica")
    for i in REBANADA:
        e = por_id[i]
        _, d, _ = trazas_pl[e["linea"]].proyectar(float(e["x_m"]), float(e["y_m"]))
        if d > 30:
            fallar(i, "x_m/y_m", f"a {d:.0f} m de su traza (máximo 30)")
    for ln in LINEAS:
        seg = [g for g in segmentos if g["linea"] == ln]
        largo = trazas_pl[ln].longitud
        if not seg or abs(float(seg[-1]["hasta_m"]) - largo) > 15 or float(seg[0]["desde_m"]) != 0:
            fallar(f"línea {ln}", "segmentos", "no cubren la traza completa")
        for a, b in zip(seg, seg[1:]):
            if a["hasta_m"] != b["desde_m"]:
                fallar(f"línea {ln}", "segmentos", f"hueco o traslape en {a['hasta_m']} m")


def textos_esperados() -> dict:
    """Extrae los «…» de las secciones 11.1–11.5 de los requerimientos."""
    texto = (RAIZ / "docs" / "requerimientos-rebanada-prueba.md").read_text(encoding="utf-8")
    inicio = texto.index("## 11. HUD y textos exactos")
    fin = texto.index("## 12. Audio")
    seccion = texto[inicio:fin]
    salida, actual = {}, None
    for linea in seccion.splitlines():
        m = re.match(r"### (11\.\d)", linea)
        if m:
            actual = m.group(1)
            salida[actual] = []
        elif actual:
            salida[actual] += re.findall(r"«([^»]+)»", linea)
    return salida


FAMILIAS = {"A_superficie", "A_subterranea_terminal", "nueve_elevada_terminal", "cuatro_elevada",
            "siete_profunda", "b_simple"}
MATERIALES = {"Concrete", "Marble", "Metal", "Glass", "SmoothPlastic", "DiamondPlate", "Granite", "Slate", "Plastic",
              "Wood", "Brick", "CorrodedMetal", "Fabric", "Neon"}
CUBIERTAS = {"boveda_canon", "lucernario", "plafon_perforado", "losa_plana", "vigas_madera"}
COLUMNAS = {"triada_tubos", "porticada", "rectangular", "circular"}
ICONOS = {"espigas", "canoa", "banderas", "mazorca", "auditorio", "generico"}
HEX = re.compile(r"^#[0-9A-Fa-f]{6}$")


def adn_juego() -> dict:
    """Lee datos/adn/juego/*.json y valida sus campos (Fase 06 §3.2)."""
    salida = {}
    for p in sorted((DATOS / "adn" / "juego").glob("*.json")):
        d = json.loads(p.read_text(encoding="utf-8"))
        donde = f"adn/juego/{p.name}"
        if d.get("familia") not in FAMILIAS:
            raise ErrorValidacion(f"{donde}: familia: {d.get('familia')!r} no es una de {sorted(FAMILIAS)}")
        for k, v in d.get("paleta", {}).items():
            if not HEX.match(v):
                raise ErrorValidacion(f"{donde}: paleta.{k}: {v!r} no es un hex #RRGGBB")
        for k, v in d.get("materiales", {}).items():
            if v not in MATERIALES:
                raise ErrorValidacion(f"{donde}: materiales.{k}: {v!r} no es un Enum.Material conocido")
        if d.get("cubierta") not in CUBIERTAS:
            raise ErrorValidacion(f"{donde}: cubierta: {d.get('cubierta')!r}")
        if d.get("columnas", {}).get("tipo") not in COLUMNAS:
            raise ErrorValidacion(f"{donde}: columnas.tipo")
        if d.get("icono") not in ICONOS:
            raise ErrorValidacion(f"{donde}: icono: {d.get('icono')!r}")
        for prov in d.get("provisionales", []):
            if prov.get("tipo") not in ("familia", "por_confirmar") or not prov.get("foto"):
                raise ErrorValidacion(f"{donde}: provisionales: tipo o foto inválidos en {prov.get('campo')!r}")
        salida[d["id"]] = d
    return salida


def main() -> int:
    plano = Plano()
    trazas = trazas_sgirpc(plano)
    trazas_pl = {ln: Polilinea(p) for ln, p in trazas.items()}
    est_raw = leer_csv("estaciones.csv")
    tramos_raw = leer_csv("tramos.csv")
    corr_raw = leer_csv("correspondencias.csv")
    seg_raw = leer_csv("segmentos.csv")
    try:
        validar(est_raw, tramos_raw, corr_raw, seg_raw, trazas_pl)
    except ErrorValidacion as e:
        print(f"ERROR de validación: {e}", file=sys.stderr)
        return 1

    entradas = sorted([p for p in DATOS.glob("*.csv")] + [p for p in DATOS.glob("*.json")] + list((DATOS / "adn").glob("*.json"))
                      + list((DATOS / "adn" / "juego").glob("*.json"))
                      + list((DATOS / "trenes").glob("*.json")) + list((DATOS / "control").glob("*.json"))
                      + list((DATOS / "escenarios").glob("*.json"))
                      + list((DATOS / "vialidades").glob("*.geojson")) + [DATOS / "crudos" / "sgirpc_metro_lineas.geojson"])
    h = hashlib.sha256()
    for p in entradas:
        h.update(p.name.encode())
        h.update(p.read_bytes())
    hash_datos = h.hexdigest()[:16]
    hoy = date.today().isoformat()

    estaciones = {}
    for e in est_raw:
        r = convertir(e)
        estaciones[e["id"]] = r
    # ADN de juego (Fase 06): parámetros estructurados por estación para las familias.
    try:
        for id_, adn in adn_juego().items():
            if id_ not in estaciones:
                raise ErrorValidacion(f"adn/juego/{id_}.json: estación desconocida")
            estaciones[id_]["adn"] = adn
    except ErrorValidacion as e:
        print(f"ERROR de validación: {e}", file=sys.stderr)
        return 1
    lineas = {}
    for l in leer_csv("lineas.csv"):
        r = convertir(l)
        r["estaciones"] = [e["id"] for e in sorted((e for e in est_raw if e["linea"] == l["linea"]), key=lambda e: int(e["orden"]))]
        lineas[l["linea"]] = r
    tramos = {t["id_tramo"]: convertir(t) for t in tramos_raw}
    correspondencias = {c["slug"]: convertir(c) for c in corr_raw}
    segmentos = {}
    for g in seg_raw:
        segmentos.setdefault(g["linea"], []).append(convertir(g))
    pasillos = [convertir(p) for p in leer_csv("pasillos.csv")]
    referencias = {r["id"]: convertir(r) for r in leer_csv("referencias_visuales.csv")}
    terminales = {k: v for k, v in json.loads((DATOS / "terminales.json").read_text(encoding="utf-8")).items() if not k.startswith("_")}
    trazas_planas = {ln: [round(c, 1) for p in pts for c in p] for ln, pts in trazas.items()}

    datos_red = {
        "Meta": {"generado": hoy, "hashDatos": hash_datos, "versionEsquema": VERSION_ESQUEMA,
                 "origen": "Zócalo/Tenochtitlan (L2-13); x al oriente, y al norte; metros reales",
                 "fuentes": "SGIRPC CDMX, STC, Wikipedia (CC BY-SA), OpenStreetMap (ODbL); ver docs/atribuciones.md"},
        "Rebanada": REBANADA,
        "Lineas": lineas,
        "Estaciones": estaciones,
        "Tramos": tramos,
        "Correspondencias": correspondencias,
        "Segmentos": segmentos,
        "NivelPorTipoSegmento": NIVEL_POR_TIPO_SEGMENTO,
        "Pasillos": pasillos,
        "Terminales": terminales,
        "Referencias": referencias,
        "Trazas": trazas_planas,
    }
    encabezado = (f"--!strict\n-- GENERADO por tools/datos/importar.py el {hoy}: no editar a mano.\n"
                  f"-- Hash de los datos de origen: {hash_datos} · versión de esquema {VERSION_ESQUEMA}.\n"
                  "-- Coordenadas en metros reales del plano local; la conversión a studs es de Escala.\n")
    (SALIDA / "DatosRed.luau").write_text(encabezado + "\nreturn " + luau(datos_red) + " :: any\n", encoding="utf-8")

    trenes = {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((DATOS / "trenes").glob("*.json")) if p.name != "esquema.json"}
    control = {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((DATOS / "control").glob("*.json")) if p.name != "esquema.json"}
    (SALIDA / "DatosTrenes.luau").write_text(encabezado + "\nreturn " + luau({"Trenes": trenes, "Control": control}) + " :: any\n", encoding="utf-8")

    # Fase 09B: escenarios de capacitación y códigos de falta.
    escenarios = {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((DATOS / "escenarios").glob("*.json"))}
    faltas = json.loads((DATOS / "faltas.json").read_text(encoding="utf-8"))
    for idx, e in escenarios.items():
        for campo in ("id", "sentido", "destino", "modoInicial", "guion", "procedimiento", "fin"):
            if campo not in e:
                fallar(f"escenario {idx}", campo, "falta")
        ids = {gu["id"] for gu in e["guion"]}
        for pa in e["procedimiento"]:
            if pa.get("tras") and pa["tras"] not in ids:
                fallar(f"escenario {idx}", f"procedimiento.{pa['id']}.tras", f"no hay guion {pa['tras']}")
    # Datos heterogéneos (guion y acciones de forma libre): sin análisis de tipos en este módulo.
    encabezado_esc = encabezado.replace("--!strict", "--!nocheck", 1)
    (SALIDA / "DatosEscenarios.luau").write_text(encabezado_esc + "\nreturn " + luau({"Escenarios": escenarios, "Faltas": faltas}) + " :: any\n", encoding="utf-8")

    vialidades = {}
    for p in sorted((DATOS / "vialidades").glob("*.geojson")):
        d = json.loads(p.read_text(encoding="utf-8"))
        vias, semaforos = [], []
        for f in d["features"]:
            if f["geometry"]["type"] == "LineString":
                pts = [c for lo, la in f["geometry"]["coordinates"] for c in (round(v, 1) for v in plano.xy(lo, la))]
                pr = f["properties"]
                vias.append({"tipo": pr["highway"], "nombre": pr.get("name") or None, "carriles": pr["lanes"],
                             "carrilesInferido": pr["lanes_inferido"], "sentido": pr["oneway"],
                             "velocidad": pr["maxspeed"], "puente": pr.get("bridge") or None, "puntos": pts})
            else:
                lo, la = f["geometry"]["coordinates"]
                x, y = plano.xy(lo, la)
                semaforos += [round(x, 1), round(y, 1)]
        vialidades[p.stem] = {"vias": vias, "semaforos": semaforos}
    (SALIDA / "DatosVialidades.luau").write_text(encabezado + "\nreturn " + luau(vialidades) + " :: any\n", encoding="utf-8")

    (RAIZ / "tests" / "datos" / "textos_esperados.json").write_text(
        json.dumps(textos_esperados(), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    tam = {n: (SALIDA / n).stat().st_size for n in ("DatosRed.luau", "DatosTrenes.luau", "DatosVialidades.luau")}
    print(f"Importación OK · hash {hash_datos} · " + ", ".join(f"{n} {t / 1024:.0f} KB" for n, t in tam.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
