# Entrega 22 — Fase 17: HUD final, textos exactos y menú de pruebas

**Fecha:** 2026-12-16 · **Paquete:** `entrega-22.bundle` (todas las ramas; incluye 04 a 21) · **De:**
Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/16-audio` | Igual que en las entregas 04 a 21 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-21.md` |
| `fase/17-hud` | **Fase 17 en la nube:** interfaz final con un sistema visual común (`src/client/HUD/`): pantalla inicial con estado del servicio, «Cómo jugar» con los controles del dispositivo, créditos con atribuciones, no afiliación y versión; HUD del pasajero con modo vista; cabina del conductor adaptable (palanca, botonera de una o dos columnas, alarmas) y paneles por sistema de control (SACEM, PA 135, CBTC); informe de capacitación, panel del instructor y menú de pruebas. Todo texto sale de `Textos`, todo botón mide al menos 44 pt y la interfaz respeta el área segura y se escala en PC | Subir, abrir un PR **hacia `fase/16-audio`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-22.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/17-hud`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 21, hazlos primero.
> - Abre un PR de `fase/17-hud` hacia `fase/16-audio` con la sección «Informe de cierre» de
>   `entregas/ENTREGA-22.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 17 (sección de abajo). Guarda las capturas en
>   `evidencia/fase-17/studio/` (con `resultado.md`) y súbelas a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-22.bundle` con `git bundle create vuelta-22.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/17-hud`, `rojo serve` y Play. Usa el emulador de dispositivos (*Test → Device*)
en las cuatro resoluciones: teléfono chico (iPhone SE, 667 × 375 en horizontal), teléfono grande
(iPhone 15 Pro Max, 932 × 430), tableta (iPad Air, 1180 × 820) y PC a 1920 × 1080.

1. En cada resolución, captura: pantalla inicial, «Cómo jugar», créditos, HUD del pasajero con
   una misión aceptada, modo vista (V o botón «Vista»), menú de misiones, resumen de misión,
   menú de turno, cabina en marcha, cabina con FU (pásate de la velocidad), vista exterior (C o
   botón «Exterior»), resultado del turno, selector de escenarios, informe de capacitación, menú
   de pruebas (botón «Pruebas») y, en un servidor privado o Studio con dos clientes, el panel del
   instructor. Compáralas con `evidencia/fase-17/<pantalla>__<dispositivo>.png` (dibujadas en la
   nube con una aproximación del motor y la tipografía Inter).
2. Revisa: nada tapa los botones de Roblox ni queda bajo la muesca; todo botón se puede tocar con
   el pulgar; la palanca de la cabina responde en el teléfono chico; la botonera se desplaza en
   el teléfono y tiene dos columnas en PC; ningún texto se corta.
3. A bordo de un tren que sale a superficie (Pantitlán → Agrícola Oriental), el HUD del pasajero
   debe quedar en la banda de abajo (modo vista automático) y volver al entrar al túnel.
4. Anota cualquier error de consola con su mensaje completo.

## Informe de cierre de la Fase 17

**Criterios de aceptación** (`docs/fases/fase-17-hud.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Cada texto visible coincide con `Textos` | **Cumplido (N1)**: se arman las 21 pantallas en los 4 dispositivos (84) y cada texto coincide con una plantilla de `Textos` o es un dato (nombre de estación, posición del manipulador); ningún script del cliente escribe cadenas sueltas. N3 en Studio: **pendiente** (paso 1) | `tests/compartido/fase17.prueba.luau`, `tests/arnes/PantallasHUD.luau` |
| 2 | Capturas en las 4 resoluciones de cada pantalla | N4 **cumplido**: 84 capturas con revisión automática sin problemas (toque, área segura, texto, encimados). N6 en el emulador: **pendiente** | `evidencia/fase-17/*.png`, `evidencia/fase-17/revision.md`, `tests/datos/test_hud.py` |
| 3 | Un jugador nuevo completa una misión y un turno solo con la interfaz | N7: **pendiente del dueño** (guía §8) | — |
| 4 | Créditos con atribuciones completas | **Cumplido (N1)**: OpenStreetMap, Overture, Microsoft, Google, Copernicus, SGIRPC, ProfileStore, audio, aviso de no afiliación y versión con hash de datos | `evidencia/fase-17/creditos__*.png` |

