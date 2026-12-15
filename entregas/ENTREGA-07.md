# Entrega 07 — Fase 03: escala en gris

**Fecha:** 2026-12-15 · **Paquete:** `entrega-07.bundle` (todas las ramas; incluye 04 a 06) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas`, `fase/01-datos-v2`, `fase/02-nucleo` | Igual que en las entregas 04 a 06 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-06.md` |
| `fase/03-escala-gris` | **Fase 03 completa en la nube:** vía en gris de A y 9, andenes, pasillo A–9, ciudad de cajas en dos hipótesis, tren simple con plataforma móvil, tráfico del cliente, menú de pruebas ampliado, mediciones y 24 capturas | Subir, abrir un PR **hacia `fase/02-nucleo`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-07.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae las ramas `fase/00-herramientas`, `fase/01-datos-v2`, `fase/02-nucleo` y
> `fase/03-escala-gris` y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 06, hazlos primero (instrucciones
>   en `entregas/ENTREGA-04.md` a `ENTREGA-06.md`).
> - Abre un PR de `fase/03-escala-gris` hacia `fase/02-nucleo` con la sección «Informe de cierre»
>   de `entregas/ENTREGA-07.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 03 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-03/studio/` (con `resultado.md`) y súbelos a
>   `fase/03-escala-gris`.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR (qué paso falló y su mensaje).
>
> Al terminar, crea `vuelta-07.bundle` con `git bundle create vuelta-07.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/03-escala-gris`: `rojo serve`, conectar y darle Play (solo). En la consola, sin
errores: `Config.validar OK`, `Escena 03 con F = 2, hipótesis A (… s)` y, cada vez que el tren
llega a una parada, una línea `[MEDICION] F = 2 tramo … simulado … s, reloj del servidor … s`.

1. **Viaje de pie (criterios 1 y 4).** Apareces en el vestíbulo de Pantitlán A. Baja al andén,
   espera el tren (sale cada ciclo tras 60 s en la terminal), súbete y viaja **de pie** hasta el
   portal y de regreso. Menú → «Iniciar recorrido medido» reinicia el tren en Pantitlán y te lleva
   al andén. Graba un video corto (la escala ya está fijada en F = 2). Anota:
   - si el personaje resbala al arrancar, a velocidad máxima o al frenar;
   - si la pantalla se funde a negro con «El tren continúa fuera de la rebanada de prueba» al
     entrar al portal y si regresas en el mismo carro;
   - si puedes salir por las puertas en marcha (no deberías) y entrar con el tren detenido.
2. **Tiempos del servidor (criterio 2).** Copia de la consola las líneas `[MEDICION]` de un ciclo
   completo (simulado con F = 2: 71.5, 51.0 y 33.3 s de ida).
3. **Transbordo a pie (criterio 2).** Desde el pie de la escalera del andén de Pantitlán A, camina
   por el vestíbulo y el pasillo hasta el andén de la Línea 9. Mide el tiempo (cronómetro o
   «Registrar medición» al salir y al llegar). Simulado con F = 2: 40.5 s.
4. **Tráfico (criterio 5).** En Agrícola Oriental mira la Calz. Zaragoza: coches en ambos sentidos
   sin cruzarse. Video corto.
5. **Celular (criterio 6).** Emulador de dispositivo, un Android de gama baja de la lista de
   Studio. Anota los cuadros por segundo en Pantitlán, Agrícola Oriental y Canal de San Juan con la
   hipótesis A (si da tiempo, también la B).
6. **Capturas reales** de las cuatro cámaras: cabina al salir del
   túnel, andén de Agrícola Oriental hacia Zaragoza, andén de Canal de San Juan con el puente del
   Periférico y andén de la Línea 9 hacia el oriente.
7. **Hipótesis B.** Menú → «Cambiar hipótesis de ciudad», repite una captura desde el tren.
8. Anota en `resultado.md` cualquier error de consola con su mensaje completo y cuánto tarda la
   regeneración al cambiar de escala.

