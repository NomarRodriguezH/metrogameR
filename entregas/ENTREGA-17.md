# Entrega 17 — Fase 12: Ciudad integrada en Línea A y Pantitlán L9

**Fecha:** 2026-12-16 · **Paquetes:** `entrega-17.bundle` (todas las ramas; incluye 04 a 16) y
`ciudad-assets-17.tar.gz` (paquetes glTF para importar y cielos a 1024 px; no va al repositorio) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/11-pipeline-ciudad` | Igual que en las entregas 04 a 16 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-16.md` |
| `fase/12-ciudad-la` | **Fase 12 en la nube:** integración de la ciudad de mallas (se activa cuando Studio guarda los modelos importados), tráfico de calle con semáforos, personas, luz de ciudad (aire limpio tras la lluvia, ventanas de noche, cielo de respaldo por zona), referencias 9.3 y presupuestos | Subir, abrir un PR **hacia `fase/11-pipeline-ciudad`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

**Sin los modelos importados el juego funciona igual que antes** (ciudad de cajas, tráfico de
cajas sobre los carriles nuevos). La ciudad de mallas aparece en cuanto existan los `.rbxm` del
paso 1.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-17.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/12-ciudad-la`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 16, hazlos primero.
> - Abre un PR de `fase/12-ciudad-la` hacia `fase/11-pipeline-ciudad` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-17.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Descomprime `ciudad-assets-17.tar.gz` fuera del repositorio (por ejemplo en
>   `C:\metrogame-assets\17\`).
> - Haz la verificación en Studio de la Fase 12 (sección de abajo). Los `.rbxm` del paso 1 y los
>   ids del paso 3 sí van a la rama (commit propio). Guarda capturas, videos y resultados en
>   `evidencia/fase-12/studio/` (con `resultado.md`) y súbelos.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-17.bundle` con `git bundle create vuelta-17.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/12-ciudad-la`, un lugar abierto con `rojo serve` y **guardado en Roblox** (los
assets se suben a la cuenta del dueño).

1. **Importar la ciudad.** Para cada archivo de `paquetes/` (`LA-cercana.glb`, `LA-media.glb`,
   `L9-cercana.glb`, `L9-media.glb`, `horizonte-banda2.glb`, `horizonte-banda3.glb`,
   `vehiculos.glb`): Importar 3D, con «Fusionar mallas» **apagado** y las demás opciones por
   defecto. Cada importación crea un Model con MeshParts (el horizonte tarda más). Sin moverlo,
   clic derecho → «Guardar en archivo» como `.rbxm` con el mismo nombre en
   `assets/roblox/ciudad/` (los seis de ciudad) y `assets/roblox/vehiculos/` (`vehiculos.rbxm`).
   Borra los Models del Workspace: Rojo los pone en `ServerStorage.CiudadImportada` y
   `ReplicatedStorage.VehiculosImportados`. Anota cualquier malla que el importador rechace.
2. **Ventanas de noche.** Sube `assets/ciudad/atlas/ventanas_noche.png`. En la barra de comandos,
   con `ServerStorage.CiudadImportada` ya cargado, agrega a cada MeshPart cuyo nombre contenga
   `fachada` un `SurfaceAppearance` llamado `Ventanas` con `EmissiveMaskContent` = la imagen subida y
   `EmissiveTint` cálido (255, 214, 140); `EmissiveStrength` 0. Vuelve a guardar esos `.rbxm`.
3. **Cielos.** Sube las 6 imágenes de `assets/ciudad/cielo-prueba/` y ponlas en un `Sky`
   (`SkyboxFt` = Ft.png, etc.); mira hacia −Z y anota qué rótulo ves y si alguno sale girado.
   Fija `OrientacionCieloGrados` en `Config`. Luego sube las 42 imágenes de `cielos-1024/`
   (`<familia>/<base>/<cara>.png`) y pon en `Config.CielosRespaldo` los seis ids de cada variante
   en el orden `Ft,Bk,Lf,Rt,Up,Dn`.
4. **Viaje como pasajero** de Pantitlán a Canal de San Juan a las 08:00, 13:00 y 21:00 (menú de
   pruebas → hora), grabado. Revisa: Zaragoza con tráfico en ambos sentidos, semáforos (se
   detienen y arrancan por eje), embotellamiento en hora pico, puente del Periférico con coches
   arriba, ventanas y faros de noche, personas cruzando con el verde y formadas en los paraderos.
5. **Andén de L9 mirando al poniente:** capturas con calidad gráfica 1, 5 y 10 (con calidad 1 debe
   verse al menos el cielo de respaldo). Compara con `fase12-l9-anden-poniente-dia.png`.
6. **Comparación con foto (criterio 1):** captura desde la cabina en Agrícola Oriental y en Canal de
   San Juan junto a una foto con licencia (las fichas de `datos/estaciones.csv` citan las de
   Wikimedia Commons); súbelas lado a lado.
7. **Rendimiento:** emulador de gama baja recorriendo el tramo con tráfico (cuadros por segundo,
   tabla) y MicroProfiler con tráfico al máximo: tiempo de `TraficoCliente` y `PersonasCliente`
   por cuadro.
8. Anota cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

En tu celular, viaja por el tramo de día y de noche. ¿Se reconoce la zona? ¿Se ve viva? ¿Se traba?

## Informe de cierre de la Fase 12

