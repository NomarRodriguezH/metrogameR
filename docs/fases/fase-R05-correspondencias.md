# Fase R05 — Correspondencias grandes

**Rama:** `fase/R05-correspondencias` · **Depende de:** R04 · **Bloque:** estaciones

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Construir las 28 correspondencias físicas (60 andenes; lista en `datos/correspondencias.csv`) con sus pasillos, empezando por las grandes: Pantitlán con 4 líneas, Tacubaya (1, 7, 9), Pino Suárez, Hidalgo, Balderas, La Raza, Chabacano, Bellas Artes, Salto del Agua, Centro Médico, Guerrero, Garibaldi, Oceanía, Consulado, Morelos, San Lázaro, Candelaria, Atlalilco, Ermita, Zapata, Mixcoac, Instituto del Petróleo, Deportivo 18 de Marzo, Martín Carrera, Santa Anita, Jamaica, Tacuba.

## 1.1 Experiencia de juego

El jugador transborda caminando por pasillos señalizados con colores y direcciones; las misiones con transbordo funcionan en toda la red.

## 2. Alcance

**Dentro:** pasillos desde `datos/pasillos.csv` y `RutaPasillo`; señalización por línea; Pantitlán completo; tiempo de transbordo medido contra el real.

**Fuera:** arte final; tiendas o comercios.

## 3. Requisitos

1. Cada correspondencia se genera con las familias de sus líneas y un generador de pasillos generalizado (`GeneradorPasillo` de la rebanada).
2. Señales de dirección con `Textos.senalizacion` y colores de `DatosRed`.
3. Pantitlán: unir A, 9 (ya hechas), 1 y 5.
4. NPC caminan por los pasillos (densidad por franja de la Fase 08).
5. Tiempo de transbordo a pie medido y comparado con el real cuando exista.

## 4. Contratos

`GeneradorPasillo.generar(padre, correspondencia, geometria)` generalizado.

## 5. Datos y Config

`datos/pasillos.csv` completado; `Config` de anchos y velocidades de pasillo si cambian.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Las 28 correspondencias generan sin errores | N3 | Pruebas de escena |
| 2 | Ruta de pasillo caminable entre cada par de andenes | N1/N3 | Prueba con `RutaPasillo` |
| 3 | Presupuesto por bloque | N3 | Reporte |

## 7. Verificación en Studio

Caminar 3 transbordos grandes con señalización.

## 8. Guía de celular

Haz un transbordo en Pantitlán y di si te perdiste.

## 9. Decisiones del dueño

Qué correspondencias llevan arte especial primero (recomendación: Pantitlán, Pino Suárez y Tacubaya).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
