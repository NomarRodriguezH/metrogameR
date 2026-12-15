# Entrega 13 — Fase 09: Conductor (cabina, SACEM y PCC)

**Fecha:** 2026-12-15 · **Paquete:** `entrega-13.bundle` (todas las ramas; incluye 04 a 12) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/08-npc` | Igual que en las entregas 04 a 12 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-12.md` |
| `fase/09-conductor` | **Fase 09 completa en la nube:** dinámica por tren con datos de la ficha, cabina del FM-86 con VISUCAB, SACEM (modos, pitido, FU, triángulo), arillo de hombre muerto, PCC simulado (autorizaciones, DBO, marcha de seguridad, radio), puertas reales, calificación, turnos, relevo sin salto y FE-07 conducible (PROVISIONAL) | Subir, abrir un PR **hacia `fase/08-npc`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-13.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/09-conductor`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 12, hazlos primero.
> - Abre un PR de `fase/09-conductor` hacia `fase/08-npc` con la sección «Informe de cierre» de
>   `entregas/ENTREGA-13.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 09 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-09/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR (el paso de luau-lsp ya fallaba
>   por errores de fases anteriores; anota cuáles quedan).
>
> Al terminar, crea `vuelta-13.bundle` con `git bundle create vuelta-13.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/09-conductor`: `rojo serve` y Play. En la pantalla inicial, «Soy conductor»
abre el menú de turno (ida o regreso, FM-86 o FE-07). El turno empieza cuando un tren se detiene
con las puertas abiertas en la estación de origen (puede tardar unos minutos de juego: el menú
dice «Esperando tren en…»).

1. **Turno de ida en PC con el FM-86 (criterios 3 a 6).** Graba todo el turno:
   - Radio: «PCC: Tren NN, autorizado en CMC hasta Canal de San Juan». Gira la llave C con **K**
     hasta CMC (con el tren detenido).
   - Puertas: **G** (FD) cierra; antes, **F** (V) da el anuncio. Sin V queda la falta «Cerraste
     sin dar el anuncio de partida».
   - Mantén **Espacio** (arillo) y sube con **W** (T1…T5). Mira el VISUCAB: marco verde con el
     objetivo; amarillo cuando el objetivo baja.
   - **Criterio 4:** suelta Espacio en marcha: alarma con cuenta y FU a los 3 s. Rearma: detenido,
     **S** hasta FU (empuja dos veces desde F6) y vuelve a subir.
   - **Criterio 5:** pásate del objetivo: marco naranja con destello y, si no frenas, FU con
     triángulo rojo.
   - **Criterio 6:** en Agrícola Oriental elige el lado contrario (**E** si el andén está a la
     izquierda), **R** (OA) bajo 24 km/h y para: no abre y sale la falta. Luego **Q**, **R** y
     para alineado: abre. Prueba también **R** por encima de 24 km/h.
   - En Canal de San Juan: calificación por componentes y pesos.
2. **Regreso con el FE-07 (criterio 8).** Turno de regreso: rótulo PROVISIONAL; arranca y frena
   distinto (gráfica `evidencia/fase-09/vt.png`).
3. **Celular (criterio 3).** Emulador de teléfono: turno completo con la palanca táctil (el dedo
   sobre ella es el arillo). Levanta el dedo en marcha: FU a los 3 s. ¿Vibra en cada muesca?
4. **Control (criterio 9).** Si hay un control: RT/LT pasos, RB mantener (arillo), cruceta
   (lado, OA, secuencia), A (V y FD), Y (VG), X (radio), B (bocina).
5. **Dos clientes (criterio 7).** Test → Clients and Servers con 2: uno conductor y otro pasajero
   en su tren. Cierra el cliente conductor en marcha: el tren sigue en PA sin salto y para en la
   siguiente estación; el pasajero no nota nada. Video de ambos.
6. **Menú de pruebas:** «DBO al tren conducido» (sale «No salida» y no hay tracción detenido) y
   «Marcha de seguridad Línea A» (radio del PCC; en MAV, objetivo 35 km/h y 15 en curva; con
   «Solicito MAV» por radio, **T**, el PCC lo autoriza).
7. **Capturas de cabina** de día, de noche y en el túnel (acelera el reloj con el menú).
8. Anota los bytes por segundo de `EstadoConductor` (Developer Console → Network) y cualquier
   error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Conduce un turno. ¿La palanca con muescas se siente bien? ¿Mantener el dedo como hombre muerto es
cómodo o cansa? ¿Lograste parar en el punto? ¿Se siente como conducir un tren de verdad?

## Informe de cierre de la Fase 09