**Criterios de aceptación** (`docs/fases/fase-12-ciudad-linea-a.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Capturas desde el tren en Agrícola Oriental y Canal de San Juan, y desde el andén de L9, comparadas con foto | N4: **cumplido** con renders de la escena integrada (bandas 0 a 3, tráfico, día y noche). Comparación con foto y N6: **pendiente de Studio** (paso 6) | `evidencia/fase-12/fase12-*-dia.png` y `*-noche.png` |
| 2 | Tráfico en ambos sentidos sin cruces imposibles; hora pico más densa que valle | N1: **cumplido** (4 min simulados: nadie se encima, 0 conflictos entre ejes, ambos sentidos de Zaragoza, cupo de hora pico mayor). N6: **pendiente** (paso 4) | `tests/compartido/fase12.prueba.luau` |
| 2b | Personas en banquetas, cruces y paraderos sincronizadas con los semáforos; cero tráfico de red | N1: **cumplido** (nadie a media calle sin su verde, filas junto a los paraderos y el CETRAM, ningún `FireServer`/`RemoteEvent` en tráfico ni personas). N6: **pendiente** | mismo archivo |
| 3 | Horizonte visible desde L9 en calidad gráfica baja (al menos el cielo de respaldo) | **Pendiente de Studio** (pasos 3 y 5). Cielos renderizados: 7 variantes × 6 caras a 1024 px | `ciudad-assets-17.tar.gz` (`cielos-1024/`) |
| 4 | Referencias de la sección 9.3 con su estado y fuente | **Cumplido**: las 4 de §9.3 y las 5 de la Fase 12 confirmadas en datos y modeladas; no confirmados registrados | `evidencia/fase-12/referencias-9.3.md` |
| 5 | Cuadros por segundo en gama baja con tráfico | **Pendiente de Studio** (paso 7) | — |
| 6 | Presupuestos por bloque | **Cumplido (N3)**: todos dentro; bloque más denso LA-06-cercana (26 839 triángulos, 45 % de 60 000) | `evidencia/fase-12/presupuestos.md`, `tests/escena/ciudad12.prueba.luau` |

**Qué se construyó:**

- **Integración:** paquetes `.glb` (`tools/ciudad/paquetes.py`, verificados de ida y vuelta: 424
  objetos con su nombre, centro y triángulos); `CiudadMallas` (puro) e `IntegracionCiudad`
  (servidor), llamados desde `Escena03`: clonan las MeshParts importadas a su lugar, sin física ni
  sombra, un Model atómico por bloque, el horizonte persistente, y retiran las cajas grises que
  reemplazan. Prueba N3 con importación simulada, incluida la alineación con la vía del juego
  (paraderos a 26 m ± 6 m de la traza de `Traza`).
- **Tráfico** (`TraficoCalle` + `TraficoCliente`): semáforos de dos ejes con todo rojo, seguimiento,
  conexiones, densidad por franja, lluvia y faros; modelos importados o cajas con sus medidas;
  `BulkMoveTo` cada cuadro cerca y cada 3 lejos. Con otra escala, el tráfico gris de la Fase 03.
- **Personas** (`PersonasCalle` + `PersonasCliente`): caminantes, cruces generados en cada
  semáforo, filas en paraderos y andenes del CETRAM, paraguas y paso rápido con lluvia, siluetas
  a distancia.
- **Luz** (`CiudadLuz` + `Luz.client`): aire limpio tras la lluvia, cielo de respaldo por zona y hora
  (cuando estén los ids) y ventanas emisivas de noche.
- **Pipeline:** calles densificadas (faltaba un arroyo de Zaragoza), sin pilas ni torres sobre la
  vía, carriles del Periférico a 13.6 m, Deportivo Leandro Valle, horizonte sin duplicar las bandas
  del corredor y su alfombra 0.5 studs bajo el suelo.
- **Config nuevas:** `HorizonteSLIM`, `VelocidadesPorTipoVia`, `CicloSemaforoSegundos`,
  `DensidadTraficoPorFranja`, `DensidadPersonasPorFranja`, `RadioPersonasStuds`,
  `DistanciaTraficoLejanoStuds`, `DistanciaSeguimientoMetros`, `TiempoSeguimientoSegundos`,
  `DesaceleracionTraficoMS2`, `CielosRespaldo`, `OrientacionCieloGrados`,
  `DuracionAireLimpioSegundos`, `ReduccionBrumaAireLimpio`, `IntensidadVentanasNoche`.

**Costo de la ciudad por kilómetro** (con las calles completas): Línea A 88 063 triángulos en
3.66 km (24 000 por km, 59 piezas por km); L9 41 650 en 1.2 km. El horizonte, común a toda la red:
136 852 triángulos en 97 piezas.

**Pruebas:** 155 de Lune (17 nuevas de la Fase 12 y 9 de integración) y las de datos en verde;
StyLua y Selene sin avisos; `rojo build` correcto; luau-lsp sin errores en los archivos de la fase.
Reproducibilidad del pipeline (`prueba_ciudad.py`) en verde tras regenerar.

**Para el dueño (§9, sin bloquear):** ¿se reconoce la zona? y la densidad de tráfico (se ajusta con
`DensidadTraficoPorFranja` y `CantidadTraficoVisible`).

**Deuda conocida:** la importación es manual (7 archivos y 49 imágenes; si el dueño quiere
automatizarlo, Open Cloud con una clave suya); anuncios genéricos (§9.4) para la fase de arte;
tráfico sin vuelta a la izquierda ni carriles de giro (los carriles siguen la geometría de OSM);
las personas no esquivan entre sí.
