# Entrega 20 — Fase 15: Corredor B en Ecatepec

**Fecha:** 2026-12-16 · **Paquetes:** `entrega-20.bundle` (todas las ramas; incluye 04 a 19) y
`ciudad-assets-20.tar.gz` (paquetes glTF de LA, L9, JAM, **LB**, horizonte y vehículos, y cielos; no
va al repositorio) · **De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/14-auditorio-l7` | Igual que en las entregas 04 a 19 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-19.md` |
| `fase/15-corredor-b` | **Fase 15 en la nube:** corredor B de Múzquiz a Olímpica sin juego: vía de superficie con portales, las tres estaciones en volumen simple gris y verde (PROVISIONAL), la Av. Central y la ciudad de mallas del corredor LB con tráfico; botón «Ir a corredor Línea B · Ecatepec». Además, la ciudad de todos los corredores sale más densa y limpia (huellas gigantes de Microsoft partidas en lotes, sin astillas ni diminutas, raleo con el polígono real) | Subir, abrir un PR **hacia `fase/14-auditorio-l7`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

**Vuelve a importar todos los paquetes** de `ciudad-assets-20.tar.gz` (pasos de `ENTREGA-17.md`),
ahora con `LB-cercana.glb` y `LB-media.glb`: las mallas de todos los corredores cambiaron y
`IntegracionCiudad` no coloca un corredor si alguna malla no corresponde al manifiesto.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-20.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/15-corredor-b`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 19, hazlos primero.
> - Abre un PR de `fase/15-corredor-b` hacia `fase/14-auditorio-l7` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-20.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Descomprime `ciudad-assets-20.tar.gz` fuera del repositorio y vuelve a importar todos los
>   paquetes como dice `ENTREGA-17.md` (paso 1), ahora también `LB-cercana.glb` y `LB-media.glb`.
> - Haz la verificación en Studio de la Fase 15 (sección de abajo). Guarda capturas y resultados en
>   `evidencia/fase-15/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-20.bundle` con `git bundle create vuelta-20.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/15-corredor-b`, `rojo serve` y Play.

1. Menú de pruebas → «Ir a corredor Línea B · Ecatepec». Con la cámara libre de Studio recorre la
   Av. Central de Múzquiz a Olímpica: tráfico denso, manzanas bajas, el volumen comercial junto a
   Olímpica y las estaciones en gris y verde con el rótulo PROVISIONAL (capa de depuración).
2. Capturas desde la vía, desde la banqueta y en Olímpica; compáralas con
   `evidencia/fase-12/fase12-lb-*.png` y con fotos de la zona con licencia.
3. **Bloque más denso (criterio 3):** cuadros por segundo con el emulador de gama baja en el bloque
   LB-05 (entre Ecatepec y Olímpica, el más denso).
4. Anota cualquier error de consola con su mensaje completo.

## Informe de cierre de la Fase 15

**Criterios de aceptación** (`docs/fases/fase-15-corredor-b.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Corredor generado sin edición manual | **Cumplido (N3)** | `build/escena-15.rbxl`, `tests/escena/escena15.prueba.luau`, `evidencia/fase-15/` |
| 2 | Capturas comparadas con referencias de la zona | N4: renders de la escena integrada **hechos** (avenida, banqueta y Olímpica, de día y de noche). Comparación con fotos y N6: **pendiente de Studio** | `evidencia/fase-12/fase12-lb-*.png` |
| 3 | Bloque más denso medido | N3: **cumplido**: LB-05-cercana, 19 677 triángulos (33 % de 60 000) y 20 piezas; texturas por bloque: ninguna (color por material; solo el horizonte usa la alfombra y el atlas de ventanas). Cuadros por segundo: **pendiente** (paso 3) | `evidencia/fase-12/presupuestos.md` |
| 4 | Defectos de fuente contados | **Cumplido (N2)**: en la capa cercana de LB, la fusión tiene 18 gigantes, 112 diminutas y 6 traslapes (OSM: 65 huellas); por procedencia, Microsoft aporta 14 gigantes y Google 94 diminutas | `evidencia/fase-11/comparacion.md` («Defectos de forma por fuente») |

**Qué se construyó:**

- **Pipeline de ciudad** (vale para todos los corredores): huellas gigantes de Microsoft partidas en
  lotes de 14 m «como manzana» (sección 9.2; en LB, 344 gigantes en 10 661 lotes); diminutas
  (< 15 m²) y astillas descartadas; raleo de la capa cercana con el polígono real en lugar de su
  caja (en LB pasa de 1 223 a 1 932 edificios); conteo de defectos por fuente y procedencia.
- **Juego:** `GeometriaRebanada.tramoCorto` con varias estaciones; familia `b_simple`; `Escena15`
  (vía, estaciones, suelo, avenida gris de respaldo y ciudad LB por mallas); corredor LB en
  paquetes, datos, tráfico y personas; botón del menú de pruebas; `Config.GenerarEscena15`.

**Costo por kilómetro en periferia densa contra la Línea A** (con las mejoras de esta fase):

| Corredor | Largo | Triángulos | Piezas | Triángulos por km | Piezas por km |
|---|---:|---:|---:|---:|---:|
| Línea B (Múzquiz – Olímpica) | 2.39 km | 102 334 | 193 | 42 800 | 81 |
| Línea A (Pantitlán – Canal de San Juan + 1.2 km) | 3.66 km | 115 722 | 217 | 31 600 | 59 |

La periferia densa cuesta ~35 % más por km que la Línea A, sobre todo por la capa cercana (más
lotes chicos). El bloque más denso de toda la red sigue siendo LA-06-cercana (31 546 triángulos,
53 % del presupuesto).

**Pruebas:** 186 de Lune (6 nuevas) y las de datos en verde; reproducibilidad del pipeline en
verde; StyLua y Selene sin avisos; `rojo build` correcto; luau-lsp sin errores nuevos.

**Para el dueño (§9, sin bloquear):** fuente ganadora para la periferia. Recomendación técnica:
**fusión** (OSM tiene 65 huellas en la capa cercana de LB; la fusión, 1 935).

**Deuda conocida:** los trenes de paso de la Línea B (opcionales) no se hicieron; la capa media
de la periferia queda rala lejos de la vía; las estaciones son volumen simple hasta tener su ADN.
