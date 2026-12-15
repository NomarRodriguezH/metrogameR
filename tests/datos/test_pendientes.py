"""Fase 06 criterio 3 (N1): lista de pendientes visuales completa y consistente con H-03."""
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "tools" / "datos"))
import pendientes  # noqa: E402


def por_estacion(filas, categoria):
    r = {}
    for f in filas:
        if f["categoria"] == categoria:
            r.setdefault(f["estacion"], set()).add(f["campo"])
    return r


def test_provisionales_de_familia_como_h03():
    familia = por_estacion(pendientes.registro(), "familia")
    # H-03: Pantitlán A lleva de familia la paleta de muros, las columnas y el piso.
    assert familia["LA-01"] == {"paleta.muro", "columnas", "paleta.piso"}
    for est in ("LA-02", "LA-03", "L9-01"):
        assert est not in familia, f"{est} es completo_rebanada: no debe tener provisionales de familia"
    for est in ("L4-02", "LB-17", "LB-18", "LB-19"):
        assert est in familia


def test_iconografia_y_arte_por_confirmar_en_las_construidas():
    por = por_estacion(pendientes.registro(), "por_confirmar")
    for est in ("LA-01", "LA-02", "LA-03", "L9-01"):
        assert {"icono", "arte"} <= por[est]


def test_cada_pendiente_dice_valor_y_foto():
    for f in pendientes.registro():
        assert f["valor"] and f["foto"]


def test_archivo_generado_y_al_dia():
    pendientes.main()
    texto = pendientes.SALIDA.read_text(encoding="utf-8")
    for f in pendientes.registro():
        assert f"| {f['estacion']} |" in texto and f["campo"] in texto
