#!/usr/bin/env python3
"""Verificación independiente de la base generada (lee solo los archivos de salida)."""
import csv, json, sys, unicodedata, re
from collections import Counter
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
OFICIAL = {"1":20,"2":24,"3":21,"4":10,"5":13,"6":11,"7":14,"8":19,"9":12,"A":10,"B":21,"12":20}

def norm(s):
    s = unicodedata.normalize("NFKD", (s or "").lower())
    return re.sub(r"\s+", " ", "".join(c for c in s if not unicodedata.combining(c))).strip()

def main():
    est = json.loads((BASE / "estaciones.json").read_text(encoding="utf-8"))
    lineas = json.loads((BASE / "lineas.json").read_text(encoding="utf-8"))
    with open(BASE / "tramos.csv", encoding="utf-8") as f:
        tramos = list(csv.DictReader(f))
    with open(BASE / "correspondencias.csv", encoding="utf-8") as f:
        corr = list(csv.DictReader(f))
    errores = []
    if len(est) != 195: errores.append(f"estaciones={len(est)}")
    conteos = Counter(e["linea"] for e in est)
    for linea, n in OFICIAL.items():
        if conteos[linea] != n: errores.append(f"L{linea}={conteos[linea]}!={n}")
        ordenes = sorted(e["orden"] for e in est if e["linea"] == linea)
        if ordenes != list(range(1, n + 1)): errores.append(f"L{linea} órdenes {ordenes}")
    if len({e["id"] for e in est}) != 195: errores.append("ids duplicados")
    for e in est:
        if not e["nombre"]: errores.append(f"nombre vacío {e['id']}")
        if not (19.20 <= e["lat"] <= 19.65 and -99.35 <= e["lon"] <= -98.90):
            errores.append(f"fuera de área {e['id']}")
        for otra in e["lineas_correspondencia"]:
            pareja = [x for x in est if x["linea"] == otra and norm(x["nombre"]) == norm(e["nombre"])]
            if not pareja or e["linea"] not in pareja[0]["lineas_correspondencia"]:
                errores.append(f"correspondencia asimétrica {e['id']} L{otra}")
    if len(lineas) != 12: errores.append(f"lineas={len(lineas)}")
    if len(tramos) != 183: errores.append(f"tramos={len(tramos)}")
    if len(corr) != 28: errores.append(f"correspondencias={len(corr)}")
    print("conteos por línea:", dict(conteos))
    print("tipos:", dict(Counter(e["tipo_estacion"] for e in est)))
    print(f"estaciones={len(est)} lineas={len(lineas)} tramos={len(tramos)} correspondencias={len(corr)}")
    if errores:
        print("ERRORES:", errores); return 1
    print("VERIFICACIÓN OK")
    return 0

if __name__ == "__main__":
    sys.exit(main())
