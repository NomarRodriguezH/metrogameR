#!/usr/bin/env python3
"""Fase 16 · Sonidos del juego por síntesis propia (sin grabaciones ni voces del STC, §12).

- Efectos, tracción y ambientes: síntesis con numpy (osciladores, ruido filtrado, envolventes),
  determinista (semilla fija). Licencia: obra propia del proyecto (CC0).
- Voz de respaldo: las frases de assets/audio/frases.json con espeak-ng (voz «es-419»). El programa
  es GPL-3; el audio que produce no queda sujeto a esa licencia. La voz por defecto del juego es
  AudioTextToSpeech del motor (docs/decisiones.md); estos archivos son el respaldo si el dueño
  elige subir archivos.

Salida: build/audio/<clave>.wav (44.1 kHz, 16 bits, mono) y assets/audio/catalogo.json con grupo,
bucle, duración, sha256, fuente y licencia de cada sonido.

Uso: python tools/audio/sintetizar.py [--sin-voz]
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "build" / "audio"
CATALOGO = RAIZ / "assets" / "audio" / "catalogo.json"
SR = 44100
rng = np.random.default_rng(20261216)


# ---------- utilidades ----------

def t(seg: float) -> np.ndarray:
    return np.arange(int(seg * SR)) / SR


def ruido(seg: float) -> np.ndarray:
    return rng.standard_normal(int(seg * SR))


def pasa_bajas_rapido(x: np.ndarray, fc: float) -> np.ndarray:
    """Pasa bajas por FFT (rápido para ruido largo)."""
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (f / fc) ** 4)
    return np.fft.irfft(X, len(x))


def pasa_banda(x: np.ndarray, f0: float, ancho: float) -> np.ndarray:
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= np.exp(-0.5 * ((f - f0) / ancho) ** 2)
    return np.fft.irfft(X, len(x))


def env(n: int, ataque: float, caida: float) -> np.ndarray:
    e = np.ones(n)
    a, c = int(ataque * SR), int(caida * SR)
    if a:
        e[:a] = np.linspace(0, 1, a)
    if c:
        e[-c:] *= np.linspace(1, 0, c)
    return e


def bucle(x: np.ndarray, cruce: float = 0.25) -> np.ndarray:
    """Hace el sonido cíclico mezclando el final con el principio."""
    c = int(cruce * SR)
    y = x[:-c].copy()
    w = np.linspace(0, 1, c)
    y[:c] = y[:c] * w + x[-c:] * (1 - w)
    return y


def normal(x: np.ndarray, pico: float = 0.8) -> np.ndarray:
    m = np.max(np.abs(x)) or 1.0
    return x / m * pico


def guardar(clave: str, x: np.ndarray) -> Path:
    SALIDA.mkdir(parents=True, exist_ok=True)
    ruta = SALIDA / f"{clave}.wav"
    datos = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(str(ruta), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(datos.tobytes())
    return ruta


# ---------- tracción (conduccion-y-capacitacion §9) ----------

def chopper(f: float, seg: float, armonicos=(1, 2, 3, 5), ruido_nivel=0.05) -> np.ndarray:
    """Chopper de tono fijo: cuadrada suavizada con armónicos y algo de ruido. El cliente modula
    volumen con la corriente y PlaybackSpeed con la velocidad."""
    tt = t(seg)
    x = sum(np.sin(2 * np.pi * f * k * tt) / k for k in armonicos)
    return bucle(normal(x + ruido_nivel * ruido(seg)), 0.2)


def vvvf(seg: float) -> np.ndarray:
    """VVVF IGBT (FE-07): portadora que sube en escalones (secuencia de modulación) al arrancar."""
    tt = t(seg)
    escalones = [(0.0, 350), (0.9, 520), (1.8, 700), (2.7, 1050), (3.6, 1400)]
    f = np.zeros_like(tt)
    for t0, fr in escalones:
        f[tt >= t0] = fr
    # glisando dentro de cada escalón (sigue a la frecuencia de salida)
    fase = 2 * np.pi * np.cumsum(f * (1 + 0.25 * ((tt % 0.9) / 0.9))) / SR
    x = np.sin(fase) + 0.3 * np.sin(2 * fase)
    return normal(x * env(len(x), 0.05, 0.3))


def progresion(seg: float) -> np.ndarray:
    """MP-82: progresiones audibles (pasos de resistencia, chasquidos periódicos)."""
    x = np.zeros(int(seg * SR))
    paso = int(0.45 * SR)
    for k in range(0, len(x) - 2000, paso):
        golpe = ruido(0.03) * np.exp(-np.linspace(0, 8, int(0.03 * SR)))
        x[k:k + len(golpe)] += golpe
    tono = 0.2 * np.sin(2 * np.pi * 180 * t(seg))
    return normal(pasa_bajas_rapido(x, 3000) + tono)


def pitido(f: float, seg: float, nivel=0.7) -> np.ndarray:
    x = np.sin(2 * np.pi * f * t(seg)) + 0.2 * np.sin(2 * np.pi * 2 * f * t(seg))
    return normal(x * env(len(x), 0.005, 0.02), nivel)


def alarma(seg: float) -> np.ndarray:
    """Arillo de hombre muerto: dos tonos alternos rápidos (bucle)."""
    tt = t(seg)
    f = np.where((tt * 4) % 1 < 0.5, 880, 660)
    return bucle(normal(np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * 0.5 + np.sin(2 * np.pi * np.cumsum(f) / SR)), 0.05)


# ---------- rodadura, frenado, puertas ----------

def rodadura(seg: float, nivel: str, ferrea: bool) -> np.ndarray:
    """Capas por velocidad: ruido de rodadura con los golpes de las juntas (férrea) o el zumbido de
    la goma (neumática). El cliente mezcla las tres capas según la velocidad."""
    base = {"baja": 250, "media": 600, "alta": 1200}[nivel]
    x = pasa_bajas_rapido(ruido(seg), base)
    if ferrea:
        periodo = {"baja": 1.2, "media": 0.6, "alta": 0.3}[nivel]
        golpes = np.zeros(int(seg * SR))
        for k in np.arange(0, seg - 0.2, periodo):
            for d in (0.0, 0.11):
                i = int((k + d) * SR)
                g = ruido(0.04) * np.exp(-np.linspace(0, 10, int(0.04 * SR)))
                golpes[i:i + len(g)] += g * 2
        x = x + pasa_bajas_rapido(golpes, 1500)
    else:
        x = x + 0.3 * np.sin(2 * np.pi * {"baja": 90, "media": 140, "alta": 210}[nivel] * t(seg))
    return bucle(normal(x, 0.7))


def frenado(seg: float, ferreo: bool, emergencia: bool) -> np.ndarray:
    tt = t(seg)
    if ferreo:
        # rechinido metálico: banda estrecha que baja de tono al detenerse
        f0 = 2600 - 900 * tt / seg
        x = np.sin(2 * np.pi * np.cumsum(f0) / SR) * (0.5 + 0.5 * np.sin(2 * np.pi * 7 * tt))
        x = x * 0.6 + 0.4 * pasa_banda(ruido(seg), 2200, 300)
    else:
        # neumático: siseo de aire y zapata sobre la goma
        x = pasa_banda(ruido(seg), 900, 600) + 0.3 * np.sin(2 * np.pi * 120 * tt)
    if emergencia:
        x = x * 1.4 + 0.6 * pasa_bajas_rapido(ruido(seg), 400)
    return normal(x * env(len(x), 0.15, 0.4))


def puertas(abrir: bool) -> np.ndarray:
    seg = 1.6
    tt = t(seg)
    soplo = pasa_banda(ruido(seg), 500, 400) * env(int(seg * SR), 0.05, 0.6) * 0.6
    golpe = np.zeros_like(tt)
    i = int((1.35 if not abrir else 1.25) * SR)
    g = pasa_bajas_rapido(ruido(0.12), 700) * np.exp(-np.linspace(0, 6, int(0.12 * SR)))
    golpe[i:i + len(g)] = g * 2
    return normal(soplo + golpe)


def aviso_cierre() -> np.ndarray:
    """Aviso de cierre genérico (no es el del STC): tres tonos descendentes y zumbador corto."""
    partes = [pitido(f, 0.22) for f in (1046, 880, 698)]
    zumbador = normal(np.sign(np.sin(2 * np.pi * 420 * t(0.6))) * env(int(0.6 * SR), 0.01, 0.05), 0.5)
    silencio = np.zeros(int(0.06 * SR))
    return np.concatenate([partes[0], silencio, partes[1], silencio, partes[2], silencio, zumbador])


def aviso_cierre_fm86() -> np.ndarray:
    """FM-86 (ficha: tono monofónico parecido al de los neumáticos): un tono sostenido con trémolo."""
    tt = t(1.6)
    x = np.sin(2 * np.pi * 784 * tt) * (0.75 + 0.25 * np.sin(2 * np.pi * 6 * tt))
    return normal(x * env(len(x), 0.01, 0.08), 0.6)


def aviso_cierre_fe07() -> np.ndarray:
    """FE-07: aviso digital, dos tonos alternos repetidos (genérico)."""
    partes = []
    for _ in range(3):
        partes += [pitido(1318, 0.16, 0.55), pitido(988, 0.16, 0.55), np.zeros(int(0.08 * SR))]
    return np.concatenate(partes)


def aviso_cierre_neumatico() -> np.ndarray:
    """Neumático clásico (ficha: campana en NM-73/NM-83B): campana de parciales inarmónicos ×3."""
    golpe_seg = 0.55
    tt = t(golpe_seg)
    golpe = sum(a * np.sin(2 * np.pi * f * tt) * np.exp(-tt * d)
                for f, a, d in ((880, 1, 5), (2090, 0.5, 8), (2756, 0.3, 11), (3520, 0.15, 14)))
    return normal(np.concatenate([golpe, golpe, golpe]), 0.6)


def claxon() -> np.ndarray:
    seg = 1.2
    tt = t(seg)
    x = sum(np.sin(2 * np.pi * f * tt) for f in (311, 392, 466)) + 0.3 * np.sign(np.sin(2 * np.pi * 311 * tt))
    return normal(x * env(len(tt), 0.03, 0.15))


def torniquete() -> np.ndarray:
    seg = 0.7
    x = np.zeros(int(seg * SR))
    for i0, f in ((0, 1800), (int(0.25 * SR), 900)):
        g = pasa_banda(ruido(0.08), f, 400) * np.exp(-np.linspace(0, 7, int(0.08 * SR)))
        x[i0:i0 + len(g)] += g
    x += pitido(1500, seg, 0.15)[: len(x)] * (t(seg) < 0.12)
    return normal(x)


def escalera(seg: float) -> np.ndarray:
    tt = t(seg)
    x = 0.6 * np.sin(2 * np.pi * 100 * tt) + 0.3 * np.sin(2 * np.pi * 200 * tt) + 0.2 * pasa_bajas_rapido(ruido(seg), 300)
    golpes = (np.sin(2 * np.pi * 2.5 * tt) > 0.995).astype(float)
    return bucle(normal(x + pasa_bajas_rapido(golpes * 3, 2000)))


def paso() -> np.ndarray:
    g = pasa_bajas_rapido(ruido(0.09), 1200) * np.exp(-np.linspace(0, 9, int(0.09 * SR)))
    return normal(g, 0.6)


# ---------- ambientes ----------

def murmullo(seg: float, voces: int = 24) -> np.ndarray:
    """Murmullo de andén: muchas «voces» de ruido con formantes que se encienden y apagan."""
    x = np.zeros(int(seg * SR))
    tt = t(seg)
    for _ in range(voces):
        f1 = rng.uniform(450, 800)
        f2 = rng.uniform(1100, 1900)
        v = pasa_banda(ruido(seg), f1, 120) + 0.6 * pasa_banda(ruido(seg), f2, 180)
        silabas = 0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(3, 6) * tt + rng.uniform(0, 6))
        frases = (np.sin(2 * np.pi * rng.uniform(0.1, 0.3) * tt + rng.uniform(0, 6)) > -0.2).astype(float)
        x += v * silabas * pasa_bajas_rapido(frases, 3)
    return bucle(normal(x, 0.6), 0.5)


def ambiente(tipo: str, seg: float = 12.0) -> np.ndarray:
    tt = t(seg)
    if tipo == "tunel":
        x = pasa_bajas_rapido(ruido(seg), 120) * 2 + 0.3 * np.sin(2 * np.pi * 50 * tt)
    elif tipo == "subterranea":
        x = pasa_bajas_rapido(ruido(seg), 300) + 0.2 * np.sin(2 * np.pi * 120 * tt) + 0.1 * pasa_banda(ruido(seg), 2000, 800)
    elif tipo == "superficie":
        trafico = pasa_bajas_rapido(ruido(seg), 500) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.07 * tt))
        x = trafico + 0.08 * pasa_banda(ruido(seg), 3500, 600)
    elif tipo == "elevada":
        viento = pasa_bajas_rapido(ruido(seg), 250) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.11 * tt) ** 2)
        x = viento * 1.5 + 0.5 * pasa_bajas_rapido(ruido(seg), 600)
    elif tipo == "interior_tren":
        x = pasa_bajas_rapido(ruido(seg), 350) + 0.2 * np.sin(2 * np.pi * 95 * tt) + 0.05 * np.sin(2 * np.pi * 438 * tt)
    else:
        raise ValueError(tipo)
    return bucle(normal(x, 0.6), 0.5)


def lluvia(seg: float, bajo_techo: bool, tren: bool = False) -> np.ndarray:
    """Lluvia: siseo de fondo y gotas. A la intemperie, brillante; sobre bóveda o techo, gotas
    graves y resonantes."""
    x = pasa_banda(ruido(seg), 3500 if not bajo_techo else 1200, 1500 if not bajo_techo else 500) * 0.5
    gotas = np.zeros(int(seg * SR))
    n = int(seg * (90 if not bajo_techo else 45))
    for _ in range(n):
        i = rng.integers(0, len(gotas) - 3000)
        d = 0.03 if not bajo_techo else 0.06
        f = rng.uniform(2500, 5000) if not bajo_techo else rng.uniform(300, 900 if not tren else 1400)
        g = np.sin(2 * np.pi * f * t(d)) * np.exp(-np.linspace(0, 8, int(d * SR)))
        gotas[i:i + len(g)] += g * rng.uniform(0.2, 1.0)
    return bucle(normal(x + gotas * 0.5, 0.6), 0.5)


# ---------- catálogo ----------

# clave: (función, grupo, bucle, descripción)
EFECTOS = {
    "traccion_fm86": (lambda: chopper(438, 4.0, (1, 2, 3)), "tren", True, "FM-86: chopper de tiristores 438 Hz (2 × 219 Hz)"),
    "traccion_neumatico": (lambda: chopper(330, 4.0, (1, 3, 5)), "tren", True, "Neumático clásico: chopper de tono fijo"),
    "traccion_fe07_arranque": (lambda: vvvf(4.5), "tren", False, "FE-07: VVVF IGBT, secuencia de modulación al arrancar"),
    "traccion_fe07": (lambda: chopper(1400, 4.0, (1, 2)), "tren", True, "FE-07: VVVF en crucero"),
    "traccion_mp82": (lambda: progresion(4.0), "tren", True, "MP-82: progresiones audibles"),
    "sacem_pitido": (lambda: pitido(1200, 1.0), "efectos", False, "SACEM: pitido de 1 s por sobrevelocidad"),
    "sacem_fu": (lambda: bucle(pitido(1000, 3.0)), "efectos", True, "SACEM: tono continuo en FU"),
    "arillo_alarma": (lambda: alarma(2.0), "efectos", True, "Arillo: alarma de hombre muerto"),
    "rodadura_ferrea_baja": (lambda: rodadura(6, "baja", True), "tren", True, "Rodadura férrea (Línea A), baja velocidad"),
    "rodadura_ferrea_media": (lambda: rodadura(6, "media", True), "tren", True, "Rodadura férrea, velocidad media"),
    "rodadura_ferrea_alta": (lambda: rodadura(6, "alta", True), "tren", True, "Rodadura férrea, alta velocidad"),
    "rodadura_neumatica_baja": (lambda: rodadura(6, "baja", False), "tren", True, "Rodadura neumática (9, 4, 7), baja"),
    "rodadura_neumatica_media": (lambda: rodadura(6, "media", False), "tren", True, "Rodadura neumática, media"),
    "rodadura_neumatica_alta": (lambda: rodadura(6, "alta", False), "tren", True, "Rodadura neumática, alta"),
    "frenado_ferreo": (lambda: frenado(3.0, True, False), "tren", False, "Frenado de servicio férreo: rechinido"),
    "frenado_neumatico": (lambda: frenado(3.0, False, False), "tren", False, "Frenado de servicio neumático"),
    "frenado_emergencia_ferreo": (lambda: frenado(3.5, True, True), "tren", False, "Frenado de emergencia férreo"),
    "frenado_emergencia_neumatico": (lambda: frenado(3.5, False, True), "tren", False, "Frenado de emergencia neumático"),
    "puertas_abrir": (lambda: puertas(True), "efectos", False, "Apertura de puertas"),
    "puertas_cerrar": (lambda: puertas(False), "efectos", False, "Cierre de puertas"),
    "aviso_cierre": (aviso_cierre, "efectos", False, "Aviso de cierre (genérico, no el del STC)"),
    "aviso_cierre_fm86": (aviso_cierre_fm86, "efectos", False, "Aviso de cierre FM-86: tono monofónico (síntesis desde la ficha)"),
    "aviso_cierre_fe07": (aviso_cierre_fe07, "efectos", False, "Aviso de cierre FE-07: aviso digital (síntesis genérica)"),
    "aviso_cierre_neumatico": (aviso_cierre_neumatico, "efectos", False, "Aviso de cierre neumático: campana (síntesis desde la ficha)"),
    "claxon": (claxon, "tren", False, "Claxon"),
    "torniquete": (torniquete, "efectos", False, "Torniquete"),
    "escalera_electrica": (lambda: escalera(5.0), "ambiente", True, "Escalera eléctrica"),
    "paso": (paso, "efectos", False, "Paso"),
    "murmullo": (lambda: murmullo(10.0), "ambiente", True, "Murmullo de andén (se mezcla según los NPC)"),
    "ambiente_tunel": (lambda: ambiente("tunel"), "ambiente", True, "Túnel"),
    "ambiente_subterranea": (lambda: ambiente("subterranea"), "ambiente", True, "Estación subterránea"),
    "ambiente_superficie": (lambda: ambiente("superficie"), "ambiente", True, "Estación de superficie con ciudad"),
    "ambiente_elevada": (lambda: ambiente("elevada"), "ambiente", True, "Estación elevada: viento y tráfico abajo"),
    "ambiente_interior_tren": (lambda: ambiente("interior_tren"), "ambiente", True, "Interior de tren"),
    "lluvia_intemperie": (lambda: lluvia(8.0, False), "ambiente", True, "Lluvia a la intemperie"),
    "lluvia_techo": (lambda: lluvia(8.0, True), "ambiente", True, "Lluvia sobre bóveda o cubierta"),
    "lluvia_tren": (lambda: lluvia(8.0, True, True), "ambiente", True, "Lluvia sobre el techo del tren"),
}


def voz(frases: list[dict]) -> list[dict]:
    if not shutil.which("espeak-ng"):
        raise SystemExit("falta espeak-ng (apt-get install espeak-ng)")
    r = []
    for f in frases:
        ruta = SALIDA / f"voz_{f['clave']}.wav"
        SALIDA.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory() as d:
            crudo = Path(d) / "v.wav"
            subprocess.run(["espeak-ng", "-v", "es-419", "-s", "150", "-p", "45", "-w", str(crudo), f["texto"]], check=True)
            with wave.open(str(crudo)) as w:
                sr0 = w.getframerate()
                datos = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(float) / 32767
        # a 44.1 kHz por interpolación lineal
        n = int(len(datos) * SR / sr0)
        x = np.interp(np.linspace(0, len(datos) - 1, n), np.arange(len(datos)), datos)
        guardar(f"voz_{f['clave']}", normal(x, 0.85))
        r.append({"clave": f"voz_{f['clave']}", "texto": f["texto"], "archivo": ruta.name, "grupo": "voz", "bucle": False,
                  "duracion": round(n / SR, 2), "fuente": "espeak-ng 1.51, voz es-419 (respaldo)",
                  "licencia": "audio generado; espeak-ng es GPL-3 (no aplica al audio generado)"})
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sin-voz", action="store_true")
    a = ap.parse_args()
    catalogo = []
    for clave, (fn, grupo, es_bucle, desc) in EFECTOS.items():
        x = fn()
        ruta = guardar(clave, x)
        catalogo.append({"clave": clave, "archivo": ruta.name, "grupo": grupo, "bucle": es_bucle,
                         "duracion": round(len(x) / SR, 2), "descripcion": desc,
                         "fuente": "síntesis propia (tools/audio/sintetizar.py)", "licencia": "CC0 (obra del proyecto)"})
        print(f"[audio] {clave}: {len(x) / SR:.1f} s")
    if not a.sin_voz:
        frases = json.loads((RAIZ / "assets" / "audio" / "frases.json").read_text(encoding="utf-8"))
        catalogo += voz(frases)
        print(f"[audio] {len(frases)} frases de voz de respaldo")
    for c in catalogo:
        c["sha256"] = hashlib.sha256((SALIDA / c["archivo"]).read_bytes()).hexdigest()
    CATALOGO.write_text(json.dumps(catalogo, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"[audio] {len(catalogo)} sonidos → {CATALOGO.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
