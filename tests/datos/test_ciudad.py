"""Pruebas N2 de los datos de ciudad de la Fase 03 (tools/datos/ciudad.py)."""
import hashlib
import json
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
JSON = RAIZ / "datos" / "ciudad" / "rebanada.json"
LUAU = RAIZ / "src" / "shared" / "DatosCiudad.luau"
CONFIG = RAIZ / "src" / "shared" / "Config.luau"


def datos():
    return json.loads(JSON.read_text(encoding="utf-8"))


def valor_config(nombre):
    t = CONFIG.read_text(encoding="utf-8")
    m = re.search(r'nombre = "' + nombre + r'",.*?valor = ([0-9.]+),', t, re.S)
    return float(m.group(1))


def test_luau_generado_del_json_actual():
    texto = JSON.read_text(encoding="utf-8")
    hash_datos = hashlib.sha256(texto.encode()).hexdigest()[:16]
    assert f'hash = "{hash_datos}"' in LUAU.read_text(encoding="utf-8")


def test_radios_iguales_a_config():
    d = datos()
    assert d["radios"]["cercana"] == valor_config("RadioCorredorCiudadCercanaMetros")
    assert d["radios"]["media"] == valor_config("RadioCorredorCiudadMediaMetros")


def test_edificios_dentro_del_corredor_y_rango():
    d = datos()
    assert d["estadisticas"]["osm"] > 1000 and d["estadisticas"]["sinteticos"] > 1000
    for e in d["edificios"]:
        r = d["referencias"][e["ref"]]
        assert abs(e["l"]) <= d["radios"]["media"] + 1
        assert r["s0"] - 1 <= e["s"] <= r["s1"] + 1
        assert e["a"] > 0 and e["b"] > 0 and e["h"] >= 3


def test_sinteticos_fuera_del_corredor_de_via():
    for e in datos()["edificios"]:
        if e["origen"] == "sintetico":
            assert abs(e["l"]) >= 16 - 0.01


def test_vialidades_con_puente_del_periferico():
    vias = datos()["vias"]
    puentes = [v for v in vias if v["puente"] and v["nombre"] == "Canal de San Juan"]
    assert puentes, "falta el puente del Periférico (Canal de San Juan) sobre la Línea A"
    assert all(len(v["pts"]) == len(v["sl"]) for v in vias)
