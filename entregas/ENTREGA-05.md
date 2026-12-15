# Entrega 05 — Fase 01: datos v2

**Fecha:** 2026-12-15 · **Paquete:** `entrega-05.bundle` (todas las ramas; incluye la 04) · **De:**
Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` | Igual que en la 04 | Si no la integraste, sigue `entregas/ENTREGA-04.md` (incluye la verificación en Studio) |
| `fase/01-datos-v2` | **Fase 01 completa:** segmentación OSM de las 12 líneas, perfiles, vista desde el andén, pasillos, vialidades, referencias visuales, terminales, fichas de tren y de control, ADN en archivos, color de la Línea B, pruebas N2 y planos regenerados | Subir y abrir un PR **hacia `fase/00-herramientas`**, porque sale de ella, con el informe de abajo. **No necesita verificación en Studio.** No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-05.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae las ramas `fase/00-herramientas` y `fase/01-datos-v2` y súbelas con mi deploy key.
>
> - Si todavía no hiciste lo de `entregas/ENTREGA-04.md` (PR y verificación en Studio de la
>   Fase 00), hazlo primero.
> - Después abre un PR de `fase/01-datos-v2` hacia `fase/00-herramientas` con la sección «Informe
>   de cierre» de `entregas/ENTREGA-05.md`. No lo fusiones.
> - Anota en `evidencia/fase-01/ci.md` si la CI pasó en ambos PR (y si no, el paso y el mensaje),
>   haz commit en `fase/01-datos-v2` y súbela.
>
> Al terminar, crea `vuelta-05.bundle` con `git bundle create vuelta-05.bundle --all` y dime dónde
> quedó.

## Informe de cierre de la Fase 01

**Criterios de aceptación** (`docs/fases/fase-01-datos-v2.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Km por tipo y línea dentro de tolerancia o con excepción explicada | **Cumplido**, por proporción (±10 puntos); una excepción explicada (Línea 4) | `test_fase01.py`; `reporte-validacion.md` v2 |
| 2 | La segmentación de LA-01-02 ubica la salida del túnel con fuente | **Cumplido:** túnel hasta 1 120 m, trinchera hasta 1 260 m (OSM) | `segmentos.csv` |
| 3 | Las 195 estaciones con `nivel_riel_m` y `vista_desde_anden` | **Cumplido** | `estaciones.csv` y `.json` |
| 4 | Pasillos A–9 y 4–9 con fuente, o provisional marcado | **Cumplido como provisional marcado:** OSM no modela los pasillos interiores | `pasillos.csv` |
| 5 | Vialidades de los corredores con sentidos y carriles | **Cumplido:** 632 vías y 115 semáforos en 4 corredores | `vialidades/` |
| 6 | ADN migrado a `datos/adn/`; regenerar no lo borra | **Cumplido** | `adn/`, prueba de ida y vuelta |
| 7 | Factibilidad de escala en CI | **Cumplido:** F = 2 sin tramos inviables; F = 2.5 con 3 | `test_factibilidad_de_escala_h07` |
| 8 | Plano de vista y perfiles con datos reales | **Cumplido** | `evidencia/mapa/vista-ciudad.png` y `perfiles.png` |
| 9 | Atribuciones de OSM registradas | **Cumplido** | `docs/atribuciones.md`, `crudos/osm/FUENTE.md` |
| 10 | Referencias con línea de visión; plano con íconos | **Cumplido** (sin relieve; el DEM entra en la Fase 11) | `referencias_visuales.csv`, estrellas en el plano |
| 11 | Fichas de tren y de control válidas; sistema por tramo | Fichas FM-86, FE-07, neumático clásico, SACEM y PA 135: **cumplido**. La columna `sistema_control` por tramo **pasa a la Fase 02** | `datos/trenes/`, `datos/control/` |

**Pruebas:** N2 con 16 pruebas (4 de la Fase 00 y 12 de la Fase 01); N1 y N3 con 11 pruebas de
Lune; StyLua y Selene sin avisos.

**Hallazgos que cambian el juego:**

- **Línea A:** el portal del túnel está a **1 120 m** de Pantitlán (72 % del tramo), no a la mitad.
- **Línea 9:** elevada hasta ~4 090 m (entre Velódromo y Mixiuhca); después baja a túnel.
- **Desde el andén elevado de la Línea 9 se ve el domo del Palacio de los Deportes** (3.1 km),
  además de la Ciudad Deportiva, el Velódromo y el Autódromo.
- **Pantitlán A:** cruce de vías subterráneo justo después del andén (confirma la plantilla).
- **OSM se equivoca en varias líneas** (L2, L3, L4 y L8) y está incompleto en la L1; la
  conciliación con la base lo corrige y lo deja anotado.

**No verificado o pendiente:**

- El largo real del pasillo Pantitlán A–9 (pregunta al dueño).
- La vía de servicio de Pantitlán L9.
- Las puntas de la red fuera del extracto (La Paz, Tláhuac, Ciudad Azteca).
- SACEM en B y 8.
- El tipo de Pantitlán de la Línea 1.
- Las pendientes máximas reales: siguen los provisionales de 7 % y 4 %.
- La línea de visión con relieve (Fase 11).

**Decisiones:** `docs/decisiones.md` (2026-12-15): BBBike en lugar de Overpass, método de
segmentación y conciliación, validación por proporción, portal de la A, pasillos provisionales y
`covered=yes` como techo.

**Deuda:** el sistema de control por tramo (columna `sistema_control`) se agrega en la Fase 02
junto con el importador, que es quien lo consume.
