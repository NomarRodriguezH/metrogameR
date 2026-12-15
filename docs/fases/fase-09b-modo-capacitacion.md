# Fase 09B — Modo capacitación

**Rama:** `fase/09b-capacitacion` · **Depende de:** 09 y 10 · **Bloque:** juego

> Fase nueva del 2026-12-15, por la decisión del dueño de dar al juego un doble propósito como
> capacitador (`docs/conduccion-y-capacitacion.md`).

## 1. Objetivo

Convertir el mismo motor de conducción en un simulador de **capacitación por procedimiento**:

- escenarios;
- regulador del PCC (IA o instructor);
- evaluación tipo registrador DAM;
- informe y repetición.

**Sin sustituir la formación oficial.**

## 1.1 Experiencia de juego

1. En el menú, el jugador entra a «Capacitación». Lee el aviso: «Este simulador no sustituye la
   formación del INCADE ni autoriza a operar trenes del STC».
2. Elige un escenario, por ejemplo **C3 · Lluvia en la Línea A**.
3. Empieza en **PA**, como en el servicio real: su trabajo es cerrar puertas y dar la partida.
4. A mitad del recorrido empieza a llover. El PCC declara marcha de seguridad y ordena pasar a
   MAV. El jugador pide la autorización por radio, cambia la llave C y conduce a 35 km/h, sin
   pasar de 15 km/h en la curva.
5. Al final, el **informe**:
   - línea de tiempo con cada acción;
   - gráfica de su velocidad contra la velocidad objetivo;
   - errores marcados con su código («Sobrepaso y no reducción del punto meta»);
   - repetición desde la cabina y desde fuera.
6. **Instructor:** en un servidor privado, un instructor toma el puesto del PCC desde un panel.
   Ve el tramo, autoriza o niega, pone un objeto en la vía, cambia el clima, provoca una pérdida
   de energía en la rampa de Pantitlán y pausa para explicar.

## 2. Alcance

**Dentro:**

- Selector y aviso.
- Escenarios C1–C10 de la Línea A con el FM-86 (`conduccion-y-capacitacion.md` §8).
- Evaluación por procedimiento.
- Informe.
- Repetición.
- Regulador IA con errores a propósito en el nivel avanzado.
- Panel de instructor.
- Privacidad del registro.

**Fuera:**

- Otras líneas y trenes. Después de la rebanada, cada combinación tren/control/línea nueva añade
  sus escenarios.
- Constancias formales: no las hay.

## 3. Requisitos

**Escenarios y evaluación**

1. **Escenarios como datos.** `datos/escenarios/<id>.json` con:
   - tren, sistema y tramo;
   - modo inicial;
   - clima y hora;
   - guion de eventos (tiempo o posición → acción del PCC, falla, obstáculo, lluvia);
   - procedimiento esperado (pasos con tolerancias);
   - criterios de fin: éxito, fallo grave o tiempo.

   Un editor sencillo de escenarios queda para después de la rebanada; los de la rebanada se
   escriben a mano en JSON.
2. **Reglas del modo capacitación:**
   - sin asistencias;
   - arillo siempre activo;
   - vista de cabina obligatoria;
   - **rebasar una señal al alto, FU por causa del conductor o un cambio de modo sin
     autorización termina el escenario** con su repaso.
3. **Evaluación por procedimiento** (`EvaluacionProcedimiento.luau`, puro).
   - Compara el `RegistroConduccion` (Fase 09) con el procedimiento esperado.
   - Códigos de falta con la plantilla del registrador DAM de SACEM más los del juego, cada uno
     con descripción, peso y paso del procedimiento.
   - Resultado: aprobado o no aprobado, más la puntuación por criterio (§7 del documento de
     conducción).

**Informe, repetición y regulador**

4. **Informe final** (cliente):
   - línea de tiempo;
   - gráfica de velocidad real contra objetivo y contra límites del modo;
   - faltas con su momento;
   - recomendación.
5. **Repetición:** reconstruida desde el registro determinista (Fase 04 y Fase 09). Vista de
   cabina y vista exterior, con controles de reproducción.
