# Fase R03 — ADN de las estaciones de la red

**Rama:** `fase/R03-adn-red` · **Depende de:** nada (corre en paralelo a R01–R02) · **Bloque:** datos e investigación

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Tener el ADN de las 189 estaciones que faltan (hoy `estado_adn` = pendiente), con fuentes y licencias registradas, para que las familias generen estaciones reconocibles. Es el mayor trabajo de la red y es de investigación: lo hace una persona asistida por la IA.

## 1.1 Experiencia de juego

Cada estación tiene sus colores, materiales, icono propio del juego, tipo de andén, nivel del riel y rasgos que la hacen reconocible, aunque se construya con una familia común.

## 2. Alcance

**Dentro:** herramienta de captura y validación de ADN contra `datos/adn/esquema.json`; lista de trabajo por línea priorizada (correspondencias y terminales primero); registro de fuentes y licencias por foto; actualización de `datos/estaciones.csv` (`tipo_anden`, `nivel_riel_m`, `paleta_muros`, `materiales`, `cubierta`, `arte_rasgos`, `referencias_foto`, `estado_adn`).

**Fuera:** construir estaciones (R04–R05); fotos sin licencia; logotipos o iconos oficiales del STC (H-33).

## 3. Requisitos

1. `tools/datos/adn.py`: crea la plantilla de ADN de una estación desde la base, valida contra el esquema y reporta campos vacíos.
2. Fuentes permitidas: Wikimedia Commons (licencia registrada por foto), OSM, fotos propias del dueño. No Google Maps ni Google Earth.
3. Cada valor sin foto confirmada queda `provisional` con la foto que lo confirmaría (como `evidencia/fase-19/provisionales.md`).
4. Iconos propios del juego (no los oficiales): descripción del motivo por estación para el arte (H-33).
5. Orden: 28 correspondencias físicas y 24 terminales primero; luego por línea según R04.
6. `tipo_anden` completo para las 195 (lo necesita R01 para el lado de puertas).

## 4. Contratos

Esquema `datos/adn/esquema.json` sin cambios de forma; si hace falta un campo nuevo, se agrega con versión.

## 5. Datos y Config

`datos/adn/*.json` (investigación) y `datos/adn/juego/*.json` (lo que usa el generador); `datos/estaciones.csv`. Regenerar `DatosRed.luau`.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | 195 estaciones con `tipo_anden` | N2 | pytest |
| 2 | ADN validado contra el esquema | N2 | pytest |
| 3 | Fuente y licencia por cada foto usada | N2 | `docs/atribuciones.md` y pytest |
| 4 | Plano de la red con el avance de ADN por línea | N4 | `evidencia/mapa/red.png` |

## 7. Verificación en Studio

No aplica.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

Si se acepta usar fotos propias del dueño o de colaboradores (recomendado: sí, con permiso escrito). Cuánto detalle por estación (recomendado: el mínimo del esquema y rasgos para 1 de cada 3 estaciones comunes).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
