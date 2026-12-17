# Fase R07 — Trenes y sistemas de control por línea

**Rama:** `fase/R07-trenes-control` · **Depende de:** R01 · **Bloque:** juego (conducción)

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Que cada línea corra con su modelo de tren y su sistema de control, y que el conductor pueda manejar en más líneas que la A.

## 1.1 Experiencia de juego

En la 1 circulan NM-16/NM-22 con CBTC, en la 12 FE-10, en las de PA 135 trenes neumáticos con velocímetro y señales laterales; el jugador puede tomar turno en ellas.

## 2. Alcance

**Dentro:** fichas de trenes faltantes (NM-16, NM-22, MP-68, NE-92, FE-10, variantes NM-79/83); lógica de PA 135 (códigos de velocidad, señales laterales, modos) y de CBTC (bloque móvil, DMI); cabinas por familia de tren; asignación de modelo por línea en el servicio automático; el paquete de trenes manda el modelo al cliente (sonido por modelo).

**Fuera:** capacitación en otras líneas (puede seguir solo en A).

## 3. Requisitos

1. Fichas en `datos/trenes/` con fuente y confianza por valor (como FM-86).
2. `PA135.luau` y `CBTC.luau` puros, probados como `SACEM.luau`; datos de `datos/control/`.
3. `HUDConductor` ya elige panel por sistema (`HUDConductor.sistema`): conectar la lógica real.
4. `ModeloCabina` por familia de tren.
5. Turnos en cualquier línea con `SesionConductor` generalizado (hoy solo A).

## 4. Contratos

`SesionConductor` acepta línea y modelo; `PaqueteTrenes` lleva el modelo.

## 5. Datos y Config

`datos/trenes/*.json`, `datos/control/*.json`, `DatosTrenes`; `Config` de dinámica por ficha.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Dinámica de cada ficha dentro de ±5 % de su curva | N1 | Pruebas como Fase 09 |
| 2 | PA 135 y CBTC con sus faltas y modos | N1 | Pruebas |
| 3 | Turno completo en una línea de cada sistema | N1 | Bot conductor |

## 7. Verificación en Studio

Un turno en la 1 (CBTC) y uno en la 9 (PA 135).

## 8. Guía de celular

Maneja una estación en cada sistema y di si se entiende el tablero.

## 9. Decisiones del dueño

Qué tan fiel debe ser CBTC sin datos oficiales (recomendación: DMI genérica rotulada como aproximación hasta tener manuales).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
