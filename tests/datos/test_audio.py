"""N2 (Fase 16, criterios 1 y 2): catálogo de audio completo, con fuente y licencia, sin
grabaciones ni voces del STC."""
import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
CATALOGO = json.loads((RAIZ / "assets" / "audio" / "catalogo.json").read_text(encoding="utf-8"))
FRASES = json.loads((RAIZ / "assets" / "audio" / "frases.json").read_text(encoding="utf-8"))
TEXTOS = (RAIZ / "src" / "shared" / "Textos.luau").read_text(encoding="utf-8")


def test_cada_frase_tiene_voz_de_respaldo():
    voces = {c.get("texto") for c in CATALOGO if c["grupo"] == "voz"}
    for f in FRASES:
        assert f["texto"] in voces, f["texto"]


def test_frases_de_la_seccion_11_4_y_llegadas():
    textos = {f["texto"] for f in FRASES}
    for fija in ("Tren llegando. Detrás de la línea amarilla.", "Acceso fuera de la rebanada de prueba",
                 "Salida a la calle cerrada en esta prueba", "Servicio lento por lluvia en Línea A",
                 "Servicio restablecido en Línea A", "Retraso por objeto en la vía", "Permanece dentro de la estación"):
        assert fija in textos and fija in TEXTOS, fija
    assert "Siguiente estación: Agrícola Oriental" in textos
    assert any(t.startswith("Estación Pantitlán. Correspondencia con Línea") for t in textos)


def test_fuente_y_licencia_registradas_sin_material_del_stc():
    claves = set()
    for c in CATALOGO:
        assert c["clave"] not in claves
        claves.add(c["clave"])
        assert c["fuente"] and c["licencia"] and c["duracion"] > 0 and len(c["sha256"]) == 64
        origen = (c["fuente"] + " " + c["licencia"]).lower()
        assert origen.startswith("síntesis propia") or origen.startswith("espeak-ng"), origen
        assert "grabación" not in origen and "stc" not in origen


def test_ambientes_y_efectos_de_la_seccion_12():
    claves = {c["clave"] for c in CATALOGO}
    for c in ("ambiente_tunel", "ambiente_subterranea", "ambiente_superficie", "ambiente_elevada",
              "ambiente_interior_tren", "aviso_cierre", "aviso_cierre_fm86", "aviso_cierre_fe07", "aviso_cierre_neumatico", "puertas_abrir", "puertas_cerrar", "frenado_ferreo",
              "frenado_neumatico", "frenado_emergencia_ferreo", "claxon", "torniquete", "paso", "murmullo",
              "lluvia_techo", "lluvia_tren", "lluvia_intemperie", "traccion_fm86", "traccion_fe07", "sacem_pitido",
              "arillo_alarma"):
        assert c in claves, c


def test_ids_luau_al_dia():
    ids = (RAIZ / "src" / "shared" / "Audio" / "Ids.luau").read_text(encoding="utf-8")
    for c in CATALOGO:
        assert f'["{c["clave"]}"]' in ids
