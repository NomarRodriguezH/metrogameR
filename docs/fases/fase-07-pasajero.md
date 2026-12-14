# Fase 07 — Pasajero (P5)

**Rama:** `fase/07-pasajero` · **Depende de:** 05 y 06 · **Bloque:** juego

## 1. Objetivo

El rol de entrada: llegar de un punto a otro antes de la hora límite usando la red real.
Responde la pregunta P5 en el lado del pasajero.

## 1.1 Experiencia de juego

1. Pantalla inicial con «Metro CDMX: Hora Pico», «Rebanada de prueba · Línea A» y el estado del
   servicio.
2. El jugador elige «Soy pasajero». El HUD le ofrece misiones; acepta «Misión: llega a Canal de
   San Juan», con hora límite, cuenta regresiva y recompensa.
3. Baja al andén correcto. Si sube en dirección contraria, el HUD le avisa y le dice dónde
   corregir.
4. Durante el viaje ve «Siguiente estación…» y puede sentarse.
5. Al bajar en el destino: «Llegaste a Canal de San Juan. +{pesos} pesos», con bono si llegó
   temprano, y las estaciones selladas.
6. Si se le acaba el tiempo, la misión termina sin quitarle pesos y puede tomar otra.
7. Misión secundaria: «Objeto perdido: recógelo en Agrícola Oriental». El objeto brilla
   suavemente al acercarse; lo entrega en otra estación.
8. Al salir y volver a entrar conserva sus pesos y sus estaciones visitadas.

## 2. Alcance

**Dentro:**

- Pantalla inicial y menú de rol.
- Misiones de ruta y secundaria.
- Detección de abordaje y llegada.
- HUD de pasajero.
- Sentarse.
- Guardado mínimo.
- Reaparecer.

**Fuera:**

- Rol conductor (Fase 09).
- NPC (Fase 08). El tren lleno llega con ellos.

## 3. Requisitos

**Misiones**

1. **`Mision.luau`** (puro). Máquina de estados: `ofrecida → aceptada → enCurso → completada |
   vencida | abandonada`.
   - Cálculo de hora límite: `TiempoLimiteMisionBaseSegundos + n_estaciones ·
     TiempoLimitePorEstacionSegundos`, con el multiplicador de franja.
   - Recompensa según la sección 6.3, más `MultiplicadorRecompensaHoraPico` y
     `MultiplicadorRecompensaEvento`.
   - Bono de transbordo según H-30.
2. **Generador de misiones.**
   - Origen en la estación actual.
   - Destinos en la rebanada: incluye las cuatro de la sección 10.2.1 y las generadas.
   - Ofrece `CantidadMisionesOfrecidas`.
   - La ruta se calcula con un buscador sobre el grafo de la red de `DatosRed` (estaciones,
     tramos y correspondencias), igual al que usará la red completa.
3. **Detección** en el servidor:
   - **Abordaje:** de `ABordoServidor` (Fase 04).
   - **Dirección:** compara el sentido del tren con la ruta; si es contraria, emite el aviso de
     la sección 11.2.
   - **Llegada:** el jugador baja en la estación destino y está dentro de
     `RadioDeteccionLlegadaStuds` del andén destino.
4. **Misión secundaria de objeto perdido.**
   - El objeto aparece en `puntosInteres` de su estación, con marcador suave a menos de
     `RadioMarcadorObjetoStuds`.
   - Se recoge con la interacción contextual (`ProximityPrompt` con los textos de la sección
     11.2) y se entrega en el punto de entrega.
   - Si se abandona, regresa a su origen.

**HUD, controles y guardado**

5. **HUD de pasajero** (cliente, solo lee estado replicado):
   - misión, ruta, hora límite con cuenta, recompensa;
   - siguiente estación y estaciones restantes;
   - avisos;
   - resumen.

   Diseño provisional legible en celular; el final es de la Fase 17.
6. **Sentarse.** `Seat` en los asientos del coche local con un `ProximityPrompt` «Sentarse»
   (tecla E). Al sentarse, el `offsetLocal` lo fija el asiento (Fase 04).
7. **Controles** de PC y celular según la sección 10.7. M abre el menú de rol y misiones; Tab
   abre el mapa de la rebanada.
8. **Guardado.**
   - Librería: ProfileStore vía Wally, o la que la búsqueda indique como estándar vigente; se
     anota.
   - Esquema versionado `Guardado.v1`: pesos, misiones de ruta completadas, secundarias
     completadas, mejor calificación de turno, estaciones visitadas y rol usado por última vez.
   - Guarda al completar misión o turno y al salir.
   - Migraciones probadas en N1.
9. **Cambio de rol y reaparecer** (sección 10.1.5 y 10.8):
   - confirmación si hay actividad;
   - el botón de reaparecer lleva al vestíbulo de la estación más cercana;
   - si el pasajero se desconecta a bordo, la misión se cierra sin penalización.

**Pruebas**

10. **Pruebas N1:**
    - tabla de hora límite y recompensa;
    - transiciones de estado;
    - dirección contraria;
    - generador sin misiones imposibles;
    - guardado y migración v0→v1;
    - sesión duplicada.

## 4. Contratos

- `EventoJuego{tipo="mision", estado, datos}`.
- `Intencion{tipo="aceptarMision" | "abandonarMision" | "recoger" | "entregar" | "cambiarRol" | "reaparecer"}`.

## 5. Datos y Config

Ajusta las variables de la sección 6.3. Nueva: `RadioMarcadorObjetoStuds`, propuesto 30.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.10 | N1 | Salida |
| 2 | Misión de ruta completada, con y sin transbordo | N6 | Video |
| 3 | Misión vencida con el texto correcto y sin pérdida de pesos | N6 | Video |
| 4 | Objeto perdido de recogida a entrega | N6 | Video |
| 5 | Con 2 clientes, cada uno completa su misión en el mismo tren | N6 | Video |
| 6 | Salir y volver conserva el progreso (DataStore de Studio con API habilitada) | N6 | Captura |
| 7 | Guardado probado en el motor real con DataStore de pruebas | N5 | Registro (si hay clave) |

## 7. Verificación en Studio

1. Game Settings → Security → Enable Studio Access to API Services, en el lugar de pruebas.
2. Misión Pantitlán → Canal de San Juan completa. Luego una vencida (acelerar el reloj desde
   pruebas).
3. Misión con transbordo a Línea 9.
4. Objeto perdido.
5. Salir y volver: comprobar pesos y estaciones.
6. Dos clientes con misiones distintas en el mismo tren.

## 8. Guía de celular

Sin explicarte nada, acepta una misión y complétala. ¿Supiste qué hacer solo con el HUD y los
letreros? ¿Qué te confundió?

## 9. Decisiones del dueño

¿El loop se entiende sin ayuda? ¿La duración de la misión se siente bien?

## 10. Informe de cierre

Tiempos medidos por misión contra la hora límite calculada.
