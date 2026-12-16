# Entrega 16 — Fase 11: Pipeline de ciudad fuera de Studio

**Fecha:** 2026-12-16 · **Paquetes:** `entrega-16.bundle` (todas las ramas; incluye 04 a 15) y
`ciudad-assets-16.tar.gz` (mallas completas, ~54 MB sin comprimir) · **De:** Claude en la nube ·
**Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/10-eventos` | Igual que en las entregas 04 a 15 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-15.md` |
| `fase/11-pipeline-ciudad` | **Fase 11 completa en la nube:** pipeline Python + Blender que genera la ciudad de los corredores de la rebanada (LA, L9, Jamaica, LB), el horizonte de toda la red con relieve, cielos de respaldo, vehículos y carriles; comparación de fuentes; manifiestos y un bloque de muestra | Subir, abrir un PR **hacia `fase/10-eventos`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

`ciudad-assets-16.tar.gz` no va al repositorio: son las mallas de todos los bloques
(`LA/ L9/ JAM/ LB/ horizonte/ cielos/`). La Fase 12 las importa. Se pueden regenerar con
`tools/ciudad/` y dan los mismos sha256 del manifiesto.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-16.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/11-pipeline-ciudad`) y súbelas con mi
> deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 15, hazlos primero.
> - Abre un PR de `fase/11-pipeline-ciudad` hacia `fase/10-eventos` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-16.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Guarda `ciudad-assets-16.tar.gz` fuera del repositorio (por ejemplo en `C:\metrogame-assets\`).
> - Haz la verificación en Studio de la Fase 11 (sección de abajo). Guarda capturas y resultados en
>   `evidencia/fase-11/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-16.bundle` con `git bundle create vuelta-16.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/11-pipeline-ciudad` y un lugar vacío (no hace falta `rojo serve`):

1. **Importar el bloque de muestra (§7).** Avatar → Importar 3D (o Archivo → Importar 3D) y elige
   los `.obj` de `assets/ciudad/muestra/LA-03-cercana/` (17 `.obj` con su `.mtl`, 5 946 triángulos). Opciones:
   unidades en studs, sin escalar, «Anclado» activado. Comprueba y anota:
   - que **ninguna** malla falle por límite de triángulos (la mayor, `tinaco_0`, tiene 1 804);
   - el **pivote**: cada MeshPart debe quedar centrado en su geometría. Coloca cada una en su
     `centro_studs` de `assets/ciudad/LA/manifiesto.json` (bloque `LA-03-cercana`): las piezas
     deben encajar entre sí (calles bajo las banquetas, tinacos sobre las azoteas, el puente del
     Periférico sobre la calle);
   - los **materiales**: cada archivo trae su `.mtl` con un color; anota si el importador lo
     respeta o si hay que poner el `Color` a mano desde el nombre (`fachada_<hex>`);
   - si el importador pide orientación, la correcta es **Y arriba** (como se exportó).
2. Captura del bloque desde arriba y desde la altura de una persona.
3. Anota el tiempo que tomó importar los 17 archivos: sirve para decidir en la Fase 12 si hace
   falta automatizar la subida (Open Cloud, con clave del dueño).

## Guía de celular (para el dueño)

No aplica en esta fase. Para la Fase 12, mira los renders de `evidencia/fase-11/` y di si la
ciudad «se siente CDMX» desde la cabina (`fase11-agricola-cabina.png`, `fase11-canal-cabina.png`).

## Informe de cierre de la Fase 11

**Criterios de aceptación** (`docs/fases/fase-11-pipeline-ciudad.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pipeline reproducible: dos corridas, mismas mallas (hash) | **Cumplido (N2):** 4 corredores y horizonte, 685 archivos, todos iguales | `tools/ciudad/prueba_ciudad.py`, `evidencia/fase-11/reproducibilidad.json`, `tests/datos/test_ciudad_pipeline.py` |
| 2 | Tabla comparativa de las 3 fuentes por bloque con renders | **Cumplido (N4):** OSM contra fusión (OSM + Microsoft + Google vía Overture) en 17 bloques de 500 m, con láminas en planta y renders 3D. INEGI no accesible desde la nube | `evidencia/fase-11/comparacion.md`, `fuentes-*.png` |
| 3 | Ninguna malla de más de 20 000 triángulos; presupuesto por bloque | **Cumplido (N2):** malla mayor 7 200 (horizonte) y 4 972 (corredores); bloque mayor 12 579 de 60 000 | `reproducibilidad.json` (presupuesto por bloque), manifiestos en `assets/ciudad/` |
| 4 | Referencias de la rebanada modeladas | **Cumplido (N4):** puentes (incluido el del Periférico), CETRAM Pantitlán, Palacio de los Deportes, arboleda de la Ciudad Deportiva y Mercado de Jamaica, con equilibrio silueta/triángulos | `evidencia/fase-11/referencias.md`, `fase11-ref-*.png` |
| 5 | Vehículos y peatones low poly dentro de presupuesto | **Cumplido (N4):** 8 modelos de 30 a 110 triángulos (presupuestos de 60 a 300); carriles y rutas peatonales por corredor | `fase11-vehiculos.png`, `assets/ciudad/vehiculos/conteo.json`, `assets/ciudad/<corredor>/carriles.json` |
| 6 | Licencias registradas | **Cumplido** | `docs/atribuciones.md` (con textos de créditos para la Fase 17), `datos/crudos/ciudad/FUENTE.md` |
| 7 | Horizonte global generado y medido; render desde Jamaica hacia Reforma comparado con foto | N2: **cumplido** (136 862 triángulos; banda 2: 80 542, dentro de la estimación de 50 000 a 100 000). N4: render **cumplido**; **la comparación con foto con licencia queda para la Fase 13** (prueba fuerte en Jamaica, vista-ciudad §6.4) | `fase11-horizonte-jamaica-reforma.png`, `assets/ciudad/horizonte/manifiesto.json` |

