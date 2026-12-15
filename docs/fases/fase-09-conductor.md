# Fase 09 — Conductor: cabina, SACEM y PCC (P5, P6)

**Rama:** `fase/09-conductor` · **Depende de:** 04, 05 y 08 · **Bloque:** juego

> Reescrita el 2026-12-15 tras la decisión del dueño: la conducción es pilar del juego con doble
> propósito (`docs/conduccion-y-capacitacion.md`). Esta fase construye **la conducción real del
> FM-86 en la Línea A con SACEM** en **modo juego**. El modo capacitación se construye en la
> Fase 09B sobre este mismo motor.

## 1. Objetivo

Que conducir el Metro sea la experiencia central y se sienta como el tren real:

- cabina del FM-86;
- manipulador de 13 posiciones con arillo de hombre muerto;
- SACEM con VISUCAB;
- modos y regulador del PCC;
- puertas con su secuencia real;
- relevo sin romper el servicio.

Cierra las preguntas P5 y P6.

## 1.1 Experiencia de juego

1. El jugador elige «Soy conductor» y toma el tren 09 en Pantitlán. Aparece en la cabina del
   FM-86, con el pupitre analógico, el VISUCAB sobre el velocímetro y la catenaria al frente.
2. **Radio con el PCC:** «Tren 09, autorizado en CMC hasta Canal de San Juan». En la llave C pone
   CMC.
3. Empuña la palanca: en celular la toca con el pulgar, que es el arillo de hombre muerto; en PC
   mantiene Espacio.
4. Sube a T1, T2 y T3; el chopper zumba al arrancar. El VISUCAB muestra la velocidad objetivo en
   marco verde.
5. Sale del túnel a la luz de Zaragoza.
6. Si se pasa del objetivo, el marco se pone naranja con un pitido. Si sigue, FU, triángulo rojo
   y sonido continuo.
7. Si suelta la palanca más de 3 s, suena la alarma y el tren frena de urgencia.
8. Al llegar a Agrícola Oriental baja a F3, F2 y F1 y para en el punto normal de paro:
   - elige el lado del andén (izquierda en estación isla);
   - prepara la apertura (solo por debajo de 24 km/h);
   - las puertas abren a 6 km/h o menos.
9. Espera el abordaje, da el anuncio de partida (V), cierra (FD) y sale.
10. En Canal de San Juan termina el turno: el tren pasa al automático y el jugador recibe su
    calificación.
11. Si llueve, el PCC declara marcha de seguridad y el jugador debe pasar a MAV y no rebasar
    35 km/h (15 km/h en curva). El tren patina si acelera de más.

## 2. Alcance

**Dentro:**

- Fichas de tren FM-86 completa y FE-07 provisional, y ficha del sistema de control SACEM (las
  tres en datos).
- Dinámica por tren sobre el motor de la Fase 04.
- Cabina del FM-86.
- Mandos por dispositivo.
- VISUCAB.
- Modos PA, CMC y MAV con sus sanciones.
- Regulador del PCC simulado: autorizaciones, DBO y marcha de seguridad.
- Puertas reales.
- Calificación del modo juego.
- Turnos.
- Relevo y desconexión.
- Asistencias.

**Fuera:**

- Evaluación por procedimiento, escenarios, instructor y repetición (Fase 09B).
- Eventos de lluvia y objeto (Fase 10); esta fase deja sus ganchos.
- Neumático clásico conducible: queda en datos, conducible después de la rebanada.

## 3. Requisitos

**Datos de tren y de control**

1. **`datos/trenes/fm-86.json` y `datos/trenes/fe-07.json`**, con esquema
   `datos/trenes/esquema.json`. Cada valor lleva `valor`, `unidad`, `fuente` y `confianza`. Las
   fichas incluyen:
   - formación y masas por carro;
   - curva de esfuerzo de tracción por grado T1–T5;
   - deceleración por grado F1–F6 y FU;
   - umbrales de conjugación eléctrico/neumático;
   - límite de jerk;
   - adherencia seca y mojada;
   - Vmáx;
   - lógica de puertas (OA < 24 km/h, apertura ≤ 6 km/h);
   - tipo de manipulador;
   - instrumentos;
   - sonidos.

   Los FE-07 con datos M o NC llevan la bandera `provisional`.
