# Entrega 18 — Fase 13: Arquetipo Jamaica Línea 4

**Fecha:** 2026-12-16 · **Paquetes:** `entrega-18.bundle` (todas las ramas; incluye 04 a 17) y
`ciudad-assets-18.tar.gz` (paquetes glTF, ahora con Jamaica, y cielos; no va al repositorio) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/12-ciudad-la` | Igual que en las entregas 04 a 17 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-17.md` |
| `fase/13-jamaica-l4` | **Fase 13 en la nube:** estación Jamaica L4 desde su ADN (familia «L4 elevada»), viaducto corto con portales en ambos sentidos, tren de paso de la Línea 4 que para y abre del lado del andén, vestíbulo bajo el viaducto, correspondencia a la Línea 9 cerrada, ciudad de mercado (Mercado de Jamaica, puestos de flores, escultura) y botones «Ir a Jamaica · Línea 4» / «Volver a Pantitlán» | Subir, abrir un PR **hacia `fase/12-ciudad-la`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

Los paquetes de LA, L9 y el horizonte cambian poco respecto a la entrega 17, y se agregan
`JAM-cercana.glb` y `JAM-media.glb`. **Si ya importaste los de la 17, vuelve a importar todos**: la
ciudad se regeneró (los nombres coinciden, pero las mallas cambiaron) y `IntegracionCiudad` no
coloca un corredor si alguna malla no corresponde al manifiesto.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-18.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/13-jamaica-l4`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 17, hazlos primero.
> - Abre un PR de `fase/13-jamaica-l4` hacia `fase/12-ciudad-la` con la sección «Informe de cierre»
>   de `entregas/ENTREGA-18.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Descomprime `ciudad-assets-18.tar.gz` fuera del repositorio e importa los paquetes como dice
>   `ENTREGA-17.md` (paso 1), ahora con `JAM-cercana.glb` y `JAM-media.glb` (dos `.rbxm` más en
>   `assets/roblox/ciudad/`).
> - Haz la verificación en Studio de la Fase 13 (sección de abajo). Guarda capturas, videos y
>   resultados en `evidencia/fase-13/studio/` (con `resultado.md`) y súbelos.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-18.bundle` con `git bundle create vuelta-18.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/13-jamaica-l4`, `rojo serve` y Play.

1. **Menú de pruebas → «Ir a Jamaica · Línea 4».** Apareces en el vestíbulo bajo el viaducto.
   Recorre vestíbulo → escalera eléctrica → andén (graba). Revisa: paneles bajos naranja con la
   banda cian, cubierta con franjas translúcidas, letreros con la mazorca (provisional), la
   correspondencia a la Línea 9 con «Acceso fuera de la rebanada de prueba».
2. **Tren de paso (criterio 2).** Espera en el andén: un tren de 6 carros de la Línea 4 sale del
   portal, para en el centro del andén, **abre las puertas del lado del andén**, las cierra y sigue
   al otro portal. Luego llega por la otra vía y para en el otro andén. Graba ambos sentidos.
3. **Horizonte (criterio 3).** Desde el andén poniente, mirando al poniente: capturas con calidad
   gráfica 1, 5 y 10, a las 13:00 y a las 20:00 (menú → acelerar reloj). Compáralas con
   `evidencia/fase-12/fase12-jamaica-anden-reforma-dia.png` y con una foto con licencia desde un
   punto parecido (Wikimedia Commons). Si la silueta de Reforma o la Torre Latinoamericana no se
   reconoce, anota qué la tapa (bruma, edificios cercanos o la altura mínima).
4. **Rendimiento (criterio 4):** cuadros por segundo en el emulador de gama baja en el andén, con
   el tren llegando.
5. «Volver a Pantitlán» te regresa al vestíbulo de Pantitlán A.
6. Anota cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Desde el andén, ¿reconoces el horizonte de la ciudad?

## Informe de cierre de la Fase 13

**Criterios de aceptación** (`docs/fases/fase-13-jamaica-l4.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Estación generada desde ADN; provisionales rotulados y listados | **Cumplido (N3)**: familia `cuatro_elevada` desde `datos/adn/juego/L4-02.json`; rotulados el tipo de andén, la paleta y la cubierta (de familia, H-03); por confirmar el ícono y la escultura | `build/escena-13.rbxl`, `tests/escena/escena13.prueba.luau`, capturas `evidencia/fase-13/` |
| 2 | Tren de paso que para, abre del lado correcto y sigue | N1: **cumplido** (para en el centro del andén en ambos sentidos el tiempo de puertas, abre solo detenido y a la derecha del sentido de marcha, entra y sale con todo el tren dentro de los portales, sin saltos ni exceso de velocidad). N6: **pendiente de Studio** (paso 2) | `tests/compartido/fase13.prueba.luau`, `fase13-anden.png` |
| 3 | Horizonte hacia Reforma reconocible contra la foto de referencia | N4: **cumplido** con la escena integrada: Reforma y la Torre Latinoamericana sobre las azoteas desde 13 m. Comparación con foto y N6: **pendiente de Studio** (paso 3) | `evidencia/fase-12/fase12-jamaica-anden-reforma-dia.png`, `fase12-jamaica-anden-centro-dia.png` |
| 4 | Presupuesto dentro de límite | N3: **cumplido** (piezas por bloque de vía y estación bajo 2 000; JAM: bloque más denso JAM-02-cercana con 20 375 triángulos, 34 % de 60 000). Cuadros por segundo: **pendiente** (paso 4) | `evidencia/fase-12/presupuestos.md` (regenerado con JAM), `tests/escena/escena13.prueba.luau` |

