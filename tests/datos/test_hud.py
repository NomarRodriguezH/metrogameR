"""N4 (Fase 17, criterio 2): capturas de cada pantalla del HUD en las cuatro resoluciones y
revisión de usabilidad sin problemas (tools/hud/render.py)."""
import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
EVIDENCIA = RAIZ / "evidencia" / "fase-17"


def test_revision_sin_problemas_y_capturas_completas():
    revision = json.loads((EVIDENCIA / "revision.json").read_text(encoding="utf-8"))
    dispositivos = {r["dispositivo"] for r in revision}
    assert dispositivos == {"telefono-chico", "telefono-grande", "tableta", "pc-1080p"}
    pantallas = {r["pantalla"] for r in revision}
    assert len(pantallas) >= 20
    for r in revision:
        assert r["problemas"] == [], (r["pantalla"], r["dispositivo"], r["problemas"])
        assert (EVIDENCIA / f"{r['pantalla']}__{r['dispositivo']}.png").exists()