2. **`datos/control/sacem.json`:**
   - modos (PA, CMC, MAV), con límites y protecciones;
   - indicaciones del VISUCAB (marcos verde, naranja y amarillo, «0», triángulo rojo, 6 alarmas);
   - sanciones: FU irreversible por sobrevelocidad y pitido de 1 s;
   - comportamiento del botón VG;
   - balizas SILEC de 15/35 km/h.

   El tramo de la rebanada declara su sistema de control en `Segmentos` (Fase 01).

**Dinámica**

3. **`DinamicaTren.luau`** (puro, determinista; amplía la cinemática de la Fase 04):
   - posición del manipulador → señal P → esfuerzo por curva del tren;
   - límite por adherencia, que baja con lluvia en tramos descubiertos, con patinaje y
     deslizamiento;
   - masa con carga (ocupación de la Fase 08);
   - resistencia, pendiente y curva;
   - jerk;
   - conjugación de frenos.
   - El piloto automático (PA) usa el mismo modelo.

**Cabina y mandos**

4. **Cabina del FM-86** (modelo *low poly* legible en celular):
   - manipulador animado con 13 posiciones;
   - velocímetro de aguja, manómetros MF/ME y voltímetro;
   - VISUCAB como `SurfaceGui` con matriz LED;
   - llave C;
   - botones T1/T2, OA, V, FD y VG;
   - lámparas LOP y cofre de fallas;
   - conmutador de pantógrafo;
   - bocina;
   - radio.

   Vista desde el puesto del conductor con el parabrisas al frente.
5. **Mandos por dispositivo**, según la tabla de `conduccion-y-capacitacion.md` §4.3:
   - **PC:** pasos con W/S y topes; arillo manteniendo Espacio.
   - **Celular:** palanca vertical con muescas y háptica; arillo = dedo sobre la palanca.
   - **Gamepad:** gatillos o stick con pasos y botón de hombro como arillo.
   - Se detecta el dispositivo, y la ayuda «Cómo jugar» lo refleja.
6. **Arillo de hombre muerto.**
   - Al soltar: alarma y, a los `TiempoHombreMuertoSegundos` (3, A), FU.
   - En el modo juego se puede desactivar en Asistencias, con tope de calificación
     `TopeCalificacionSinArillo`.

**Modos, PCC y puertas**

7. **Modos y PCC simulado** (`ReguladorPCC.luau`, puro más servicio):
   - el PCC asigna el turno y autoriza CMC al inicio del modo juego;
   - cualquier cambio de la llave C sin autorización se registra como falta y, en SACEM, provoca
     FU;
   - DBO: «No salida» en el VISUCAB;
   - declara marcha de seguridad (gancho para la Fase 10);
   - mensajes de radio predefinidos con textos en `Textos`, rotulados como fraseología del
     juego.
8. **Puertas reales.**
   - Secuencia: lado (T1/T2) → OA (solo por debajo de 24 km/h, lámpara LOP) → apertura
     automática a 6 km/h o menos → abordaje → V (anuncio y aviso sonoro) → FD (cierre).
   - Lado incorrecto: el servidor lo valida contra el lado del andén (H-18). Las puertas de ese
     lado no abren, se registra la falta y el HUD avisa.
   - No hay tracción con una puerta abierta.
   - **Asistencia de puertas** (modo juego): una sola acción hace la secuencia correcta.
9. **Pantógrafo.** Arriba al tomar el turno; sin pantógrafo no hay tracción. Bajarlo en marcha es
   una falta.

**Calificación, turnos y relevo**

10. **Calificación del modo juego.** Sección 6.4 de los requerimientos más:
    - respeto a la velocidad objetivo del VISUCAB;
    - uso correcto de modos;
    - FU por causa del conductor;
    - secuencia de puertas;
    - jerk.

    Resumen por componente con textos de `Textos`.
11. **Turnos, relevo y desconexión.**
    - Como la versión anterior (sección 10.8 de los requerimientos).
    - El relevo a PA mantiene posición y velocidad en el mismo paso de simulación.
    - El tren con conductor desconectado pasa a PA con autorización automática del PCC.