**Qué se construyó:**

- Datos: ADN de juego de Jamaica (paleta, materiales, cubierta de lucernario, columnas, rasgos y
  provisionales), con la familia y el ícono nuevos en el validador del importador.
- `GeometriaRebanada.tramoCorto` (tramo de paso con dos portales), segundo portal en
  `GeneradorVia`, familia `CuatroElevada` (paneles bajos naranja, banda cian, cubierta con franjas
  translúcidas y luminarias, letreros con mazorca, escaleras eléctricas, torniquetes,
  correspondencia cerrada, conos de vista híbridos) y `Escena13` (viaducto, estación, suelo,
  avenida gris de respaldo y ciudad JAM por mallas).
- Tren de paso: `TrenPaso` (puro), `ServicioTrenPaso` (fija el origen de tiempo) y
  `TrenPasoCliente` (librea provisional con frentes cian), sin tocar `GrafoVia` ni
  `ServicioTrenes`.
- Ciudad de mercado: corredor JAM remapeado sobre la Línea 4, 13 naves del Mercado de Jamaica,
  112 puestos de flores de colores alrededor y la escultura de concreto con tubos rojos (silueta
  provisional); tráfico y personas de Congreso de la Unión en el cliente.
- Menú de pruebas: «Ir a Jamaica · Línea 4» y «Volver a Pantitlán» (textos de la sección 11 ya
  existentes). Config nueva: `GenerarEscena13`.

**Costo de la vista lejana y recomendación para las estaciones elevadas:** el horizonte es uno solo
para toda la red (136 852 triángulos en 97 piezas, persistente) y no crece con las estaciones. Lo
que cuesta por estación elevada es su capa cercana y media: en Jamaica 55 019 triángulos en 84 piezas
(bloque más denso 20 375). Recomendación para la red: cada estación elevada lleva su corredor de
±1.5 km (capa cercana de 300 m y media hasta 1.5 km) y comparte el horizonte; en gama baja, el
cielo de respaldo. Se mide en Studio (paso 4) y se cierra en la Fase 18.

**Pruebas:** 167 de Lune (12 nuevas: 7 de la escena y 5 del tren de paso) y las de datos en verde;
StyLua y Selene sin avisos; `rojo build` correcto; luau-lsp sin errores en los archivos de la fase;
reproducibilidad del pipeline de ciudad en verde.

**Para el dueño (§9, sin bloquear):** ¿se reconoce como estación elevada de la Línea 4? ¿El
horizonte convence?

**Deuda conocida:** la Línea 4 baja a superficie en Candelaria, pero los segmentos de la base la
marcan elevada completa (en el tramo corto de Jamaica no influye); la forma y la posición de la
escultura son provisionales; el tren de paso no se aborda (fuera del alcance: «jugar la Línea 4
completa»); paneles y colores son de familia (Fray Servando) hasta tener foto del andén de Jamaica.
