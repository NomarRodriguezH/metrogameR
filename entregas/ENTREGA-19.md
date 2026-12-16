# Entrega 19 — Fase 14: Arquetipo Auditorio Línea 7

**Fecha:** 2026-12-16 · **Paquete:** `entrega-19.bundle` (todas las ramas; incluye 04 a 18). Sin
paquete de assets nuevo: esta fase no agrega mallas (los de `ciudad-assets-18.tar.gz` siguen
vigentes) · **De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/13-jamaica-l4` | Igual que en las entregas 04 a 18 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-18.md` |
| `fase/14-auditorio-l7` | **Fase 14 en la nube:** Auditorio L7 desde su ADN 2026 (familia «L7 profunda»): nave a −25 m con muro central y ventanas, granito negro y gris, techo de vigas de apariencia de madera y luz cálida, mural musical y deidades como paneles de motivo, vestíbulo profundo con torniquetes, acceso de ~100 m hasta Reforma con vitrales y escaleras eléctricas, boca cerrada en la calle; tramo corto en túnel con portales y tren de paso naranja de la Línea 7; botón «Ir a Auditorio · Línea 7» | Subir, abrir un PR **hacia `fase/13-jamaica-l4`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-19.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/14-auditorio-l7`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 18, hazlos primero.
> - Abre un PR de `fase/14-auditorio-l7` hacia `fase/13-jamaica-l4` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-19.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 14 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-14/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-19.bundle` con `git bundle create vuelta-19.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/14-auditorio-l7`, `rojo serve` y Play.

1. **Menú de pruebas → «Ir a Auditorio · Línea 7».** Apareces arriba, en la boca del acceso de
   Reforma (la salida a la calle está cerrada con letrero). **Graba y cronometra** el recorrido
   hasta el andén: dos tramos de escalera con eléctrica y un descanso, el pasillo de vitrales, el
   vestíbulo profundo con torniquetes y la escalera al andén. Anota el tiempo caminando y el tiempo
   parado en las escaleras eléctricas (estimado en la nube: ~25 s caminando todo y ~1 min 40 s
   parado en las eléctricas).
2. ¿Se siente profundo? ¿Cambia la luz (tiras cálidas en el acceso, luminarias con sombra en el
   andén)? ¿Las escaleras eléctricas te mueven bien?
3. **Andén:** capturas del techo de vigas, del mural musical, de los murales de deidades junto a
   las escaleras y de las ventanas del muro central hacia el otro sentido.
4. **Tren de paso:** un tren naranja de 9 carros llega por cada vía, para, abre del lado del andén y
   sigue. Graba ambos sentidos.
5. **Comparación (criterio 4):** pon tus capturas lado a lado con las fotos citadas en
   `datos/adn/L7-08.json` (México Desconocido y El Gráfico, 2026; Commons 2025 para la geometría).
6. Cuadros por segundo en el emulador de gama baja en el andén con el tren llegando.
7. Anota cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

¿Se siente que bajas mucho? ¿Reconoces Auditorio?

## Informe de cierre de la Fase 14

**Criterios de aceptación** (`docs/fases/fase-14-auditorio-l7.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Estación generada desde ADN, sin edición manual | **Cumplido (N3)**: `datos/adn/juego/L7-08.json` → familia `siete_profunda`; la escena se arma sola | `build/escena-14.rbxl`, `tests/escena/escena14.prueba.luau` |
| 2 | El recorrido calle → andén se siente profundo; tiempo medido | N3: **cumplido** (25 m de desnivel real, 102 m de recorrido, 4 escaleras eléctricas que suben, aparición a nivel de calle). Estimado: ~25 s caminando todo, ~1 min 40 s parado en las eléctricas. N6 (sensación y tiempo real): **pendiente de Studio** (paso 1) | `fase14-acceso.png`, `fase14-vitrales.png`, `fase14-vestibulo.png` |
| 3 | Tren de paso correcto | N1: **cumplido** (las mismas 5 pruebas que la L4, ahora también para la L7: para en el centro del andén, abre solo detenido y del lado del andén, entra y sale por los portales). N6: **pendiente** | `tests/compartido/fase13.prueba.luau`, `fase14-anden.png` |
| 4 | Capturas comparadas con referencias de prensa y Commons | N4: capturas de la escena **hechas**; comparación lado a lado **pendiente de Studio** (las fotos de prensa y Commons no se pueden bajar desde la nube) | `evidencia/fase-14/` |
| 5 | Presupuesto dentro de límite | N3: **cumplido** (estación: 525 piezas en un bloque, de 2 000; luces con sombra solo en el andén). Cuadros por segundo: **pendiente** (paso 6) | `tests/escena/escena14.prueba.luau` |

**Qué se construyó:** ADN de juego de Auditorio (paleta de granito, madera y naranja, rasgos y
provisionales; familia, cubierta e ícono nuevos en el validador); familia `SieteProfunda`;
`GeneradorAndenes` deja los accesos a la familia profunda; `Escena14` (tramo corto en túnel, estación
y suelo de la calle con el hueco de la boca); tren de paso de la L7; botón «Ir a Auditorio · Línea 7»;
`Config.VelocidadEscaleraElectricaStuds` (2 studs/s) y `GenerarEscena14`.

**Lo que la familia más el ADN no alcanzó a capturar** (insumo para las estaciones insignia):

- **La obra de arte en sí:** los murales y vitrales quedan como paneles de motivo y color; una
  estación insignia necesita una pieza propia (arte encargado o una textura con permiso).
- **La señalización bilingüe** de la remodelación 2026: los textos en inglés no están en la
  sección 11 ni en H-38; agregarlos es una decisión de textos del dueño.
- **La forma exacta de la nave y del acceso:** la sección compuesta y el trazado del acceso de
  Reforma salen de la familia, no de planos; la profundidad es la de la base (−25 m) y no la de la
  ficha (28-30 m).
- **La silueta del Auditorio Nacional en la boca:** desde la boca cerrada se ve el horizonte global
  (Reforma); el Auditorio Nacional mide menos de 35 m y no entra al horizonte. No se modeló aparte.
- **Torniquetes de puertas abatibles:** quedan como los torniquetes genéricos de la familia.

**Pruebas:** 180 de Lune (8 nuevas de la escena y 5 del tren de paso de la L7) y las de datos en
verde; StyLua y Selene sin avisos; `rojo build` correcto; luau-lsp sin errores nuevos.

**Para el dueño (§9, sin bloquear):** ¿se reconoce como estación profunda de la Línea 7?
