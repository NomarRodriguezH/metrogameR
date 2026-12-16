"""Fase 11 §3.4 · Referencias visuales paramétricas low poly de la rebanada.

- Puentes: el del Periférico (Av. Canal de San Juan, OSM w27572971) y todo puente vehicular o
  peatonal de OSM en la capa cercana del corredor (los peatonales de Zaragoza son parte de la
  vista): tablero, pilas y, en los peatonales, torres de escalera.
- CETRAM Pantitlán (OSM w43705661): andenes de autobús con cubiertas largas sobre columnas.
- Palacio de los Deportes (OSM r20951534): cúpula facetada de cobre (16 × 4).
- Arboleda de la Ciudad Deportiva (OSM w346399050): árboles low poly dentro del polígono.
- Mercado de Jamaica (OSM w1164605686): nave con bóvedas en serie.
Equilibrio silueta/triángulos documentado en evidencia/fase-11/referencias.md.
"""
from __future__ import annotations

import math

import alturas as A
import corredores as C
import geometria as G
import mapeo as M

MPS = G.MPS
IDS_AREA = {"cetram": ("w", 43705661), "palacio": ("r", 20951534), "deportiva": ("w", 346399050), "jamaica": ("w", 1164605686),
             "leandro": ("w", 346399044)}
_cache: dict = {}


def _osm():
    """Polígonos de las referencias y puentes de OSM (lon, lat) del extracto."""
    if _cache:
        return _cache
    import osmium

    import fuentes as Fu

    class H(osmium.SimpleHandler):
        def __init__(self):
            super().__init__()
            self.areas = {}
            self.puentes = []

        def area(self, a):
            clave = ("w" if a.from_way() else "r", a.orig_id())
            for nombre, ident in IDS_AREA.items():
                if clave == ident:
                    for ext in a.outer_rings():
                        self.areas[nombre] = [(n.lon, n.lat) for n in ext]
                        break

        def way(self, w):
            if not w.tags.get("bridge") or not w.tags.get("highway"):
                return
            if w.tags.get("highway") not in ("trunk", "primary", "secondary", "tertiary", "footway", "motorway", "primary_link", "trunk_link"):
                return
            try:
                pts = [(n.lon, n.lat) for n in w.nodes]
            except Exception:
                return
            self.puentes.append({"id": w.id, "pts": pts, "highway": w.tags.get("highway"),
                                 "lanes": w.tags.get("lanes"), "layer": w.tags.get("layer"), "name": w.tags.get("name")})

    h = H()
    h.apply_file(str(Fu.PBF), locations=True)
    h.puentes.sort(key=lambda p: p["id"])
    _cache["areas"] = h.areas
    _cache["puentes"] = h.puentes
    return _cache


