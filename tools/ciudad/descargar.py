#!/usr/bin/env python3
"""Fase 11 · Descarga y recorte de las fuentes de la ciudad (§3.1).

- Overture Maps, tema buildings (ODbL; incluye las huellas ML de Microsoft, de OSM y de otras
  fuentes, con su procedencia): solo las cajas de los corredores. Se guarda compacto en
  datos/crudos/ciudad/overture-edificios.json.gz (lon/lat redondeados a 1e-6).
- Copernicus DEM GLO-30 (AWS, s3://copernicus-dem-30m): las teselas N19 W100 y N19 W099 se
  remuestrean a una malla de 150 m del valle (lon −99.80 a −98.55, lat 19.00 a 19.80) y se guardan
  como PNG de 16 bits con su metadatos (datos/crudos/ciudad/dem-valle-150m.png/.json). Los TIF
  originales quedan en build/dem/ (no se versionan).
- OSM: el extracto BBBike de la Fase 01 (tools/datos/descargar_osm.sh), no se versiona.
- INEGI (DSM − DTM): su host no está en la red permitida; queda documentado en FUENTE.md.

Uso (con el entorno de Blender, que trae pyarrow y tifffile):
  python tools/ciudad/descargar.py [--overture] [--dem]
"""
from __future__ import annotations

import argparse
import gzip
import json
import math
import os
import sys
import urllib.request
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corredores as C  # noqa: E402

RAIZ = C.RAIZ
SALIDA = RAIZ / "datos" / "crudos" / "ciudad"
BUILD = RAIZ / "build"
RELEASE = "2026-11-18.0"
BUCKET = "overturemaps-us-west-2"


def overture():
    import pyarrow.compute as pc
    import pyarrow.dataset as ds
    import pyarrow.fs as fs
    import shapely

    os.environ.setdefault("AWS_CA_BUNDLE", "/root/.ccr/ca-bundle.crt")
    s3 = fs.S3FileSystem(anonymous=True, region="us-west-2")
    ruta = f"{BUCKET}/release/{RELEASE}/theme=buildings/type=building/"
    datos = ds.dataset(ruta, filesystem=s3, format="parquet")
    edificios = {}
    for corredor in C.CORREDORES:
        xmin, ymin, xmax, ymax = C.caja(corredor)
        filtro = (
            (pc.field("bbox", "xmin") < xmax) & (pc.field("bbox", "xmax") > xmin)
            & (pc.field("bbox", "ymin") < ymax) & (pc.field("bbox", "ymax") > ymin)
        )
        tabla = datos.to_table(
            filter=filtro,
            columns=["id", "geometry", "height", "num_floors", "class", "subtype", "sources", "names"],
        )
        n0 = len(edificios)
        geoms = shapely.from_wkb(tabla.column("geometry").to_pylist())
        for i, fila in enumerate(tabla.to_pylist()):
            g = geoms[i]
            if g is None or g.is_empty:
                continue
            if g.geom_type == "MultiPolygon":
                g = max(g.geoms, key=lambda x: x.area)
            if g.geom_type != "Polygon":
                continue
            anillo = [[round(x, 6), round(y, 6)] for x, y in g.exterior.coords]
            fuentes = sorted({s.get("dataset") or "" for s in (fila["sources"] or [])})
            nombre = (fila["names"] or {}).get("primary") if fila["names"] else None
            edificios[fila["id"]] = {
                "a": anillo,
                "h": fila["height"],
                "n": fila["num_floors"],
                "c": fila["class"] or fila["subtype"],
                "f": fuentes,
                "nom": nombre,
            }
        print(f"[overture] {corredor}: {len(edificios) - n0} edificios nuevos ({len(tabla)} en la caja)")
    SALIDA.mkdir(parents=True, exist_ok=True)
    lista = [{"id": k, **v} for k, v in sorted(edificios.items())]
    datos_json = {
        "fuente": f"Overture Maps Foundation, release {RELEASE}, tema buildings (s3://{BUCKET})",
        "licencia": "ODbL 1.0 (huellas de OSM, Microsoft ML Building Footprints y otras fuentes abiertas)",
        "descarga": date.today().isoformat(),
        "cajas": {k: C.caja(k) for k in C.CORREDORES},
        "edificios": lista,
    }
    destino = SALIDA / "overture-edificios.json.gz"
    with gzip.GzipFile(destino, "wb", mtime=0) as f:
        f.write(json.dumps(datos_json, ensure_ascii=False, separators=(",", ":")).encode())
    print(f"[overture] {len(lista)} edificios → {destino} ({destino.stat().st_size // 1024} KB)")


DEM_CAJA = (-99.80, 19.00, -98.55, 19.80)  # lon_min, lat_min, lon_max, lat_max
DEM_PASO = 150.0  # m