## Guía de celular (para el dueño)

1. Abre el lugar de pruebas publicado (o la copia de equipo) en tu celular.
2. Viaja de Pantitlán a Canal de San Juan de pie mirando por la ventana.
3. Anota: ¿se siente corto, correcto o largo? ¿La ciudad parece maqueta? ¿Se traba?

## Informe de cierre de la Fase 03

**Criterios de aceptación** (`docs/fases/fase-03-escala-en-gris.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Viaje completo Pantitlán → portal → Pantitlán en las 3 escalas sin errores | N3: **cumplido** (dos ciclos simulados por escala, escena generada sin errores en 3 escalas × 2 hipótesis). N6: **pendiente** | `fase03.prueba.luau`, `escena03.prueba.luau`; pasos 1 y 2 de Studio |
| 2 | Tabla de mediciones completa por escala | N3: **cumplido**. Columnas N6 (tiempos del servidor y transbordo medido): **pendientes** | `evidencia/fase-03/mediciones.{json,md}` |
| 3 | Capturas N4 de 4 cámaras × 3 escalas × 2 hipótesis | **Cumplido:** 24 PNG | `evidencia/fase-03/fase03-F*-*.png` |
| 4 | El jugador de pie no resbala a velocidad máxima ni al frenar | Implementado (plataforma móvil del cliente). **Pendiente de Studio** | Paso 1 de Studio |
| 5 | Tráfico en ambos sentidos de Zaragoza sin cruzarse | N1 y N4: **cumplido** en las calzadas principales (los retornos cortos sí se cruzan a nivel: sin semáforos todavía). N6: **pendiente** | `fase03.prueba.luau`, capturas, paso 4 de Studio |
| 6 | Cuadros por segundo con el emulador de celular de gama baja | **Pendiente de Studio** | Paso 5 |
| 7 | Decisión del dueño registrada y escalas descartadas retiradas de `Config` | **Cumplido:** F = 2, hipótesis A, 9 carros (2026-12-15) | `docs/decisiones.md`, `Config.luau` |

**Mediciones N3:**

| Medición | F = 1.5 | F = 2 | F = 2.5 |
|---|---:|---:|---:|
| Pantitlán → Agrícola Oriental (s) | 85.4 | 71.5 | 63.1 |
| Agrícola Oriental → Canal de San Juan (s) | 61.7 | 51.0 | 44.6 |
| Canal de San Juan → portal (s) | 37.0 | 33.3 | 30.9 |
| Transbordo Pantitlán A → 9 a pie (s) | 54.5 | 40.5 | 32.1 |
| Partes de la escena, hipótesis A / B | 9 730 / 14 031 | 9 243 / 13 688 | 8 911 / 13 437 |
| Bloque mayor, hipótesis A | 1 978 (vía LA-01–02) | 1 781 | 1 650 |
| Bloque mayor, hipótesis B | 1 978 (vía LA-01–02) | 1 788 (ciudad LA-01–02) | 1 778 (ciudad LA-01–02) |
| Bloques sobre el presupuesto de 2 000, A / B | 0 / 0 | 0 / 0 | 0 / 0 |
| Distancia máxima al origen (studs) | 27 054 | 20 734 | 16 191 |

Tiempos con FM-86 (1.0 m/s² en aceleración y frenado), 70 km/h y 30 km/h en el cruce de
Pantitlán; Pantitlán → Agrícola incluye la salida lenta por la terminal.

**Decisión del dueño (2026-12-15): F = 2, hipótesis A y 9 carros**, como se recomendó. Las
escalas 1.5 y 2.5 se retiraron de `Config`; las mediciones y capturas de las tres quedan como
evidencia de la comparación.

| Decisión | Elegido | Por qué |
|---|---|---|
| F | **2** | Los dos tramos quedan en 71 y 51 s, dentro del objetivo de 45–75 s. Con 1.5, Pantitlán → Agrícola pasa de 85 s; con 2.5 quedan 3 tramos inviables en otras líneas (Fase 02) |
| Tiempo objetivo entre estaciones | 45–75 s | Se cumple con F = 2 sin tocar la velocidad (H-07) |
| Hipótesis de ciudad | **A** | La B pone cajas pegadas al andén y encima de Zaragoza (efecto maqueta) y usa unas 4 400 partes más; la A tiene la sección real de la calle junto al tren. Compara las capturas `-A-` y `-B-` |
| Largo de tren | 9 carros | Llena el andén de 150 m |

**Qué se construyó:**

- **Datos:** `tools/datos/ciudad.py` genera `datos/ciudad/rebanada.json` y `DatosCiudad.luau`
  (9 439 edificios: 3 460 de OSM y 5 979 sintéticos; 300 vialidades del corredor con el puente
  del Periférico).
- **Compartido:** `GeometriaRebanada`, `CinematicaSimple` (tren 1D determinista con portal de
  retorno y cruce delantero), `MapeoCiudad` (hipótesis A y B, raleo por prioridad),
  `RutaPasillo`, `ModeloTren` (caja gris con ventanas recortadas y bloqueos de puertas) y
  `Trafico` (carriles por sentido, sin estado). `MapeoCiudad` además despeja la vía y los
  andenes.
- **`Traza`:** entreeje variable para andenes isla y la terminal de tres vías, y extensión en
  recta más allá de los extremos.
- **Servidor:** `GeneradorVia` (losa, rieles, durmientes en andenes, túnel, trinchera, malla,
  viaducto, catenaria de la A, portales), `GeneradorAndenes` (laterales, isla y tres vías con
  escaleras, pasarelas y vestíbulos), `GeneradorPasillo`, `GeneradorCiudad` (suelo con huecos,
  calles, puentes y edificios), `Escena03` y `TrenSimple`.
- **Cliente:** `TrenesCliente` (dibujo, plataforma móvil y fundido del portal) y
  `TraficoCliente` (reserva de 60 coches).
- **Menú de pruebas:** cambiar la hipótesis de ciudad e iniciar un recorrido medido.
- **Config:** 18 variables nuevas (dimensiones del carro, andenes, catenaria, túnel, viaducto,
  escaleras, pasillo y tráfico).

**Errores que las pruebas encontraron y se corrigieron:**

1. La traza no se extendía más allá de su primer punto: la cola detrás de Pantitlán y cinco
   carros del tren colapsaban en un punto.
2. Fuera de la traza el tipo de segmento caía en «superficie»: aparecía un portal de túnel dentro
   de la estación Pantitlán.
3. El avance mínimo del tren al llegar rebasaba la aceleración al arrancar.
4. Los vehículos de un carril se alcanzaban al dar la vuelta.
5. Medias manzanas sintéticas fuera del radio de la capa media.
6. En el nodo de Pantitlán, edificios ubicados respecto a una línea caían sobre el andén de la
   otra (tapaban la vista de la Línea 9); ahora el mapeo despeja la vía y los andenes de ambas.

**Pruebas:** 61 de Lune (N1 y N3; con la escala fijada, la escena se prueba con F = 2 en las dos
hipótesis; antes de la decisión fueron 81 con las tres escalas) y 27 de datos (N2), todas en
verde. StyLua
y Selene sin avisos; `rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), la CI en GitHub y el análisis de tipos
estricto con luau-lsp (solo corre en la CI).

**Deuda conocida:**

- Durmientes en barras solo en andenes; el resto de la losa va lisa hasta tener textura.
- Los retornos y cruces del tráfico se cruzan a nivel sin semáforos (vista-ciudad §4.1 completo
  llega con la ciudad).
- Las vialidades conservan su ancho real también en la hipótesis B.
- `DatosCiudad.luau` pesa unos 800 KB; si la ciudad crece conviene partirlo por bloque.
- El tren simple es desechable: la Fase 04 lo reemplaza.
