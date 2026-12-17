# Fase R08 — Eventos por línea

**Rama:** `fase/R08-eventos-linea` · **Depende de:** R01 · **Bloque:** juego

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Llevar los eventos a la red: lluvia por zona, inundación de la Línea 8, hundimientos de la 9 y la B, y objeto en vías en cualquier línea.

## 1.1 Experiencia de juego

En temporada de lluvias el servicio se vuelve lento en las líneas expuestas; en la 9 y la B hay tramos de marcha lenta por hundimiento; el jugador oye los avisos y los ve en las pantallas.

## 2. Alcance

**Dentro:** `Eventos.luau` por línea con segmentos inundables y de hundimiento desde datos; anuncios por línea en `Textos`; efectos en el motor (zonas de velocidad) y en el PCC.

**Fuera:** eventos nuevos de seguridad (incendios, evacuaciones) sin revisión de tono.

## 3. Requisitos

1. Segmentos de riesgo en datos (`datos/eventos/*.json`) con fuente.
2. Un evento por línea a la vez; frecuencia por minuto de juego (`Config`).
3. Hundimiento: restricción permanente de velocidad en el tramo (no aleatoria).
4. Textos de aviso por línea con plantilla (`Textos.anden.lluvia` generalizado).

## 4. Contratos

`Eventos.activar(tipo, linea)` sin cambios; nuevos tipos registrados.

## 5. Datos y Config

`datos/eventos/`; `Config` de frecuencias.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Cada evento probado en su línea | N1 | Pruebas como Fase 10 |
| 2 | Textos de aviso desde Textos | N1 | Prueba de textos |

## 7. Verificación en Studio

Activar cada evento desde el menú de pruebas.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

Tono de los eventos (recomendación: informativo, sin dramatizar accidentes reales).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
