# Fase 09 — Conductor (P5, P6)

**Rama:** `fase/09-conductor` · **Depende de:** 04, 05 y 08 · **Bloque:** juego

## 1. Objetivo

El segundo rol: conducir el tramo real con turno, calificación y relevo sin romper el servicio.
Cierra las preguntas P5 y P6.

## 1.1 Experiencia de juego

1. El jugador elige «Soy conductor» y ve la lista de turnos. Toma el tren que sale de Pantitlán
   hacia La Paz y aparece en la cabina, con uniforme provisional.
2. El HUD muestra «Turno Línea A · Dirección La Paz», la siguiente estación, la velocidad en
   km/h, las puertas, la señal y el horario.
3. Acelera; el tren sale del túnel a la luz de Zaragoza.
4. Al acercarse a Agrícola Oriental aparece la zona de parada. Frena suave y para alineado:
   «Parada precisa».
5. Abre las puertas del lado del andén (izquierda en estación isla). Si se equivoca, las puertas
   de ese lado se cierran solas, ve «Puertas del lado contrario al andén» y pierde puntos.
6. Ve el conteo de abordaje y «Andén despejado. Puedes cerrar puertas.». Cierra con el aviso
   sonoro y sale.
7. En Canal de San Juan repite la parada. Al cerrar, el turno termina: el tren sigue en
   automático hacia el portal y el jugador queda en el andén con su resumen: «Turno completado.
   Calificación {calificacion} · +{pesos} pesos».
8. Si frena de golpe, los NPC de pie se caen y los jugadores tropiezan (H-31).
9. Si se desconecta, el tren sigue solo sin salto visible.

## 2. Alcance

**Dentro:**

- Turnos (en terminal y por relevo).
- Cabina.
- Controles de PC y celular.
- HUD de conductor.
- Calificación.
- Fin de turno.
- Relevo.
- Desconexión.

**Fuera:**

- Eventos (Fase 10). Esta fase deja listo el gancho `respuestaEvento`.

## 3. Requisitos

**Turnos y cabina**

1. **Turnos.** El servidor ofrece:
   - el tren listo en Pantitlán hacia Canal de San Juan;
   - el relevo del siguiente tren automático al llegar a una estación;
   - el turno de regreso desde Canal de San Juan (sección 10.4.9).

   Un turno ocupado se muestra ocupado. `ServicioAutomatico:tomarTren(id)` cede el mando.
2. **Cabina.**
   - Modelo de cabina en el coche 1 del sentido de marcha, con tablero (velocímetro, señal y
     puertas) y ventana.
   - Cámaras: cabina y exterior (tecla C).
   - El conductor va anclado a la cabina; no camina por el tren durante el turno.

**Controles**

3. **PC** (sección 10.7):

   | Tecla | Acción |
   |---|---|
   | W / ↑ | Acelerar |
   | S / ↓ | Frenar |
   | Espacio | Freno de emergencia |
   | Q | Puertas izquierdas |
   | E | Puertas derechas |
   | H | Claxon |
   | C | Cámara |
   | M | Menú |

   El mando es una palanca en pasos: −4 a +4, con mantener para mover.
4. **Celular.**
   - Palanca vertical de tracción y freno en pantalla, de tamaño cómodo para el pulgar.
   - Botones de emergencia, puertas izquierda y derecha, claxon, cámara y menú.
   - Disposición probada en las resoluciones de la Fase 17.
5. **Intenciones.** El cliente envía `Intencion{tipo="mando", valor}`,
   `{tipo="puertas", lado, abrir}`, `{tipo="emergencia"}` y `{tipo="claxon"}`. El servidor
   limita la frecuencia y valida que el jugador sea el conductor de ese tren.

**Calificación y fin de turno**

6. **`Calificacion.luau`** (puro), según la sección 6.4:

   | Concepto | Cómo se cuenta |
   |---|---|
   | Parada precisa | `ToleranciaParadaStuds` |
   | Puertas del lado correcto | Por estación |
   | Puntualidad | `VentanaPuntualidadSegundos` contra el horario de la Fase 05 |
   | Respuesta a evento | Gancho para la Fase 10 |
   | Frenazo | Desaceleración > `UmbralFrenazo`, una penalización por frenazo con enfriamiento (H-31) |
   | Puerta del lado incorrecto | Penalización y cierre inmediato |
   | Salida con puertas abiertas | Penalización |

   Resumen con los textos de la sección 11.3.
7. **Frenazo.**
   - El servidor emite `EventoJuego{tipo="frenazo", tren}`.
   - NPC: caer y levantarse (Fase 08).
   - Jugadores de pie: animación de tropiezo de `DuracionTropiezoJugadorSegundos`, sin empuje y
     con la entrada bloqueada solo ese tiempo, si `FrenazoAfectaJugadores`.
8. **Fin de turno.**
   - Al cerrar puertas en la estación final, el tren vuelve al automático.
   - El jugador aparece en el andén, recibe la recompensa
     (`RecompensaTurnoBasePesos + calificación · RecompensaPorPuntoCalificacionPesos`) y se
     guarda su mejor calificación.

**Relevo y desconexión**

9. **Relevo y desconexión** (sección 10.8):
   - **Desconexión en movimiento:** el piloto automático toma el mando en el mismo paso de
     simulación, con la misma velocidad y la siguiente parada.
   - **Con puertas abiertas:** el automático completa el abordaje y sale según horario.
   - **El turno queda incompleto**, sin recompensa.
   - **Reaparecer siendo conductor** cierra el turno con relevo.

**Pruebas**

10. **Pruebas N1:**
    - tabla de calificación;
    - una sola penalización por frenazo;
    - relevo sin discontinuidad: posición y velocidad continuas en el paso del cambio;
    - intenciones de un jugador que no es el conductor rechazadas.

## 4. Contratos

- `Intencion{tipo="tomarTurno", idTurno}`.
- `EventoJuego{tipo="turno", estado, calificacion?}`.
- `Calificacion.registrar(evento)` para que la Fase 10 sume la respuesta a eventos.

## 5. Datos y Config

Ajusta las variables de la sección 6.4. Nueva: `PasosPalanca`, propuesto 4.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.10 | N1 | Salida |
| 2 | Turno completo de ida y de regreso con resumen | N6 | Video |
| 3 | Puerta del lado incorrecto: penalización, aviso y el turno continúa | N6 | Video |
| 4 | Frenazo: NPC caen, el jugador tropieza, una sola penalización | N6 | Video |
| 5 | Un pasajero jugador viaja en el tren del conductor jugador y completa su misión | N6 | Video de 2 clientes |
| 6 | Desconexión en movimiento sin salto visible | N6 | Video desde el cliente pasajero |
| 7 | Desconexión con puertas abiertas: completa, cierra y sale | N6 | Video |
| 8 | Controles de celular usables en el emulador de teléfono | N6 | Captura |

## 7. Verificación en Studio

1. Turno de ida y regreso en PC.
2. Emulador de teléfono: turno de ida con la palanca en pantalla.
3. Clients and Servers (2): el cliente 1 conduce y el cliente 2 es pasajero con misión. Cerrar el
   cliente 1 en movimiento y luego con puertas abiertas.

## 8. Guía de celular

Conduce un turno de ida. ¿La palanca se siente bien? ¿Lograste parar alineado? ¿Se siente como
conducir el tramo real?

## 9. Decisiones del dueño

Sensación de conducir. Las palancas son la aceleración, la curva de frenado y la tolerancia de
parada.

## 10. Informe de cierre

Calificaciones de prueba y ajustes de `Config`.
