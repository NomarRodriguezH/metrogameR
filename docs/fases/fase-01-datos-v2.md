# Fase 01 — Datos v2

**Rama:** `fase/01-datos-v2` · **Depende de:** 00 · **Bloque:** base

## 1. Objetivo

Cerrar los huecos de datos para que la red generada sea fiel también en altura, en dónde entra
y sale de túnel, en qué se ve desde el andén y en por dónde pasan los coches. Resuelve H-22 a
H-27 de `resolucion-huecos.md` y lo pendiente de `vista-ciudad-por-linea.md`.

## 1.1 Experiencia de juego

Todavía no hay juego, pero esta fase decide cosas que el jugador notará:

- El tren sale del túnel de Pantitlán donde sale en la realidad, no a la mitad arbitraria del
  tramo.
- La Línea 9 sube al viaducto y baja a túnel por sus rampas reales.
- Desde un andén híbrido se ve la ciudad por donde se ve en la realidad.
- Los coches circulan por las avenidas reales y en el sentido correcto.

Evidencia visible al cerrar:

- Plano de vista de ciudad con la segmentación real, no la aproximación por tipo de estación.
- Perfiles verticales con las rampas reales.

## 2. Alcance

**Dentro:**

- Datos de las 12 líneas para segmentación, perfil y vista. Cuestan lo mismo por línea y sirven
  para planear la red completa.
- Pasillos y avenidas **solo de la rebanada**: corredores de Línea A, Pantitlán L9, Jamaica y
  Línea B en Ecatepec.

**Fuera:**

- Edificios (Fase 11).
- ADN de otras estaciones.

## 3. Requisitos

**Fuentes**

1. **Hosts.** El maestro pide al dueño, con la herramienta del entorno, el acceso a un espejo de
   Overpass o a un extracto de OSM de la zona metropolitana. Buscar primero cuál está vivo y
   permitido: Geofabrik para México, Overpass o el extracto en un bucket de `*.amazonaws.com`, que
   ya está permitido. La descarga se guarda en `datos/crudos/osm/` con fecha y licencia ODbL.
2. **Registro.** Todo lo que entra se anota en `docs/atribuciones.md`.

**Segmentación de vía (H-22)**

3. **Vías de OSM.** `tools/datos/segmentar.py` toma las vías con `railway=subway` (y `rail` si
   el metro está etiquetado así) de cada línea, con sus etiquetas `tunnel`, `bridge`, `layer`,
   `covered`, `cutting` y `embankment`.
4. **Proyección.** Las vías se proyectan sobre la traza SGIRPC por cadenamiento. Resultado:
   `datos/segmentos.csv`, una fila por segmento homogéneo:

   | Campo | Contenido |
   |---|---|
   | `linea`, `desde_m`, `hasta_m` | Línea e intervalo sobre la traza |
   | `tipo` | `tunel`, `superficie`, `trinchera`, `cubierta` o `elevado` |
   | `layer` | Capa de OSM |
   | `fuente`, `confianza` | Procedencia |
   | `notas` | Advertencias |

5. **Validación.** La suma de kilómetros por tipo y línea se compara contra `km_*_oficial` de
   `lineas.csv`, con tolerancia por línea del 10 % o 300 m. Lo que no cuadra va al reporte con su
   explicación (vías de maniobra, cocheras).
6. **Casos conocidos:** la Calzada Flotante de la Línea 2 (Tlaxcoaque–Chabacano) se marca
   `cubierta`. Los tramos en trinchera de L5 y L8 se confirman o descartan con OSM (`cutting=yes`)
   y una foto con licencia.

**Perfil vertical (vista-ciudad §3)**

7. **`nivel_riel_m` por estación** en `estaciones.csv`:
   - valor provisional por construcción (tabla de vista-ciudad §3);
   - se reemplaza por el de una fuente cuando la haya (`fuente_nivel`, `confianza_nivel`).
8. **Puntos de cambio de nivel** en `segmentos.csv`, desde los límites entre segmentos de
   distinto tipo.
9. **Pendiente máxima real** por rodadura: buscar una fuente técnica del STC o de literatura
   ferroviaria. Si no aparece, quedan 7 % neumática y 4 % férrea como provisionales.
10. **Prueba:** ninguna rampa supera la pendiente máxima real con las distancias reales.

**Traza fina (H-23)**

11. **Comparación por línea** entre la polilínea SGIRPC y el eje de las vías OSM: distancia de
    Hausdorff y diferencia de longitud.
12. **Si OSM es más fino** (más vértices en curvas y Hausdorff < 25 m), se genera
    `datos/trazas/<linea>.geojson` con la forma de OSM anclada a los puntos oficiales de estación.
    Si no, se conserva la de SGIRPC.
13. **Las distancias de tramo no cambian** salvo que la diferencia supere 1 %. Si la supera, se
    reporta y decide el maestro.

**Vista desde el andén (vista-ciudad §2)**

14. **`vista_desde_anden`** por estación: `abierta`, `hibrida`, `cubierta`, `trinchera`,
    `cerrada` o `por_confirmar`.
    - Valor por defecto por familia y tipo; propio en las seis estaciones con ADN.
    - Las 195 llevan valor y confianza.

**Pasillos (H-24)**

15. **`datos/pasillos.csv`:**

    | Campo | Contenido |
    |---|---|
    | `estacion`, `desde_id`, `hasta_id` | Par de andenes |
    | `longitud_recorrido_m` | Largo del recorrido a pie |
    | `desnivel_m` | Diferencia de altura |
    | `escaleras_electricas` | Sí o no |
    | `fuente`, `confianza` | Procedencia |

    Para Pantitlán A–9 y Jamaica 4–9: medir con las rutas peatonales de OSM (`highway=footway`,
    `steps` o `corridor`, `indoor`). Si no existen, usar el provisional de H-24 con fuente
    publicada si se encuentra.
