#!/usr/bin/env python3
"""Fase 03: escenas y capturas N4 de 4 cámaras × 3 escalas × 2 hipótesis, más las mediciones.

Uso: python3 tools/evidencia/fase03.py
- lune run tools/escena/construir 03 <F> <hipótesis>  → evidencia/escena/escena-03-F<F>-<H>.json
- node tools/evidencia/capturar.js con las cámaras calculadas desde la traza → evidencia/fase-03/
- lune run tools/escena/medir → evidencia/fase-03/mediciones.{json,md}
"""
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
EV = RAIZ / "tools" / "evidencia"
ESCALAS = ["1.5", "2", "2.5"]


def correr(*cmd):
    print("$", " ".join(str(c) for c in cmd), flush=True)
    subprocess.run([str(c) for c in cmd], cwd=RAIZ, check=True)


def main():
    for f in ESCALAS:
        for h in ("A", "B"):
            nombre = f"03-F{f}-{h}"
            correr("lune", "run", "tools/escena/construir", "03", f, h)
            correr("node", EV / "capturar.js", RAIZ / "evidencia" / "escena" / f"escena-{nombre}.json",
                   RAIZ / "evidencia" / "escena" / f"camaras-{nombre}.json", RAIZ / "evidencia" / "fase-03")
    correr("lune", "run", "tools/escena/medir")


if __name__ == "__main__":
    sys.exit(main())
