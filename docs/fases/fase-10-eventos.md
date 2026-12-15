# Fase 10 — Eventos

**Rama:** `fase/10-eventos` · **Depende de:** 09 · **Bloque:** juego

## 1. Objetivo

Los eventos que hacen distinta cada sesión y que se comparten en video. En la rebanada: lluvia
con inundación en la Línea A y objeto en vías.

## 1.1 Experiencia de juego

**Lluvia.**

1. Las pantallas dicen «Servicio lento por lluvia en Línea A».
2. El cielo se nubla y cae lluvia sobre la superficie: se oye en la bóveda de Agrícola Oriental y
   los coches de la Calz. Zaragoza van más lento con los cristales mojados.
3. El agua sube en la zona baja entre Pantitlán y Agrícola Oriental. El tren pasa despacio
   salpicando y el conductor ve «Velocidad reducida por agua en la vía».
4. Al final: «Servicio restablecido en Línea A».

**Objeto en vías.**

1. Aparece un objeto en la vía adelante y el conductor ve «Objeto en la vía adelante. Frena
   antes de la zona marcada.». Las pantallas dicen «Retraso por objeto en la vía».
2. El tren automático frena y espera. Un trabajador NPC con chaleco llega, lo retira y la señal
   cambia a verde.
3. El conductor que para a tiempo gana puntos. El que no, activa la emergencia automática y
   pierde puntos.

## 2. Alcance

**Dentro:** los dos eventos, su efecto en el servicio y las misiones, su activación aleatoria y
manual, y los anuncios en texto.

**Fuera:**

- Audio (Fase 16): la lluvia lleva un gancho de sonido provisional.
- Eventos de otras líneas, como el hundimiento de L9 y B o la inundación de L8 (anotados en
  vista-ciudad §5).

## 3. Requisitos

1. **`Eventos.luau`** (puro). Máquina de estados por evento:
   `inactivo → anunciado → activo → terminando → inactivo`.
   - Probabilidades por minuto de juego y por línea (H-32).
   - Un evento a la vez por línea en la rebanada.
2. **Lluvia, lógica.**
   - Velocidad máxima del segmento afectado × `FactorVelocidadInundacion` (aplicado en
     `GrafoVia`).
   - Duración `DuracionEventoLluviaSegundos`.
   - Las misiones activas conservan su hora límite. Las nuevas aplican
     `MultiplicadorRecompensaEvento`.
3. **Lluvia, visual** (cliente):
   - partículas solo en el exterior, con un volumen que sigue a la cámara y se apaga bajo techo;
   - cielo y atmósfera de tormenta;
   - plano de agua con material de agua que sube por curva en el segmento bajo (definido en
     `Config` por distancia);
   - salpicadura al paso del tren;
   - piso mojado (cambio de material o reflectancia) en los andenes híbridos;
   - tráfico más lento (vista-ciudad §4.1).
4. **Objeto en vías.**
   - Aparece en un punto del tramo a más de una distancia de frenado del tren más cercano.
   - Zona marcada de `LongitudZonaObjetoStuds`.
   - El piloto automático frena antes.
   - Personal NPC: modelo de trabajador que camina desde la estación más cercana por el andén y
     la vía, retira el objeto en `TiempoRetiroObjetoSegundos` y regresa.
   - Señal en verde al terminar.
4b. **Lluvia y PCC.** Con lluvia en tramo descubierto, el `ReguladorPCC` (Fase 09) declara
    **marcha de seguridad**: en SACEM, MAV o CMR con 35 km/h en recta y 15 km/h en curva. La
    adherencia mojada de la ficha del tren entra en vigor. El evento se registra en el
    `RegistroConduccion` para la Fase 09B.
5. **Respuesta del conductor** (gancho de la Fase 09):
   - Para antes de la zona sin frenazo: `PuntosRespuestaEvento`.
   - Entra a la zona: emergencia automática y penalización.
   - La emergencia justificada no cuenta como frenazo (H-31).
6. **Menú de pruebas:** «Activar lluvia» y «Activar objeto en vías».
7. **Pruebas N1:**
   - transiciones;
   - factor de velocidad aplicado solo en el segmento;
   - recompensa durante el evento;
   - puntos y penalización del conductor;
   - el objeto nunca aparece dentro de la distancia de frenado.

## 4. Contratos

- `EstadoServicio.EventoActivo` (atributo): `{tipo, linea, fase}` serializado.
- `EventoJuego{tipo="evento", ...}` para anuncios.

## 5. Datos y Config

Ajusta las variables de la sección 6.5. Nuevas:

| Variable | Propuesta |
|---|---|
| `LongitudZonaObjetoStuds` | 40 |
| `SegmentoInundableLA` | Intervalo sobre la traza; provisional desde la cota más baja del perfil |
| `NivelAguaMaxStuds` | 1.2 |

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.7 | N1 | Salida |
| 2 | Lluvia: anuncio de inicio y fin, agua visible, velocidad reducida solo en el segmento | N6 | Video desde el tren y desde el andén |
| 3 | Objeto: el tren automático para y espera el retiro; el conductor gana o pierde puntos según su respuesta | N6 | Video |
| 4 | Lluvia sin caída de cuadros por segundo mayor al 15 % en el emulador de gama baja | N6 | Tabla |
| 5 | Capturas N4 del agua en su nivel máximo | N4 | PNG |

## 7. Verificación en Studio

1. Activar lluvia desde el menú. Viajar como pasajero y luego como conductor.
2. Activar objeto con tren automático y luego con conductor (frenar a tiempo y no frenar).
3. Cuadros por segundo con lluvia en el emulador de gama baja.

## 8. Guía de celular

¿Se entiende qué pasa en cada evento solo por las pantallas y el HUD?

## 9. Decisiones del dueño

Frecuencia de eventos. Recomendación: lluvia en 1 de cada 3 sesiones de 20 minutos.

## 10. Informe de cierre

Costo de la lluvia en celular y ajustes.