16. **Verificar los puntos SGIRPC.** Comprobar si LA-01 y L9-01 son centros de andén o extremos
    de línea, contra la posición de los andenes en OSM (`railway=platform`). Corregir las
    coordenadas de andén en un campo nuevo `x_anden_m` y `y_anden_m` sin tocar las originales.

**Avenidas para el tráfico (vista-ciudad §4)**

17. **`datos/vialidades/<corredor>.geojson`:** vías `highway` primarias, secundarias, troncales
    y terciarias dentro de 600 m del corredor visible de la rebanada, con:
    - `lanes`, `oneway`, `maxspeed` y nombre;
    - cruces con semáforo (`highway=traffic_signals`).

    Si faltan carriles, se infieren por tipo de vía, marcados como inferidos.

**Otros**

18. **`color_hex_secundario`** en `lineas.csv` (B: `#00843D` desde la ficha de Wikipedia ya
    guardada).
19. **ADN en archivos (H-26).**
    - `datos/adn/<id>.json` con esquema `datos/adn/esquema.json` (JSON Schema).
    - `construir_base.py` lo mezcla por id; `llenar_adn_rebanada.py` queda como migración única y
      se borra tras migrar.
    - Prueba: regenerar la base no cambia el ADN.
20. **Verificación web (H-27):**
    - reapertura de Auditorio (2026-05-18);
    - método INEGI (noviembre 2026);
    - flota y número de carros por línea;
    - tipo de Pantitlán Línea 1.

    Cada uno queda en `reporte-validacion.md` con su fuente, o como «no confirmado».
21. **Terminales (H-19).** Buscar fotos o diagramas con licencia del trazo de vías de Pantitlán A
    y de Pantitlán L9: cruces, vías de cola y vía de servicio. Resultado en
    `datos/terminales.json` con la plantilla elegida y su confianza.
22. **Factibilidad de escala (H-07)** como prueba N2: los 183 tramos con F en {1.5, 2, 2.5},
    andén de 150 m y hueco de 60 m. La tabla sale en `reporte-validacion.md`.
23. **Referencias visuales** (`vista-ciudad-por-linea.md` §5): `datos/referencias_visuales.csv`
    con coordenadas de OSM y altura.
    - Prueba de línea de visión desde la vía de cada tramo con vista: DEM más alturas
      etiquetadas o estimadas, a la altura de ojos del jugador en el andén y en el tren.
    - Las P se confirman o se descartan con su motivo.
    - El plano de vista dibuja las confirmadas.
24. **Conducción (`conduccion-y-capacitacion.md` §2–§3).**
    - Esquemas `datos/trenes/esquema.json` y `datos/control/esquema.json`.
    - Primeras fichas desde `docs/investigacion/`: `fm-86.json`, `fe-07.json` y
      `neumatico-clasico.json` (con NM-79 como base y sus variantes), más `sacem.json` y
      `pa135.json`. Cada valor con fuente y confianza.
    - **Sistema de control por tramo** en `segmentos.csv`: columna `sistema_control`.
    - Verificación web de lo «no confirmado» del reporte que sea barato de cerrar:
      - si SACEM sigue en las Líneas B y 8;
      - velocidad operativa de la Línea A;
      - fotos con licencia de la cabina del FE-07.

## 4. Contratos

- **Formato de `segmentos.csv`, `pasillos.csv` y `vialidades/*.geojson`:** documentado en
  `datos/README.md` (diccionario actualizado).
- **El importador de la Fase 02 consume todo lo anterior.** Ningún dato nuevo se lee directo
  desde el juego.

## 5. Datos y Config

- Datos nuevos: los de §3.
- `Config` no cambia. Los valores provisionales de nivel y pendiente viven en datos, no en
  `Config`, porque describen la red real.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Kilómetros por tipo y línea dentro de tolerancia, o con excepción explicada | N2 | Tabla en el reporte |
| 2 | La segmentación de LA-01-02 ubica la salida del túnel con fuente | N2 | Fila de `segmentos.csv` más plano recortado |
| 3 | Las 195 estaciones con `nivel_riel_m` y `vista_desde_anden` | N2 | Prueba más conteo |
| 4 | Pasillos A–9 y 4–9 con longitud y desnivel con fuente, o provisional marcado | N2 | `pasillos.csv` |
| 5 | Vialidades del corredor con sentidos y carriles | N2 | GeoJSON más captura del plano con avenidas |
| 6 | ADN migrado a `datos/adn/`; regenerar la base no lo borra | N2 | Prueba |
| 7 | Factibilidad de escala en CI | N2 | Tabla |
| 8 | Plano de vista y perfiles regenerados con datos reales | N4 | `vista-ciudad.png`, `perfiles.png` |
| 9 | Atribuciones de OSM registradas | — | `atribuciones.md` |
| 10 | Referencias visuales con línea de visión calculada; plano con íconos | N2, N4 | CSV más `vista-ciudad.png` |
| 11 | Fichas de tren y de control válidas contra su esquema; sistema de control por tramo | N2 | Prueba |

## 7. Verificación en Studio

No aplica.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

- Aprobar los hosts de datos (aprobación en pantalla).
- Si OSM no confirma una trinchera o un nivel y no hay foto libre, ¿aceptas el provisional o
  aportas una foto propia? Recomendación: aceptar el provisional y seguir.

## 10. Informe de cierre

Diferencias encontradas entre fuentes, lo no confirmado y su efecto en el juego.
