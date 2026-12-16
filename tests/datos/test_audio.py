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


HOJAS = json.loads((RAIZ / "assets" / "audio" / "hojas.json").read_text(encoding="utf-8"))
BUILD = RAIZ / "build" / "audio"


def test_hojas_cubren_todo_sin_traslapes():
    regiones = HOJAS["sonidos"]
    assert set(regiones) == {c["clave"] for c in CATALOGO}
    nombres = {h["nombre"] for h in HOJAS["hojas"]}
    por_hoja = {}
    for c in CATALOGO:
        r = regiones[c["clave"]]
        assert r["hoja"] in nombres
        assert abs((r["fin"] - r["inicio"]) - c["duracion"]) < 0.02, c["clave"]
        assert r["inicio"] >= 0.5
        por_hoja.setdefault(r["hoja"], []).append((r["inicio"], r["fin"]))
    for lista in por_hoja.values():
        lista.sort()
        for (_, fin), (ini, _) in zip(lista, lista[1:]):
            assert ini - fin >= 0.49  # medio segundo de silencio entre vecinos
    # La voz nunca comparte hoja con los efectos (con la voz del motor no se sube).
    for c in CATALOGO:
        assert regiones[c["clave"]]["hoja"].startswith("hoja_voz") == (c["grupo"] == "voz")
    assert len(HOJAS["hojas"]) <= 6


def test_archivos_generados_coinciden_y_suenan():
    """Solo donde está build/audio (la nube o quien corrió sintetizar.py y hojas.py)."""
    import hashlib
    import wave

    import pytest

    if not BUILD.exists():
        pytest.skip("build/audio no está: corre tools/audio/sintetizar.py y hojas.py")
    np = pytest.importorskip("numpy")
    for c in CATALOGO:
        ruta = BUILD / c["archivo"]
        assert hashlib.sha256(ruta.read_bytes()).hexdigest() == c["sha256"], c["clave"]
        with wave.open(str(ruta), "rb") as w:
            x = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(float) / 32768
        pico, rms = np.abs(x).max(), np.sqrt((x ** 2).mean())
        assert pico < 0.999, f"{c['clave']}: recorte"
        assert rms > 0.01, f"{c['clave']}: casi silencio"
    for h in HOJAS["hojas"]:
        ruta = BUILD / "hojas" / h["archivo"]
        assert hashlib.sha256(ruta.read_bytes()).hexdigest() == h["sha256"], h["nombre"]