def _minimo(a, r):
    """Mínimo en una ventana (2r + 1)² por desplazamientos (sin scipy)."""
    import numpy as np

    p = np.pad(a, r, mode="edge")
    out = a.copy()
    h, w = a.shape
    for dy in range(2 * r + 1):
        for dx in range(2 * r + 1):
            np.minimum(out, p[dy:dy + h, dx:dx + w], out=out)
    return out


def _maximo(a, r):
    import numpy as np

    p = np.pad(a, r, mode="edge")
    out = a.copy()
    h, w = a.shape
    for dy in range(2 * r + 1):
        for dx in range(2 * r + 1):
            np.maximum(out, p[dy:dy + h, dx:dx + w], out=out)
    return out


def dem():
    import numpy as np
    import tifffile
    from PIL import Image

    BUILD.mkdir(exist_ok=True)
    (BUILD / "dem").mkdir(exist_ok=True)
    teselas = {}
    for lon in (-100, -99):
        nombre = f"Copernicus_DSM_COG_10_N19_00_W{abs(lon):03d}_00_DEM"
        local = BUILD / "dem" / f"{nombre}.tif"
        if not local.exists():
            url = f"https://copernicus-dem-30m.s3.amazonaws.com/{nombre}/{nombre}.tif"
            print(f"[dem] descargando {url}")
            urllib.request.urlretrieve(url, local)
        teselas[lon] = tifffile.imread(local).astype("float32")
        print(f"[dem] {nombre}: {teselas[lon].shape}")
    lon0, lat0, lon1, lat1 = DEM_CAJA
    # Mosaico de 30 m (1″) recortado a la caja: fila 0 = latitud 20 (norte), columna 0 = lon_t.
    n = teselas[-100].shape[0]
    todo = np.concatenate([teselas[-100], teselas[-99]], axis=1)
    f0, f1 = int(round((20 - lat1) * n)), int(round((20 - lat0) * n))
    c0, c1 = int(round((lon0 + 100) * n)), int(round((lon1 + 100) * n))
    dsm = todo[f0:f1, c0:c1]
    # El GLO-30 es de superficie (edificios y árboles). Una apertura morfológica de 3 × 3 celdas
    # (~90 m: mínimo y luego máximo) quita lo más angosto que eso, torres y árboles sueltos, y
    # conserva las cimas de los cerros (con 210 m el Marqués perdía 80 m).
    terreno = _maximo(_minimo(dsm, 1), 1)
    # Paso a 150 m con el máximo de cada celda, para no recortar las cimas.
    latm = (lat0 + lat1) / 2
    ancho = int(round((lon1 - lon0) * 111_320 * math.cos(math.radians(latm)) / DEM_PASO))
    alto = int(round((lat1 - lat0) * 110_574 / DEM_PASO))
    filas = np.linspace(0, terreno.shape[0], alto + 1).astype(int)
    cols = np.linspace(0, terreno.shape[1], ancho + 1).astype(int)
    salida = np.maximum.reduceat(np.maximum.reduceat(terreno, filas[:-1], axis=0), cols[:-1], axis=1).astype("float32")
    minimo = float(np.floor(salida.min()))
    escala = 0.1  # 0.1 m por unidad: hasta 6 553 m sobre el mínimo
    entero = np.clip(np.round((salida - minimo) / escala), 0, 65535).astype("uint16")
    SALIDA.mkdir(parents=True, exist_ok=True)
    Image.fromarray(entero).save(SALIDA / "dem-valle-150m.png", optimize=True)
    meta = {
        "fuente": "Copernicus DEM GLO-30 (s3://copernicus-dem-30m), teselas N19 W100 y N19 W099",
        "licencia": "© DLR e.V. 2010-2014 y © Airbus Defence and Space GmbH 2014-2018, provisto bajo COPERNICUS por la Unión Europea y la ESA; uso libre con atribución",
        "descarga": date.today().isoformat(),
        "caja": DEM_CAJA,
        "paso_m": DEM_PASO,
        "ancho": ancho,
        "alto": alto,
        "altura_minima_m": minimo,
        "escala_m": escala,
        "altura_maxima_m": float(salida.max()),
        "nota": "fila 0 = norte; altura = minimo + valor × escala; terreno: apertura morfológica de 90 m sobre el DSM de 30 m (quita edificios y árboles sueltos) y máximo por celda de 150 m",
    }
    (SALIDA / "dem-valle-150m.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n")
    print(f"[dem] {ancho}×{alto}, {minimo:.0f}–{salida.max():.0f} m → dem-valle-150m.png")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--overture", action="store_true")
    ap.add_argument("--dem", action="store_true")
    a = ap.parse_args()
    todo = not (a.overture or a.dem)
    if a.overture or todo:
        overture()
    if a.dem or todo:
        dem()


if __name__ == "__main__":
    main()
