#!/usr/bin/env python3
"""Fase 16 §3.6 · Junta los sonidos de build/audio/ en «hojas» (pocos archivos largos) para subir
menos assets: el cliente toca cada sonido con Sound.PlaybackRegion y, si es bucle, LoopRegion.

Motivo: la subida de audio a Roblox tiene cuota mensual por cuenta; 69 archivos sueltos la
agotarían. Con hojas son 4 o 5 archivos. Ver docs/decisiones.md (Fase 16).

Entre sonido y sonido va medio segundo de silencio para que una región no alcance al vecino.
Cada hoja dura como máximo HOJA_MAX segundos. La voz de respaldo va en hojas aparte (si se usa la
voz del motor, esas no hace falta subirlas).

Salida:
- build/audio/hojas/<hoja>.wav (no va al repositorio)
- assets/audio/hojas.json: { "hojas": [{nombre, archivo, duracion, sha256}],
                             "sonidos": {clave: {hoja, inicio, fin}} }

Uso: python3 tools/audio/hojas.py   (después de sintetizar.py)
"""
from __future__ import annotations

import hashlib
import json
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "build" / "audio"
SALIDA = ORIGEN / "hojas"
CATALOGO = RAIZ / "assets" / "audio" / "catalogo.json"
INDICE = RAIZ / "assets" / "audio" / "hojas.json"

SR = 44100
SEPARACION = 0.5  # s de silencio entre sonidos
HOJA_MAX = 100.0  # s por hoja (≈ 8.8 MB en WAV mono de 16 bits)


def leer(ruta: Path) -> bytes:
    with wave.open(str(ruta), "rb") as w:
        assert w.getnchannels() == 1 and w.getsampwidth() == 2 and w.getframerate() == SR, ruta
        return w.readframes(w.getnframes())


def escribir(ruta: Path, datos: bytes) -> None:
    with wave.open(str(ruta), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(datos)


def main():
    catalogo = json.loads(CATALOGO.read_text(encoding="utf-8"))
    SALIDA.mkdir(parents=True, exist_ok=True)
    for viejo in SALIDA.glob("*.wav"):
        viejo.unlink()
    silencio = b"\x00\x00" * int(SEPARACION * SR)
    hojas, sonidos = [], {}
    for familia, filtro in (("efectos", lambda c: c["grupo"] != "voz"), ("voz", lambda c: c["grupo"] == "voz")):
        actual, n, cursor = bytearray(), 1, 0.0

        def cerrar():
            nonlocal actual, n, cursor
            if not actual:
                return
            nombre = f"hoja_{familia}_{n}"
            ruta = SALIDA / f"{nombre}.wav"
            escribir(ruta, bytes(actual))
            hojas.append({"nombre": nombre, "archivo": ruta.name, "duracion": round(len(actual) / 2 / SR, 3),
                          "sha256": hashlib.sha256(ruta.read_bytes()).hexdigest()})
            actual, n, cursor = bytearray(), n + 1, 0.0

        for c in filter(filtro, catalogo):
            datos = leer(ORIGEN / c["archivo"])
            dur = len(datos) / 2 / SR
            if cursor > 0 and cursor + dur > HOJA_MAX:
                cerrar()
            actual += silencio  # también al principio: ninguna región empieza en 0
            cursor += SEPARACION
            sonidos[c["clave"]] = {"hoja": f"hoja_{familia}_{n}", "inicio": round(cursor, 4),
                                   "fin": round(cursor + dur, 4)}
            actual += datos
            cursor += dur
        actual += silencio
        cerrar()
    INDICE.write_text(json.dumps({"hojas": hojas, "sonidos": sonidos}, ensure_ascii=False, indent=1) + "\n",
                      encoding="utf-8")
    for h in hojas:
        print(f"[audio] {h['archivo']}: {h['duracion']:.1f} s")
    print(f"[audio] {len(sonidos)} sonidos en {len(hojas)} hojas → {INDICE.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
