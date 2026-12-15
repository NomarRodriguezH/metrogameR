#!/usr/bin/env python3
"""Fase 06 criterio 2: captura N4 de cada andén lado a lado con la foto de referencia de la ficha.

Si existe evidencia/fase-06/referencias/<id>.jpg (o .png), la pone a la derecha; si no, un panel
con la referencia de la ficha (enlace y descripción) para que la sesión de Windows la descargue.
Uso: python3 tools/evidencia/comparar.py
"""
import json
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[2]
EV = RAIZ / "evidencia" / "fase-06"
REF = EV / "referencias"
ESTACIONES = ["LA-01", "LA-02", "LA-03", "L9-01"]


def main():
    for est in ESTACIONES:
        captura = EV / f"fase06-{est.lower()}-anden.png"
        if not captura.exists():
            continue
        izq = Image.open(captura).convert("RGB").resize((960, 540))
        lienzo = Image.new("RGB", (1920, 600), "white")
        lienzo.paste(izq, (0, 60))
        d = ImageDraw.Draw(lienzo)
        d.text((10, 20), f"{est} · captura N4 (generada desde el ADN)", fill=(0, 0, 0))
        foto = next((p for p in (REF / f"{est}.jpg", REF / f"{est}.png") if p.exists()), None)
        if foto:
            der = Image.open(foto).convert("RGB")
            der.thumbnail((960, 540))
            lienzo.paste(der, (960, 60))
            d.text((970, 20), f"{est} · foto de referencia de la ficha", fill=(0, 0, 0))
        else:
            ficha = json.loads((RAIZ / "datos" / "adn" / f"{est}.json").read_text(encoding="utf-8"))
            d.rectangle((960, 60, 1919, 599), fill=(235, 235, 230))
            d.text((970, 20), f"{est} · foto de referencia pendiente (guardar en evidencia/fase-06/referencias/{est}.jpg)",
                   fill=(150, 0, 0))
            y = 80
            for ref in ficha["referencias_foto"].split("; "):
                for linea in textwrap.wrap(ref, 120):
                    d.text((975, y), linea, fill=(20, 20, 20))
                    y += 16
                y += 8
        lienzo.save(EV / f"comparativa-{est.lower()}.png")
        print(f"PNG: comparativa-{est.lower()}.png ({'con foto' if foto else 'sin foto'})")


if __name__ == "__main__":
    main()
