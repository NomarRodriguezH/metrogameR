# Fase 18 — Rendimiento y endurecimiento (P7)

**Rama:** `fase/18-rendimiento` · **Depende de:** 12 a 17 · **Bloque:** cierre

## 1. Objetivo

Demostrar que la rebanada corre en celular de gama media y baja y en un servidor con varios
jugadores, dentro de presupuestos medidos. Responde la pregunta P7.

## 1.1 Experiencia de juego

El juego se mueve fluido en un celular de gama baja de pasajero y de conductor, con lluvia y hora
pico. Entrar al juego no tarda demasiado. Con varios jugadores no hay tirones de los trenes.

## 2. Alcance

**Dentro:**

- Medición.
- Presupuestos.
- Optimización dentro de `Config` y de los generadores.
- Pruebas de carga.
- Robustez: desconexiones y reintentos de guardado.

**Fuera:** funciones nuevas.

## 3. Requisitos

1. **Objetivos.** Valores propuestos, a confirmar con la primera medición:

   | Dispositivo | Cuadros por segundo promedio | Mínimo | Memoria del cliente |
   |---|---:|---:|---:|
   | Gama media | 45 | 30 | ≤ 1.2 GB |
   | Gama baja | 30 | 20 | ≤ 800 MB |

   Carga inicial: ≤ 25 s en gama media. Red: ≤ 4 KB/s por jugador entre trenes, NPC y estado.
2. **Reporte automático de presupuestos** por bloque (N3): instancias, triángulos, texturas y
   materiales. Bloque más denso.
3. **Carga lógica (N1):** 30 jugadores virtuales en roles mezclados, lluvia y hora pico, durante
   30 minutos de juego. Se mide el tiempo de paso de la simulación del servidor y los bytes por
   jugador.
4. **Servidor real** (N5, si hay clave): tiempos de generación y de paso con la API real del
   motor.
5. **Studio (N6):**
   - servidor local con el máximo de clientes que soporte el equipo;
   - MicroProfiler en cliente y servidor;
   - memoria por categoría (Developer Console);
   - emulador de gama baja con calidad 1 a 3;
   - horizonte con SLIM, Persistent y solo cielo (vista-ciudad §6.3).
6. **Optimización:**
   - ajustes de `Config`: densidades, radios, reserva de tráfico y tope de NPC;
   - fusión de mallas;
   - reducción de luces con sombra;
   - streaming (`StreamingTargetRadius`, `ModelStreamingMode` por modelo).

   Cada cambio se mide antes y después.
7. **Robustez:**
   - guardado con reintentos y sesión bloqueada;
   - salir a mitad de guardado;
   - cambio rápido de servidor;
   - cierre del servidor (`BindToClose`) que guarda a todos.

## 4. Contratos

Sin cambios.

## 5. Datos y Config

Ajuste final de los presupuestos de la sección 6.6 con sus excepciones justificadas.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Reporte de presupuestos por bloque | N3 | Reporte |
| 2 | Carga lógica de 30 jugadores estable | N1 | Medición |
| 3 | Emulador de gama baja dentro del objetivo en el tramo completo | N6 | Tabla |
| 4 | Celular real de gama media y baja (guía) | N7 | Tabla del dueño |
| 5 | Pruebas de robustez de guardado | N1, N6 | Registro |

## 7. Verificación en Studio

Guion de medición paso a paso, para que la sesión Studio lo repita igual en cada corrida y los
números sean comparables.

## 8. Guía de celular

Un minuto por dispositivo:

1. Abre la consola de desarrollador (F9 en PC; en celular, el menú de ajustes).
2. Recorre Pantitlán → Canal de San Juan como pasajero.
3. Anota los cuadros por segundo y la memoria que muestra.

## 9. Decisiones del dueño

Aceptar los objetivos o cambiarlos tras la primera medición.

## 10. Informe de cierre

Tabla de rendimiento final, lo que no se alcanzó y su causa medida.
