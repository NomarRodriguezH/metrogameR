# Fase 13 — Arquetipo Jamaica Línea 4

**Rama:** `fase/13-jamaica` · **Depende de:** 06 y 12 · **Bloque:** estaciones

## 1. Objetivo

Probar la familia elevada prefabricada de la Línea 4 y el caso más exigente de vista lejana: el
horizonte de la ciudad desde un andén elevado (vista-ciudad §6).

## 1.1 Experiencia de juego

El jugador llega por el menú de pruebas («Ir a Jamaica · Línea 4»):

1. Aparece en el vestíbulo bajo el viaducto y sube al andén elevado.
2. Ve paneles naranja bajos, la banda cian, lucernarios y la Av. Congreso de la Unión abajo con
   tráfico.
3. Al sur, el rumbo del Mercado de Jamaica con sus puestos; hacia el norte y el poniente, el
   Centro con la Torre Latinoamericana y, a lo lejos, el perfil de Reforma.
4. Un tren de la Línea 4 para, abre puertas y sigue.
5. La correspondencia a la Línea 9 está señalizada y cerrada: «Acceso fuera de la rebanada de
   prueba».

## 2. Alcance

**Dentro:**

- Familia L4 elevada.
- Estación Jamaica con ADN (provisionales de H-03).
- Viaducto con tramo corto y portales en ambos sentidos.
- Tren de paso de Línea 4.
- Ciudad cercana de mercado.
- Horizonte.

**Fuera:** jugar la Línea 4 completa.

## 3. Requisitos

1. **Familia L4 elevada prefabricada:**
   - viaducto de concreto sobre el eje de la avenida;
   - andenes laterales (provisional H-03);
   - paneles bajos naranjas;
   - cubierta con franjas translúcidas;
   - vestíbulo bajo el viaducto con escaleras eléctricas;
   - `vista_desde_anden = hibrida`.
2. **Tramo corto de vía** con perfil real (la Línea 4 baja a superficie en Candelaria según la
   base), portales y tren de la Línea 4 con su servicio mínimo (reutiliza las Fases 04 y 05:
   neumático, librea provisional y cian).
3. **Capa cercana de mercado:**
   - Mercado de Jamaica (volumen y techos);
   - puestos de flores con colores;
   - la escultura exterior de concreto gris con tubos rojos (ficha ADN) como silueta;
   - tráfico en Congreso de la Unión.
4. **Prueba fuerte del horizonte.** Capturas desde el andén hacia el Centro y Reforma, con foto
   de referencia con licencia desde un punto parecido: la buscan las Fases 01 y 11. Se ajustan
   la bruma y la altura mínima del horizonte hasta que la silueta se reconozca.
5. **Correspondencia a L9:** señalizada y cerrada.
6. **Presupuestos y pendientes visuales.**

## 4. Contratos

Reutiliza `Familia.generar`, `GrafoVia` y `ServicioTrenes` sin cambios. Si hiciera falta
cambiarlos, se escala al maestro.

## 5. Datos y Config

Ajusta `AlturaMinimaHorizonteMetros` y los valores de `Atmosphere` por franja.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Estación generada desde ADN; provisionales rotulados y listados | N3 | `.rbxl` más lista |
| 2 | Tren de paso que para, abre del lado correcto y sigue | N6 | Video |
| 3 | Horizonte hacia Reforma reconocible contra la foto de referencia | N4, N6 | PNG lado a lado |
| 4 | Presupuesto dentro de límite | N3, N6 | Reporte más cuadros por segundo |

## 7. Verificación en Studio

1. Menú de pruebas → Jamaica.
2. Recorrido vestíbulo → andén.
3. Capturas al poniente con calidad 1, 5 y 10, a las 13:00 y a las 20:00.
4. Llegada del tren.

## 8. Guía de celular

Desde el andén, ¿reconoces el horizonte de la ciudad?

## 9. Decisiones del dueño

¿Se reconoce como estación elevada de Línea 4? ¿El horizonte convence?

## 10. Informe de cierre

Costo de la vista lejana medido y recomendación para todas las estaciones elevadas de la red.
