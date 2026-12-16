# Cubo de prueba del cielo (Fase 12)

Seis imágenes rotuladas con la convención de los renders de `tools/ciudad/render_horizonte.py`:
`Ft` mira al norte (−Z del juego), `Bk` al sur (+Z), `Lf` al oeste (−X), `Rt` al este (+X).

En Studio: sube las seis, ponlas en un `Sky` (SkyboxFt = Ft.png, etc.) y mira con la cámara
hacia −Z (la vista por defecto). Anota qué rótulo se ve y si alguno sale girado. Con eso se fija
`Config.OrientacionCieloGrados` (giro en Y) y, si hace falta, se rotan las imágenes al subirlas.
