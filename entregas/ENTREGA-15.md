# Entrega 15 — Fase 10: Eventos (lluvia e inundación, objeto en vías)

**Fecha:** 2026-12-16 · **Paquete:** `entrega-15.bundle` (todas las ramas; incluye 04 a 14) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/09b-capacitacion` | Igual que en las entregas 04 a 14 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-14.md` |
| `fase/10-eventos` | **Fase 10 completa en la nube:** lluvia con inundación en la Línea A y objeto en vías, con su máquina de estados, activación aleatoria y manual, efectos en el servicio, el conductor y las misiones, anuncios y visuales | Subir, abrir un PR **hacia `fase/09b-capacitacion`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-15.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/10-eventos`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 14, hazlos primero.
> - Abre un PR de `fase/10-eventos` hacia `fase/09b-capacitacion` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-15.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 10 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-10/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-15.bundle` con `git bundle create vuelta-15.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/10-eventos`: `rojo serve` y Play.

1. **Lluvia (criterio 2).** Menú de pruebas → «Activar lluvia». Graba desde el andén de Agrícola
   Oriental y luego viajando en un tren hacia Pantitlán:
   - pantallas: «Servicio lento por lluvia en Línea A» (alterna con la llegada) y, al final,
     «Servicio restablecido en Línea A»;
   - cielo nublado, gotas al aire libre que se apagan bajo techo, andén mojado, tráfico más lento;
   - el agua sube en la trinchera a la salida del túnel de Pantitlán y el tren pasa despacio
     salpicando (solo ahí).
   - Como conductor: «Velocidad reducida por agua en la vía», radio de marcha de seguridad y
     adherencia mojada (patina si acelera de más).
2. **Objeto en vías (criterio 3).** «Activar objeto en vías» con trenes automáticos: el tren se
   detiene antes, llega el trabajador con chaleco, retira el objeto y el tren sigue. Luego como
   conductor (turno de ida): una vez frena a tiempo («Paraste a tiempo…», puntos de Eventos) y otra
   no frenes (emergencia automática y penalización, sin falta de frenazo).
3. **Cuadros por segundo con lluvia (criterio 4).** Emulador de gama baja en el andén de Agrícola
   Oriental: FPS sin lluvia y con lluvia (la caída debe ser menor a 15 %). Si no se cumple, baja
   `Rate` del emisor en `EventosCliente`.
4. Anota cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

¿Se entiende qué pasa en cada evento solo por las pantallas y el HUD?

## Informe de cierre de la Fase 10

**Criterios de aceptación** (`docs/fases/fase-10-eventos.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.7 | **Cumplido** (7 pruebas): transiciones y un evento a la vez; frecuencia aleatoria por minuto de juego; factor de velocidad solo en el segmento; recompensa con evento y hora límite intacta; el objeto nunca dentro de la distancia de frenado; el automático para antes y sigue tras el retiro; el conductor gana al parar a tiempo y pierde al entrar (sin frenazo) | `tests/compartido/fase10.prueba.luau` |
| 2 | Lluvia: anuncios, agua visible, velocidad reducida solo en el segmento | N1: **cumplido**. N6: **pendiente de Studio** | Paso 1 |
| 3 | Objeto: el automático para y espera; puntos del conductor | N1: **cumplido**. N6: **pendiente** | Paso 2 |
| 4 | Lluvia sin caída de FPS mayor al 15 % en gama baja | **Pendiente de Studio** | Paso 3 |
| 5 | Capturas N4 del agua en su nivel máximo | **Cumplido** | `evidencia/fase-10/fase10-agua-maxima.png`, `fase10-agua-cerca.png`, `fase10-objeto-en-via.png` |

**Qué se construyó:**

- **Puros:** `Eventos` (estados, activación por minuto de juego, colocación segura del objeto,
  efectos y serializado); zonas de velocidad en `GrafoVia`; objetos en la vía en `MotorTrenes`
  (fin de autoridad del automático, emergencia del conductor); respuesta a eventos en
  `Calificacion` (componente «Eventos») y en `SesionConductor`; `ModeloEventos` (agua por tramos,
  objeto con zona marcada y trabajador).
- **Servidor:** `ServicioEventos` (1 Hz con el reloj del juego, `EventoActivo` en JSON, avisos,
  marcha de seguridad del PCC y registro para el conductor) y los botones del menú de pruebas.
- **Cliente:** `EventosCliente` (lluvia, nubes y tormenta con `Luz`, agua, salpicaduras, andén
  mojado, tráfico más lento, objeto y trabajador), pantallas de andén con el evento y HUD del
  conductor.

**Ajuste importante:** las probabilidades de `Config` (0.02 y 0.03 por minuto de juego) ponían
lluvia casi todo el tiempo con el día de 40 minutos. Bajaron a 0.0006 (lluvia en ≈ 1 de cada 3
sesiones de 20 minutos) y 0.001. **Decisión del dueño:** lluvia en 1 de cada 3 sesiones.

**Errores que las pruebas encontraron y se corrigieron:** el objeto caía lejos de los trenes y se
retiraba antes de que alguno llegara; ahora aparece delante de un tren en marcha, más allá de su
distancia de frenado y de la vista del conductor.

**Pruebas:** 129 de Lune (7 nuevas) y las de datos en verde. StyLua y Selene sin avisos;
`rojo build` correcto; luau-lsp sin errores en los archivos de la fase.

**Costo de la lluvia en celular:** no medido en la nube (paso 3). Palancas: `Rate` del emisor
(900 a intensidad máxima), tamaño del volumen (160 × 160 studs) y tramos de agua (21).

**Deuda conocida:** sonido de la lluvia (Fase 16, gancho listo); el agua es de piezas, no de
Terrain; animación del trabajador por código; eventos de otras líneas (después de la rebanada).