**Criterios de aceptación** (`docs/fases/fase-09-conductor.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.13 | **Cumplido** (15 pruebas): señal P y esfuerzo por grado; F1–F6 y FU dentro de ±5 %; conjugación; patinaje con lluvia; arillo → FU a los 3 s; sobrevelocidad → pitido y FU irreversible; VISUCAB; modos sin autorización; puertas (OA > 24 km/h, lado incorrecto, V/FD, tracción con puertas); calificación; intenciones de un no conductor; turnos completos; relevo sin salto; FE-07 | `tests/compartido/fase09.prueba.luau` |
| 2 | Escena N3 de la cabina y capturas N4 del pupitre y del VISUCAB | **Cumplido** | `evidencia/fase-09/fase09-cabina-conductor.png`, `fase09-pupitre.png`, `fase09-visucab-{verde,amarillo,naranja,cero,triangulo}.png` |
| 3 | Turno completo de ida y de regreso en CMC con el FM-86, de PC y celular | N1: **cumplido** con un conductor automático (100 puntos en ambos sentidos). N6: **pendiente de Studio** | Prueba; pasos 1 y 3 |
| 4 | Soltar el arillo produce FU a los 3 s con alarma | N1: **cumplido**. N6: **pendiente** | Paso 1 |
| 5 | Sobrevelocidad: naranja, pitido, FU con triángulo | N1: **cumplido** (el pitido es por ahora un destello: los sonidos son de la Fase 16). N6: **pendiente** | Paso 1 |
| 6 | Puertas con la secuencia real; lado incorrecto bloqueado y registrado | N1: **cumplido**. N6: **pendiente** | Paso 1 |
| 7 | Pasajero en el tren del conductor; desconexión sin salto | N1: **cumplido** (relevo: misma posición y velocidad, error de avance < 0.05 studs, llega a la parada en PA). N6: **pendiente** | Paso 5 |
| 8 | El FE-07 se conduce con dinámica distinta | N1: **cumplido** (llega antes a 30 km/h; frena más corto). N6: **pendiente** | `evidencia/fase-09/vt.png`; paso 2 |
| 9 | Mandos de gamepad | **Pendiente de Studio** | Paso 4 |

**Gráficas velocidad–tiempo** (`evidencia/fase-09/vt.png`): A, arranque en T5 y frenado en F6 en
vía plana a 3/4 de carga, simulación contra la curva de la ficha; B, turno de ida Pantitlán →
Canal de San Juan con el conductor automático: FM-86 en 147 s (100 puntos), FE-07 en 140 s.

**Qué se construyó:**

- **Datos:** fichas del FM-86 y del FE-07 con curva de tracción, tracción y frenado por grado,
  conjugación, adherencia seca y mojada, composición y masas; SACEM con sobrevelocidad (pitido,
  márgenes, liberación), MAV 35/15 y marco amarillo.
- **Puros:** `DinamicaTren` (curva de esfuerzo, masa con carga, jerk, conjugación, patinaje y
  deslizamiento, pendiente y curva), `SACEM` (modos, supervisión, marcos y matriz de 512 LED),
  `ReguladorPCC`, `PuertasConductor`, `Conductor` (cabina completa), `Calificacion`,
  `RegistroConduccion`, `Turnos`, `SesionConductor` (turnos sobre el motor) y `ModeloCabina`.
- **Motor:** trenes conducidos (puertas y partida del conductor, parada rebasada, topera, respaldo
  de urgencia sin autoridad), objetivo y curva de supervisión por tren, radio de curva en
  `GrafoVia`.
- **Servidor:** `ServicioConductor` (intenciones validadas, estado de cabina a 10 Hz, mensajes,
  pago, relevo por desconexión, frenazo H-31) y botones de DBO y marcha de seguridad en el menú de
  pruebas.
- **Cliente:** `Conductor.client` (menú de turno, cabina en el carro de cabeza con cambio de
  cabina en la terminal, vista del conductor y exterior, VISUCAB, HUD, radio, asistencias, mandos
  de PC, celular y control).

**Errores que las pruebas encontraron y se corrigieron:**

1. Con la curva de tracción de la ficha, las pantallas de llegada bajaron a 91 % de acierto (la
   Fase 05 pide 95 %): calibración por tramo, ahora 96.8 %.
2. El propio piloto rebasaba el objetivo al bajar de límite y SACEM pitaba en cada paso: curva de
   supervisión con el frenado de servicio completo, márgenes de 2 y 6 km/h, histéresis y velocidad
   de liberación.
3. El umbral de frenazo (1.6 m/s²) era inalcanzable con el FU del FM-86 (1.27): bajó a 1.2 y se
   mide la desaceleración que sienten los pasajeros (sin la pendiente).

**Pruebas:** 117 de Lune (15 nuevas) y las de datos en verde. StyLua y Selene sin avisos;
`rojo build` correcto. `luau-lsp analyze` (1.70.0) sin errores en los archivos de la fase; quedan
errores de fases anteriores (lista en `docs/decisiones.md`).

**Datos provisionales:**

| Dato | Confianza |
|---|---|
| FE-07: aceleración, frenados, vmáx (es.wiki) | M |
| FE-07: curva de tracción, masas, cabina y manipulador | NC (PROVISIONAL) |
| FM-86: tracción y frenado por grado (señal P lineal), composición, jerk | B |
| Adherencia seca y mojada | B |
| SACEM: márgenes de pitido y FU, liberación, radio de curva para MAV | B / juego |
| Marco amarillo (anticipación) | NC |
| Vmáx operativa del FM-86 | NC (se usa la de diseño; manda el límite de la vía) |

**No verificado en la nube:** Studio (pasos de arriba), la CI, la sensación de conducción, la
háptica en celular y el tráfico real de `EstadoConductor`.

**Decisiones del dueño:**

- Sensación de conducción del FM-86: palancas en la ficha (curva de tracción) y en las
  asistencias.
- ¿Arillo activo por defecto en el modo juego? **Recomendación: sí**, con asistencia para
  desactivarlo (tope de calificación 80). Así quedó.

**Deuda conocida:**

- Sonidos (chopper, pitido, alarma, bocina): Fase 16. Hoy son visuales.
- El modelo 3D del FE-07 es el del FM-86.
- El VG solo se registra; franquear con autorización queda para la Fase 09B.