def agregar(acu: G.Acumulador, corredor: str, mp, bloque, stats: dict):
    datos = _osm()
    x0, y0, x1, y1 = C.caja(corredor, C.RADIO_MEDIA + 2500)
    stats.setdefault("referencias", {})
    tris = stats.setdefault("triangulos_referencias", {})

    def total():
        return sum(len(m.t) for lista in acu.mallas.values() for m in lista)

    def dentro(lon, lat, caja=(x0, y0, x1, y1)):
        if not (caja[0] <= lon <= caja[2] and caja[1] <= lat <= caja[3]):
            return False
        return C.dueno(*mp.plano.xy(lon, lat)) == corredor

    # Puentes en la capa cercana.
    vias = mp.vias_mundo([mp.ref])
    for p in datos["puentes"]:
        pts_mundo, s_lista = [], []
        lon_c = sum(q[0] for q in p["pts"]) / len(p["pts"])
        lat_c = sum(q[1] for q in p["pts"]) / len(p["pts"])
        if not dentro(lon_c, lat_c):
            continue
        for lon, lat in p["pts"]:
            x, y = mp.plano.xy(lon, lat)
            s, l, tg = mp.sl(x, y)
            if abs(l) > C.RADIO_CERCANA:
                continue
            pts_mundo.append(mp.mundo_centro(s, l, tg))
            s_lista.append(s)
        if len(pts_mundo) < 2:
            continue
        peatonal = p["highway"] == "footway"
        antes = total()
        ancho = 2.6 if peatonal else max(int(p["lanes"] or 2), 2) * 3.2 + 1.0
        alto = 5.6 if peatonal else 6.8 * (2 if p["layer"] == "2" else 1)
        b = bloque(s_lista[len(s_lista) // 2], "cercana")
        n = len(pts_mundo) - 1
        G.cinta(acu.malla(b, "puente", 12 * n), pts_mundo, ancho / MPS, (alto - 0.8) / MPS, 0.8 / MPS)
        if peatonal:
            G.cinta(acu.malla(b, "barandal", 12 * n), G.desplazar(pts_mundo, ancho / 2 / MPS), 0.08 / MPS, alto / MPS, 1.1 / MPS)
            for x, z in (pts_mundo[0], pts_mundo[-1]):
                if any(math.hypot(x - vx, z - vz) < M.LIBRE_VIA_M / MPS for vx, vz in vias):
                    continue  # torre de escalera sobre la vía: el acceso real baja al andén
                G.caja(acu.malla(b, "puente", 12), (x, 0, z), (3.0 / MPS, alto / MPS, 3.0 / MPS))
        for x, z, _ in G.muestrear(pts_mundo, 25 / MPS):
            # Ninguna pila sobre la vía (el Periférico cruza Zaragoza encima de la Línea A).
            if any(math.hypot(x - vx, z - vz) < M.LIBRE_VIA_M / MPS for vx, vz in vias):
                continue
            G.caja(acu.malla(b, "puente", 12), (x, 0, z), (1.2 / MPS, (alto - 0.8) / MPS, 1.2 / MPS))
        clave = "puentes_peatonales" if peatonal else "puentes_vehiculares"
        stats["referencias"][clave] = stats["referencias"].get(clave, 0) + 1
        tris[clave] = tris.get(clave, 0) + total() - antes

    areas = datos["areas"]
    # CETRAM Pantitlán: cubiertas largas paralelas al eje mayor del polígono.
    def jamaica(acu, mp, pts, bloque, stats):
        _mercado(acu, mp, pts, bloque, stats)
        _flores(acu, mp, pts, bloque, stats)
        _escultura(acu, mp, bloque, stats)

    def leandro(acu, mp, pts, bloque, stats):
        # Deportivo Leandro Valle (visible desde Agrícola Oriental, fase-12 §3.5): arboleda y
        # canchas como masa verde, igual que la Ciudad Deportiva.
        _arboleda(acu, mp, pts, bloque, stats, "deportivo_leandro_valle_arboles")

    for clave, funcion in (("cetram", _cetram), ("palacio", _cupula), ("deportiva", _arboleda), ("jamaica", jamaica),
                           ("leandro", leandro)):
        if clave in areas and dentro(*areas[clave][0]):
            antes = total()
            funcion(acu, mp, areas[clave], bloque, stats)
            tris[clave] = total() - antes


def _plano(mp, pts):
    return [mp.plano.xy(lon, lat) for lon, lat in pts]


def _ejes(pl):
    """Rectángulo mínimo del polígono: centro, eje mayor unitario, largo y ancho (m)."""
    from shapely.geometry import Polygon

    r = Polygon(pl).minimum_rotated_rectangle
    c = list(r.exterior.coords)[:4]
    l1 = math.hypot(c[1][0] - c[0][0], c[1][1] - c[0][1])
    l2 = math.hypot(c[2][0] - c[1][0], c[2][1] - c[1][1])
    if l1 >= l2:
        u = ((c[1][0] - c[0][0]) / l1, (c[1][1] - c[0][1]) / l1)
        largo, ancho = l1, l2
    else:
        u = ((c[2][0] - c[1][0]) / l2, (c[2][1] - c[1][1]) / l2)
        largo, ancho = l2, l1
    cx = sum(p[0] for p in c) / 4
    cy = sum(p[1] for p in c) / 4
    return (cx, cy), u, largo, ancho


def _rigido(mp, cx, cy, u, largo, ancho):
    """Rectángulo colocado como pieza rígida: centro mapeado con la hipótesis A, orientación del
    eje mayor según el mapeo local y tamaño real × F^−0.5 (como el frente de la capa cercana).
    Devuelve las cuatro esquinas (X, Z) en el orden a, b (a lo largo), c, d."""
    s, l, tg = mp.sl(cx, cy)
    X, Z = mp.mundo_centro(s, l, tg)
    paso = 20.0
    s2, l2, tg2 = mp.sl(cx + u[0] * paso, cy + u[1] * paso)
    X2, Z2 = mp.mundo_centro(s2, l2, tg2)
    du = (X2 - X, Z2 - Z)
    n = math.hypot(*du)
    if n < 1e-6:  # fuera de la punta del eje: la orientación del plano (Z = −y)
        du, n = (u[0], -u[1]), 1.0
    du = (du[0] / n, du[1] / n)
    dv = (-du[1], du[0])
    k = M.F ** -0.5 / MPS
    L, A_ = largo * k / 2, ancho * k / 2
    return [(X + du[0] * a * L + dv[0] * c * A_, Z + du[1] * a * L + dv[1] * c * A_)
            for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def _cetram(acu, mp, pts, bloque, stats):
    """Cubiertas largas paralelas al eje mayor del polígono del CETRAM.

    El CETRAM está en la punta del corredor L9 (Pantitlán): ahí la proyección sobre el eje se pega
    al extremo y mapear esquinas o filas por separado las abre en abanico. Se coloca rígido con
    _rigido y las filas se trazan dentro de ese rectángulo."""
    (cx, cy), u, largo, ancho = _ejes(_plano(mp, pts))
    s_c = mp.sl(cx, cy)[0]
    (ax, az), (bx, bz), (qx, qz), (dx, dz) = _rigido(mp, cx, cy, u, largo, ancho)

    def punto(t, f):
        x0, z0 = ax + (bx - ax) * t, az + (bz - az) * t
        x1, z1 = dx + (qx - dx) * t, dz + (qz - dz) * t
        return (x0 + (x1 - x0) * f, z0 + (z1 - z0) * f)

    filas = max(2, int(ancho // 14))
    bl = bloque(s_c, "cercana")
    for i in range(filas):
        f = (i + 0.5) / filas
        linea = [punto(0.1, f), punto(0.9, f)]
        # Banqueta de cada andén: donde se forman las filas de personas (Fase 12).
        stats.setdefault("cetram_andenes", []).append([[round(x, 2), 0.0, round(z, 2)] for x, z in linea])
        G.cinta(acu.malla(bl, "cetram_techo", 12), linea, 7.0 / MPS, 4.2 / MPS, 0.35 / MPS)
        for x, z, _ in G.muestrear(linea, 20 / MPS):  # columnas cada 20 m: silueta igual, mitad de triángulos
            G.caja(acu.malla(bl, "cetram_columna", 12), (x, 0, z), (0.35 / MPS, 4.2 / MPS, 0.35 / MPS))
        G.cinta(acu.malla(bl, "banqueta", 12), linea, 3.0 / MPS, 0.0, 0.2 / MPS)
    stats["referencias"]["cetram_andenes"] = filas  # (las líneas van en stats["cetram_andenes"])


def _cupula(acu, mp, pts, bloque, stats):
    pl = _plano(mp, pts)
    cx = sum(p[0] for p in pl) / len(pl)
    cy = sum(p[1] for p in pl) / len(pl)
    s, l, tg = mp.sl(cx, cy)
    X, Z = mp.mundo_centro(s, l, tg)
    cercana = abs(l) <= C.RADIO_CERCANA
    # Cúpula de unos 130 m de diámetro. Fuera de la capa cercana una referencia icónica se reduce
    # solo por 1/√F (como el frente cercano), no por 1/F: si no, desde L9 queda como un punto.
    radio = 66.0 if cercana else 66.0 / 2 ** 0.5
    alto = 30.0 * (1 if cercana else C.EXAGERACION)
    b = bloque(s, "cercana" if cercana else "media")
    m = acu.malla(b, "cupula_cobre", 16 * 4 * 2 + 16)
    lados, anillos = 16, 4
    filas = []
    for k in range(anillos + 1):
        f = k / anillos
        r = radio * math.cos(f * math.pi / 2)
        y = alto * math.sin(f * math.pi / 2) + 6.0
        filas.append([m.vertice(((X * MPS + r * math.cos(2 * math.pi * j / lados)) / MPS, y / MPS,
                                 (Z * MPS + r * math.sin(2 * math.pi * j / lados)) / MPS)) for j in range(lados)])
    for k in range(anillos):
        for j in range(lados):
            a, bb = filas[k][j], filas[k][(j + 1) % lados]
            c, d = filas[k + 1][(j + 1) % lados], filas[k + 1][j]
            m.tri(a, c, bb)
            m.tri(a, d, c)
    # Tambor de base.
    G.cilindro(acu.malla(b, "concreto", 64), (X, 0, Z), radio / MPS, 6.0 / MPS, 16)
    stats["referencias"]["palacio_de_los_deportes"] = 1


def _arboleda(acu, mp, pts, bloque, stats, clave="arboleda_deportiva_arboles"):
    from shapely.geometry import Point, Polygon

    pl = _plano(mp, pts)
    poly = Polygon(pl)
    x0, y0, x1, y1 = poly.bounds
    paso = 38.0
    n = 0
    y = y0
    while y < y1 and n < 1600:
        x = x0
        while x < x1 and n < 1600:
            jx = (A.azar(round(x), round(y), "x") - 0.5) * paso * 0.8
            jy = (A.azar(round(x), round(y), "y") - 0.5) * paso * 0.8
            if poly.contains(Point(x + jx, y + jy)):
                s, l, tg = mp.sl(x + jx, y + jy)
                X, Z = mp.mundo_centro(s, l, tg)
                cercana = abs(l) <= C.RADIO_CERCANA
                k = 1.0 if cercana else 1 / 2 ** 0.5
                b = bloque(s, "cercana" if cercana else "media")
                G.copa(acu.malla(b, "copa", 8), (X, 1.5 / MPS, Z), 4.0 * k / MPS, 9.0 * k / MPS)
                n += 1
            x += paso
        y += paso
    stats["referencias"][clave] = n


COLORES_FLORES = ["c8283c", "f2c230", "e86fa0", "f4f1ea", "e8762c", "8b3fa8"]
ESCULTURA = (19.41072, -99.12135)  # lat, lon: junto al acceso de L4-02 (provisional, ficha ADN)


def _flores(acu, mp, pts, bloque, stats):
    """Puestos de flores en la banqueta alrededor del Mercado de Jamaica (fase-13 §3.3): mesa,
    toldo y cubetas de un color por puesto, cada 4 m a 3 m afuera del muro."""
    from shapely.geometry import Polygon

    pl = Polygon(_plano(mp, pts)).minimum_rotated_rectangle
    anillo = list(pl.buffer(3.0, join_style=2).exterior.coords)
    n = 0
    for (x0, y0), (x1, y1) in zip(anillo, anillo[1:]):
        largo = math.hypot(x1 - x0, y1 - y0)
        k = 2.0
        while k < largo - 2.0:
            u = k / largo
            x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
            s, l, tg = mp.sl(x, y)
            X, Z = mp.mundo_centro(s, l, tg)
            b = bloque(s, "cercana" if abs(l) <= C.RADIO_CERCANA else "media")
            rumbo = math.atan2(-(y1 - y0), x1 - x0)
            color = COLORES_FLORES[int(A.azar(round(x), round(y), "flor") * len(COLORES_FLORES))]
            G.caja(acu.malla(b, "puesto", 12), (X, 0, Z), (2.4 / MPS, 0.9 / MPS, 1.2 / MPS), rumbo)
            G.caja(acu.malla(b, f"flores_{color}", 12), (X, 0.9 / MPS, Z), (2.2 / MPS, 0.45 / MPS, 1.0 / MPS), rumbo)
            G.caja(acu.malla(b, "toldo", 12), (X, 2.2 / MPS, Z), (2.8 / MPS, 0.12 / MPS, 2.0 / MPS), rumbo)
            n += 1
            k += 4.0
    stats["referencias"]["puestos_de_flores"] = n


def _escultura(acu, mp, bloque, stats):
    """Escultura exterior de Jamaica (ficha ADN): volumen gris de concreto con tubos rojos y base
    roja, como silueta de 6 m. Posición y forma provisionales (H-03)."""
    x, y = mp.plano.xy(ESCULTURA[1], ESCULTURA[0])
    s, l, tg = mp.sl(x, y)
    X, Z = mp.mundo_centro(s, l, tg)
    b = bloque(s, "cercana")
    G.caja(acu.malla(b, "escultura_base", 12), (X, 0, Z), (3.2 / MPS, 0.5 / MPS, 3.2 / MPS))
    G.caja(acu.malla(b, "escultura_concreto", 12), (X, 0.5 / MPS, Z), (1.6 / MPS, 5.5 / MPS, 1.0 / MPS), 0.3)
    G.caja(acu.malla(b, "escultura_concreto", 12), (X + 0.8 / MPS, 3.0 / MPS, Z), (2.6 / MPS, 0.9 / MPS, 0.8 / MPS), -0.4)
    for i, dx in enumerate((-0.9, 0.0, 0.9)):
        G.cilindro(acu.malla(b, "escultura_tubo", 24), (X + dx / MPS, 0.5 / MPS, Z + 0.9 / MPS), 0.18 / MPS,
                   (4.0 + i) / MPS, 6)
    stats["referencias"]["escultura_jamaica"] = 1


def _mercado(acu, mp, pts, bloque, stats):
    (cx, cy), u, largo, ancho = _ejes(_plano(mp, pts))
    v = (-u[1], u[0])
    s, l, tg = mp.sl(cx, cy)
    cercana = abs(l) <= C.RADIO_CERCANA
    b = bloque(s, "cercana" if cercana else "media")
    esquinas = []
    for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x = cx + u[0] * a * largo / 2 + v[0] * c * ancho / 2
        y = cy + u[1] * a * largo / 2 + v[1] * c * ancho / 2
        ss, ll, tt = mp.sl(x, y)
        esquinas.append(mp.mundo_centro(ss, ll, tt))
    G.extrusion(acu.malla(b, "mercado_muro", 16), esquinas, 0.0, 6.0 / MPS, acu.malla(b, "mercado_muro", 4))
    # Bóvedas en serie a lo ancho (perfil de 6 segmentos cada 12 m).
    naves = max(2, int(largo // 12))
    m = acu.malla(b, "mercado_techo", naves * 6 * 2)
    (ax, az), (bx, bz), (cx2, cz2), (dx, dz) = esquinas
    for i in range(naves):
        t0, t1 = i / naves, (i + 1) / naves
        for k in range(6):
            f0, f1 = k / 6, (k + 1) / 6
            def punto(t, f):
                # sobre el borde largo (a→b) en t, a lo ancho (a→d) en f
                x = ax + (bx - ax) * t + (dx - ax) * f
                z = az + (bz - az) * t + (dz - az) * f
                y = 6.0 + 3.0 * math.sin(f * math.pi)
                return (x, y / MPS, z)
            # cada nave es una bóveda a lo ancho que se repite a lo largo
            p00, p01 = punto(t0, f0), punto(t0, f1)
            p10, p11 = punto(t1, f0), punto(t1, f1)
            i0, i1, i2, i3 = m.vertice(p00), m.vertice(p01), m.vertice(p11), m.vertice(p10)
            m.tri(i0, i2, i1)
            m.tri(i0, i3, i2)
    stats["referencias"]["mercado_de_jamaica_naves"] = naves
