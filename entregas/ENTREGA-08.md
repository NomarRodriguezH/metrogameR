# Entrega 08 — Fase 04: motor de tren

**Fecha:** 2026-12-15 · **Paquete:** `entrega-08.bundle` (todas las ramas; incluye 04 a 07) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/03-escala-gris` | Igual que en las entregas 04 a 07 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-07.md` |
| `fase/04-motor-tren` | **Fase 04 completa en la nube:** grafo de vías, cinemática por ficha de tren, piloto automático, cantones y señales, motor con portales y maniobra, paquete binario, dibujo en el cliente con puertas animadas, jugador a bordo validado por el servidor e interior básico del carro | Subir, abrir un PR **hacia `fase/03-escala-gris`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-08.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/04-motor-tren`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 07, hazlos primero.
> - Abre un PR de `fase/04-motor-tren` hacia `fase/03-escala-gris` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-08.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 04 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-04/studio/` (con `resultado.md`) y súbelos a
>   `fase/04-motor-tren`.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-08.bundle` con `git bundle create vuelta-08.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/04-motor-tren`: `rojo serve` y conectar. Al arrancar deben aparecer, sin
errores, `Escena 03 con F = 2, hipótesis A` y, cuando los trenes llegan a las estaciones, líneas
`[TRENES] tren N llega a LA-0X (error … studs)`. Arrancan 3 trenes en la Línea A y 1 en la 9.

1. **Test → Clients and Servers con 2 clientes.** En Network → Incoming Replication Lag pon
   150 ms.
2. **Dos jugadores en el mismo coche (criterios 4 y 5).** Suban al mismo coche en Pantitlán A y
   caminen de un extremo a otro del tren en la curva de salida y en la rampa, también mientras
   frena. Graben desde ambos clientes. Anota si alguno resbala, atraviesa paredes o ve al otro
   flotar o temblar.
3. **Puerta cerrada (criterio 6).** Con el tren en el andén y las puertas cerradas, intenta saltar
   dentro. No debes poder pasar; si lo logras (por ejemplo, por arriba), en la consola del servidor
   debe salir `[ABORDO] rechazado … puerta cerrada` y volverás al andén. Captura del registro.
4. **Portal con pasajero (criterio 8).** Quédate a bordo hasta el portal: fundido a negro con «El
   tren continúa fuera de la rebanada de prueba» y regreso en el mismo coche. Video.
5. **Puertas.** En Agrícola Oriental y Canal de San Juan deben abrir hacia la isla; en Pantitlán A
   hacia el andén lateral de su vía; en Pantitlán 9, a las dos islas. Al cerrar no debe poder
   atravesarse la puerta.
6. **Señales.** El jugador de pruebas ve esferas de colores sobre la vía en la entrada de cada
   cantón (verde, amarillo, rojo). Captura de un tren detenido en rojo detrás de otro (con 3
   trenes en la A pasa en la terminal).
7. **Bytes por segundo (criterio 7).** Menú de pruebas → «Iniciar recorrido medido» imprime
   `[TRENES] recorrido medido: N B/s por jugador`. Anótalo (objetivo ≤ 2 048).
8. **MicroProfiler** en el cliente durante el viaje: tiempo por cuadro de `RenderTrenes`
   (`PreSimulation`). Captura.
9. Anota en `resultado.md` cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Viaja de pie de Pantitlán a Canal de San Juan caminando por el tren. Anota si algo tiembla, si te
resbalas o si la cámara marea. Si marea, la palanca es suavizar la cámara a bordo, no la física.

## Informe de cierre de la Fase 04

**Criterios de aceptación** (`docs/fases/fase-04-motor-de-tren.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.13 en verde | **Cumplido:** 13 pruebas nuevas (determinismo bit a bit, jerk y regulador, conjugación de frenos, lados de puertas, 2 horas con 6 trenes sin alcance, parada en tolerancia en las 4 estaciones, portal, maniobra alternada, salida tras la maniobra, validación de abordaje, paquete y 8 clientes virtuales) | `tests/compartido/fase04.prueba.luau` |
| 2 | Escena N3: tren en las 4 estaciones con puertas del lado correcto | **Cumplido** | `build/escena-04.rbxl`, `evidencia/fase-04/fase04-*-puertas.png` |
| 3 | Traza y CFrames de carros con la API real ±0.01 | **No verificado:** N5 necesita la clave de Open Cloud | — |
| 4 | Caminar en el tren con 150 ms, sin resbalar ni atravesar | **Pendiente de Studio** | Paso 2 |
| 5 | Dos jugadores estables entre sí | **Pendiente de Studio** | Paso 2 |
| 6 | Atravesar una puerta cerrada no cuenta como abordaje | N1: **cumplido**. N6: **pendiente** | Prueba de validación, paso 3 |
| 7 | Bytes por segundo por jugador ≤ objetivo | N1: **cumplido** (≈ 1.2 KB/s con 6 trenes y 0.85 KB/s con los 4 iniciales, contando el factor de escala del evento). N6: **pendiente** | Prueba del paquete, paso 7 |
| 8 | Portal con pasajero a bordo | N1 (motor): **cumplido**. N6: **pendiente** | Paso 4 |

