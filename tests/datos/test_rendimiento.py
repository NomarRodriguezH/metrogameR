"""Fase 18 (criterios 1 y 2): presupuestos por bloque dentro de Config (N3) y carga lógica de 30
jugadores dentro de los objetivos de red (N1), según la evidencia generada por tools/rendimiento."""
import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
EV = RAIZ / "evidencia" / "fase-18"


def test_presupuestos_por_bloque():
    d = json.loads((EV / "presupuestos.json").read_text(encoding="utf-8"))
    assert len(d["escenas"]) == 4
    assert not d["excedidos"]  # Lune escribe la lista vacía como {}
    assert d["masDenso"]["triangulos"] <= d["presupuestos"]["triangulos"]
    auditorio = next(e for e in d["escenas"] if e["nombre"].startswith("Escena14"))
    assert auditorio["total"]["sombras"] <= 12


def test_carga_de_30_jugadores():
    d = json.loads((EV / "carga.json").read_text(encoding="utf-8"))
    assert d["segundos"] >= 1800
    principal = d["corridas"][0]
    assert principal["jugadores"] == 30 and principal["lluvia"]
    s = principal["resumen"]
    assert s["bytesPasajeroPorSegundo"] <= 4096
    assert s["bytesConductorPorSegundo"] <= 4096
    assert s["pasoP99Ms"] < s["presupuestoPasoMs"] * 0.2
