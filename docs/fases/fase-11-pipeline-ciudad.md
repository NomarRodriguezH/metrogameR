# Fase 11 — Pipeline de ciudad fuera de Studio (P4)

**Rama:** `fase/11-pipeline-ciudad` · **Depende de:** 03 (escala e hipótesis decididas) · **Bloque:** ciudad

## 1. Objetivo

Generar la ciudad exterior por datos, de forma repetible, y responder qué fuente es más fiel por
zona (pregunta P4). El pipeline debe servir para casi 93 km de vía con vista en la red completa
(vista-ciudad §1).

## 1.1 Experiencia de juego

No se juega todavía. Al cerrar:

- Hay renders desde la cabina en Agrícola Oriental, Canal de San Juan y el andén L9, con la
  ciudad real en *low poly*: casas de 2 a 3 niveles con tinacos, comercio en planta baja, la
  Calz. Zaragoza con su camellón arbolado, el puente del Periférico y el domo del Palacio de los
  Deportes al fondo desde L9.
- Hay una comparación lado a lado de las tres fuentes en el mismo corredor.

## 2. Alcance

**Dentro:**

- Descarga y recorte.
- Comparación de fuentes.
- Generación de mallas por capas.
- Referencias visuales.
- Vehículos y peatones *low poly*.
- Exportación.
- Registro de licencias.

**Fuera:** integración en el juego (Fase 12).

## 3. Requisitos

**Fuentes**

1. **Descarga y recorte** del corredor visible: franja de `RadioCorredorCiudadMediaMetros`
   alrededor de los tramos con vista de la rebanada (Línea A de Pantitlán al portal, L9
   Pantitlán–portal, Jamaica y LB-17 a LB-19), más la capa lejana. Fuentes:
   - OSM, ODbL;
   - Microsoft Global ML Building Footprints, ODbL;
   - INEGI con el método DSM − DTM, si su cobertura alcanza;
   - Copernicus DEM, en `*.amazonaws.com`.

   Cada una se guarda en `datos/crudos/ciudad/` con fecha y licencia. Los hosts se piden según
   la necesidad.
2. **Comparación por zona** (bloques de 500 m sobre el corredor):

   | Métrica | Qué mide |
   |---|---|
   | Conteo de edificios | Cobertura |
   | Huellas gigantes | Polígonos de más de `AreaHuellaGiganteM2`, contados como defecto (H-13 y sección 9.2) |
   | Alturas | Plausibles por zona |
   | Triángulos resultantes | Costo |
   | Parecido visual | Render contra foto de referencia con licencia, por las mismas cámaras |

   Resultado: `evidencia/fase-11/comparacion.md` con tabla y renders.

**Generación**

3. **Generación en Blender sin interfaz** (`bpy`). Scripts en `tools/ciudad/`, invocados por
   `python3 tools/ciudad/generar.py --corredor LA --fuente auto`.
   - **Capa cercana** (H-13, hipótesis elegida en la Fase 03):
     - extrusión por alturas (niveles × 3 m, o altura etiquetada);
     - azoteas con tinacos y antenas instanciados;
     - fachadas con color por zona desde paleta;
     - avenidas con banquetas, camellones y árboles;
     - postes y cableado simplificado;
     - puestos y paraderos.
   - **Solo dentro del cono de vista** de las estaciones híbridas y de la franja visible desde el
     tren.
   - **Capa media:** manzanas fusionadas por bloque y material, con exageración de altura.
   - **Capa lejana:** silueta y cerros desde el DEM, en muy baja poligonización.
4. **Referencias visuales.** Modelado paramétrico *low poly* de las referencias confirmadas
   (`datos/referencias_visuales.csv`). Para la rebanada:
   - puente del Periférico;
   - CETRAM Pantitlán;
   - Palacio de los Deportes, visible desde L9;
   - arboleda de la Ciudad Deportiva;
   - Mercado de Jamaica.

   Se busca en Blender el equilibrio silueta/triángulos y se documenta.
5. **Vehículos y personas** (vista-ciudad §4.1 y §4.2): juego de mallas *low poly*, sin
   logotipos, con materiales por color. Rutas peatonales de OSM (`footway` y `crossing`) en el
   mismo formato que los carriles. Los vehículos llevan pivote al centro del eje trasero
   para seguir splines.