12. **FE-07 conducible** como segunda flota, con manipulador del FM-86 rotulado PROVISIONAL
    mientras no haya referencia de su cabina.

**Pruebas**

13. **Pruebas N1:**
    - señal P y esfuerzo por grado, contra la ficha;
    - frenado F1–F6 y FU dentro de ±5 % de la ficha;
    - el arillo produce FU a 3 s;
    - sobrevelocidad en CMC produce pitido y luego FU irreversible;
    - cambio de modo sin autorización;
    - secuencia de puertas, incluidos OA por encima de 24 km/h y lado incorrecto;
    - patinaje con lluvia al acelerar de más;
    - el relevo no rompe la continuidad;
    - intenciones de un no conductor rechazadas.

## 4. Contratos

- `Intencion{tipo = "manipulador", posicion}` (−7..+5: FU..T5),
  `{tipo = "arillo", activo}`, `{tipo = "llaveC", modo}`, `{tipo = "puertas", accion, lado?}`,
  `{tipo = "vg"}`, `{tipo = "pantografo", arriba}`, `{tipo = "radio", mensaje}`,
  `{tipo = "bocina"}`.
- `ReguladorPCC:autorizar(tren, modo, hasta)`, `:dbo(tren, activo)` y
  `:marchaSeguridad(linea, tramo, activa)`.
- `RegistroConduccion:evento(t, tipo, datos)`: el registro que usará la Fase 09B. Se graba
  desde esta fase.

## 5. Datos y Config

| Variable | Propuesta |
|---|---|
| `TiempoHombreMuertoSegundos` | 3 (dato A) |
| `TopeCalificacionSinArillo` | 0.8 |
| `ToleranciaParadaJuegoM` | 2.0 |
| `UmbralPatinajeFactor` | Tabla |
| `AsistenciasPorDefecto` | Puertas asistidas: sí; arillo: sí; guía de parada: sí |

Los valores físicos viven en las fichas de tren, no en `Config`.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.13 | N1 | Salida |
| 2 | Escena N3 de la cabina; captura N4 del pupitre y del VISUCAB en sus estados | N3, N4 | PNG |
| 3 | Turno completo de ida y de regreso en CMC con el FM-86, de PC y celular (emulador) | N6 | Video |
| 4 | Soltar el arillo produce FU a los 3 s con alarma | N6 | Video |
| 5 | Sobrevelocidad: marco naranja, pitido y luego FU con triángulo rojo | N6 | Video |
| 6 | Puertas con la secuencia real; lado incorrecto bloqueado y registrado | N6 | Video |
| 7 | Un pasajero jugador viaja en el tren del conductor jugador; desconexión sin salto | N6 | Video de 2 clientes |
| 8 | El FE-07 se conduce con su dinámica distinta, perceptible en arranque y frenado | N1, N6 | Gráfica velocidad–tiempo de ambos más video |
| 9 | Mandos de gamepad funcionales | N6 | Captura o video |

## 7. Verificación en Studio

1. Turno de ida en PC (FM-86, CMC) y de regreso con el FE-07.
2. Emulador de teléfono: turno completo con la palanca táctil; probar soltar el dedo (arillo).
3. Si hay un control conectado al equipo de Windows, un turno con gamepad.
4. Clients and Servers (2): conductor más pasajero; cerrar el cliente conductor en movimiento.
5. Capturas de la cabina con luz de día, de noche y en el túnel.

## 8. Guía de celular

Conduce un turno. ¿La palanca con muescas se siente bien? ¿Mantener el dedo como hombre muerto
es cómodo o cansa? ¿Lograste parar en el punto? ¿Se siente como conducir un tren de verdad?

## 9. Decisiones del dueño

- Sensación de conducción con el FM-86: palancas de ajuste en la ficha (curva de tracción) y en
  las asistencias.
- ¿El arillo activo por defecto en el modo juego? Recomendación: sí, con asistencia para
  desactivarlo.

## 10. Informe de cierre

Gráficas de velocidad–tiempo de FM-86 y FE-07 contra su ficha, y lista de datos provisionales.
