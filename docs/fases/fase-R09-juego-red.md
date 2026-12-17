# Fase R09 — Juego en la red completa

**Rama:** `fase/R09-juego-red` · **Depende de:** R01, R05 · **Bloque:** juego

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Que el loop de pasajero y conductor funcione en toda la red y tenga progresión para volver a jugar (pregunta P5).

## 1.1 Experiencia de juego

El jugador acepta misiones entre cualquier par de estaciones, colecciona estaciones selladas de las 12 líneas, sube de nivel y elige turnos en varias líneas.

## 2. Alcance

**Dentro:** misiones en la red con `Rutas`; recompensas por distancia y transbordos; colección de estaciones (ya en el guardado v1); progresión y desbloqueos; guardado v2 con migración.

**Fuera:** tienda con dinero real (requiere decisión de monetización del dueño).

## 3. Requisitos

1. Ofertas de misión según la estación y la franja, con destinos en toda la red.
2. Guardado v2 con migración desde v1 probada (como Fase 07).
3. Economía en `Config` con simulación de progreso (N1).
4. HUD: mapa de la red con estaciones selladas (pantalla nueva con `Componentes`).

## 4. Contratos

`Mision`, `Guardado` (v2), `HUDPasajero`.

## 5. Datos y Config

`Config` de economía; `Textos` nuevos.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Misión entre dos líneas cualquiera completada por bot | N1 | Prueba |
| 2 | Migración v1 → v2 sin pérdida | N1 | Prueba |
| 3 | Simulación de economía de 10 horas | N1 | Reporte |

## 7. Verificación en Studio

Jugar 30 minutos y anotar progreso.

## 8. Guía de celular

Juega 15 minutos y di si quieres volver.

## 9. Decisiones del dueño

Monetización (pases, cosméticos) y si hay tienda (decisión del dueño; recomendación: solo cosméticos, sin ventaja en el juego).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
