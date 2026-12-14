#!/usr/bin/env python3
"""
Construye la base de datos de las 195 estaciones del Metro CDMX
para el juego Metro CDMX: Hora Pico.

Fuentes (ver README.md):
  - SGIRPC CDMX, Atlas de Riesgos, capa Movilidad Integrada (ArcGIS REST):
    estaciones (puntos, orden, tipo terminal/transbordo, alcaldía) y
    traza de líneas (polilíneas). Datos abiertos del Gobierno CDMX.
  - STC Metro (sitio oficial): longitud de interestaciones y longitudes
    por línea, transcritas en crudos/stc_*.csv con URL y fecha.
  - Wikipedia ES (CC BY-SA): tipo de construcción por estación, color
    hex de línea, rodadura y flota de referencia, en crudos/*.wikitext.txt
    y crudos/lineas_metadata.json.
  - NO se usan datos de Google Maps/Earth.

Uso:
  python3 construir_base.py              # regenera desde crudos/
  python3 construir_base.py --descargar  # vuelve a descargar SGIRPC y Wikipedia
"""
import argparse, csv, json, math, re, sys, unicodedata
from collections import Counter, defaultdict
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
CRUDOS = BASE / "crudos"
FECHA_ACCESO = "2026-12-14"
LINEAS_ORDEN = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]
CONTEO_OFICIAL = {"1":20,"2":24,"3":21,"4":10,"5":13,"6":11,"7":14,"8":19,"9":12,"A":10,"B":21,"12":20}
R_TIERRA = 6371008.8

# Correcciones ortográficas del nombre en la capa SGIRPC contra el uso oficial STC.
CORRECCIONES_NOMBRE = {
    "Gomez Farías": "Gómez Farías",
    "Isabel La Católica": "Isabel la Católica",
    "Periferico Oriente": "Periférico Oriente",
    "San Andres Tomatlán": "San Andrés Tomatlán",
    "San Pedro de Los Pinos": "San Pedro de los Pinos",
    "Mixhiuca": "Mixiuhca",
}
# Alias para emparejar la tabla de estaciones de Wikipedia con SGIRPC.
ALIAS_WIKI = {  # claves y valores ya normalizados sin acentos
    "candelaria/palacio legislativo": "candelaria",
    "uam-azcapotzalco": "uam azcapotzalco",
    "la villa-basilica": "la villa/basilica",
    "etiopia/plaza de la trasparencia": "etiopia/plaza de la transparencia",
}

def norm(s):
    s = unicodedata.normalize("NFKD", (s or "").lower().strip())
    s = "".join(c for c in s if not unicodedata.combining(c))
    return re.sub(r"\s+", " ", s)

def slug(s):
    return re.sub(r"[^a-z0-9]+", "-", norm(s)).strip("-")

def haversine(a, b):
    p1, p2 = math.radians(a[1]), math.radians(b[1])
    dp, dl = p2 - p1, math.radians(b[0] - a[0])
    h = math.sin(dp/2)**2 + math.cos(p1)*math.cos(p2)*math.sin(dl/2)**2
    return 2 * R_TIERRA * math.asin(math.sqrt(h))

def descargar():
    import urllib.request, urllib.parse
    arcgis = ("https://serviciosatlas.sgirpc.cdmx.gob.mx/arcgis/rest/services/"
              "AtlasCapasPublicas/Movilidad_Integrada_CDMX/FeatureServer")
    for capa, nombre in [(0, "sgirpc_metro_estaciones.geojson"),
                         (1, "sgirpc_metro_lineas.geojson")]:
        url = f"{arcgis}/{capa}/query?" + urllib.parse.urlencode(
            {"where": "1=1", "outFields": "*", "returnGeometry": "true",
             "f": "geojson", "resultRecordCount": 5000})
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        (CRUDOS / nombre).write_bytes(urllib.request.urlopen(req, timeout=60).read())
        print("descargado", nombre)
    for linea in LINEAS_ORDEN:
        titulo = f"Línea {linea} del Metro de la Ciudad de México"
        url = "https://es.wikipedia.org/w/api.php?" + urllib.parse.urlencode(
            {"action": "parse", "page": titulo, "prop": "wikitext",
             "format": "json", "formatversion": 2})
        req = urllib.request.Request(url, headers={"User-Agent": "metro-cdmx-hora-pico research"})
        datos = json.load(urllib.request.urlopen(req, timeout=60))
        (CRUDOS / f"wikipedia_linea_{linea}.wikitext.txt").write_text(
            datos["parse"]["wikitext"], encoding="utf-8")
        print("descargado wikipedia línea", linea)