6. **Splines de carril** desde `Vialidades`: una por carril y sentido, con velocidades y cruces
   con ciclo de semáforo. Formato: `assets/ciudad/<corredor>/carriles.json` (studs, ya
   comprimido según la hipótesis).

**Horizonte urbano** (vista-ciudad §6)

5b. **Horizonte global por mosaicos** de 2 km × 2 km para toda la ciudad, no solo para el
    corredor.
    - Edificios de `AlturaMinimaHorizonteMetros` o más, desde OSM y `rascacielos.csv`.
    - Íconos con silueta propia.
    - Prismas simples para el resto.
    - Atlas de ventanas nocturnas.
    - Alfombra urbana sobre el DEM con textura de densidad.
    - Bandas 2 y 3 con compresión uniforme incluida la altura (§6.2.5).
5c. **Cielos de respaldo.** Render de seis caras desde nuestra escena (día, atardecer y noche) en
    varias posiciones de referencia de la red. Se elige el número mínimo de variantes de cielo
    que no se note al cambiar de zona.
5e. **Relieve desde el DEM** (vista-ciudad §6.5, H-47). Terrain Tiles públicos de AWS para la zona
    metropolitana; mosaicos de terreno con la altura sobre el fondo del valle; cerros cercanos
    (Marqués, Peñón de los Baños, Estrella, Tepeyac) con más resolución; sierras y volcanes en la
    banda 3. Render N4 desde Canal de San Juan hacia el Marqués y la Estrella, desde Martín
    Carrera hacia el Tepeyac y desde Universidad hacia el Ajusco.
5d. **Costo medido.** Triángulos totales del horizonte y por mosaico, contra la estimación de §6.2.

**Exportación y licencias**

7. **Exportación y límites.**
   - FBX u OBJ por bloque y material.
   - Ninguna malla con más de 20 000 triángulos (H-35).
   - Atlas de textura por familia de edificio; variación de color por material.
   - Manifiesto `assets/ciudad/<corredor>/manifiesto.json` por bloque:

     ```
     {bloque, capa, archivos, triangulos, materiales, centro_studs}
     ```

8. **Subida (H-36).** Decisión del dueño:
   - **(a)** la sesión Studio importa con el Importador 3D;
   - **(b)** Claude sube por Open Cloud Assets con clave.

   Alternativa a evaluar: crear la geometría en tiempo de ejecución con `EditableMesh`. Se busca
   su estado y sus límites de memoria vigentes y se decide con evidencia.
9. **Licencias.** `docs/atribuciones.md` actualizado y textos de créditos para la Fase 17.

## 4. Contratos

`manifiesto.json` y `carriles.json` son el contrato con la Fase 12.

## 5. Datos y Config

Nuevas:

| Variable | Propuesta |
|---|---|
| `AreaHuellaGiganteM2` | 3000 |
| `AlturaNivelMetros` | 3 |
| `TriangulosMaxMalla` | 20000 |

Usa `FactorExageracionAlturaEdificios` y los radios de corredor.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pipeline reproducible: dos corridas dan las mismas mallas (hash) | N2 | Prueba |
| 2 | Tabla comparativa de las 3 fuentes por bloque con renders | N4 | `comparacion.md` |
| 3 | Ninguna malla excede 20 000 triángulos; presupuesto por bloque reportado | N2 | Manifiesto |
| 4 | Referencias de la rebanada modeladas | N4 | Renders |
| 5 | Juego de vehículos y peatones *low poly* dentro de presupuesto | N4 | Render más conteo |
| 6 | Licencias registradas | — | `atribuciones.md` |
| 7 | Horizonte global generado y medido; render desde Jamaica hacia Reforma comparado con foto de referencia | N2, N4 | Manifiesto más PNG |

## 7. Verificación en Studio

Importar un bloque de prueba con el Importador 3D y comprobar que respeta el límite, el pivote y
los materiales.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

- Fuente ganadora por zona, viendo los renders.
- Camino de subida de mallas (§3.8).

## 10. Informe de cierre

Costo por kilómetro de corredor (triángulos, archivos y tiempo de generación), para planear la
red completa.
