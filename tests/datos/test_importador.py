"""N2: el importador valida y detiene la generación nombrando registro y campo (Fase 02, criterio 1)."""
import copy
import sys
from pathlib import Path

import pytest

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "tools" / "datos"))
import importar  # noqa: E402
from geo import Plano, Polilinea, leer_csv, trazas_sgirpc  # noqa: E402


@pytest.fixture(scope="module")
def base():
    plano = Plano()
    trazas = {ln: Polilinea(p) for ln, p in trazas_sgirpc(plano).items()}
    return (leer_csv("estaciones.csv"), leer_csv("tramos.csv"), leer_csv("correspondencias.csv"), leer_csv("segmentos.csv"), trazas)


def test_datos_reales_validan(base):
    importar.validar(*base)


def test_orden_no_consecutivo(base):
    est, tr, co, se, tz = copy.deepcopy(base[:4]) + (base[4],)
    next(e for e in est if e["id"] == "LA-02")["orden"] = "7"
    with pytest.raises(importar.ErrorValidacion, match=r"LA-0\d: orden"):
        importar.validar(est, tr, co, se, tz)


def test_distancia_no_positiva(base):
    est, tr, co, se, tz = copy.deepcopy(base[:4]) + (base[4],)
    next(t for t in tr if t["id_tramo"] == "LA-01-02")["distancia_traza_m"] = "0"
    with pytest.raises(importar.ErrorValidacion, match=r"LA-01-02: distancia_traza_m"):
        importar.validar(est, tr, co, se, tz)


def test_coordenada_fuera_del_area(base):
    est, tr, co, se, tz = copy.deepcopy(base[:4]) + (base[4],)
    next(e for e in est if e["id"] == "LB-18")["lat"] = "21.0"
    with pytest.raises(importar.ErrorValidacion, match=r"LB-18: lat/lon"):
        importar.validar(est, tr, co, se, tz)


def test_correspondencia_asimetrica(base):
    est, tr, co, se, tz = copy.deepcopy(base[:4]) + (base[4],)
    next(e for e in est if e["id"] == "L9-01")["lineas_correspondencia"] = "1;5"
    with pytest.raises(importar.ErrorValidacion, match=r"lineas_correspondencia"):
        importar.validar(est, tr, co, se, tz)


def test_hueco_en_segmentos(base):
    est, tr, co, se, tz = copy.deepcopy(base[:4]) + (base[4],)
    seg_a = [g for g in se if g["linea"] == "A"]
    seg_a[1]["desde_m"] = str(float(seg_a[1]["desde_m"]) + 50)
    with pytest.raises(importar.ErrorValidacion, match=r"línea A: segmentos"):
        importar.validar(est, tr, co, se, tz)