**Mediciones en la nube:**

| Medición | Valor |
|---|---|
| Error de dibujo, 8 clientes, 150 ms, 5 % de pérdida | 99.8 % de los cuadros < 1 stud; mediana 0.002, percentil 99 de 0.05 studs; los picos son los saltos intencionales al reaparecer del portal |
| Error de parada automática | máximo 0.54 studs (la tolerancia es 3.6) |
| 2 horas con 6 trenes | 0 cantones compartidos; llegadas a las 4 estaciones; llegada alternada a los dos andenes de Pantitlán A |
| Paquete | 9 bytes de encabezado más 17 por tren a 10 Hz |
| Tiempo por cuadro de `RenderTrenes` | pendiente de Studio (paso 8) |

**Qué se construyó:**

- **`GrafoVia`:** aristas con sentido sobre la Traza (vía 1, vía 2, cruces de la terminal de
  Pantitlán A y vía central de Pantitlán 9), paradas con el lado de puertas sacado del andén,
  límites por tipo de segmento y 30 km/h en cruces, pendiente, tramo descubierto y cantones.
- **`FichaTren`** (FM-86 de la Fase 01; manipulador de 13 posiciones a señal P) y **`Cinematica`**
  (jerk, adherencia, conjugación de frenos, resistencia, pendiente, regulador; registro
  reproducible para la Fase 09B).
- **`Piloto`:** curva de frenado a la parada y ante cada baja de límite, respeta la autoridad.
- **`MotorTrenes`:** trenes, ciclo de puertas (apertura, aviso, cierre), cantones con señales,
  portales (H-16), maniobra con llegada alternada y reserva de andén (H-19), mando del conductor
  listo para la Fase 09.
- **`PaqueteTrenes`**, **`Reconstruccion`** y **`ValidacionAbordo`** (puros).
- **Servidor:** `ServicioTrenes` (10 Hz, paquete, eventos, bytes por jugador, señales) y
  `ABordoServidor` (abordaje validado, bajada, réplica del offset).
- **Cliente:** `RenderTrenes` (dibujo en `Workspace.TrenesLocales`, puertas animadas, plataforma
  móvil, publicación de `ABordo`, otros pasajeros relativos a su carro, fundido del portal y
  señales para quien prueba).
- **`ModeloTren`:** interior con asientos, tubos, pasamanos y puertas de dos hojas con colisión.
- Se retiraron `TrenSimple` y `TrenesCliente` de la Fase 03.

**Errores que las pruebas encontraron y se corrigieron:**

1. `A-sale2` entraba al inicio de `A-ida` en vez de después del cruce: el tren aparecía encima
   del que esperaba en el andén 1 y la línea se bloqueaba.
2. Dos trenes elegían el mismo andén de la terminal y se trababan en el cruce (ahora hay reserva).
3. El regulador se pasaba 2 km/h del límite por el jerk (banda de anticipación).
4. El tren de 9 × 16.6 m no cabía en el andén de 150 m (ahora 16.4 m, como la ficha del FM-86).

**Pruebas:** 74 de Lune (N1 y N3) y 27 de datos (N2), todas en verde. StyLua y Selene sin avisos;
`rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), N5 (sin clave de Open Cloud), la CI y el
análisis de tipos estricto con luau-lsp.

**Deuda conocida:**

- El aviso de cierre de puertas suena en la Fase 16 (audio); ahora solo cambia el estado.
- La curva de esfuerzo es genérica (potencia constante sobre 40 km/h); la dinámica validada contra
  la ficha se cierra en la Fase 09.
- El largo de carro cambió a 16.4 m: las mediciones de la Fase 03 quedan como estaban (diferencia
  menor a 1 s por tramo).
