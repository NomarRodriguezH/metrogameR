# Fase 17 — HUD final, textos exactos y menú de pruebas

**Rama:** `fase/17-hud` · **Depende de:** 07, 09 y 10 · **Bloque:** juego

## 1. Objetivo

Interfaz final legible en celular y PC, con los textos exactos y los créditos.

## 1.1 Experiencia de juego

- El jugador nuevo entiende sin tutorial qué hacer.
- Los botones se pueden tocar con el pulgar.
- El HUD no tapa la vista de la ciudad cuando el tren sale a superficie.
- En «Cómo jugar» ve los controles de su dispositivo.
- En créditos ve las atribuciones de datos y el aviso de proyecto no afiliado.

## 2. Alcance

**Dentro:**

- Diseño final de pantalla inicial, HUD de pasajero, HUD de conductor, pantallas de andén,
  avisos y menú de pruebas.
- Ayuda.
- Créditos.
- Textos de la sección 11 y de H-38.

**Fuera:** tienda y progresión (después de la rebanada).

## 3. Requisitos

1. **Sistema visual:**
   - paleta neutra con acento del color de la línea;
   - tipografía legible elegida en la Fase 06;
   - tamaños mínimos de toque de 44 × 44 pt;
   - áreas seguras de pantalla (notch).
   - Componentes reutilizables: tarjeta, botón, aviso y contador.
2. **Textos.** Todas las cadenas salen de `Textos`. Prueba N1 que recorre la GUI generada en N3 y
   compara cada `TextLabel` contra `Textos`, sin cadenas sueltas.
3. **«Cómo jugar»:** ayuda de pasajero y de conductor (sección 11.1), con los controles según el
   dispositivo detectado.
4. **Menú de pruebas completo** (sección 11.5), solo para la lista de administradores en `Config`.
4b. **Cabina por sistema de control** (Fases 09 y 09B):
    - VISUCAB (SACEM), velocímetro con señales laterales (PA 135) o DMI genérica (CBTC);
    - mensajes de radio del PCC;
    - informe de capacitación;
    - textos de radio y de faltas en `Textos`.
5. **Créditos:**
   - atribuciones (H-34);
   - aviso de no afiliación (H-38);
   - versión y hash de datos.
6. **Resoluciones de prueba:** teléfono pequeño, teléfono grande, tableta y PC de 1080p.
7. **El HUD se minimiza durante la vista exterior.** Opción de «modo vista» que oculta todo menos
   lo esencial.

## 4. Contratos

Componentes en `Cliente/HUD/`. Solo leen estado replicado.

## 5. Datos y Config

Nueva: `AdministradoresPrueba`, lista de UserIds. No es secreta, pero se mantiene corta.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Cada texto visible coincide con `Textos` | N1, N3 | Prueba |
| 2 | Capturas en las 4 resoluciones de cada pantalla | N4, N6 | PNG |
| 3 | Un jugador nuevo completa una misión y un turno solo con la interfaz (sección 10.1.6) | N7 | Nota del dueño o de un tercero |
| 4 | Créditos con atribuciones completas | — | Captura |

## 7. Verificación en Studio

Emulador de dispositivos en las 4 resoluciones, con capturas de cada pantalla y del menú de
pruebas.

## 8. Guía de celular

Dale el juego a alguien que no lo conozca. Anota dónde se atora.

## 9. Decisiones del dueño

Estilo visual del HUD, con capturas.

## 10. Informe de cierre

Problemas de usabilidad encontrados y cómo se resolvieron.
