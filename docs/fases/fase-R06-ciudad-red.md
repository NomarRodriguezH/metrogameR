# Fase R06 — Ciudad de la red completa

**Rama:** `fase/R06-ciudad-red` · **Depende de:** R02 · **Bloque:** ciudad

**Estado:** propuesta (2026-12-17), pendiente de aprobación con el plan R01–R10
(`docs/reporte-rebanada.md` §6). La IA que la implemente puede afinarla antes de empezar,
registrando el cambio en `docs/decisiones.md`.

## 1. Objetivo

Generar la ciudad visible de los ~78 km de superficie, elevado y trinchera con el pipeline de la Fase 11 (fusión de fuentes) e importarla, dentro del presupuesto por bloque.

## 1.1 Experiencia de juego

Desde cualquier tramo exterior de cualquier línea se ve la ciudad de la zona, con referencias reconocibles.

## 2. Alcance

**Dentro:** corredores nuevos en `tools/ciudad/corredores.py` para cada tramo visible; generación por lotes; referencias de la sección 9.3 por línea; paquetes de importación; subida (Importador 3D o Open Cloud con clave); `DatosCiudadMallas` por corredor.

**Fuera:** tramos subterráneos (no se ven); interiores de edificios.

## 3. Requisitos

1. Corredores definidos desde `datos/segmentos.csv` (tipos superficie, elevado, trinchera).
2. Generación determinista por corredor (mismos sha256 en dos corridas).
3. Presupuesto por bloque: ≤ 60 000 triángulos y ≤ 2 000 instancias; reporte por corredor.
4. Importación: ~6 100 piezas de malla; recomendado Open Cloud con clave para automatizar (si no, Importador 3D por lotes desde Windows).
5. Referencias visuales por línea en `datos/referencias_visuales.csv` con línea de visión.

## 4. Contratos

Mismo contrato de nombres `<bloque>__<material>_<k>` e `IntegracionCiudad`.

## 5. Datos y Config

`assets/ciudad/<corredor>/manifiesto.json`, `DatosCiudadMallas.luau`; atribuciones (ODbL) actualizadas.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Todos los corredores visibles generados y reproducibles | N2 | `tools/ciudad/prueba_ciudad.py` |
| 2 | Todos los bloques dentro de presupuesto | N2/N3 | Reporte |
| 3 | Renders por línea | N4 | `evidencia/fase-R06/` |

## 7. Verificación en Studio

Importar un lote de corredores y recorrerlos desde la cabina.

## 8. Guía de celular

Viaja un tramo elevado y di si reconoces la zona.

## 9. Decisiones del dueño

Dar una clave de Open Cloud para subir mallas automáticamente (recomendado; se pide con el formulario seguro, nunca en el chat).

## 10. Informe de cierre

Cada criterio con su evidencia, lo no verificado, decisiones y deuda conocida.
