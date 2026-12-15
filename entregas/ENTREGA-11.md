# Entrega 11 — Fase 07: pasajero

**Fecha:** 2026-12-15 · **Paquete:** `entrega-11.bundle` (todas las ramas; incluye 04 a 10) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/06-estaciones-a-y-9` | Igual que en las entregas 04 a 10 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-10.md` |
| `fase/07-pasajero` | **Fase 07 completa en la nube:** pantalla inicial y rol, misiones de ruta (con y sin transbordo) y de objeto perdido, detección de abordaje, dirección y llegada, HUD, menú (M), mapa (Tab), correr, sentarse, reaparecer, cambio de rol y guardado con ProfileStore | Subir, abrir un PR **hacia `fase/06-estaciones-a-y-9`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-11.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/07-pasajero`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 10, hazlos primero.
> - Abre un PR de `fase/07-pasajero` hacia `fase/06-estaciones-a-y-9` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-11.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 07 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-07/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-11.bundle` con `git bundle create vuelta-11.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

En el lugar de pruebas: **Game Settings → Security → Enable Studio Access to API Services**. Con
la rama `fase/07-pasajero`: `rojo serve` y Play.

1. **Pantalla inicial.** Deben verse «Metro CDMX: Hora Pico», «Rebanada de prueba · Línea A», el
   estado del servicio y «Soy pasajero», «Soy conductor» y «Cómo jugar». Elige «Soy pasajero».
2. **Misión sin transbordo (criterio 2).** Acepta «Misión: llega a Canal de San Juan» desde
   Pantitlán. Sube al tren correcto, siéntate con E, baja en Canal de San Juan. Debe salir el
   resumen con pesos, bono si aplica y estaciones selladas. Video.
3. **Dirección contraria.** Desde Agrícola Oriental con destino Canal de San Juan, sube al tren
   hacia Pantitlán: debe salir «Vas en dirección contraria…».
4. **Misión con transbordo (criterio 2).** Agrícola Oriental → Pantitlán (Línea 9): baja en
   Pantitlán, sigue la franja café y llega al andén de la 9. Luego sube a un tren de la 9 para el
   resto del bono. Video.
5. **Misión vencida (criterio 3).** Acepta una misión, acelera el reloj desde el menú de pruebas o
   espera sin viajar: «Se acabó el tiempo de la misión…» sin perder pesos. Video.
6. **Objeto perdido (criterio 4).** Acepta la secundaria, ve a su estación (el objeto brilla al
   acercarte), recógelo con E y entrégalo en el punto verde de la otra estación. Video.
7. **Dos clientes (criterio 5).** Test → Clients and Servers con 2: cada uno con su misión, en el
   mismo tren. Video.
8. **Guardado (criterio 6).** Sal y vuelve a entrar: pesos y estaciones deben conservarse. Captura
   del HUD antes y después.
9. **Controles.** M abre el menú, Tab el mapa, Shift corre; en el emulador de celular, botones de
   menú, mapa y correr.
10. Anota en `resultado.md` cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Sin explicarte nada, acepta una misión y complétala. ¿Supiste qué hacer solo con el HUD y los
letreros? ¿Qué te confundió?

## Informe de cierre de la Fase 07

**Criterios de aceptación** (`docs/fases/fase-07-pasajero.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.10 | **Cumplido:** hora límite y recompensa, transiciones, dirección contraria, generador sin misiones imposibles, guardado con migración v0→v1 y sesión duplicada; más pago con bonos y rutas en la red completa | `tests/compartido/fase07.prueba.luau` (8 pruebas) |
| 2 | Misión de ruta, con y sin transbordo | **Pendiente de Studio** | Pasos 2 y 4 |
| 3 | Misión vencida sin pérdida de pesos | N1: **cumplido** (transición). N6: **pendiente** | Paso 5 |
| 4 | Objeto perdido de recogida a entrega | **Pendiente de Studio** | Paso 6 |
| 5 | Dos clientes en el mismo tren | **Pendiente de Studio** | Paso 7 |
| 6 | Salir y volver conserva el progreso | **Pendiente de Studio** | Paso 8 |
| 7 | Guardado en el motor real (N5) | **No verificado:** sin clave de Open Cloud | — |

**Tiempos por misión contra la hora límite** (`evidencia/fase-07/tiempos-misiones.md`; servicio
automático de 2 horas, viajes cada 20 s, F = 2):

| Misión | Hora límite valle / pico | Medio | Máximo | Dentro |
|---|---:|---:|---:|---:|
| Pantitlán → Canal de San Juan | 540 / 483 s | 268 s | 397 s | 100 % |
| Canal de San Juan → Pantitlán | 540 / 483 s | 272 s | 401 s | 100 % |
| Agrícola Oriental → Pantitlán (L9) | 540 / 483 s | 233 s | 362 s | 100 % |
| Canal de San Juan → Pantitlán (L9) | 630 / 586 s | 313 s | 442 s | 100 % |

Con la fórmula de §6.3 sin la espera del tren solo cabían entre 71 y 88 % de los viajes; la hora
límite ahora suma el intervalo de la franja (ver «Decisiones del dueño»).

**Qué se construyó:**

- **Puros:** `Rutas` (Dijkstra sobre la red completa, restringible a lo construido), `Mision`
  (estados, hora límite, recompensa, bonos de H-30 y de llegada temprana, dirección, ofertas),
  `Guardado` (esquema v1 y migración desde v0), `SesionGuardado` (sesión con almacén inyectado) y
  `DibujoMapa` (mapa compartido por el vestíbulo y la tecla Tab).
- **Servidor:** `ServicioGuardado` (ProfileStore) y `ServicioPasajero` (roles, ofertas, misiones,
  abordaje y dirección, llegada, vencimiento, objeto perdido con ProximityPrompt, reaparecer,
  cambio de rol y cierre sin penalización al desconectarse).
- **Cliente:** `Pasajero` (pantalla inicial, HUD, menú, mapa, correr, sentarse, marcador del objeto,
  avisos y resumen).
- **Tren:** dos lugares (`Seat`) por banca; sentado, el tren lo lleva con el asiento.
- **Paquete de terceros:** ProfileStore 1.0.3 en `Paquetes/` (Apache 2.0).

**Errores que las pruebas encontraron y se corrigieron:**

1. La hora límite de §6.3 no cabía en la mayoría de los viajes en valle (no contaba la espera).

**Pruebas:** 96 de Lune (8 nuevas) y 31 de datos, todas en verde. StyLua y Selene sin avisos;
`rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), DataStore real, la CI y el análisis de
tipos estricto con luau-lsp.

**Decisiones del dueño:**

- ¿El loop se entiende sin ayuda? ¿La duración de la misión se siente bien?
- **Hora límite con la espera del tren incluida** (recomendado; sin ella, hasta 3 de cada 10
  misiones en valle eran imposibles).

**Deuda conocida:**

- El rol de conductor muestra un aviso hasta la Fase 09.
- El tren lleno (NPC) llega en la Fase 08.
- El HUD es provisional; el diseño final es de la Fase 17.
