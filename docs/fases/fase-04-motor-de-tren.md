# Fase 04 — Motor de tren (P6)

**Rama:** `fase/04-motor-tren` · **Depende de:** 03 · **Bloque:** juego

## 1. Objetivo

El riesgo técnico mayor: trenes fluidos en celular, con jugadores caminando dentro, servidor con
autoridad y varios jugadores viéndose estables entre sí (H-14). Reemplaza el `TrenSimple` de la
Fase 03.

## 1.1 Experiencia de juego

- El jugador ve llegar el tren de 9 carros sin tirones. Frena alineado con el andén y abre las
  puertas del lado correcto. Al cerrar, suena el aviso y las puertas se cierran de verdad: no se
  puede atravesar una puerta cerrada.
- Dentro, el jugador camina de un extremo al otro del tren en curva, en rampa y frenando, y no
  se resbala ni atraviesa paredes.
- Otro jugador en el mismo coche se ve parado a su lado, no flotando ni temblando.
- Si dos trenes van en la misma vía, el de atrás se detiene en rojo. En la pantalla de pruebas
  se ven las señales.
- El tren que entra al portal regresa por la otra vía. Un pasajero a bordo ve el fundido a negro
  y vuelve con el tren.

## 2. Alcance

**Dentro:**

- Simulación 1D.
- Grafo de vías.
- Cantones y señales.
- Portales de retorno.
- Maniobra en terminal.
- Réplica.
- Dibujo en el cliente.
- Puertas.
- Jugador a bordo.
- Interior básico del coche: piso, asientos como cajas, tubos y puertas.

**Fuera:**

- Servicio con horario (Fase 05).
- Conducción por jugador (Fase 09), aunque los controles del motor quedan listos.
- NPC (Fase 08).

## 3. Requisitos

**Grafo de vías**

1. **`GrafoVia.luau`** (compartido, puro). Aristas con:
   - polilínea de `Traza`;
   - longitud en studs;
   - velocidad máxima por intervalo, por tipo de segmento;
   - conexiones (cruces).

   Nodos de tipo `portal` con `TiempoRecorridoFueraRebanadaSegundos`. La plantilla de terminal
   sale de `Terminales` (H-19). Posición de un tren: `{arista, s, sentido}`.

**Cinemática**

2. **`Cinematica.luau`** (puro, determinista). Paso fijo `1/TasaSimulacionServidorHz`. Graba cada
   paso en un registro reproducible: es la base de la repetición de la Fase 09B.
   - Estado: `{arista, s, v, a, mando, frenoEmergencia, objetivoParada}`.
   - Mando continuo en [−1, 1]: tracción positiva, freno negativo.
   - Límites: `AceleracionTren`, `FrenadoServicio`, `FrenadoEmergencia` y la velocidad máxima
     de la arista, con anticipación de frenado ante una baja de límite.
   - Las cuentas usan studs y segundos.
3. **Piloto automático.**
   - Curva de frenado a la parada objetivo con margen `ToleranciaParadaStuds`/2.
   - Arranque al recibir permiso.
   - Respeta la señal en rojo.

2b. **Preparado para dinámica por tren** (`conduccion-y-capacitacion.md` §2).
    - `Cinematica` recibe sus límites de una **ficha de tren**, no de constantes, y el mando es
      la posición del manipulador (−7..+5) convertida a señal P.
    - Incluye adherencia, jerk y conjugación de frenos.
    - En esta fase basta el FM-86 con su ficha provisional de la Fase 01. La dinámica completa y
      validada contra la ficha se cierra en la Fase 09.

**Cantones y señales**

4. **`Cantones.luau`.** Cantones de `LongitudCantonMetros` comprimidos.
   - Un tren no entra a un cantón ocupado.
   - Las señales se derivan de los cantones y se exponen como estado para el dibujo y el HUD.
   - Los cruces de terminal se bloquean como un cantón.

**Servicio de trenes**

5. **`ServicioTrenes`** (servidor). Lista de trenes, simulación a 10 Hz y emisión de estado.
   - Paquete `buffer` por `EstadoTrenes`, por tren:

     | Campo | Tipo |
     |---|---|
     | `id` | u8 |
     | `arista` | u16 |
     | `s` | f32 |
     | `v` | f32 |
     | `a` | f32 |
     | `bitsPuertas` | u8 (izquierda y derecha, abriendo, cerrando) |
     | `bitsEstado` | u8 |

     Encabezado: `tServidor` en f64.
   - Medición de bytes por segundo por jugador: objetivo ≤ 2 KB/s con 6 trenes.

**Dibujo y puertas**

6. **`RenderTrenes`** (cliente).
   - Coches en el cliente, en `Workspace.TrenesLocales`, fuera del streaming del servidor.
   - Cada cuadro: extrapolación desde el último estado, con interpolación hacia el nuevo en
     `SuavizadoCorreccionSegundos`.
   - Posición de cada coche por `Traza.marco(d − k·LongitudCarro)`, con articulación en curvas y
     rampas.
   - Corrección máxima por cuadro limitada para que no haya saltos.
