#!/usr/bin/env python3
"""Fase 11 §3.2 · Comparación de fuentes por bloques de 500 m sobre cada corredor.

Para cada bloque (cadenamiento sobre el eje del corredor, capa cercana: hasta
RadioCorredorCiudadCercanaMetros a cada lado) y cada fuente («osm» y «fusion» de Overture):
- conteo de edificios (cobertura) y área construida sobre el área del bloque;
- huellas gigantes (> AreaHuellaGiganteM2), contadas como defecto (H-13, §9.2);
- alturas: fracción con dato propio (etiqueta o niveles) y mediana de la altura resultante;
- triángulos de la extrusión;
- en la fusión, el aporte de cada origen (OSM, Microsoft ML, Google).
Recomendación por bloque: la fuente con más cobertura sin aumentar los defectos de forma
desproporcionada. Escribe evidencia/fase-11/comparacion.json y comparacion.md (los renders del
parecido visual los agrega render.py).

Uso: python tools/ciudad/comparar.py
"""
from __future__ import annotations

import json
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "datos"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from geo import Plano, Polilinea  # noqa: E402

import alturas as A  # noqa: E402
import corredores as C  # noqa: E402
import fuentes as F  # noqa: E402

SALIDA = C.RAIZ / "evidencia" / "fase-11"
FUENTES = ["osm", "fusion"]
ORIGENES = ["OpenStreetMap", "Microsoft ML Buildings", "Google Open Buildings"]


def centro(e):
    xs = [p[0] for p in e["anillo"]]
    ys = [p[1] for p in e["anillo"]]
    return sum(xs) / len(xs), sum(ys) / len(ys)


def bloques(corredor: str) -> list[dict]:
    plano = Plano()
    eje = Polilinea([plano.xy(lon, lat) for lat, lon in C.puntos(corredor)])
    n = max(1, int(eje.longitud // C.BLOQUE) + (1 if eje.longitud % C.BLOQUE > 50 else 0))
    filas = [{"bloque": f"{corredor}-{i + 1:02d}", "s0": i * C.BLOQUE, "s1": min((i + 1) * C.BLOQUE, eje.longitud),
              "fuentes": {}} for i in range(n)]
    caja = C.caja(corredor, C.RADIO_CERCANA + 100)
    for fuente in FUENTES:
        por = [[] for _ in filas]
        for e in F.huellas(fuente, caja):
            x, y = centro(e)
            s, d, _ = eje.proyectar(x, y)
            # Fuera de los extremos del eje la proyección se pega a la punta: no cuenta.
            if d <= C.RADIO_CERCANA and 0 < s < eje.longitud:
                k = min(int(s // C.BLOQUE), n - 1)
                por[k].append(e)
        for f, lista in zip(filas, por):
            area_bloque = (f["s1"] - f["s0"]) * 2 * C.RADIO_CERCANA
            alturas = [A.altura(e, corredor) for e in lista]
            origen = {o: sum(1 for e in lista if e["origen"] == o) for o in ORIGENES}
            f["fuentes"][fuente] = {
                "edificios": len(lista),
                "cobertura": round(sum(e["area"] for e in lista) / area_bloque, 3),
                "gigantes": sum(1 for e in lista if e["area"] > C.AREA_GIGANTE),
                "con_altura": round(sum(1 for _, m in alturas if m != "regla") / max(len(lista), 1), 3),
                "altura_mediana_m": round(statistics.median([h for h, _ in alturas]), 1) if alturas else 0,
                "triangulos": sum(A.triangulos_extrusion(e) for e in lista),
                "origen": origen,
            }
    for f in filas:
        o, u = f["fuentes"]["osm"], f["fuentes"]["fusion"]
        # Fusión si cubre bastante más (los gigantes se parten en la generación, H-13); si cubren
        # casi lo mismo, OSM (curado a mano; la fusión ya lo contiene).
        mejor = "fusion" if u["edificios"] >= 1.15 * o["edificios"] else "osm"
        f["recomendada"] = mejor
    return filas


def main():
    SALIDA.mkdir(parents=True, exist_ok=True)
    resultado = {k: bloques(k) for k in C.CORREDORES}
    (SALIDA / "comparacion.json").write_text(json.dumps(resultado, ensure_ascii=False, indent=1) + "\n")
    L = ["# Comparación de fuentes de la ciudad (Fase 11 §3.2)", "",
         "Generado por `tools/ciudad/comparar.py`. Bloques de 500 m sobre el eje de cada corredor, capa",
         f"cercana (hasta {C.RADIO_CERCANA:.0f} m a cada lado). «Fusión» es Overture (OSM + Microsoft ML +",
         "Google Open Buildings, deduplicado). INEGI no se pudo descargar desde la nube (ver",
         "`datos/crudos/ciudad/FUENTE.md`). Las alturas casi nunca vienen en la fuente: se usa la regla de",
         "`tools/ciudad/alturas.py`.", ""]
    for k, filas in resultado.items():
        L += [f"## {C.CORREDORES[k]['nombre']} ({k})", "",
              "| Bloque | OSM edif. | Fusión edif. | OSM cobertura | Fusión cobertura | Gigantes OSM / fusión | Con altura OSM / fusión | Triángulos OSM / fusión | Fusión: OSM · MS · Google | Recomendada |",
              "|---|---|---|---|---|---|---|---|---|---|"]
        for f in filas:
            o, u = f["fuentes"]["osm"], f["fuentes"]["fusion"]
            og = u["origen"]
            L.append(f"| {f['bloque']} | {o['edificios']} | {u['edificios']} | {o['cobertura']:.0%} | {u['cobertura']:.0%} | "
                     f"{o['gigantes']} / {u['gigantes']} | {o['con_altura']:.0%} / {u['con_altura']:.0%} | "
                     f"{o['triangulos']:,} / {u['triangulos']:,} | {og['OpenStreetMap']} · {og['Microsoft ML Buildings']} · "
                     f"{og['Google Open Buildings']} | **{f['recomendada']}** |".replace(",", " "))
        tot = {fu: sum(f["fuentes"][fu]["edificios"] for f in filas) for fu in FUENTES}
        L += ["", f"Total en la capa cercana: OSM {tot['osm']}, fusión {tot['fusion']}. "
              f"Recomendada en {sum(1 for f in filas if f['recomendada'] == 'fusion')} de {len(filas)} bloques: fusión.", ""]
    (SALIDA / "comparacion.md").write_text("\n".join(L) + "\n")
    print("evidencia/fase-11/comparacion.md")


if __name__ == "__main__":
    main()