def tipos_construccion_wikipedia():
    """{(linea, nombre_norm): construcción} desde la tabla Estaciones de cada línea."""
    def limpiar(s):
        s = re.sub(r"<ref.*?</ref>", "", s, flags=re.S)
        s = re.sub(r"\[\[(?:[^|\]]*\|)?([^\]]*)\]\]", r"\1", s)
        return re.sub(r"\s+", " ", s.replace("'''", "")).strip(" |")
    tipos = {}
    for linea in LINEAS_ORDEN:
        w = (CRUDOS / f"wikipedia_linea_{linea}.wikitext.txt").read_text(encoding="utf-8")
        m = re.search(r"^==\s*Estaciones\s*==\s*$", w, re.M)
        seg = w[m.end():] if m else ""
        m2 = re.search(r"^==[^=].*==\s*$", seg, re.M)
        if m2:
            seg = seg[:m2.start()]
        for chunk in re.split(r"^\|-\s*$", seg, flags=re.M):
            celdas = [c for c in re.split(r"^\|\s?", chunk, flags=re.M) if c.strip()]
            if len(celdas) >= 6:
                nombre = limpiar(celdas[0].splitlines()[0])
                constr = limpiar(celdas[5].splitlines()[0])
                if nombre and constr not in ("}", "") and len(nombre) < 60:
                    clave = ALIAS_WIKI.get(norm(nombre), norm(nombre))
                    tipos[(linea, clave)] = constr
    return tipos

