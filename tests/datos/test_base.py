"""Pruebas N2 de la base de datos (ejemplo de la Fase 00; la Fase 01 las amplía)."""
import csv
from pathlib import Path

DATOS = Path(__file__).resolve().parents[2] / "datos"


def leer(nombre):
    with open(DATOS / nombre, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def test_hay_195_estaciones():
    assert len(leer("estaciones.csv")) == 195


def test_ids_unicos():
    ids = [e["id"] for e in leer("estaciones.csv")]
    assert len(ids) == len(set(ids))


def test_distancias_positivas():
    for t in leer("tramos.csv"):
        assert float(t["distancia_traza_m"]) > 0, t["id_tramo"]


def test_proporcion_tramos_rebanada():
    tramos = {t["id_tramo"]: float(t["distancia_traza_m"]) for t in leer("tramos.csv")}
    assert tramos["LA-01-02"] == 1556.4
    assert tramos["LA-02-03"] == 1247.2
