# Referencias del tramo Pantitlán – Canal de San Juan (requerimientos §9.3; Fase 12 §3.5)

Lista de verificación con su estado: **C** = confirmada en datos abiertos y modelada en su capa;
**P** = no confirmada (o confirmada solo en parte), con la fuente consultada. Las cifras salen de
los manifiestos de `assets/ciudad/` y de `assets/ciudad/<corredor>/carriles.json`.

## Lista de la sección 9.3

| # | Referencia | Estado | Fuente | Dónde y cómo |
|---|---|---|---|---|
| 1 | Avenida que sigue la Línea A en superficie (Calz. General Ignacio Zaragoza) y sus cruces principales, con camellón, carriles y tráfico | **C** | OSM (`datos/vialidades/`, ODbL) | Arroyos de ambos sentidos a los lados de la vía, camellón con árboles, banquetas cortadas en los cruces; 36 carriles de Zaragoza y 8 cruces con semáforo en el corredor; tráfico de `TraficoCalle` en ambos sentidos. Render: `fase12-agricola-cabina-dia.png` |
| 2 | Entorno de terminal y paraderos de Pantitlán visible desde el andén elevado de L9 | **C** | OSM w43705661 (CETRAM Pantitlán), por id; por nombre no aparece (`datos/referencias_visuales.csv`) | 16 andenes con cubierta (1 760 triángulos) y filas de personas en cada andén (`PersonasCalle`); paraderos con filas junto a las estaciones. Render: `fase11-ref-cetram.png`, `fase12-l9-anden-poniente-dia.png` |
| 3 | Tejido urbano bajo y denso de Iztacalco alrededor de Agrícola Oriental y Canal de San Juan, con azoteas, tinacos y antenas | **C** (alturas **P**) | Overture 2026-11-18.0: OSM + Microsoft ML + Google Open Buildings (ODbL) | 1 220 edificios en la capa cercana y 604 manzanas en la media de LA; 764 tinacos, 240 antenas, 447 postes con cableado, 228 árboles. Las alturas son por regla de zona: casi ninguna huella trae altura medida (`docs/decisiones.md`) |
| 4 | Siluetas lejanas de cerros al oriente y suroriente en días despejados | **C** | Copernicus DEM GLO-30 (relieve) y OSM `natural=peak` (cimas) | Cerro del Marqués (99 m sobre el valle en el modelo, a 3.8 km de Canal de San Juan), Cerro de la Estrella (185 m, a 6.9 km) y Sierra de Santa Catarina en el horizonte global; más nítidos tras la lluvia (`CiudadLuz.aireLimpio`). Renders: `fase11-relieve-canal-marques.png`, `fase11-relieve-canal-estrella.png` |

## Lista de la Fase 12 §3.5

| Referencia | Estado | Fuente | Dónde y cómo |
|---|---|---|---|
| Puente del Periférico (Av. Canal de San Juan) con tráfico arriba | **C** | OSM w27572971 (trunk, `layer=2`) | Tablero a 13.6 m con pilas fuera de la vía; sus carriles van a la misma altura (48.6 studs) y llevan tráfico. Render: `fase12-canal-cabina-dia.png` |
| CETRAM | **C** | ver la fila 2 | |
| Deportivo Leandro Valle | **C** | OSM w346399044 | Masa verde de 49 árboles (392 triángulos) en la capa media junto a Agrícola Oriental |
| Palacio de los Deportes desde L9 | **C** | OSM r20951534 | Cúpula de cobre (174 triángulos); se ve a la izquierda desde el andén de L9 mirando al poniente. Render: `fase12-l9-anden-poniente-dia.png`, `fase11-l9-anden.png` |
| Arboleda de la Ciudad Deportiva | **C** | OSM w346399050 | 1 029 árboles (8 232 triángulos) |

## No confirmado o pendiente

- **Comparación con fotografía con licencia** (criterio 1): los hosts de Wikimedia Commons no
  están en la red de la nube. Las fichas de `datos/estaciones.csv` citan fotos con licencia de
  Canal de San Juan; la comparación lado a lado la hace la sesión de Studio con su captura (N6).
- **Peñón del Marqués por nombre**: OSM lo tiene como «Cerro del Marqués» (nodo de cima); la
  búsqueda por el nombre de la lista no lo encuentra. Se usa la cima de OSM y el DEM.
- **Anuncios genéricos sin marcas** (§9.4): no se modelaron todavía; quedan para la fase de arte.
