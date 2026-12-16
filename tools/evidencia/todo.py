#!/usr/bin/env python3
"""Regenera toda la evidencia de una entrega: planos de la red y capturas de escena.

Uso: python3 tools/evidencia/todo.py [NN]   (sin NN: todas las escenas con cámaras)
- Planos: red completa, recorte de la rebanada, vista de ciudad y perfiles verticales.
- Escena: lune run tools/escena/construir NN y capturas con las cámaras camaras-NN.json.
"""
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
EV = RAIZ / "tools" / "evidencia"
MAPA = RAIZ / "evidencia" / "mapa"


def correr(*cmd):
    print("$", " ".join(str(c) for c in cmd))
    subprocess.run([str(c) for c in cmd], cwd=RAIZ, check=True)


def main():
    nn = sys.argv[1] if len(sys.argv) > 1 else "00"
    MAPA.mkdir(parents=True, exist_ok=True)
    correr(sys.executable, "-I", EV / "mapa_red.py", "--salida", MAPA / "red.svg")
    correr(sys.executable, "-I", EV / "mapa_red.py", "--salida", MAPA / "rebanada.svg", "--recorte", "rebanada")
    correr(sys.executable, "-I", EV / "mapa_red.py", "--salida", MAPA / "vista-ciudad.svg", "--capa", "vista")
    correr(sys.executable, "-I", EV / "perfiles.py", "--salida", MAPA / "perfiles.svg")
    for nombre in ("red", "rebanada", "vista-ciudad", "perfiles"):
        correr("node", EV / "svg_a_png.js", MAPA / f"{nombre}.svg", MAPA / f"{nombre}.png")
    # Todas las escenas que tienen cámaras definidas (camaras-NN.json), o solo la pedida.
    fases = [nn] if len(sys.argv) > 1 else sorted(p.stem.split("-")[1] for p in EV.glob("camaras-*.json"))
    # Fases 04 y 05: escenas con cámaras calculadas por construir (camaras04/05.luau).
    for calculada in ("04", "05", "06", "08", "09", "10", "13", "14", "15"):
        if len(sys.argv) == 1 or nn == calculada:
            correr("lune", "run", "tools/escena/construir", calculada)
            correr("node", EV / "capturar.js", RAIZ / "evidencia" / "escena" / f"escena-{calculada}.json",
                   RAIZ / "evidencia" / "escena" / f"camaras-{calculada}.json", RAIZ / "evidencia" / f"fase-{calculada}")
    if len(sys.argv) == 1 or nn == "09":
        # Fase 09: gráfica velocidad–tiempo del FM-86 y del FE-07.
        correr("lune", "run", "tools/escena/vt09")
        correr(sys.executable, "-I", EV / "vt09.py")
        correr("node", EV / "svg_a_png.js", RAIZ / "evidencia" / "fase-09" / "vt.svg", RAIZ / "evidencia" / "fase-09" / "vt.png")
    if len(sys.argv) == 1 or nn == "09b":
        # Fase 09B: informes de capacitación de ejemplo.
        correr("lune", "run", "tools/escena/informe09b")
        correr(sys.executable, "-I", EV / "informe09b.py")
        correr("node", EV / "svg_a_png.js", RAIZ / "evidencia" / "fase-09b" / "informes.svg", RAIZ / "evidencia" / "fase-09b" / "informes.png")
    if len(sys.argv) == 1 or nn == "06":
        correr(sys.executable, "-I", RAIZ / "tools" / "datos" / "pendientes.py")
        correr(sys.executable, EV / "comparar.py")
    for fase in fases:
        camaras = EV / f"camaras-{fase}.json"
        if camaras.exists():
            correr("lune", "run", "tools/escena/construir", fase)
            correr("node", EV / "capturar.js", RAIZ / "evidencia" / "escena" / f"escena-{fase}.json", camaras,
                   RAIZ / "evidencia" / f"fase-{fase}")


if __name__ == "__main__":
    main()
