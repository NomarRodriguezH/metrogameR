#!/usr/bin/env python3
"""Fase 17 · Acomoda y dibuja las pantallas del HUD (build/hud/pantallas.json, de
tools/hud/exportar.luau) en las cuatro resoluciones de prueba, con el área segura de Roblox
(ScreenInsets = CoreUISafeInsets: barra superior y muesca), y revisa la usabilidad:

- botones de menos de 44 × 44 pt;
- elementos fuera del área segura o de la pantalla;
- texto que no cabe en su caja;
- tarjetas que se enciman.

Es una aproximación del motor de Roblox (UDim2, AnchorPoint, UIListLayout, UIGridLayout,
UIPadding, UISizeConstraint, AutomaticSize Y, ScrollingFrame), suficiente para revisar tamaños y
encimados. La tipografía es Inter (parecida a BuilderSans, que no está en la nube).

Salida: evidencia/fase-17/<pantalla>__<dispositivo>.png, revision.md y revision.json.
Uso: python3 tools/hud/render.py [pantallas.json] [--solo pantalla,...]
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "evidencia" / "fase-17"
FUENTES = {
    "Bold": "/usr/share/fonts/opentype/inter/Inter-Bold.otf",
    "Medium": "/usr/share/fonts/opentype/inter/Inter-Medium.otf",
}
TOQUE = 44
# Avisos y alarmas: duran unos segundos y deben quedar encima; no cuentan como encimados.
TRANSITORIOS = {"Avisos", "Alarma", "Abajo", "Radio", "Destello"}
ALTO_LINEA = 1.18

# Los dispositivos (tamaño, insets, escala) vienen en el JSON (tests/arnes/PantallasHUD.luau).
DISPOSITIVOS: dict = {}

_fuentes: dict = {}


def fuente(peso: str, tam: float) -> ImageFont.FreeTypeFont:
    clave = ("Bold" if peso in ("Bold", "SemiBold", "Heavy", "ExtraBold") else "Medium", round(tam * 4) / 4)
    if clave not in _fuentes:
        _fuentes[clave] = ImageFont.truetype(FUENTES[clave[0]], max(1, int(round(clave[1]))))
    return _fuentes[clave]


def lineas_de(texto: str, f: ImageFont.FreeTypeFont, ancho: float, envuelve: bool) -> list[str]:
    salida = []
    for parrafo in texto.split("\n"):
        if not envuelve:
            salida.append(parrafo)
            continue
        actual = ""
        for palabra in parrafo.split(" "):
            prueba = (actual + " " + palabra) if actual else palabra
            if f.getlength(prueba) <= ancho or not actual:
                actual = prueba
            else:
                salida.append(actual)
                actual = palabra
        salida.append(actual)
    return salida


def alto_texto(n: dict, ancho: float) -> float:
    if not n.get("texto"):
        return 0.0
    f = fuente(n.get("peso", "Medium"), n.get("tamTexto", 14))
    return len(lineas_de(n["texto"], f, ancho, n.get("envuelve", False))) * n.get("tamTexto", 14) * ALTO_LINEA


def hijos(n: dict) -> list[dict]:
    h = n.get("hijos") or []
    return h if isinstance(h, list) else []


def modificador(n: dict, clase: str) -> dict | None:
    for h in hijos(n):
        if h["clase"] == clase:
            return h
    return None


def es_gui(n: dict) -> bool:
    return "tam" in n


class Caja:
    __slots__ = ("x", "y", "w", "h", "n", "hijos", "visible", "recorte", "k")

    def __init__(self, n, x, y, w, h):
        self.n, self.x, self.y, self.w, self.h = n, x, y, w, h
        self.hijos: list[Caja] = []
        self.visible = n.get("visible", True)
        self.recorte = None
        self.k = 1.0


def limitar(n: dict, w: float, h: float) -> tuple[float, float]:
    c = modificador(n, "UISizeConstraint")
    if c:
        mx = c.get("max") or []
        if isinstance(mx, list):
            if len(mx) > 0 and mx[0] is not None:
                w = min(w, mx[0])
            if len(mx) > 1 and mx[1] is not None:
                h = min(h, mx[1])
    return w, h


def medir(n: dict, pw: float, ph: float) -> tuple[float, float]:
    """Tamaño propio (sin AutomaticSize) relativo al área del padre."""
    sx, ox, sy, oy = n["tam"]
    w, h = sx * pw + ox, sy * ph + oy
    return limitar(n, max(w, 0), max(h, 0))


def relleno(n: dict) -> tuple[float, float, float, float]:
    p = modificador(n, "UIPadding")
    return tuple(p["relleno"]) if p else (0, 0, 0, 0)


def acomodar(n: dict, x: float, y: float, w: float, h: float) -> Caja:
    """Acomoda el nodo con su caja ya resuelta (x, y, w, h) y a sus hijos."""
    caja = Caja(n, x, y, w, h)
    t, b, l, r = relleno(n)
    cx, cy, cw, ch = x + l, y + t, max(w - l - r, 0), max(h - t - b, 0)
    if n["clase"] == "ScrollingFrame":
        cw = max(cw, 0)
    gui = [h_ for h_ in hijos(n) if es_gui(h_)]
    lista = modificador(n, "UIListLayout")
    grid = modificador(n, "UIGridLayout")
    contenido = 0.0
    if grid:
        cel_w, cel_h = grid["celda"]
        ex, ey = grid["espacioCelda"]
        por_fila = max(1, int((cw + ex) // (cel_w + ex)))
        visibles = sorted([g for g in gui if g.get("visible", True)], key=lambda g: g.get("orden", 0))
        for i, g in enumerate(visibles):
            fila, col = divmod(i, por_fila)
            caja.hijos.append(acomodar(g, cx + col * (cel_w + ex), cy + fila * (cel_h + ey), cel_w, cel_h))
        filas = math.ceil(len(visibles) / por_fila) if visibles else 0
        contenido = filas * cel_h + max(filas - 1, 0) * ey
        for g in gui:
            if not g.get("visible", True):
                caja.hijos.append(acomodar(g, cx, cy, *medir(g, cw, ch)))
    elif lista:
        visibles = sorted([g for g in gui if g.get("visible", True)], key=lambda g: g.get("orden", 0))
        vertical = lista["direccion"] == "Vertical"
        pos = 0.0
        tams = []
        for g in visibles:
            gw, gh = medir(g, cw, ch)
            gw, gh = auto(g, gw, gh)
            tams.append((g, gw, gh))
        total = sum(t_[2] if vertical else t_[1] for t_ in tams) + max(len(tams) - 1, 0) * lista["espacio"]
        if vertical:
            inicio = {"Center": (ch - total) / 2, "Bottom": ch - total}.get(lista["alineaV"], 0)
        else:
            inicio = {"Center": (cw - total) / 2, "Right": cw - total}.get(lista["alineaH"], 0)
        pos = inicio
        for g, gw, gh in tams:
            if vertical:
                gx = cx + {"Center": (cw - gw) / 2, "Right": cw - gw}.get(lista["alineaH"], 0)
                caja.hijos.append(acomodar(g, gx, cy + pos, gw, gh))
                pos += gh + lista["espacio"]
            else:
                gy = cy + {"Center": (ch - gh) / 2, "Bottom": ch - gh}.get(lista["alineaV"], 0)
                caja.hijos.append(acomodar(g, cx + pos, gy, gw, gh))
                pos += gw + lista["espacio"]
        contenido = total
        for g in gui:
            if not g.get("visible", True):
                caja.hijos.append(acomodar(g, cx, cy, *medir(g, cw, ch)))
    else:
        for g in gui:
            gw, gh = medir(g, cw, ch)
            gw, gh = auto(g, gw, gh)
            px, ox, py, oy = g["pos"]
            ax, ay = g["ancla"]
            caja.hijos.append(acomodar(g, cx + px * cw + ox - ax * gw, cy + py * ch + oy - ay * gh, gw, gh))
            contenido = max(contenido, (caja.hijos[-1].y + caja.hijos[-1].h) - cy)
    if n["clase"] == "ScrollingFrame" or n.get("recorta"):
        caja.recorte = (x, y, w, h)
    return caja


def auto(n: dict, w: float, h: float) -> tuple[float, float]:
    """Alto con AutomaticSize Y: el del contenido (texto o hijos en lista) más el relleno."""
    if n.get("auto") not in ("Y", "XY"):
        return w, h
    t, b, l, r = relleno(n)
    cw = max(w - l - r, 0)
    contenido = 0.0
    if "texto" in n:
        contenido = alto_texto(n, cw)
    lista = modificador(n, "UIListLayout")
    gui = [g for g in hijos(n) if es_gui(g) and g.get("visible", True)]
    if lista and gui:
        if lista["direccion"] == "Vertical":
            altos = [auto(g, *medir(g, cw, 0))[1] for g in gui]
            contenido = max(contenido, sum(altos) + max(len(altos) - 1, 0) * lista["espacio"])
        else:
            contenido = max([contenido] + [auto(g, *medir(g, cw, 0))[1] for g in gui])
    _, hmax = limitar(n, w, 1e9)
    return w, min(max(h, contenido + t + b), hmax)


# ===== Dibujo =====

def fondo_escena(w: int, h: int) -> Image.Image:
    """Escena neutra de fondo: cielo, ciudad lejana y andén (para ver la transparencia)."""
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for yy in range(h):
        k = yy / max(h - 1, 1)
        if k < 0.55:
            c = (int(120 + 60 * k), int(150 + 50 * k), int(185 + 30 * k))
        else:
            c = (int(70 - 20 * k), int(70 - 20 * k), int(78 - 20 * k))
        d.line([(0, yy), (w, yy)], fill=c)
    paso = max(w // 40, 6)
    for i in range(0, w, paso):
        alto = int(h * (0.08 + 0.12 * ((i * 7919) % 97) / 97))
        d.rectangle([i, int(h * 0.55) - alto, i + paso - 2, int(h * 0.55)], fill=(96, 102, 116))
    d.rectangle([0, int(h * 0.86), w, int(h * 0.88)], fill=(214, 190, 40))  # línea amarilla
    return im


def mezclar(c, a):
    return tuple(c) + (int(255 * (1 - a)),)


def radio_de(n: dict, w: float, h: float) -> float:
    c = modificador(n, "UICorner")
    if not c:
        return 0
    s, o = c["radio"]
    return min(s * min(w, h) + o, min(w, h) / 2)


def dibujar(caja: Caja, capa: Image.Image, e: float, recorte=None):
    if not caja.visible:
        return
    n = caja.n
    x0, y0, x1, y1 = caja.x * e, caja.y * e, (caja.x + caja.w) * e, (caja.y + caja.h) * e
    if recorte:
        rx0, ry0, rx1, ry1 = recorte
        if x1 < rx0 or y1 < ry0 or x0 > rx1 or y0 > ry1:
            return
    lienzo = Image.new("RGBA", capa.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lienzo)
    transp = n.get("transp", 1)
    k = caja.k
    radio = radio_de(n, caja.w / k, caja.h / k) * k * e
    if n.get("rotacion"):
        # Segmentos de la gráfica: línea rotada.
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        ang = math.radians(n["rotacion"])
        dx, dy = math.cos(ang) * (x1 - x0) / 2, math.sin(ang) * (x1 - x0) / 2
        d.line([(cx - dx, cy - dy), (cx + dx, cy + dy)], fill=mezclar(n["fondo"], transp), width=max(1, int(2 * e * k)))
    elif transp < 1 and x1 > x0 and y1 > y0:
        d.rounded_rectangle([x0, y0, x1, y1], radius=radio, fill=mezclar(n["fondo"], transp))
    trazo = modificador(n, "UIStroke")
    if trazo and transp < 1:
        d.rounded_rectangle([x0, y0, x1, y1], radius=radio, outline=tuple(trazo["color"]), width=max(1, int(trazo["grosor"] * e * k)))
    if n.get("texto"):
        t, b, l, r = (v * k for v in relleno(n))
        # Corte de líneas en unidades de la interfaz (como el acomodo); se dibuja escalado.
        f1 = fuente(n.get("peso", "Medium"), n.get("tamTexto", 14))
        lineas = lineas_de(n["texto"], f1, (caja.w - l - r) / k, n.get("envuelve", False))
        f = fuente(n.get("peso", "Medium"), n.get("tamTexto", 14) * e * k)
        ancho = (caja.w - l - r) * e
        alto_l = n.get("tamTexto", 14) * ALTO_LINEA * e * k
        total = alto_l * len(lineas)
        ty0 = y0 + t * e
        th = (caja.h - t - b) * e
        ty = {"Top": ty0, "Bottom": ty0 + th - total}.get(n.get("alineaY"), ty0 + (th - total) / 2)
        for i, linea in enumerate(lineas):
            lw = f.getlength(linea)
            tx = {"Left": x0 + l * e, "Right": x1 - r * e - lw}.get(n.get("alineaX"), x0 + l * e + (ancho - lw) / 2)
            d.text((tx, ty + i * alto_l + alto_l * 0.08), linea, font=f, fill=tuple(n.get("colorTexto", (255, 255, 255))))
    if recorte:
        mascara = Image.new("L", capa.size, 0)
        ImageDraw.Draw(mascara).rectangle(recorte, fill=255)
        lienzo.putalpha(Image.composite(lienzo.getchannel("A"), Image.new("L", capa.size, 0), mascara))
    capa.alpha_composite(lienzo)
    nuevo = recorte
    if caja.recorte:
        rx, ry, rw, rh = caja.recorte
        r2 = (rx * e, ry * e, (rx + rw) * e, (ry + rh) * e)
        nuevo = r2 if not recorte else (max(r2[0], recorte[0]), max(r2[1], recorte[1]), min(r2[2], recorte[2]), min(r2[3], recorte[3]))
    for h in sorted(caja.hijos, key=lambda c: c.n.get("z", 1)):
        dibujar(h, capa, e, nuevo)


# ===== Revisión =====

def revisar(raiz: Caja, area: tuple[float, float, float, float], pantalla: tuple[int, int]) -> list[dict]:
    problemas = []
    ax0, ay0, ax1, ay1 = area

    def recorrer(c: Caja, recortado: tuple | None, padre_visible: bool):
        if not (c.visible and padre_visible):
            return
        n = c.n
        x0, y0, x1, y1 = c.x, c.y, c.x + c.w, c.y + c.h
        dentro = True
        if recortado:
            rx0, ry0, rx1, ry1 = recortado
            dentro = not (y1 <= ry0 + 1 or y0 >= ry1 - 1)
        if n.get("boton") and dentro and (c.w < TOQUE - 0.5 or c.h < TOQUE - 0.5):
            problemas.append({"tipo": "toque", "detalle": f"«{n.get('texto', '')}» mide {c.w:.0f} × {c.h:.0f} pt"})
        if es_gui(n) and n.get("transp", 1) < 1 or n.get("texto") or n.get("boton"):
            if not recortado and (x0 < ax0 - 0.5 or y0 < ay0 - 0.5 or x1 > ax1 + 0.5 or y1 > ay1 + 0.5):
                problemas.append({"tipo": "fuera", "detalle": f"{n['nombre']} «{n.get('texto', '')[:40]}» sale del área segura ({x0:.0f},{y0:.0f})–({x1:.0f},{y1:.0f})"})
        if n.get("texto") and n.get("auto") not in ("Y", "XY") and dentro:
            t, b, l, r = relleno(n)
            f = fuente(n.get("peso", "Medium"), n.get("tamTexto", 14))
            cw, ch = c.w / c.k, c.h / c.k
            lineas = lineas_de(n["texto"], f, cw - l - r, n.get("envuelve", False))
            ancho = max(f.getlength(li) for li in lineas)
            alto = len(lineas) * n.get("tamTexto", 14) * ALTO_LINEA
            if ancho > cw - l - r + 1 or alto > ch - t - b + 2:
                problemas.append({"tipo": "texto", "detalle": f"«{n['texto'][:50]}» no cabe en {c.w:.0f} × {c.h:.0f} pt"})
        nuevo = recortado
        if c.recorte:
            rx, ry, rw, rh = c.recorte
            nuevo = (rx, ry, rx + rw, ry + rh)
        for h in c.hijos:
            recorrer(h, nuevo, True)

    recorrer(raiz, None, True)
    # Tarjetas del primer nivel que se enciman (solo las visibles con fondo).
    tarjetas = []

    def primer_nivel(c: Caja):
        for h in c.hijos:
            if not h.visible or h.n["nombre"] in TRANSITORIOS:
                continue
            if h.n.get("transp", 1) < 1 and h.n["clase"] in ("Frame", "TextLabel", "ScrollingFrame") and h.w * h.h > 0:
                tarjetas.append(h)
            elif h.n.get("transp", 1) >= 1 and h.n["clase"] == "Frame":
                primer_nivel(h)

    primer_nivel(raiz)
    for i, a in enumerate(tarjetas):
        for b in tarjetas[i + 1:]:
            if a.n["nombre"] == "Destello" or b.n["nombre"] == "Destello":
                continue
            sx = min(a.x + a.w, b.x + b.w) - max(a.x, b.x)
            sy = min(a.y + a.h, b.y + b.h) - max(a.y, b.y)
            if sx > 2 and sy > 2:
                problemas.append({"tipo": "encimado", "detalle": f"{a.n['nombre']} y {b.n['nombre']} se enciman {sx:.0f} × {sy:.0f} pt"})
    return problemas


def escalar_cajas(c: Caja, ox: float, oy: float, k: float):
    """Pasa una caja acomodada en unidades de la interfaz a pt de pantalla (UIScale)."""
    c.x, c.y, c.w, c.h = ox + c.x * k, oy + c.y * k, c.w * k, c.h * k
    c.k = k
    if c.recorte:
        rx, ry, rw, rh = c.recorte
        c.recorte = (ox + rx * k, oy + ry * k, rw * k, rh * k)
    for h in c.hijos:
        escalar_cajas(h, ox, oy, k)


def raiz_pantalla(arbol: dict, disp: dict) -> tuple[Caja, tuple]:
    w, h = disp["tam"]
    il, it, ir, ib = disp["insets"]
    area = (il, it, w - ir, h - ib)
    u = modificador(arbol, "UIScale")
    k = u["escala"] if u else 1.0
    aw, ah = (area[2] - area[0]) / k, (area[3] - area[1]) / k
    falsa = {"clase": "ScreenGui", "nombre": "Pantalla", "tam": [0, aw, 0, ah],
             "pos": [0, 0, 0, 0], "ancla": [0, 0], "transp": 1, "hijos": hijos(arbol)}
    caja = acomodar(falsa, 0, 0, aw, ah)
    escalar_cajas(caja, area[0], area[1], k)
    return caja, area


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("entrada", nargs="?", default=str(RAIZ / "build" / "hud" / "pantallas.json"))
    ap.add_argument("--solo", default="")
    a = ap.parse_args()
    datos = json.loads(Path(a.entrada).read_text(encoding="utf-8"))
    for d in datos["dispositivos"]:
        DISPOSITIVOS[d["clave"]] = {"tam": (d["ancho"], d["alto"]), "insets": tuple(d["insets"]), "escala": d["escala"], "nombre": d["nombre"]}
    solo = set(filter(None, a.solo.split(",")))
    for viejo in SALIDA.glob("*__*.png"):
        viejo.unlink()
    SALIDA.mkdir(parents=True, exist_ok=True)
    informe = []
    for p in datos["pantallas"]:
        if solo and p["nombre"] not in solo:
            continue
        for clave, disp in [(p["dispositivo"], DISPOSITIVOS[p["dispositivo"]])]:
            caja, area = raiz_pantalla(p["arbol"], disp)
            e = disp["escala"]
            w, h = disp["tam"]
            im = fondo_escena(w * e, h * e).convert("RGBA")
            dibujar(caja, im, e)
            # Área segura punteada (solo como guía).
            d = ImageDraw.Draw(im)
            if area != (0, 0, w, h):
                d.rectangle([area[0] * e, area[1] * e, area[2] * e - 1, area[3] * e - 1], outline=(255, 255, 255, 90), width=1)
            ruta = SALIDA / f"{p['nombre']}__{clave}.png"
            im.convert("RGB").save(ruta, optimize=True)
            problemas = revisar(caja, area, (w, h))
            informe.append({"pantalla": p["nombre"], "dispositivo": clave, "problemas": problemas})
    (SALIDA / "revision.json").write_text(json.dumps(informe, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    lineas = ["# Revisión de usabilidad del HUD (N4, generada)", "",
              "Generada por `tools/hud/render.py` sobre `tools/hud/exportar.luau`. Aproximación del motor:",
              "confirmar en el emulador de Studio. Los avisos y la alarma (transitorios) pueden quedar",
              "encima de las tarjetas: no cuentan como encimados.", "",
              "| Pantalla | Dispositivo | Problemas |", "|---|---|---|"]
    for r in informe:
        txt = "; ".join(f"{x['tipo']}: {x['detalle']}" for x in r["problemas"]) or "ninguno"
        lineas.append(f"| {r['pantalla']} | {DISPOSITIVOS[r['dispositivo']]['nombre']} | {txt} |")
    total = sum(len(r["problemas"]) for r in informe)
    lineas += ["", f"Total: {total} problemas en {len(informe)} capturas."]
    (SALIDA / "revision.md").write_text("\n".join(lineas) + "\n", encoding="utf-8")
    print(f"[hud] {len(informe)} capturas, {total} problemas → {SALIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
