"""Pruebas N2 de la Fase 01 (docs/fases/fase-01-datos-v2.md §6)."""
import csv
import copy
import json
import math
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DATOS = RAIZ / "datos"
sys.path.insert(0, str(RAIZ / "tools" / "datos"))
import enriquecer  # noqa: E402
from geo import Plano, Polilinea, trazas_sgirpc  # noqa: E402

LINEAS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "12"]
TIPOS = {"tunel", "superficie", "trinchera", "cubierta", "elevado"}
CATEGORIA = {"tunel": "subterraneo", "superficie": "superficial", "trinchera": "superficial", "cubierta": "superficial", "elevado": "elevado"}
# Excepción documentada en datos/reporte-validacion.md (sección v2): OSM mapea toda la Línea 4
# como elevada; la base y el STC dan 1.31 km a nivel de calle (Candelaria y Martín Carrera).
EXCEPCIONES_TOLERANCIA = {("4", "superficial"), ("4", "elevado")}
TOLERANCIA_PUNTOS = 10.0  # puntos porcentuales; las vías de maniobra de terminales pesan en la cifra oficial


def leer(nombre):
    with open(DATOS / nombre, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def test_segmentos_cubren_cada_linea_sin_huecos():
    seg = leer("segmentos.csv")
    plano = Plano()
    trazas = trazas_sgirpc(plano)
    for ln in LINEAS:
        s = [g for g in seg if g["linea"] == ln]
        assert s, ln
        assert float(s[0]["desde_m"]) == 0, ln
        for a, b in zip(s, s[1:]):
            assert a["hasta_m"] == b["desde_m"], (ln, a, b)
        assert abs(float(s[-1]["hasta_m"]) - Polilinea(trazas[ln]).longitud) < 15, ln
        for g in s:
            assert g["tipo"] in TIPOS, g
            assert g["fuente"], g


def test_proporcion_por_tipo_dentro_de_tolerancia_o_excepcion():
    """Compara proporciones, no km: el STC suma longitud de operación (con vías de maniobra) y la
    traza mide la de servicio entre terminales."""
    seg = leer("segmentos.csv")
    oficial = {l["linea"]: l for l in leer("lineas.csv")}
    for ln in LINEAS:
        km = {"subterraneo": 0.0, "superficial": 0.0, "elevado": 0.0}
        for g in seg:
            if g["linea"] == ln:
                km[CATEGORIA[g["tipo"]]] += (float(g["hasta_m"]) - float(g["desde_m"])) / 1000
        of = {c: float(oficial[ln][f"km_{c}_oficial"] or 0) for c in km}
        tot, tot_of = sum(km.values()), sum(of.values())
        for cat in km:
            if (ln, cat) in EXCEPCIONES_TOLERANCIA:
                continue
            p, p_of = 100 * km[cat] / tot, 100 * of[cat] / tot_of
            assert abs(p - p_of) <= TOLERANCIA_PUNTOS, (ln, cat, round(p, 1), round(p_of, 1))


def test_portal_del_tunel_linea_a_entre_pantitlan_y_agricola():
    seg = [g for g in leer("segmentos.csv") if g["linea"] == "A"]
    fin_tunel = 0.0
    for g in seg:  # tramo de túnel continuo desde Pantitlán (puede venir de varias fuentes)
        if g["tipo"] != "tunel":
            break
        fin_tunel = float(g["hasta_m"])
    assert 900 < fin_tunel < 1400, fin_tunel  # LA-01-02 mide 1556.4 m
    assert seg[0]["tipo"] == "tunel"


def test_linea_9_baja_a_tunel_entre_velodromo_y_mixiuhca():
    seg = [g for g in leer("segmentos.csv") if g["linea"] == "9"]
    assert seg[0]["tipo"] == "elevado"
    primer_tunel = next(float(g["desde_m"]) for g in seg if g["tipo"] == "tunel")
    assert 3740 < primer_tunel < 4770, primer_tunel  # Velódromo 3740 m, Mixiuhca 4770 m


def test_estaciones_con_nivel_y_vista():
    est = leer("estaciones.csv")
    assert len(est) == 195
    for e in est:
        float(e["nivel_riel_m"])
        assert e["vista_desde_anden"] in {"abierta", "hibrida", "cubierta", "trinchera", "cerrada", "por_confirmar"}, e["id"]
        assert e["fuente_vista"] and e["fuente_nivel"]
    js = json.loads((DATOS / "estaciones.json").read_text(encoding="utf-8"))
    assert {e["id"]: e["vista_desde_anden"] for e in js} == {e["id"]: e["vista_desde_anden"] for e in est}


def test_adn_en_archivos_y_regenerar_no_lo_borra():
    est = leer("estaciones.csv")
    fichas = [p for p in (DATOS / "adn").glob("*.json") if p.name != "esquema.json"]
    assert len(fichas) == 6
    esquema = json.loads((DATOS / "adn" / "esquema.json").read_text(encoding="utf-8"))
    for p in fichas:
        f = json.loads(p.read_text(encoding="utf-8"))
        for campo in esquema["required"]:
            assert campo in f, (p.name, campo)
        assert set(f) <= set(esquema["properties"]), p.name
    # Simula la regeneración de construir_base.py (ADN en null) y reaplica.
    original = copy.deepcopy(est)
    for e in est:
        for k in enriquecer.CAMPOS_ADN:
            e[k] = "" if k != "estado_adn" else "pendiente"
    assert enriquecer.aplicar_adn(est) == 6
    for a, b in zip(original, est):
        if a["estado_adn"] != "pendiente":
            assert all(a[k] == b[k] for k in enriquecer.CAMPOS_ADN), a["id"]


def test_pasillos_de_la_rebanada():
    p = leer("pasillos.csv")
    assert {(r["desde_id"], r["hasta_id"]) for r in p} == {("LA-01", "L9-01"), ("L4-02", "L9-06")}
    for r in p:
        assert float(r["longitud_recorrido_m"]) > 0
        if r["fuente"] == "provisional":
            assert "PROVISIONAL" in r["notas"]


def test_vialidades_de_los_corredores():
    for nombre in ("linea-a", "linea-9", "jamaica", "linea-b-ecatepec"):
        d = json.loads((DATOS / "vialidades" / f"{nombre}.geojson").read_text(encoding="utf-8"))
        vias = [f for f in d["features"] if f["geometry"]["type"] == "LineString"]
        assert len(vias) > 20, nombre
        for f in vias:
            assert isinstance(f["properties"]["lanes"], int) and f["properties"]["lanes"] >= 1


def test_referencias_visuales():
    r = {x["id"]: x for x in leer("referencias_visuales.csv")}
    assert r["palacio-deportes"]["visible"] == "sí"  # el domo se ve desde Pantitlán L9
    for x in r.values():
        assert x["confianza"] in ("C", "P")


def test_factibilidad_de_escala_h07():
    tramos = leer("tramos.csv")
    inviables = {}
    for F in (1.5, 2.0, 2.5):
        inviables[F] = sum(1 for t in tramos if float(t["distancia_traza_m"]) / F - 150 < 60)
    assert inviables[2.0] == 0  # escala activa por defecto
    assert inviables == {1.5: 0, 2.0: 0, 2.5: 3}


def test_color_secundario_linea_b():
    l = {x["linea"]: x for x in leer("lineas.csv")}
    assert l["B"]["color_hex_secundario"] == "#00843D"
    assert all(l[k]["color_hex_secundario"] == "" for k in LINEAS if k != "B")


def test_fichas_de_tren_con_fuente_y_confianza():
    def revisar(nodo, ruta):
        if isinstance(nodo, dict):
            if "valor" in nodo:
                assert nodo.get("fuente") is not None and nodo.get("confianza") in ("A", "M", "B", "NC"), ruta
                return
            for k, v in nodo.items():
                revisar(v, f"{ruta}.{k}")
    for p in (DATOS / "trenes").glob("*.json"):
        if p.name == "esquema.json":
            continue
        f = json.loads(p.read_text(encoding="utf-8"))
        for campo in ("modelo", "lineas", "rodadura", "dinamica", "manipulador", "puertas", "provisional"):
            assert campo in f, (p.name, campo)
        revisar(f, p.name)
    fm = json.loads((DATOS / "trenes" / "fm-86.json").read_text(encoding="utf-8"))
    assert fm["dinamica"]["frenado_emergencia"]["valor"] == 1.27
    assert fm["manipulador"]["hombre_muerto_s"]["valor"] == 3