7. **Puertas.**
   - El estado lo decide el servidor.
   - El lado sale de `Traza.estacion(id).lado_anden` (H-18).
   - Paneles animados en el cliente.
   - La colisión de la puerta cerrada está en el modelo local, y el servidor valida el paso:
     **cruzar una puerta cerrada no cuenta como abordaje ni como bajada**.

**Jugador a bordo**

8. **`ABordo`** (cliente):
   - Cuando el `HumanoidRootPart` del jugador queda sobre un piso de coche, el cliente guarda
     `{tren, coche, offsetLocal}`. En cada cuadro aplica al personaje la diferencia de CFrame del
     coche (plataforma móvil) antes de la física del personaje.
   - Publica `{tren, coche, offsetLocal}` por `ABordo` a 10 Hz.
9. **`ABordoServidor`:**
   - **Abordaje válido:** el jugador estaba en zona de puerta con esa puerta abierta, y su
     distancia 1D está dentro del coche.
   - **Si no es válido:** devuelve al jugador al andén (con aviso a los registros) y descarta.
   - **Bajada:** sin coche durante 0.5 s con puertas abiertas en estación.
10. **Otros jugadores a bordo.** Cada cliente dibuja a los demás jugadores a bordo relativos a su
    propio coche local, usando el `offsetLocal` replicado (atributo del personaje o canal del
    servidor) e ignorando su posición mundial replicada mientras están a bordo.

**Portales y terminal**

11. **Portales.** Al llegar al portal, el tren sale de la escena y vuelve por la arista contraria
    tras el tiempo configurado.
    - Los jugadores a bordo reciben `EventoJuego{tipo="portal"}`: fundido y texto (H-16).
    - Sus personajes se transportan con el tren conservando su `offsetLocal`.
12. **Maniobra en terminal** (Pantitlán A con cruce delantero, H-19): llegada alternada por vía y
    salida en sentido contrario tras `TiempoManiobraTerminalSegundos`.

**Pruebas de lógica**

13. **Pruebas N1:**
    - determinismo: la misma secuencia de mandos da el mismo estado bit a bit;
    - parada automática dentro de tolerancia en las 4 estaciones;
    - ningún alcance entre trenes en 2 horas simuladas con 6 trenes;
    - portal y retorno;
    - maniobra;
    - validación de abordaje (válido, puerta cerrada, distancia fuera, teletransporte);
    - **clientes virtuales:** 8 clientes con 150 ms de latencia y 5 % de pérdida reconstruyen la
      posición con error menor a 1 stud el 99 % del tiempo.

## 4. Contratos

- `Cinematica.paso(estado, mando, dt, limites): estado`.
- `ServicioTrenes:crear(linea, aristaInicial, s): idTren`.
- `ServicioTrenes:mandar(idTren, mando)` para el piloto automático o el conductor (Fase 09).
- `EventoJuego{tipo, ...}`: `portal`, `puertas`, `llegada`.

## 5. Datos y Config

Nuevas:

| Variable | Propuesta |
|---|---|
| `SuavizadoCorreccionSegundos` | 0.25 |
| `TiempoValidacionBajadaSegundos` | 0.5 |
| `BytesMaxPorJugadorSegundo` | 2048 |

Ajusta, con nota:

- `ToleranciaParadaStuds`
- `LongitudCantonMetros`
- `TiempoManiobraTerminalSegundos`

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.13 en verde | N1 | Salida |
| 2 | Escena N3: tren generado en las 4 estaciones con puertas del lado correcto | N3, N4 | PNG por estación |
| 3 | Comprobación en el motor real: `Traza` y CFrames de coches con la API real coinciden con Lune ±0.01 | N5 | Registro (si hay clave) |
| 4 | Con 2 a 4 clientes y 150 ms de latencia simulada: caminar en el tren en curva y frenando, sin resbalar ni atravesar | N6 | Video |
| 5 | Dos jugadores en el mismo coche se ven estables entre sí | N6 | Video desde ambos clientes |
| 6 | Atravesar una puerta cerrada no cuenta como abordaje | N1, N6 | Prueba más video |
| 7 | Bytes por segundo por jugador ≤ objetivo | N1, N6 | Medición |
| 8 | Portal con pasajero a bordo | N6 | Video |

## 7. Verificación en Studio

1. Test → Clients and Servers con 2 clientes. En Network → Incoming Replication Lag, poner
   150 ms.
2. Los dos jugadores suben al mismo coche en Pantitlán y caminan de un extremo a otro en la curva
   de salida y en la rampa. Grabar desde ambos clientes.
3. Uno intenta saltar dentro con las puertas cerradas en el andén: no debe contar. Captura del
   registro.
4. Quedarse a bordo hasta el portal: fundido y retorno.
5. MicroProfiler en el cliente durante el viaje: tiempo por cuadro de `RenderTrenes`.

## 8. Guía de celular

Viaja de pie de Pantitlán a Canal de San Juan caminando por el tren. Anota si algo tiembla, si te
resbalas o si la cámara marea.

## 9. Decisiones del dueño

Sensación de ir de pie en el tren. Si marea, la palanca es suavizar la cámara a bordo, no la
física.

## 10. Informe de cierre

Mediciones de error de dibujo, bytes y tiempo por cuadro.
