"""Pruebas N2 del pipeline de ciudad de la Fase 11 que no necesitan Blender.

La reproducibilidad (dos corridas, mismos sha256) corre con bpy en tools/ciudad/prueba_ciudad.py y
deja evidencia/fase-11/reproducibilidad.json; aquí se revisa esa evidencia, los manifiestos
versionados (assets/ciudad/<corredor>/manifiesto.json) y que las constantes del pipeline sean las
de Config.
"""
import json
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
CONFIG = (RAIZ / "src" / "shared" / "Config.luau").read_text(encoding="utf-8")
CORREDORES = (RAIZ / "tools" / "ciudad" / "corredores.py").read_text(encoding="utf-8")
MAPEO = (RAIZ / "tools" / "ciudad" / "mapeo.py").read_text(encoding="utf-8")
HORIZONTE = (RAIZ / "tools" / "ciudad" / "horizonte.py").read_text(encoding="utf-8")
NOMBRES = ["LA", "L9", "JAM", "LB", "horizonte"]


def config(nombre):
    m = re.search(r'nombre = "' + nombre + r'",.*?valor = ([0-9.]+),', CONFIG, re.S)
    assert m, nombre
    return float(m.group(1))


def constante(texto, nombre):
    m = re.search(r"^" + nombre + r" = ([0-9.]+)", texto, re.M)
    assert m, nombre
    return float(m.group(1))


def test_constantes_del_pipeline_iguales_a_config():
    pares = [
        (CORREDORES, "RADIO_CERCANA", "RadioCorredorCiudadCercanaMetros"),
        (CORREDORES, "RADIO_MEDIA", "RadioCorredorCiudadMediaMetros"),
        (CORREDORES, "AREA_GIGANTE", "AreaHuellaGiganteM2"),
        (CORREDORES, "ALTURA_NIVEL", "AlturaNivelMetros"),
        (CORREDORES, "TRIANGULOS_MAX", "TriangulosMaxMalla"),
        (CORREDORES, "EXAGERACION", "FactorExageracionAlturaEdificios"),
        (MAPEO, "F", "EscalaCandidataActiva"),
        (MAPEO, "MPS", "MetrosPorStud"),
        (MAPEO, "EXPONENTE_FRENTE", "ExponenteFrenteCercano"),
        (HORIZONTE, "ALTURA_MIN", "AlturaMinimaHorizonteMetros"),
    ]
    for texto, py, luau in pares:
        assert constante(texto, py) == config(luau), (py, luau)


def manifiesto(nombre):
    return json.loads((RAIZ / "assets" / "ciudad" / nombre / "manifiesto.json").read_text(encoding="utf-8"))


def test_ninguna_malla_pasa_del_limite():
    limite = config("TriangulosMaxMalla")
    for n in NOMBRES:
        for b in manifiesto(n)["bloques"]:
            for a in b["archivos"]:
                assert 0 < a["triangulos"] <= limite, (n, a["archivo"])


def test_bloques_de_corredor_dentro_de_presupuesto():
    presupuesto = config("PresupuestoTriangulosPorBloque")
    for n in NOMBRES[:-1]:
        for b in manifiesto(n)["bloques"]:
            assert b["triangulos"] <= presupuesto, (n, b["bloque"])
            assert b["triangulos"] == sum(a["triangulos"] for a in b["archivos"])


def test_contrato_del_manifiesto():
    for n in NOMBRES:
        m = manifiesto(n)
        assert m["F"] == config("EscalaCandidataActiva") and m["metros_por_stud"] == config("MetrosPorStud")
        for b in m["bloques"]:
            assert {"bloque", "capa", "archivos", "triangulos", "materiales", "centro_studs"} <= set(b)
            for a in b["archivos"]:
                assert re.fullmatch(r"[0-9a-f]{64}", a["sha256"]) and a["archivo"].endswith(".obj")
                assert len(a["centro_studs"]) == 3


def test_reproducibilidad_registrada():
    r = json.loads((RAIZ / "evidencia" / "fase-11" / "reproducibilidad.json").read_text(encoding="utf-8"))
    assert not r["fallas"]
    for n in NOMBRES:
        assert r["resultados"][n]["reproducible"], n
        # La evidencia corresponde a los manifiestos versionados.
        assert r["resultados"][n]["archivos"] == sum(len(b["archivos"]) for b in manifiesto(n)["bloques"])


def test_muestra_para_studio_coincide_con_el_manifiesto():
    import hashlib

    bloque = next(b for b in manifiesto("LA")["bloques"] if b["bloque"] == "LA-03-cercana")
    for a in bloque["archivos"]:
        ruta = RAIZ / "assets" / "ciudad" / "muestra" / a["archivo"]
        assert hashlib.sha256(ruta.read_bytes()).hexdigest() == a["sha256"], a["archivo"]


def test_vehiculos_dentro_de_presupuesto():
    conteo = json.loads((RAIZ / "assets" / "ciudad" / "vehiculos" / "conteo.json").read_text(encoding="utf-8"))
    assert set(conteo) >= {"compacto", "sedan", "taxi", "microbus", "autobus", "carga", "moto", "persona"}
    for nombre, c in conteo.items():
        assert c["dentro"] and c["triangulos"] <= c["presupuesto"], nombre
