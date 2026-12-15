# Entrega 06 — Fase 02: núcleo compartido

**Fecha:** 2026-12-15 · **Paquete:** `entrega-06.bundle` (todas las ramas; incluye la 04 y la 05) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas`, `fase/01-datos-v2` | Igual que en las entregas 04 y 05 | Si no las integraste, sigue `ENTREGA-04.md` y `ENTREGA-05.md` |
| `fase/02-nucleo` | **Fase 02 completa en la nube:** importador y módulos generados, Config completo, Escala, Polilinea, Perfil, Traza 3D, Textos, Tipos, Red, escena de marcadores y menú de pruebas | Subir, abrir un PR **hacia `fase/01-datos-v2`** con el informe de abajo y etiqueta `verificar-en-studio`. No fusionar |

**Aviso sobre la CI de las Fases 00 y 01.** El StyLua que compilé en la nube para esas fases no
tenía soporte de Luau y daba un falso «sin avisos». Es probable que la CI de GitHub (que usa el
StyLua completo) **falle en el paso de formato** en los PR de las Fases 00 y 01. En
`fase/02-nucleo` ya está corregido y reformateado. Si quieres esos PR en verde, se puede
reformatear cada rama con `stylua src tests tools/escena`.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-06.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae las ramas `fase/00-herramientas`, `fase/01-datos-v2` y `fase/02-nucleo` y súbelas con mi
> deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 y 05, hazlos primero (instrucciones
>   en `entregas/ENTREGA-04.md` y `ENTREGA-05.md`).
> - Abre un PR de `fase/02-nucleo` hacia `fase/01-datos-v2` con la sección «Informe de cierre»
>   de `entregas/ENTREGA-06.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 02 (sección de abajo). Guarda capturas y resultados
>   en `evidencia/fase-02/studio/` (con `resultado.md`) y súbelos a `fase/02-nucleo`.
> - Anota en el mismo `resultado.md` el resultado de la CI de los tres PR (qué paso falló y su
>   mensaje, si falló).
>
> Al terminar, crea `vuelta-06.bundle` con `git bundle create vuelta-06.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

1. Con la rama `fase/02-nucleo`: `rojo serve`, conectar y darle Play (solo). En la consola deben
   aparecer, sin errores:
   - `Config.validar OK · DatosRed <hash>`
   - `Marcadores generados con F = 2`
   - `cliente OK`
2. **Cámara libre por la Línea A.** Captura:
   - Pantitlán: andén bajo tierra, caja rosa;
   - la salida a superficie, a unos 1 120 m reales;
   - Agrícola Oriental;
   - Canal de San Juan;
   - el portal naranja.
3. **Menú de pruebas** (a la izquierda) → «Cambiar escala candidata» tres veces. Captura la vista
   cenital del tramo en cada escala (1.5, 2 y 2.5) y anota si los marcadores se regeneran sin
   errores.
4. **Menú → «Ir a la estación… Pantitlán (L9-01)».** Desde ahí, captura de lado la rampa de la
   Línea 9 bajando a túnel entre Velódromo y Mixiuhca.
5. **«Registrar medición»:** confirma que aparece una línea `[MEDICION] {...}` en la consola.
6. Anota en `resultado.md` cualquier error de consola con su mensaje completo.

## Informe de cierre de la Fase 02

**Criterios de aceptación** (`docs/fases/fase-02-nucleo.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | `DatosRed` generado con encabezado; un dato inválido detiene la generación nombrando registro y campo | **Cumplido** | `test_importador.py` (6 pruebas) |
| 2 | Proporción 1556.4 : 1247.2 en las tres escalas, ±0.5 studs por tramo | **Cumplido** (exacta por construcción) | `traza.prueba.luau` |
| 3 | Rumbo continuo, radio mínimo respetado | **Cumplido.** Criterio de rumbo ajustado al radio mínimo (ver decisiones) | `traza.prueba.luau` |
| 4 | El perfil de la L9 sube y baja en los segmentos reales; ninguna rampa excede la pendiente de juego | **Cumplido:** Pantitlán y Puebla a +9 m, Mixiuhca a −6 m, rampa entre Velódromo y Mixiuhca, sin advertencias | `traza.prueba.luau`, `fase02-rampa-linea-9.png` |
| 5 | Lado de andén: LA-02 y LA-03 a la izquierda; LA-01 a la derecha | **Cumplido.** La prueba encontró un error real (corregido) | `traza.prueba.luau` |
| 6 | `Config.validar()` pasa; nombre desconocido da error | **Cumplido:** 105 variables con propósito, rango y nota | `config.prueba.luau` |
| 7 | Textos idénticos a la sección 11 más H-38 | **Cumplido:** 61 de 61 carácter por carácter | `textos.prueba.luau` |
| 8 | Escena de marcadores N3 fotografiada | **Cumplido:** 2 436 instancias | `build/escena-02.rbxl`, `evidencia/fase-02/*.png` |
| 9 | Cambiar de escala regenera los marcadores sin errores | Lógica: **cumplido** (prueba de la señal). Studio: **pendiente** | Pasos 3 y 4 de Studio |

**Pruebas:** 40 de Lune (N1 y N3) y 22 de datos (N2), todas en verde. StyLua (ahora con Luau) y
Selene sin avisos; `rojo build` correcto.

**Qué se construyó:**

- **`tools/datos/importar.py`** genera `DatosRed.luau` (415 KB, carga en ~30 ms),
  `DatosTrenes.luau`, `DatosVialidades.luau` y `textos_esperados.json`, con validaciones que
  detienen la generación.
- **`Config.luau`:** 105 variables en 9 grupos (escala, servicio, pasajero, conductor, NPC,
  eventos, ciudad y pruebas), cada una con propósito, unidad, rango, nota y estado.
- **`Escala`:** conversiones, velocidad del HUD, tramos inviables y cambio de candidata con
  señal.
- **`Polilinea`:** cadenamiento, proyección y suavizado Catmull-Rom centrípeto.
- **`Perfil`:** andenes planos, rampas en los cambios de nivel de OSM y advertencias si no
  caben.
- **`Traza`:** curva 3D por línea y vía, con el cadenamiento ajustado por tramo; incluye
  posición, marco, estación con lado de andén, tramo y radio mínimo.
- **`Textos`:** 61 textos exactos, más H-38, conducción y capacitación, con formato por clave o
  por orden.
- **`Tipos`** y **`Red`:** canales; validación de intenciones con conteo de rechazos.
- **`Generacion/Marcadores`:** traza coloreada por tipo de segmento, andenes con etiqueta y
  portales.
- **`Pruebas`** (servidor) y **`MenuPruebas`** (cliente): cambiar la escala, ir a una estación y
  registrar una medición. Solo en Studio o para administradores.
- **Datos:** pasillo Pantitlán A–9 de 375 m con tu dato (5 minutos caminando) y sistema de
  control por segmento (la deuda de la Fase 01).

**Errores que las pruebas encontraron y se corrigieron:**

1. `Traza` convertía con el F activo y no con el de construcción.
2. El lado de andén de Pantitlán A salía como isla por la palabra «centrales».
3. StyLua sin soporte de Luau (ver el aviso de arriba).
4. El visor tapaba lo subterráneo con el suelo; ahora acepta suelo translúcido por cámara.

**No verificado en la nube:** Studio (pasos de arriba) y la CI en GitHub.

**Deuda conocida:**

- El tipo de andén de 189 estaciones es provisional («laterales» por defecto) hasta tener su ADN.
- `DatosRed` crecerá con la red completa; si pasa de ~1 MB conviene partirlo por línea (Fase 19).