6. **Regulador IA:**
   - guion del escenario más reglas;
   - mensajes de radio predefinidos;
   - en el nivel avanzado (C10) emite una orden incorrecta a propósito y evalúa que el jugador la
     rechace con el procedimiento correcto.
7. **Panel de instructor.** Disponible en servidores privados para la lista de instructores de
   `Config`:
   - mapa del tramo con trenes y señales;
   - autorizar o negar;
   - DBO;
   - marcha de seguridad;
   - inyectar falla (pérdida de energía, pantógrafo, puertas, ocupación intempestiva);
   - obstáculo;
   - clima;
   - pausa;
   - mensaje libre del instructor, solo de texto y solo para el aprendiz de su servidor.

**Privacidad y cuidado**

8. **Privacidad (`conduccion-y-capacitacion.md` §10.4).**
   - El registro detallado es **local a la sesión**: se borra al salir, salvo que el aprendiz
     descargue su informe.
   - El guardado persistente solo lleva los agregados anónimos: escenarios completados y mejor
     resultado.
   - Guardar registros nominales queda desactivado hasta una decisión del dueño con revisión
     legal.
9. **Aviso** obligatorio al entrar y en cada informe. Ningún texto dice «certificado» ni
   «certificación».
10. **Accidentes reales.** Escenarios inspirados, sin nombres, números de tren, fechas ni
    víctimas.

**Pruebas**

11. **Pruebas N1:**
    - cada escenario de C1 a C10 se ejecuta de punta a punta con un conductor virtual que sigue
      el procedimiento y **aprueba**;
    - un conductor virtual con cada falta típica **no aprueba**, con el código correcto;
    - la repetición reproduce el estado bit a bit;
    - el registro no se guarda en el almacén persistente.

## 4. Contratos

- `Escenario.cargar(id)`, `Escenario.paso(estado, dt)` y `Evaluacion.evaluar(registro,
  procedimiento)`.
- `Intencion{tipo = "instructor", accion, datos}`, validada contra la lista de instructores y el
  servidor privado.

## 5. Datos y Config

- Datos nuevos: `datos/escenarios/` y `datos/faltas.json` (códigos y pesos).
- Config:

  | Variable | Propuesta |
  |---|---|
  | `InstructoresCapacitacion` | Lista de UserIds |
  | `ToleranciaParadaCapacitacionM` | 1.0 |
  | `PuntuacionMinimaAprobado` | 0.85 |

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.11 | N1 | Salida |
| 2 | Los 10 escenarios jugables de principio a fin | N6 | Video por escenario |
| 3 | Informe y repetición correctos tras un escenario con faltas | N6 | Video |
| 4 | Panel de instructor en un servidor local con 2 clientes (instructor y aprendiz) | N6 | Video desde ambos |
| 5 | Aviso visible; ningún texto de «certificación» | N1 | Prueba sobre `Textos` |
| 6 | Registro no persistente comprobado | N1, N6 | Prueba |

## 7. Verificación en Studio

1. Jugar C1, C3, C7 y C10. Las demás con el conductor virtual acelerado, desde el menú de
   pruebas.
2. Clients and Servers (2): el cliente 1 es instructor y el cliente 2 aprendiz. El instructor
   inyecta una pérdida de energía en la rampa y el aprendiz aplica el estacionamiento en rampa.
3. Capturas del informe y de la repetición.

## 8. Guía de celular

Haz C2 y C3 en tu celular. ¿Se entiende qué te evalúan? ¿El informe te dice qué hiciste mal?

Si alguien con experiencia de conducción (por ejemplo, un contacto del STC) puede probarlo, su
opinión vale doble.

## 9. Decisiones del dueño

- Si se busca una colaboración con el INCADE y cuándo (§10.7 del documento de conducción).
- Si algún día se guardan registros nominales (requiere revisión legal).

## 10. Informe de cierre

Qué tan cerca está de un uso real de capacitación y qué datos oficiales faltarían.
