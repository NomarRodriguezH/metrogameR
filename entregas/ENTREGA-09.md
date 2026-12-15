# Entrega 09 — Fase 05: servicio automático y red viva

**Fecha:** 2026-12-15 · **Paquete:** `entrega-09.bundle` (todas las ramas; incluye 04 a 08) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/04-motor-tren` | Igual que en las entregas 04 a 08 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-08.md` |
| `fase/05-servicio-automatico` | **Fase 05 completa en la nube:** horario por franja, servicio automático con regularidad, reloj del día, luz y luminarias, pantallas de andén y vestíbulo, anuncios en el letrero del tren y estado completo para quien entra | Subir, abrir un PR **hacia `fase/04-motor-tren`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-09.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/05-servicio-automatico`) y súbelas con mi
> deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 08, hazlos primero.
> - Abre un PR de `fase/05-servicio-automatico` hacia `fase/04-motor-tren` con la sección «Informe
>   de cierre» de `entregas/ENTREGA-09.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 05 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-05/studio/` (con `resultado.md`) y súbelos a
>   `fase/05-servicio-automatico`.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-09.bundle` con `git bundle create vuelta-09.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/05-servicio-automatico`: `rojo serve` y Play (solo). Al arrancar deben salir,
sin errores, `[SERVICIO] Línea A: 5 trenes, ciclo de … s`, `[SERVICIO] Línea 9: 2 trenes, …` y
`[SERVICIO] listo en … s` (anota cuánto tarda: incluye el perfil ideal y 10 minutos de servicio
simulado en vacío).

1. **20 minutos de servicio (criterio 2).** Juega solo 20 minutos. En el menú de pruebas,
   «Acelerar reloj ×10» para recorrer varias franjas. Video acelerado. En la consola no debe haber
   errores; las líneas `[TRENES] … llega a …` deben seguir apareciendo todo el tiempo.
2. **Pantallas (criterio 3).** En Agrícola Oriental, graba una pantalla de andén con la cuenta
   «Próximo tren dirección La Paz: 1 min 20 s» hasta «Tren llegando. Detrás de la línea
   amarilla.» y la llegada del tren. Anota la diferencia entre la cuenta y la llegada real
   (objetivo ±2 s).
3. **Anuncios.** A bordo, el letrero del techo debe decir «Siguiente estación: …» al salir y
   «Estación Pantitlán. Correspondencia con Línea 1, 5 y 9» al llegar.
4. **Jugador que entra a mitad de servicio (criterio 4).** Test → Clients and Servers con 2
   clientes; el segundo entra a los 10 minutos. Debe ver los trenes donde están, la misma hora y
   las mismas pantallas que el primero. Video de los dos.
5. **Ciclo de luz (criterio 5).** Con el reloj acelerado ×60 (un día en 40 s), captura amanecer,
   mediodía, tarde y noche desde el andén de Agrícola Oriental; de noche deben encenderse las
   luminarias.
6. Anota en `resultado.md` cualquier error de consola con su mensaje completo y el tiempo por
   cuadro del cliente con las pantallas activas (MicroProfiler).

## Guía de celular (para el dueño)

Quédate 3 minutos en el andén de Agrícola Oriental: ¿se siente viva la estación con los trenes y
la luz?

## Informe de cierre de la Fase 05