**Qué se construyó:**

- `src/client/HUD/`: `Tema` (paleta, tipografía, tamaños, escala), `Componentes` (pantalla,
  tarjeta, etiqueta, botón, fila, aviso, contador, lista desplazable), `Inicio`, `ComoJugar`,
  `Creditos`, `HUDPasajero`, `HUDConductor` (con `sistema(línea)` y paneles PA 135 y CBTC),
  `InformeCapacitacion`, `PanelInstructor` y `MenuPruebas`. Los scripts del cliente (Pasajero,
  Conductor, Informe, Instructor, MenuPruebas) solo conectan.
- `Textos`: ayuda por dispositivo, créditos, botones del HUD, textos de cabina, nombres de los
  eventos y criterios del informe. `Config`: `VersionJuego`, `TamanoToqueMinimo`,
  `DuracionAvisoSegundos`, `MaxAvisosVisibles`; `AdministradoresPrueba` documentado.
- Mandos nuevos del pasajero: Y (misiones), Select (mapa), L3 (correr) y cruceta abajo (modo vista)
  en el mando; V (modo vista) en el teclado.
- `tools/hud/`: exportador y dibujante con revisión de usabilidad.

**Problemas de usabilidad encontrados y cómo se resolvieron** (§10):

| Problema (antes) | Dónde | Solución |
|---|---|---|
| La botonera de la cabina medía 400 pt de alto | Teléfono chico (317 pt útiles) | Lista desplazable; una columna en pantallas angostas, dos en PC; las puertas primero |
| La barra de repetición del informe medía ~790 pt de ancho | Teléfono chico | Dos filas que se reparten el ancho |
| La tarjeta de misión y la de marcha se salían por abajo | Teléfono chico | Tarjetas más bajas; en pantallas de menos de 520 pt se ocultan los datos secundarios (ruta, recompensa, destino, modo) |
| Los avisos del pasajero tapaban la botonera y la tarjeta | Teléfonos | Avisos a la izquierda, bajo la botonera; siguiente estación en banda inferior |
| Alarma, avisos y radio de la cabina tapaban la tarjeta de marcha | Teléfonos | Van en la franja libre entre tarjeta y botonera; la alarma encima de todo |
| «Pantógrafo», «Asistencias» y «Freno de estacionamiento» no cabían en los botones | Todas | Botones de 140 pt con texto en dos líneas |
| Botones de 30 a 40 pt de alto (menú de turno, escenarios, radio, instructor, menú de pruebas) | Todas | Todos a 44 pt o más; prueba N1 que lo vigila |
| El panel del instructor no cabía y «Enviar» quedaba fuera | Teléfono chico | Órdenes, mensaje y «Enviar» en lista desplazable |
| El HUD se veía diminuto | PC 1080p | `UIScale` de hasta 1.5 según la pantalla |
| La interfaz de la cabina ignoraba la barra de Roblox (`IgnoreGuiInset`) | Todas | Área segura `CoreUISafeInsets` en todas las ScreenGui |
| Textos armados fuera de `Textos` (tipo de evento interno, «(DAM)», tiempo de repetición, estado del instructor) y estaciones escritas a mano en el instructor | Informe e instructor | Plantillas en `Textos` y estaciones desde `DatosRed` |

**Pruebas:** 202 de Lune (7 nuevas) y 46 de datos en verde; StyLua y Selene sin avisos; `rojo
build` correcto; luau-lsp sin errores en los archivos tocados.

**Para el dueño (§9, sin bloquear):** estilo visual del HUD con las capturas de
`evidencia/fase-17/`. Recomendación técnica: mantener la paleta oscura con acento de línea (se lee
sobre túnel, cielo y andén).

**Deuda conocida:** los paneles PA 135 y CBTC solo se ven en la evidencia (en la rebanada solo se
conduce la Línea A con SACEM); el mapa del pasajero (Tab) conserva el dibujo de la Fase 07; las
capturas de la nube usan Inter en lugar de BuilderSans.
