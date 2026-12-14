# Fase 14 — Arquetipo Auditorio Línea 7

**Rama:** `fase/14-auditorio` · **Depende de:** 06 · **Bloque:** estaciones

## 1. Objetivo

Probar la familia de túnel profundo, el contrario de la Línea A, y si familia más ADN alcanzan
para reconocer una estación insignia.

## 1.1 Experiencia de juego

El jugador llega por el menú de pruebas («Ir a Auditorio · Línea 7»):

1. Aparece arriba, en el acceso de Reforma, y baja un acceso largo de escaleras y escaleras
   eléctricas hasta unos 28 m de profundidad. Siente la profundidad: el tramo es largo y la luz
   cambia.
2. Pasa los vitrales de colores del acceso (colibrí, mazorca, nopal y ajolote como paneles
   simplificados) y llega al vestíbulo profundo con torniquetes automáticos.
3. Llega al andén de granito negro y gris con el techo de vigas de apariencia de madera y luz
   cálida.
4. Ve el mural musical conservado y los murales de deidades junto a las escaleras, como paneles
   de motivo.
5. Por las ventanas del muro central ve el otro sentido.
6. Un tren naranja de la Línea 7 llega, para y sigue.

## 2. Alcance

**Dentro:**

- Familia L7 profunda.
- Estación Auditorio con ADN 2026.
- Accesos.
- Tramo corto en túnel con portales.
- Tren de paso.
- Acceso a la calle cerrado.

**Fuera:**

- Ciudad exterior, salvo lo que se vea desde el acceso cerrado.

## 3. Requisitos

1. **Familia L7 túnel profundo:**
   - caverna de sección compuesta con columna o muro central y ventanas;
   - andenes laterales;
   - accesos largos con tramos de escaleras y escaleras eléctricas;
   - vestíbulo profundo;
   - nivel de riel −25 m (o el de la Fase 01).
2. **ADN 2026** si la Fase 01 lo confirma; si no, el estado anterior con fotos de 2025.
   - Los hex «por confirmar» van sin rótulo, según H-03.
   - Arte como paneles de motivo y paleta, sin copiar obras.
3. **Escaleras eléctricas** que mueven al jugador. La longitud del acceso es la real a escala de
   avatar: la profundidad no se comprime.
4. **Tramo corto en túnel** con portales, tren de la Línea 7 y servicio mínimo (reutiliza las
   Fases 04 y 05).
5. **Acceso a la calle cerrado** con letrero, y la silueta del Auditorio Nacional y de Reforma
   visibles en la boca del acceso si la cámara lo requiere.
6. **Presupuesto.** Iluminación con sombras solo en el andén; el resto, emisivos.

## 4. Contratos

Reutiliza los de las Fases 04 a 06.

## 5. Datos y Config

Nueva: `VelocidadEscaleraElectricaStuds`, propuesto 2.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Estación generada desde ADN, sin edición manual | N3 | `.rbxl` |
| 2 | El recorrido calle → andén se siente profundo; tiempo medido | N6 | Video más tiempo |
| 3 | Tren de paso correcto | N6 | Video |
| 4 | Capturas comparadas con referencias de prensa y Commons | N4, N6 | PNG |
| 5 | Presupuesto dentro de límite | N3, N6 | Reporte |

## 7. Verificación en Studio

Recorrido completo desde el acceso hasta el andén, grabado, con capturas del vestíbulo, del andén
y del arte.

## 8. Guía de celular

¿Se siente que bajas mucho? ¿Reconoces Auditorio?

## 9. Decisiones del dueño

¿Se reconoce como estación profunda de Línea 7?

## 10. Informe de cierre

Lo que la familia más el ADN no alcanzó a capturar: insumo para decidir las estaciones insignia.