**Además (§5c y §5e):** relieve desde el DEM con renders desde Canal de San Juan (Marqués y
Estrella), Martín Carrera (Tepeyac y la sierra) y Universidad (Ajusco, a 15.7 km, 6° sobre el
horizonte); cielos de respaldo de seis caras en día, atardecer y noche desde 8 estaciones, con
**7 variantes** suficientes (3 de día, 3 de atardecer y 1 de noche; `cielos.json`,
`fase11-cielos.png`).

**Costo por kilómetro de corredor** (para planear la red completa):

| Corredor | Largo | Triángulos | Archivos | Triángulos por km | Generación |
|---|---:|---:|---:|---:|---:|
| Línea A (Pantitlán – Canal de San Juan + 1.2 km) | 3.66 km | 62 903 | 215 | 17 200 | 11.6 s |
| Línea B (Múzquiz – Olímpica) | 2.39 km | 59 506 | 193 | 24 900 | 12.8 s |
| Línea 9 (Pantitlán + 1.2 km) | 1.20 km | 35 050 | 112 | 29 200 | 8.5 s |
| Jamaica (punto de correspondencia) | 0.21 km | 22 524 | 68 | — | 8.4 s |

Regla para planear: **~20 000 a 25 000 triángulos y 60 a 80 archivos por km de tramo visible**
(superficie o elevado; el túnel solo lleva capa cercana junto a las estaciones), y unos 3 s de
generación por km. El horizonte es único para toda la red: 136 862 triángulos en 97 archivos.

**Qué se construyó** (`tools/ciudad/`, ver `tools/ciudad/README.md`):

- Descarga de fuentes (Overture con Microsoft y Google, Copernicus DEM) y comparación por bloque.
- Generador en Blender: capa cercana (fusión de huellas, alturas por regla, tinacos y antenas,
  calles con banquetas, camellones, árboles, postes y cables, puestos y paraderos) y capa media
  (manzanas por celda de 60 m), con la hipótesis A y el corredor dueño; exportación OBJ por bloque
  y material con manifiesto y sha256.
- Referencias, vehículos y personas, carriles y rutas peatonales.
- Horizonte: 488 edificios altos de OSM y 12 íconos con silueta (`datos/rascacielos.csv`),
  alfombra urbana con textura generada desde la red de calles, relieve con apertura morfológica
  del DEM, sierras y volcanes; atlas de ventanas para la noche.
- `Config`: `AreaHuellaGiganteM2` (3 000) y `AlturaNivelMetros` (3), con prueba de que el pipeline
  usa los mismos valores que `Config`.

**Decisión técnica tomada (H-36):** subida de mallas con el Importador 3D de la sesión de Windows;
`EditableMesh` no sirve para cientos de mallas estáticas (presupuesto de memoria por cliente).
Si el dueño quiere automatizarlo, la alternativa es Open Cloud con una clave suya (decisión de
cuenta, no técnica). Las demás decisiones están en `docs/decisiones.md`.

**Errores que los renders encontraron y se corrigieron:** cubiertas del CETRAM en abanico (la
proyección se pegaba a la punta del eje), banquetas y camellones atravesando las calles en los
cruces y calles coplanares (parpadearían en Roblox), el DEM de superficie que levantaba la ciudad
y recortaba las cimas, y el horizonte exportado en 998 archivos.

**Pruebas:** las de Lune y de datos en verde (7 nuevas de pytest para la ciudad), StyLua y Selene
sin avisos, `rojo build` correcto. La reproducibilidad con Blender corre aparte
(`prueba_ciudad.py`).

**Para la decisión del dueño (§9, sin bloquear):** fuente por zona (recomendación técnica:
fusión salvo L9-02 y L9-03) y si la ciudad se siente CDMX en los renders.

**Deuda conocida:** OSM solo da 488 edificios de 35 m o más con altura en el extracto BBBike
(su caja es −99.27 a −98.97, menor que la ciudad): Santa Fe y el norte quedan cortos; si hace
falta, se completa en la Fase 13 con `rascacielos.csv`. Alturas por regla (no medidas). Los cielos
se renderizaron a 256 px por cara para elegir variantes; la Fase 12 los renderiza a 1024 px con
`render_horizonte.py --cielos --lado 1024`. La comparación con foto (criterio 7) pasa a la
Fase 13.