**Criterios de aceptación** (`docs/fases/fase-05-servicio-automatico.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.8 | **Cumplido:** 2 horas de servicio sin trenes detenidos más de 60 s fuera de una parada; intervalo medio por franja dentro de ±10 %; horario ideal igual a la simulación ±1 s por tramo. Más: reloj y franjas, desvíos y precisión de pantallas | `tests/compartido/fase05.prueba.luau` (8 pruebas) |
| 2 | 20 minutos con 1 jugador sin atascos | N1: **cumplido** (2 horas). N6: **pendiente** | Paso 1 |
| 3 | Pantallas con cuenta correcta (±2 s) | N1: **cumplido** (≥ 95 % de las estimaciones de hasta 2 min, con el estado exacto). N6: **pendiente** | Prueba de pantallas, paso 2 |
| 4 | Jugador que entra a mitad de servicio ve el estado correcto | Implementado (estado completo en un paquete). **Pendiente de Studio** | Paso 4 |
| 5 | Ciclo de luz completo en un día | N4: **cumplido** (5 franjas). N6: **pendiente** | `evidencia/fase-05/fase05-luz-*.png`, paso 5 |

**Intervalos y desvíos medidos (2 horas simuladas, reloj desde las 7:00, 40 min por día):**

| Franja | Objetivo | Medido A | Medido 9 |
|---|---:|---:|---:|
| Pico mañana | 120 s | 120.0 s | 120.0 s |
| Pico tarde | 120 s | 120.0 s | 120.0 s |
| Valle, noche, madrugada | 240 s | 240.0 s | 240.0 s |

- Desvío en las paradas contra el horario: medio 0.3 s, máximo 2.2 s.
- Trenes: 5 en la Línea A (ciclo de 532 s) y 2 en la 9 (ciclo de 176 s), lo mínimo para 120 s.
- Tramos ideales (F = 2, FM-86): Pantitlán → Agrícola Oriental 71.4 s; Agrícola → Canal de San
  Juan 56.6 s; Canal de San Juan → portal 26.5 s; portal → Canal de San Juan 36.8 s; vuelta
  Canal → Agrícola 56.6 s; Agrícola → Pantitlán 74.1 s.

**Qué se construyó:**

- **`Reloj`** (puro): día de DuracionDiaJuegoSegundos (40 min), franjas y aceleración.
- **`Horario`** (puro): perfil ideal por simulación del piloto (H-20), intervalos por franja,
  trenes necesarios y tabla de salidas.
- **`ServicioAutomatico`** (puro): despacho por horario con el portal como cochera, regularidad
  (parada de 12 a 35 s), registro de desvíos y salidas, `tomarTren`/`devolverTren` para la Fase 09.
- **`Llegadas`** (puro): tiempo estimado para las pantallas, calibrado con el propio perfil.
- **Servidor:** `ServicioTrenes` con reloj replicado, calentamiento de 10 minutos, anuncios,
  salidas próximas y estado completo para quien entra; menú «Acelerar reloj».
- **Cliente:** `Luz` (ClockTime, atmósfera por franja y luminarias), `Pantallas` (SurfaceGui con
  cuenta regresiva) y letreros interiores en `RenderTrenes`.
- **Escena:** pantallas por andén y dirección, pantalla de vestíbulo, luminarias y letrero en
  cada carro.
- **Config:** 7 variables nuevas, incluidos los preajustes de atmósfera por franja.

**Errores que las pruebas encontraron y se corrigieron:**

1. Al perfil le faltaban las tablas de `A-llega2` y `A-sale2` (un ciclo solo pasa por un andén):
   ahora simula tres ciclos.
2. Las llegadas estimadas tenían un sesgo de 0.6 s por tramo y 2 s por parada: se calibran con el
   mismo perfil.

**Pruebas:** 82 de Lune (8 nuevas) y 27 de datos, todas en verde. StyLua y Selene sin avisos;
`rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), la CI y el análisis de tipos estricto con
luau-lsp. La luz real de Roblox (Lighting y Atmosphere) solo se ve en Studio; las capturas N4
usan el visor con los colores de los preajustes.

**Decisión del dueño:** duración del día de juego. Recomendación: 40 minutos (valor actual).

**Deuda conocida:**

- La voz de los anuncios llega en la Fase 16.
- El perfil ideal se calcula al arrancar el servidor y, en el cliente, la primera vez que se
  necesita una pantalla (menos de 1 s); si en celular se nota, se replica el perfil.
- El cierre nocturno existe (`CierreNocturnoActivo`) pero está apagado en la rebanada; con él,
  los trenes esperan en el portal hasta la apertura.
