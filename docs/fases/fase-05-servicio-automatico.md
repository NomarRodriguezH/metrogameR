# Fase 05 — Servicio automático y red viva

**Rama:** `fase/05-servicio` · **Depende de:** 04 · **Bloque:** juego

## 1. Objetivo

Que el mundo funcione solo, con un jugador o con el servidor lleno: trenes con horario, reloj del
día, pantallas y anuncios. Primera mitad de la pregunta P6.

## 1.1 Experiencia de juego

- Al entrar, el jugador ve trenes circulando en ambos sentidos de la Línea A y llegando a
  Pantitlán L9.
- Las pantallas del andén dicen «Próximo tren dirección La Paz: 1 min 20 s» y la cuenta baja en
  tiempo real.
- Al llegar el tren: «Tren llegando. Detrás de la línea amarilla.».
- El cielo cambia con la hora del juego: amanecer, mediodía, tarde y noche. En la superficie se
  ve la luz cambiar y de noche se encienden las luminarias de la estación.
- Un jugador que entra a mitad de servicio ve los trenes donde están, no recién creados.

## 2. Alcance

**Dentro:**

- Horario.
- Intervalos.
- Reloj del día.
- Luz.
- Pantallas de andén con datos.
- Anuncios en texto.
- Estado inicial para jugadores nuevos.

**Fuera:**

- Audio de anuncios (Fase 16).
- Diseño final del HUD (Fase 17).

## 3. Requisitos

**Horario y reloj**

1. **`Horario.luau`** (puro). Genera la tabla de salidas por sentido desde `IntervaloTrenesSegundos`
   y por franja (`FranjasHorarias`). Tiempos de recorrido ideales: simulación del piloto
   automático de la Fase 04 sin tráfico (H-20). Cantidad de trenes: lo mínimo para cumplir el
   intervalo, sin exceder `TrenesMaximosPorLinea`.
2. **`ServicioAutomatico`** (servidor):
   - despacha trenes desde el portal o la terminal según la tabla;
   - mantiene la regularidad: si un tren va retrasado, reduce la parada hasta
     `TiempoPuertasAbiertasMinSegundos`;
   - registra los desvíos.
3. **`Reloj`** (servidor):
   - hora del juego desde `DuracionDiaJuegoSegundos`;
   - atributo `EstadoServicio.Reloj` (minutos del día);
   - franja actual;
   - el servicio cierra de 24:00 a 05:00, con estaciones vacías y trenes en cochera. En la
     rebanada, `CierreNocturnoActivo = false` por defecto: la noche corre sin cierre para no
     bloquear pruebas.

**Luz y pantallas**

4. **Luz** (cliente):
   - `Lighting.ClockTime` desde el reloj;
   - preajustes de atmósfera por franja (nubosidad urbana y bruma);
   - transición suave.
5. **Pantallas de andén:**
   - Una `SurfaceGui` por pantalla, con el próximo tren por dirección calculado en el cliente
     desde el estado replicado (sin tráfico extra).
   - Avisos de evento (Fase 10) y textos de `Textos`.
   - Una pantalla por andén y otra en el vestíbulo.

**Anuncios y nuevos jugadores**

6. **Anuncios en texto** (`EventoJuego{tipo="anuncio"}`):
   - «Siguiente estación: {estacion}»;
   - «Estación {estacion}. Correspondencia con Línea {linea}».

   Se muestran en el letrero interior del tren y quedan listos para la voz de la Fase 16.
7. **Jugador que entra:** recibe en un solo paquete el estado de trenes, reloj, evento activo y
   escala. Se prueba con un cliente que entra a los 10 minutos.

**Pruebas**

8. **Pruebas N1:**
   - 2 horas de juego simuladas: ningún tren atascado más de 60 s fuera de una parada
     programada;
   - intervalo medio dentro de ±10 % del objetivo por franja;
   - horario ideal igual a la simulación ±1 s por tramo.

## 4. Contratos

- `Horario.generar(linea, franjas, perfilRecorrido): {salidas}`.
- `ServicioAutomatico:tomarTren(idTren)` y `:devolverTren(idTren)`. Los usará el conductor en la
  Fase 09.

## 5. Datos y Config

Nuevas:

| Variable | Propuesta |
|---|---|
| `TrenesMaximosPorLinea` | 6 |
| `TiempoPuertasAbiertasMinSegundos` | 12 |
| `CierreNocturnoActivo` | false |
| `PreajustesAtmosfera` | tabla por franja |

Ajusta:

- `IntervaloTrenesSegundos`: 120 en pico y 240 en valle, propuesto.
- `DuracionDiaJuegoSegundos`: 2400, propuesto. Un día de juego dura 40 minutos reales.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.8 | N1 | Salida |
| 2 | 20 minutos de servicio con 1 jugador sin atascos | N6 | Registro más video acelerado |
| 3 | Pantallas con cuenta correcta (±2 s contra la llegada real) | N6 | Video |
| 4 | Jugador que entra a mitad de servicio ve el estado correcto | N6 | Video de 2 clientes |
| 5 | Ciclo de luz completo en un día de juego | N4, N6 | Capturas por franja |

## 7. Verificación en Studio

1. Play solo durante 20 minutos con la hora acelerada desde el menú de pruebas («Acelerar
   reloj ×10»).
2. Grabar una pantalla de andén y la llegada del tren.
3. Clients and Servers: el segundo cliente entra a los 10 minutos.

## 8. Guía de celular

Quédate 3 minutos en el andén de Agrícola Oriental: ¿se siente viva la estación con los trenes y
la luz?

## 9. Decisiones del dueño

Duración del día de juego. Recomendación: 40 minutos.

## 10. Informe de cierre

Intervalos medidos por franja y desvíos.
