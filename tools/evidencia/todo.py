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
    # Fase 04: un tren por estación con las cámaras calculadas por construir (camaras04.luau).
    if len(sys.argv) == 1 or nn == "04":
        correr("lune", "run", "tools/escena/construir", "04")
        correr("node", EV / "capturar.js", RAIZ / "evidencia" / "escena" / "escena-04.json",
               RAIZ / "evidencia" / "escena" / "camaras-04.json", RAIZ / "evidencia" / "fase-04")
    for fase in fases:
        camaras = EV / f"camaras-{fase}.json"
        if camaras.exists():
            correr("lune", "run", "tools/escena/construir", fase)
            correr("node", EV / "capturar.js", RAIZ / "evidencia" / "escena" / f"escena-{fase}.json", camaras,
                   RAIZ / "evidencia" / f"fase-{fase}")


if __name__ == "__main__":
    main()