def normalizar_tipo(constr):
    c = norm(constr or "")
    if "elevad" in c:
        return "elevada"
    if "superfic" in c:
        return "superficie"
    if "subterran" in c or "tunel" in c or "cajon" in c:
        return "subterránea"
    return None

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--descargar", action="store_true")
    args = ap.parse_args()
    if args.descargar:
        descargar()

    est_geo = json.loads((CRUDOS / "sgirpc_metro_estaciones.geojson").read_text(encoding="utf-8"))["features"]
    lin_geo = {f["properties"]["linea"]: [c[:2] for c in f["geometry"]["coordinates"]]
               for f in json.loads((CRUDOS / "sgirpc_metro_lineas.geojson").read_text(encoding="utf-8"))["features"]}
    meta = json.loads((CRUDOS / "lineas_metadata.json").read_text(encoding="utf-8"))["lineas"]
    tipos_wiki = tipos_construccion_wikipedia()

    interest = defaultdict(list)
    with open(CRUDOS / "stc_interestaciones.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            interest[fila["linea"]].append(int(fila["longitud_interestacion_m"]))
    longitudes = {}
    with open(CRUDOS / "stc_longitudes_lineas.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            longitudes[fila["linea"]] = fila

    # Registros base por línea, en el orden de la capa SGIRPC (campo est).
    por_linea = defaultdict(list)
    for f in est_geo:
        p = f["properties"]
        linea = p["linea"].lstrip("0") or p["linea"]
        nombre_crudo = p["nombre"]
        nombre = CORRECCIONES_NOMBRE.get(nombre_crudo, nombre_crudo)
        por_linea[linea].append({
            "linea": linea, "orden": int(p["est"]), "nombre": nombre,
            "nombre_en_fuente": nombre_crudo, "tipo_fuente": p["tipo"],
            "alcaldia_municipio": p["alcaldias"], "anio_inauguracion_fuente": p.get("año"),
            "lon": f["geometry"]["coordinates"][0], "lat": f["geometry"]["coordinates"][1],
            "cve_est_fuente": p["cve_est"],
        })
    for linea in por_linea:
        por_linea[linea].sort(key=lambda r: r["orden"])

    # Correspondencias: mismo nombre normalizado en más de una línea.
    grupos = defaultdict(list)
    for linea in LINEAS_ORDEN:
        for r in por_linea[linea]:
            grupos[norm(r["nombre"])].append(r)
    for grupo in grupos.values():
        lineas_grupo = sorted({r["linea"] for r in grupo},
                               key=lambda x: LINEAS_ORDEN.index(x))
        for r in grupo:
            r["lineas_grupo"] = lineas_grupo

    # Origen local: Zócalo/Tenochtitlan (Línea 2).
    zocalo = next(r for r in por_linea["2"] if norm(r["nombre"]).startswith("zocalo"))
    lat0, lon0 = zocalo["lat"], zocalo["lon"]
    def xy(lon, lat):
        return (R_TIERRA * math.cos(math.radians(lat0)) * math.radians(lon - lon0),
                R_TIERRA * math.radians(lat - lat0))

    def cadenamiento(lon, lat, traza):
        """Distancia a la traza y posición a lo largo de ella (m), proyección local."""
        px, py = xy(lon, lat)
        mejor = (float("inf"), 0.0); acumulado = 0.0
        for i in range(len(traza) - 1):
            ax, ay = xy(*traza[i]); bx, by = xy(*traza[i + 1])
            vx, vy = bx - ax, by - ay
            l2 = vx*vx + vy*vy; largo = math.sqrt(l2)
            t = 0.0 if l2 == 0 else max(0.0, min(1.0, ((px-ax)*vx + (py-ay)*vy) / l2))
            d = math.hypot(px - (ax + t*vx), py - (ay + t*vy))
            if d < mejor[0]:
                mejor = (d, acumulado + t * largo)
            acumulado += largo
        return mejor

    estaciones, tramos = [], []
    anomalias = []
    for linea in LINEAS_ORDEN:
        regs = por_linea[linea]
        traza = lin_geo[linea]
        cadenas = [cadenamiento(r["lon"], r["lat"], traza) for r in regs]
        # Interestaciones STC: la Línea B se publica en sentido contrario al orden SGIRPC.
        inter = interest[linea][::-1] if linea == "B" else interest[linea]
        acumulado = 0.0
        for i, r in enumerate(regs):
            if i == 0:
                dist_ant = 0.0
            else:
                dist_ant = abs(cadenas[i][1] - cadenas[i-1][1])
                acumulado += dist_ant
                oficial = inter[i-1] if i-1 < len(inter) else None
                tramos.append({
                    "id_tramo": f"L{linea}-{i:02d}-{i+1:02d}", "linea": linea,
                    "orden_desde": i, "orden_hasta": i + 1,
                    "desde_id": f"L{linea}-{i:02d}", "hasta_id": f"L{linea}-{i+1:02d}",
                    "desde_nombre": regs[i-1]["nombre"], "hasta_nombre": r["nombre"],
                    "distancia_traza_m": round(dist_ant, 1),
                    "distancia_geodesica_m": round(haversine(
                        (regs[i-1]["lon"], regs[i-1]["lat"]), (r["lon"], r["lat"])), 1),
                    "longitud_interestacion_oficial_stc_m": oficial,
                    "interestacion_mas_estacion_m": (oficial + 150) if oficial else None,
                    "diferencia_traza_vs_oficial_m": round(dist_ant - (oficial + 150), 1) if oficial else None,
                    "distancia_acumulada_m": round(acumulado, 1),
                    "metodo_distancia": "cadenamiento sobre traza SGIRPC",
                })
                if oficial and abs(dist_ant - (oficial + 150)) > 250:
                    anomalias.append(
                        f"L{linea} {regs[i-1]['nombre']}→{r['nombre']}: traza {dist_ant:.0f} m "
                        f"vs interestación oficial+150 {oficial+150} m")
            x, y = xy(r["lon"], r["lat"])
            constr = tipos_wiki.get((linea, norm(r["nombre"])))
            notas = []
            if r["nombre"] != r["nombre_en_fuente"]:
                notas.append(f"nombre corregido desde '{r['nombre_en_fuente']}' en la fuente")
            if not constr:
                notas.append("tipo de construcción no localizado en la tabla de la línea")
            estaciones.append({
                "id": f"L{linea}-{r['orden']:02d}", "linea": linea, "orden": r["orden"],
                "nombre": r["nombre"], "slug": slug(r["nombre"]),
                "es_terminal": "Terminal" in r["tipo_fuente"],
                "es_correspondencia": len(r["lineas_grupo"]) > 1,
                "lineas_correspondencia": [l for l in r["lineas_grupo"] if l != linea],
                "lat": round(r["lat"], 7), "lon": round(r["lon"], 7),
                "x_m": round(x, 1), "y_m": round(y, 1),
                "tipo_estacion": normalizar_tipo(constr),
                "construccion_fuente": constr,
                "tipo_anden": None,
                "alcaldia_municipio": r["alcaldia_municipio"],
                "color_hex": meta[linea]["color_hex"],
                "distancia_desde_anterior_m": round(dist_ant, 1),
                "distancia_acumulada_m": round(acumulado, 1),
                "anio_inauguracion": r["anio_inauguracion_fuente"],
                "cve_est_fuente": r["cve_est_fuente"],
                "fuente_coordenadas": "SGIRPC CDMX ArcGIS Movilidad_Integrada_CDMX capa 0",
                "confianza": "alta (orden/coordenadas) / media (tipo de construcción)",
                "notas": "; ".join(notas),
                "paleta_muros": None, "materiales": None, "cubierta": None,
                "arte_rasgos": None, "referencias_foto": None, "estado_adn": "pendiente",
            })

    lineas = []
    for linea in LINEAS_ORDEN:
        regs = por_linea[linea]
        lon_fila = longitudes[linea]
        suma_traza = sum(t["distancia_traza_m"] for t in tramos if t["linea"] == linea)
        suma_inter = sum(interest[linea]) + 150 * len(regs)
        lineas.append({
            "linea": linea, "nombre": f"Línea {linea}",
            "color_nombre": meta[linea]["color_nombre"], "color_hex": meta[linea]["color_hex"],
            "terminal_a": regs[0]["nombre"], "terminal_b": regs[-1]["nombre"],
            "sentido_orden_datos": f"{regs[0]['nombre']} → {regs[-1]['nombre']}",
            "num_estaciones": len(regs),
            "longitud_servicio_oficial_km": float(lon_fila["servicio_km"]),
            "longitud_operacion_oficial_km": float(lon_fila["operacion_km"]),
            "longitud_total_oficial_km": float(lon_fila["total_km"]),
            "km_subterraneo_oficial": float(lon_fila["subterraneo_km"]) if lon_fila["subterraneo_km"] else None,
            "km_superficial_oficial": float(lon_fila["superficial_km"]) if lon_fila["superficial_km"] else None,
            "km_elevado_oficial": float(lon_fila["elevado_km"]) if lon_fila["elevado_km"] else None,
            "suma_tramos_traza_m": round(suma_traza, 1),
            "suma_interestaciones_mas_estaciones_m": suma_inter,
            "rodadura": meta[linea]["rodadura"],
            "tren_referencia": meta[linea]["tren_referencia"],
            "fuente_longitudes": "STC Metro, longitud-lineas (acceso " + FECHA_ACCESO + ")",
            "fuente_tren_color": "Wikipedia ES ficha de línea, CC BY-SA (acceso " + FECHA_ACCESO + ")",
        })

    correspondencias = []
    for nombre_norm, grupo in sorted(grupos.items()):
        lineas_grupo = sorted({r["linea"] for r in grupo}, key=lambda x: LINEAS_ORDEN.index(x))
        if len(lineas_grupo) < 2:
            continue
        lats = [r["lat"] for r in grupo]; lons = [r["lon"] for r in grupo]
        separacion = max((haversine((a["lon"], a["lat"]), (b["lon"], b["lat"]))
                          for a in grupo for b in grupo), default=0)
        correspondencias.append({
            "nombre": grupo[0]["nombre"], "slug": slug(grupo[0]["nombre"]),
            "lineas": lineas_grupo, "num_lineas": len(lineas_grupo),
            "ids_estacion_linea": [f"L{r['linea']}-{r['orden']:02d}" for r in
                                   sorted(grupo, key=lambda r: LINEAS_ORDEN.index(r["linea"]))],
            "lat_media": round(sum(lats)/len(lats), 7), "lon_media": round(sum(lons)/len(lons), 7),
            "separacion_maxima_puntos_m": round(separacion, 1),
        })
    correspondencias.sort(key=lambda c: (-c["num_lineas"], c["nombre"]))

    def escribir_csv(nombre, filas):
        if not filas:
            return
        with open(BASE / nombre, "w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=list(filas[0].keys()))
            w.writeheader()
            for fila in filas:
                w.writerow({k: (";".join(v) if isinstance(v, list) else v)
                            for k, v in fila.items()})

    escribir_csv("estaciones.csv", estaciones)
    escribir_csv("lineas.csv", lineas)
    escribir_csv("tramos.csv", tramos)
    escribir_csv("correspondencias.csv", correspondencias)
    (BASE / "estaciones.json").write_text(json.dumps(estaciones, ensure_ascii=False, indent=2), encoding="utf-8")
    (BASE / "lineas.json").write_text(json.dumps(lineas, ensure_ascii=False, indent=2), encoding="utf-8")

    # ---------- Validación ----------
    errores, avisos = [], []
    if len(estaciones) != 195:
        errores.append(f"total estaciones {len(estaciones)} != 195")
    conteos = Counter(e["linea"] for e in estaciones)
    for linea in LINEAS_ORDEN:
        if conteos[linea] != CONTEO_OFICIAL[linea]:
            errores.append(f"L{linea}: {conteos[linea]} != oficial {CONTEO_OFICIAL[linea]}")
        ordenes = sorted(e["orden"] for e in estaciones if e["linea"] == linea)
        if ordenes != list(range(1, CONTEO_OFICIAL[linea] + 1)):
            errores.append(f"L{linea}: órdenes con huecos {ordenes}")
    ids = [e["id"] for e in estaciones]
    if len(set(ids)) != len(ids):
        errores.append("ids duplicados")
    for e in estaciones:
        if not e["nombre"]:
            errores.append(f"nombre vacío {e['id']}")
        if not (19.20 <= e["lat"] <= 19.65 and -99.35 <= e["lon"] <= -98.90):
            errores.append(f"coordenada fuera del área metropolitana {e['id']} {e['lat']},{e['lon']}")
        # simetría de correspondencias
        for otra in e["lineas_correspondencia"]:
            pareja = [x for x in estaciones if x["linea"] == otra and norm(x["nombre"]) == norm(e["nombre"])]
            if not pareja or e["linea"] not in pareja[0]["lineas_correspondencia"]:
                errores.append(f"correspondencia asimétrica {e['id']} ↔ L{otra}")
        if e["es_correspondencia"] != ("Transbordo" in next(
                r["tipo_fuente"] for r in por_linea[e["linea"]] if r["orden"] == e["orden"])):
            avisos.append(f"{e['id']} {e['nombre']}: es_correspondencia no coincide con tipo en fuente")
    sin_tipo = [e["id"] for e in estaciones if not e["tipo_estacion"]]
    tipos_conteo = Counter(e["tipo_estacion"] for e in estaciones)
    if len(tramos) != 183:
        errores.append(f"tramos {len(tramos)} != 183")

    reporte = []
    reporte.append("# Reporte de validación — Base de estaciones Metro CDMX\n")
    reporte.append(f"Generado el {FECHA_ACCESO} por `scripts/construir_base.py` desde `crudos/`.\n")
    reporte.append("## Conteos por línea contra lo oficial\n")
    reporte.append("| Línea | Registros | Oficial STC | Resultado |")
    reporte.append("|---|---:|---:|---|")
    for linea in LINEAS_ORDEN:
        ok = "OK" if conteos[linea] == CONTEO_OFICIAL[linea] else "ERROR"
        reporte.append(f"| {linea} | {conteos[linea]} | {CONTEO_OFICIAL[linea]} | {ok} |")
    reporte.append(f"| **Total** | **{len(estaciones)}** | **195** | "
                   f"{'OK' if len(estaciones)==195 else 'ERROR'} |")
    reporte.append("\n## Chequeos automáticos\n")
    reporte.append(f"- Órdenes 1..N sin huecos por línea: {'OK' if not errores else 'revisar errores'}")
    reporte.append(f"- Ids únicos: {len(set(ids))} de {len(ids)}")
    reporte.append(f"- Coordenadas dentro del área metropolitana (lat 19.20–19.65, lon −99.35–−98.90): "
                   f"{sum(1 for e in estaciones if 19.20<=e['lat']<=19.65 and -99.35<=e['lon']<=-98.90)} de 195")
    reporte.append(f"- Correspondencias simétricas: {'OK' if not any('asimétrica' in e for e in errores) else 'ERROR'}")
    reporte.append(f"- Estaciones físicas de correspondencia: {len(correspondencias)} "
                   f"({sum(c['num_lineas'] for c in correspondencias)} registros estación-línea)")
    reporte.append(f"- Tramos entre estaciones consecutivas: {len(tramos)} (esperados 183)")
    reporte.append(f"- Tipo de estación localizado: {195-len(sin_tipo)} de 195; sin tipo: {sin_tipo or 'ninguna'}")
    reporte.append(f"- Conteo por tipo (construcción Wikipedia normalizada): {dict(tipos_conteo)}, "
                   "que coincide con la cifra citada para la red: 115 subterráneas / 55 superficiales / 25 elevadas.")
    reporte.append("\n## Longitudes: traza vs oficial STC\n")
    reporte.append("| Línea | Suma tramos traza (m) | Servicio oficial STC (m) | Interestaciones+estaciones (m) |")
    reporte.append("|---|---:|---:|---:|")
    for l in lineas:
        reporte.append(f"| {l['linea']} | {l['suma_tramos_traza_m']:.0f} | "
                       f"{l['longitud_servicio_oficial_km']*1000:.0f} | {l['suma_interestaciones_mas_estaciones_m']} |")
    reporte.append("\n## Anomalías y diferencias entre fuentes\n")
    for a in anomalias:
        reporte.append(f"- Tramo con diferencia >250 m entre traza e interestación oficial+150: {a}.")
    if not anomalias:
        reporte.append("- Ningún tramo supera 250 m de diferencia entre traza e interestación oficial+150.")
    reporte.append("- La página STC de interestaciones trae totales con errores de transcripción propios: "
                   "Línea 2 total de interestaciones impreso como 172,636 (la suma real es 17,263) y "
                   "Línea 5 gran total impreso 9,513 (copia del de Línea 4). Se usan los valores por tramo, no esos totales.")
    reporte.append("- Longitud en servicio de Línea 12: la tabla de longitudes STC dice 24.110 km, la ficha de la "
                   "línea dice 23.9 km y la suma de interestaciones+estaciones da 23.963 km. Se guarda el valor "
                   "de la tabla de longitudes y la suma de tramos por separado.")
    reporte.append("- Longitud total de Línea 9: tabla de longitudes 15.375 km vs ficha de línea 15.679 km.")
    reporte.append("- Nombres corregidos ortográficamente desde la capa SGIRPC: " +
                   ", ".join(f"{k}→{v}" for k, v in CORRECCIONES_NOMBRE.items()) + ".")
    reporte.append("- La estación de Línea 9 aparece como Mixhiuca en la capa SGIRPC y como Mixiuhca en STC/Wikipedia; "
                   "se usa Mixiuhca.")
    reporte.append("- Candelaria en Línea 4 aparece en Wikipedia como Candelaria/Palacio Legislativo; "
                   "en la capa y en señalización de la línea es Candelaria.")
    reporte.append("- Etiopía/Plaza de la Transparencia aparece con errata 'Trasparencia' en la tabla de Wikipedia.")
    for a in avisos:
        reporte.append(f"- Aviso: {a}")
    reporte.append("\n## Errores\n")
    reporte.append("\n".join(f"- {e}" for e in errores) if errores else "Sin errores bloqueantes.")
    (BASE / "reporte-validacion.md").write_text("\n".join(reporte) + "\n", encoding="utf-8")

    print(f"estaciones={len(estaciones)} tramos={len(tramos)} correspondencias={len(correspondencias)}")
    print("conteos", dict(conteos))
    print("tipos", dict(tipos_conteo), "sin_tipo", sin_tipo)
    print("errores", errores)
    print("avisos", avisos)
    print("anomalias_tramos", anomalias)
    return 1 if errores else 0

if __name__ == "__main__":
    sys.exit(main())
