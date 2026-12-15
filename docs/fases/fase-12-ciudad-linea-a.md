# Fase 12 — Ciudad integrada en Línea A y Pantitlán L9

**Rama:** `fase/12-ciudad-la` · **Depende de:** 11 y 06 · **Bloque:** ciudad

## 1. Objetivo

Que la ciudad que se ve desde el tren y los andenes del tramo jugable se reconozca y se vea viva,
dentro del presupuesto de celular.

## 1.1 Experiencia de juego

**Desde el tren, saliendo del túnel de Pantitlán:**

- La luz cambia y aparece la Calz. Zaragoza con su tráfico: autos, taxis rosa y blanco,
  microbuses verdes y camiones, en ambos sentidos y con embotellamiento en hora pico.
- Pasan colonias bajas con tinacos y antenas, el Deportivo Leandro Valle y los paraderos del
  CETRAM.
- En Canal de San Juan, el puente del Periférico cruza por encima con coches arriba.

**Desde el andén elevado de L9:** se ve el CETRAM, la arboleda de la Ciudad Deportiva y, a lo
lejos, el domo de cobre del Palacio de los Deportes y el horizonte de la ciudad hasta las sierras.

**De noche:** ventanas encendidas, faros en la avenida y el mar de luces del horizonte.

## 2. Alcance

**Dentro:**

- Bandas 0 a 3 (vista-ciudad §6) en el corredor de la Línea A y de L9.
- Horizonte global (el de la Fase 11).
- Tráfico.
- Peatones lejanos.
- Luz por franja.
- Referencias de la sección 9.3 de los requerimientos.

**Fuera:** Jamaica (13) y corredor B (15).

## 3. Requisitos

1. **Integración de mallas** desde `manifiesto.json`:
   - un bloque por tramo o estación, con nombre por id;
   - sin colisión (`CanCollide`, `CanQuery` y `CanTouch` en false);
   - `CastShadow` en false.
2. **Streaming del horizonte** (vista-ciudad §6.3).
   - Bandas 0 y 1 por streaming normal.
   - Horizonte con `LevelOfDetail` SLIM si está disponible en producción. Si no, `Persistent` o
     `StreamingMesh`, según la medición. Se busca el estado vigente y se anota.
   - Cielo de respaldo por zona y franja.
2b. **Relieve** (vista-ciudad §6.5, H-47): integrar los mosaicos de relieve de la Fase 11 bajo la
    ciudad. Capturas desde Canal de San Juan al oriente (Cerro del Marqués) y al sur (Cerro de la
    Estrella) y desde Pantitlán L9 (Peñón de los Baños). Decisión visual del dueño sobre la
    altura de los cerros cercanos.
3. **Tráfico** (`Cliente/Trafico.luau`):
   - reserva de `CantidadTraficoVisible` vehículos;
   - spawn y reciclaje dentro de `RadioTraficoStuds`;
   - seguimiento de splines de `carriles.json`;
   - modelo de seguimiento simple (velocidad deseada, distancia mínima y frenado);
   - ciclos de semáforo en cruces;
   - densidad por franja;
   - más lento con lluvia;
   - faros emisivos de noche.

   Actualización en lote de CFrame (`BulkMoveTo`) a la frecuencia de cuadro para los cercanos y
   menor para los lejanos.
4. **Personas en la calle** (`Cliente/Personas.luau`, vista-ciudad §4.2):
   - solo en el cliente, en una reserva de `CantidadPersonasVisibles`;
   - rutas peatonales y cruces sincronizados con el ciclo de semáforo del tráfico;
   - filas en paraderos y el CETRAM;
   - densidad por franja;
   - más rápido y con paraguas en la lluvia;
   - impostores a distancia.
5. **Referencias de la sección 9.3** con la lista de verificación confirmada en datos (Fase 01)
   y estado C o no confirmada en el informe:
   - puente del Periférico con tráfico arriba;
   - CETRAM;
   - Deportivo;
   - Palacio de los Deportes desde L9.
6. **Luz y bruma** por franja (Fase 05): ventanas emisivas por bloque de noche y aire limpio tras
   la lluvia.
7. **Presupuestos por bloque** verificados al generar y al importar. Se identifica el bloque más
   denso.

## 4. Contratos

`Trafico` no usa red ni servidor. Recibe la franja y el evento de los atributos de
`EstadoServicio`.

## 5. Datos y Config

Ajusta `CantidadTraficoVisible`, `RadioTraficoStuds`, `CantidadArbolesPorBloque` y
`DensidadDetalleCercano`. Nuevas:

| Variable | Propuesta |
|---|---|
| `VelocidadesPorTipoVia` | tabla |
| `CicloSemaforoSegundos` | 30 |
| `CantidadPersonasVisibles` | 120 |
| `DistanciaImpostorPersonasStuds` | 150 |

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Capturas desde el tren en Agrícola Oriental y Canal de San Juan, y desde el andén de L9, comparadas con foto de referencia | N4, N6 | PNG lado a lado |
| 2 | Tráfico en ambos sentidos sin cruces imposibles; hora pico más densa que valle | N6 | Video |
| 2b | Personas en banquetas, cruces y paraderos, sincronizadas con los semáforos; cero tráfico de red por ellas | N1, N6 | Prueba más video |
| 3 | Horizonte visible desde L9 en calidad gráfica baja (al menos el cielo de respaldo) | N6 | Captura con calidad 1 |
| 4 | Referencias de la sección 9.3 con su estado y fuente | — | Informe |
| 5 | Cuadros por segundo en el emulador de gama baja recorriendo el tramo, con tráfico | N6 | Tabla |
| 6 | Presupuestos por bloque | N3 | Reporte |

## 7. Verificación en Studio

1. Viaje como pasajero de Pantitlán a Canal de San Juan a las 08:00, 13:00 y 21:00, grabado.
2. Andén L9 mirando al poniente: capturas con calidad gráfica 1, 5 y 10.
3. MicroProfiler con tráfico al máximo: tiempo de `Trafico` por cuadro.

## 8. Guía de celular

En tu celular, viaja por el tramo de día y de noche. ¿Se reconoce la zona? ¿Se ve viva? ¿Se traba?

## 9. Decisiones del dueño

¿Se reconoce la zona? Ajustes de densidad de tráfico.

## 10. Informe de cierre

Referencias confirmadas y no confirmadas, costo de la ciudad por kilómetro y bloque más denso.
