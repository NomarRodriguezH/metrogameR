# Entrega 10 — Fase 06: estaciones de Línea A y Línea 9 con ADN

**Fecha:** 2026-12-15 · **Paquete:** `entrega-10.bundle` (todas las ramas; incluye 04 a 09) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/05-servicio-automatico` | Igual que en las entregas 04 a 09 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-09.md` |
| `fase/06-estaciones-a-y-9` | **Fase 06 completa en la nube:** ADN de juego estructurado, tres familias constructivas, las cuatro estaciones jugables, pasillo señalizado, mapa de la rebanada, barreras, escaleras eléctricas y lista de pendientes visuales | Subir, abrir un PR **hacia `fase/05-servicio-automatico`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-10.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/06-estaciones-a-y-9`) y súbelas con mi
> deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 09, hazlos primero.
> - Abre un PR de `fase/06-estaciones-a-y-9` hacia `fase/05-servicio-automatico` con la sección
>   «Informe de cierre» de `entregas/ENTREGA-10.md` y la etiqueta `verificar-en-studio`. No lo
>   fusiones.
> - **Fotos de referencia:** descarga las fotos libres que cita cada ficha (`datos/adn/<id>.json`,
>   campo `referencias_foto`; las de Wikimedia Commons con su licencia) y guárdalas como
>   `evidencia/fase-06/referencias/LA-01.jpg`, `LA-02.jpg`, `LA-03.jpg` y `L9-01.jpg`. Luego corre
>   `python tools/evidencia/comparar.py` para armar las comparativas lado a lado.
> - Haz la verificación en Studio de la Fase 06 (sección de abajo). Guarda capturas, videos y
>   resultados en `evidencia/fase-06/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-10.bundle` con `git bundle create vuelta-10.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/06-estaciones-a-y-9`: `rojo serve` y Play (solo).

1. **Recorrido completo (criterio 4).** Desde el vestíbulo de Pantitlán A: andén A (por la
   escalera o la escalera eléctrica; la eléctrica debe subirte sola), vuelta al vestíbulo, pasa
   los torniquetes, sigue la franja café por el pasillo y sube al andén de la Línea 9. Capturas en
   vestíbulo, andén A, pasillo y andén 9; video del recorrido. Anota huecos, atascos o escalones
   donde te trabes.
2. **Letrero desde el tren (criterio 5).** A bordo, entrando a Agrícola Oriental: captura del
   letrero con el nombre; ¿se lee a 40 km/h?
3. **Barreras (criterio 6).** Intenta salir por cada acceso cerrado (Líneas 1 y 5 en Pantitlán A,
   salidas a la calle en Agrícola Oriental y Canal de San Juan), camina fuera del vestíbulo hacia
   la ciudad y salta a la vía en un andén. Debes recibir el aviso y volver. Video.
4. **Capa de depuración.** Menú de pruebas → «Capa de depuración (provisionales)»: en Pantitlán A
   deben aparecer rótulos naranjas «PROVISIONAL» (muros, columnas y piso).
5. **Luz.** Capturas finales de las 4 estaciones a las 12:00 y a las 20:00 (menú «Acelerar
   reloj»).
6. Anota en `resultado.md` cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Recorre Pantitlán A → Línea 9 sin ver el mapa. ¿Encontraste el camino solo con la señalización?

## Informe de cierre de la Fase 06

**Criterios de aceptación** (`docs/fases/fase-06-estaciones-a-y-9.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Las 4 estaciones generadas desde ADN sin edición manual | **Cumplido** | `build/escena-06.rbxl`, `estaciones06.prueba.luau` |
| 2 | Capturas N4 lado a lado con la foto de referencia de la ficha | **Parcial:** capturas N4 y comparativas armadas; las fotos las baja la sesión de Windows (la red de la nube no llega a Wikimedia) | `evidencia/fase-06/fase06-*.png`, `comparativa-*.png` |
| 3 | Lista de pendientes visuales completa y consistente con H-03 | **Cumplido** | `evidencia/fase-06/pendientes-visuales.md`, `tests/datos/test_pendientes.py` |
| 4 | Recorrido caminable sin huecos ni atascos | **Pendiente de Studio** | Paso 1 |
| 5 | Letrero legible desde el tren | **Pendiente de Studio** (3.2 × 0.7 m cada 25 m, BuilderSans Bold) | Paso 2 |
| 6 | Barreras funcionan y no se sale del sistema | Implementado. **Pendiente de Studio** | Paso 3 |
| 7 | Presupuesto por estación | **Cumplido:** 240 a 380 partes por estación (presupuesto: 2 000 instancias y 60 000 triángulos) | Prueba N3 |

**Qué se construyó:**

- **ADN de juego** (`datos/adn/juego/*.json`): familia, paleta en hex, materiales, cubierta,
  columnas, piso, ícono, rasgos y provisionales de H-03; el importador lo valida y lo publica en
  `DatosRed.Estaciones[id].adn`.
- **Familias** (`Generacion/Familias/`):
  - A superficie (Agrícola Oriental y Canal de San Juan): bóveda de cañón abierta, triadas de
    tubos rojos, muros bajos de cerámica azul, mezzanine amarillo, salidas a la calle cerradas y
    conos de vista a Zaragoza.
  - A subterránea terminal (Pantitlán A): andenes porticados, lucernario, puente central con
    escaleras piramidales, vestíbulo con torniquetes, taquilla, mapa y accesos cerrados a las
    Líneas 1 y 5.
  - 9 elevada terminal (Pantitlán L9): plafón perforado, damero, correspondencia A · 5 · 1, placas
    conmemorativas, «Dirección Tacubaya» (H-17) y vista abierta.
- **Módulos comunes:** andén con franja amarilla y guía táctil, columnas, cubiertas, muros, franja de
  línea, escaleras eléctricas, torniquetes, taquilla, bancas, botes, anuncios genéricos, arte,
  letreros de nombre con pictograma propio (espigas, canoa, banderas), letreros de dirección,
  accesos cerrados, barreras, mapa de la rebanada y conos de vista.
- **Pasillo A–9:** franja café de la Línea 9 y señales en cada vuelta.
- **Servidor:** `Barreras` (avisos, zona permitida y regreso al andén tras caer a la vía).
- **Cliente:** escaleras eléctricas y capa de depuración de provisionales en el menú.
- **Para la Fase 12:** `evidencia/fase-06/conos-vista.json` con los conos de vista de cada andén.

**Errores que las pruebas encontraron y se corrigieron:**

1. La propiedad `Font` de los letreros no se serializaba en el lugar exportado (Lune); ahora se
   usa `FontFace`, que es la vigente en Roblox.

**Pruebas:** 88 de Lune (6 nuevas, N3) y 31 de datos (4 nuevas), todas en verde. StyLua y Selene
sin avisos; `rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), las fotos de referencia, la CI y el
análisis de tipos estricto con luau-lsp.

**Decisiones del dueño:**

- **Reconocimiento visual:** ¿se ve como Agrícola Oriental? ¿Como Pantitlán? (comparativas y
  Studio).
- **Vía de servicio de la Línea 9 (H-17).** Recomendación: la central (es la que opera hoy el motor).

**Deuda conocida:**

- Los pictogramas son trazos simples; el dibujo definitivo y la revisión de derechos están en la
  lista de pendientes (H-33).
- El damero del piso usa losetas de 4 m para no gastar instancias; con texturas (Fase 11) se
  sustituye por material.
- Las luminarias cilíndricas colgantes de la Línea A son barras simples.
