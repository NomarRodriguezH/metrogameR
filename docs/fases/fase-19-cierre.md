# Fase 19 — Cierre de la rebanada

**Rama:** `fase/19-cierre` · **Depende de:** 00 a 18 · **Bloque:** cierre

## 1. Objetivo

Responder con evidencia las siete preguntas de la sección 1 de los requerimientos y entregar las
decisiones de la sección 16, para planear la red completa.

## 1.1 Experiencia de juego

La rebanada completa, jugable de principio a fin:

- pasajero con misión y transbordo;
- conductor con turno;
- eventos;
- NPC;
- ciudad viva;
- tres estaciones arquetipo;
- corredor de periferia.

Corre en celular.

## 2. Alcance

**Dentro:**

- Reporte final.
- Checklist de la sección 15.
- Revisión de deuda.
- Plan para la red completa.
- Plano de la red con el estado de construcción.

## 3. Requisitos

1. **Reporte de la sección 16**, con evidencia enlazada:
   1. escala elegida;
   2. `Config` final con justificación;
   3. provisionales visuales;
   4. fuentes de ciudad por zona;
   5. referencias confirmadas y no confirmadas;
   6. presupuestos alcanzados;
   7. huecos de datos;
   8. riesgos para las 12 líneas.
2. **Checklist de la sección 15**, cada punto con su evidencia: captura, video, medición o
   prueba.
3. **Costo por kilómetro y por estación**, medido:
   - ciudad por kilómetro, en las bandas 0 y 1;
   - horizonte global, una sola vez;
   - estación por familia;
   - tiempo de generación.

   Con eso, la estimación para los 226 km y las 195 estaciones.
4. **Qué escala directo a las 12 líneas y qué requiere trabajo nuevo:**
   - familias faltantes;
   - ADN de 189 estaciones;
   - terminales;
   - correspondencias grandes;
   - eventos por línea (hundimiento en L9 y B, inundación en L8).
5. **Plano de la red** (`tools/evidencia/mapa_red.py`) con el avance:
   - estaciones generadas;
   - ADN;
   - tramos con ciudad.
6. **Propuesta de plan de fases para la red completa**, para aprobación.
7. **Estado del modo capacitación:**
   - qué tan cerca está de un uso real;
   - qué datos oficiales faltan (cabinas del NM-22 y del FE-07, manual, fraseología);
   - recomendación sobre la colaboración con el INCADE.

## 4. Contratos

No aplica.

## 5. Datos y Config

`Config` congelado como v1 de la rebanada.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Las 7 preguntas con respuesta y evidencia | — | Reporte |
| 2 | Checklist de la sección 15 completo, o con excepciones justificadas | — | Reporte |
| 3 | Estimación de costo de la red completa | — | Tabla |
| 4 | Plan de la red completa propuesto | — | Documento |

## 7. Verificación en Studio

Una partida completa con 2 clientes que recorra todo el checklist de juego de la sección 15.2.

## 8. Guía de celular

Juega 15 minutos libres y cuéntanos si te dan ganas de seguir: es la pregunta de retención de la
P5.

## 9. Decisiones del dueño

Aprobación final de la rebanada y del plan de la red completa.

## 10. Informe de cierre

El propio reporte de la sección 16.
