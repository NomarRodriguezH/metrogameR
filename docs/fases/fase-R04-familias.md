# Fase R04 — Familias de estación faltantes

**Rama:** `fase/R04-familias` · **Depende de:** R01, R02 y R03 parcial · **Bloque:** estaciones

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Cubrir con familias constructivas todos los tipos de estación de la red, para generar las ~180 estaciones comunes sin modelado único (la rebanada tiene 7 familias para A, 9, 4, 7 y B).

## 1.1 Experiencia de juego

Cualquier estación común de las 12 líneas aparece con su familia, sus colores y rasgos del ADN, y se reconoce como de su línea.

## 2. Alcance

**Dentro:** familias: cajón subterráneo de L1–L3 (andenes laterales y central), subterránea profunda de L12, superficie de L2/L8/A, elevadas de L12 y B completas, terminales (por plantilla de R01); reutilizar `Familias/Modulos.luau`; presupuesto por estación (≤ 2 000 instancias por bloque).

**Fuera:** correspondencias grandes (R05), arte final.

## 3. Requisitos

1. Una familia por tipo de construcción y época (ver `docs/adn-rebanada.md` y la base de tipos: 115 subterráneas, 55 de superficie, 25 elevadas).
2. Cada familia recibe el ADN y el contexto (traza, nivel, andén) igual que las de la rebanada.
3. Generar todas las estaciones de una línea en Lune y medir instancias y triángulos con `tools/rendimiento/presupuestos.luau`.
4. Capturas N4 por familia con `tools/escena/camaras*.luau`.
5. Los provisionales de cada estación se registran como en la Fase 06.

## 4. Contratos

Contrato de familia igual que la rebanada: `Familia.construir(ctx, adn)`.

## 5. Datos y Config

`datos/adn/juego/*.json` por estación; `Config` solo si hay medidas nuevas de familia.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Todas las familias generan sin errores en Lune | N3 | Pruebas de escena |
| 2 | Una línea completa generada dentro de presupuesto | N3 | `evidencia/fase-R04/presupuestos.md` |
| 3 | Capturas por familia | N4 | `evidencia/fase-R04/` |

## 7. Verificación en Studio

Recorrer una línea completa generada y comparar 5 estaciones con fotos.

## 8. Guía de celular

Recorre 3 estaciones de otra línea y di si se reconocen.

## 9. Decisiones del dueño

Estilo de las familias con capturas (recomendación: mantener el gris con acentos de línea de la rebanada hasta la fase de arte).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
