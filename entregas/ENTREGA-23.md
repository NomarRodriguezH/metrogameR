# Entrega 23 — Fase 18: Rendimiento y endurecimiento

**Fecha:** 2026-12-16 · **Paquete:** `entrega-23.bundle` (todas las ramas; incluye 04 a 22) · **De:**
Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/17-hud` | Igual que en las entregas 04 a 22 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-22.md` |
| `fase/18-rendimiento` | **Fase 18 en la nube:** carga lógica de 30 jugadores medida; estado de cabina en diferencias (menos red); reporte de presupuestos por bloque; sombras en la mitad de las luminarias de Auditorio; guardado robusto (reintentos, salida a mitad de carga, cambio rápido de servidor, cierre del servidor que guarda a todos) | Subir, abrir un PR **hacia `fase/17-hud`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-23.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/18-rendimiento`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 22, hazlos primero.
> - Abre un PR de `fase/18-rendimiento` hacia `fase/17-hud` con la sección «Informe de cierre» de
>   `entregas/ENTREGA-23.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Sigue el «Guion de medición» de abajo, paso a paso. Guarda las tablas y capturas en
>   `evidencia/fase-18/studio/` (con `resultado.md`) y súbelas a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-23.bundle` con `git bundle create vuelta-23.bundle --all` y dime dónde
> quedó.

## Guion de medición en Studio (§7)

Repetirlo igual en cada corrida para que los números se puedan comparar. Rama
`fase/18-rendimiento`, `rojo serve`, la ciudad importada (`ciudad-assets-20.tar.gz`) y el audio
(`audio-21.tar.gz`) si ya están. Anota todo en una tabla en `resultado.md`.

1. **Preparación:** cierra otros programas. *File → Studio Settings → Rendering*: modo de gráficos
   automático. En el menú de pruebas: «Forzar hora pico» y «Activar lluvia».
2. **Carga inicial:** con un cronómetro, desde Play hasta ver la pantalla inicial. Tres veces;
   anota el promedio (objetivo ≤ 25 s en gama media).
3. **Pasajero, tramo completo:** «Soy pasajero», acepta una misión a Canal de San Juan, sube en
   Pantitlán y viaja hasta Canal de San Juan. Con *View → Stats* (o Shift+F5) anota cuadros por
   segundo promedio y mínimo, y con la consola (F9 → *Memory*) la memoria total y por categoría
   (*PlaceMemory*, *Graphics*, *Physics*, *Sounds*).
4. **Conductor:** «Soy conductor», un turno de ida con FM-86; mismas anotaciones. Repite con la
   vista exterior (C) en el tramo de superficie.
5. **Emulador de gama baja:** *Test → Device* con un teléfono de gama baja y calidad de gráficos
   1, 2 y 3 (*Escape → Settings → Graphics Quality*). Repite los pasos 3 y 4 en cada calidad.
6. **MicroProfiler:** Ctrl+F6 en el cliente durante el paso por Agrícola Oriental (lluvia y hora
   pico); guarda un volcado (*Dump*) del cliente y otro del servidor (*View → MicroProfiler* en la
   ventana del servidor). Anota el tiempo de *Heartbeat* del servidor (el paso de la simulación).
7. **Red:** en la consola del servidor, *Network* → bytes recibidos por cliente durante 60 s de
   viaje (objetivo ≤ 4 KB/s por jugador). Hazlo como pasajero y como conductor.
8. **Varios clientes:** *Test → Clients and Servers*, servidor local con el máximo de clientes que
   aguante tu equipo (empieza con 4). Repite los pasos 6 y 7 y anota si los trenes dan tirones.
9. **Horizonte:** en Jamaica, compara cuadros por segundo con el horizonte SLIM, Persistent y solo
   cielo (vista-ciudad §6.3; Config `HorizonteSLIM`).
10. **Auditorio:** cuadros por segundo en el andén profundo, en el emulador de gama baja, con
    `LucesConSombraCadaN` = 1 (todas con sombra) y = 2 (actual).
11. **Streaming:** repite el paso 3 con `Workspace.StreamingMinRadius` = 64 (por omisión) y = 192;
    anota si aparecen huecos de ciudad desde el tren y la memoria.
12. **Robustez:** con el guardado de Studio activado, completa una misión y cierra el juego a
    media carga; vuelve a entrar y revisa que los pesos estén. Entra con la misma cuenta en dos
    clientes y revisa el aviso de sesión duplicada.

## Guía de celular (§8)

Un minuto por dispositivo, en un celular de gama media y en uno de gama baja:

1. Abre la consola de desarrollador (en celular: menú de Roblox → *Settings* → *Developer Console*).
2. Recorre Pantitlán → Canal de San Juan como pasajero.
3. Anota los cuadros por segundo y la memoria que muestra, con el modelo del celular.

## Informe de cierre de la Fase 18

**Criterios de aceptación** (`docs/fases/fase-18-rendimiento.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Reporte de presupuestos por bloque | **Cumplido (N3)**: 4 escenas, todos los bloques dentro de `Config`; el más denso, LA-06-cercana con 31 546 triángulos | `evidencia/fase-18/presupuestos.md`, `tools/rendimiento/presupuestos.luau` |
| 2 | Carga lógica de 30 jugadores estable | **Cumplido (N1)**: 30 min de juego con lluvia y hora pico, paso estable y red dentro del objetivo | `evidencia/fase-18/carga.md`, `tests/compartido/fase18_carga.prueba.luau` |
| 3 | Emulador de gama baja dentro del objetivo en el tramo completo | N6: **pendiente de Studio** (guion, paso 5) | — |
| 4 | Celular real de gama media y baja | N7: **pendiente del dueño** (guía) | — |
| 5 | Pruebas de robustez de guardado | **Cumplido (N1)**: 8 pruebas (reintentos, salida a mitad de carga, guardado fallido, cambio rápido de servidor, robo de sesión, cierre del servidor). N6: **pendiente** (guion, paso 12) | `tests/compartido/fase18_guardado.prueba.luau` |

**Tabla de rendimiento (nube).** Carga lógica, 30 minutos de juego (CPU de Luau en Lune; el
servidor real se mide en Studio):

| Corrida | Paso promedio | Paso p99 | B/s pasajero | B/s conductor |
|---|---:|---:|---:|---:|
| 30 jugadores · lluvia · hora pico | 0.46 ms | 1.34 ms | 1498 | 2508 |
| 30 jugadores · sin lluvia · hora valle | 0.57 ms | 1.84 ms | 1505 | 2509 |
| 1 jugador (referencia) | 0.47 ms | 1.44 ms | 1510 | 1510 |
| 30 jugadores · lluvia · pico · cabina sin diferencias (antes) | 0.50 ms | 1.50 ms | 1498 | 8383 |

Presupuestos por escena (N3):

| Escena | Instancias | Triángulos | Luces (con sombra) |
|---|---:|---:|---:|
| Escena03 | 6226 | 372233 | 66 (0) |
| Escena13 | 1106 | 71897 | 38 (0) |
| Escena14 | 1412 | 16724 | 24 (12) |
| Escena15 | 2388 | 126934 | 42 (0) |

**Optimizaciones, cada una medida antes y después:**

| Cambio | Antes | Después |
|---|---:|---:|
| Estado de cabina en diferencias (`EstadoDelta`) | ~6.9 KB/s por conductor | ~1.0 KB/s |
| Sombras en una de cada dos luminarias de Auditorio | 24 luces con sombra | 12 |
| Vía contada por celdas de 500 m (antes, un solo «bloque» de varios km) | 2 576 instancias en un bloque (fuera de presupuesto) | ningún bloque fuera |

**Lo que no se alcanzó o no se pudo medir y por qué:** cuadros por segundo, memoria y carga
inicial solo se miden en Studio y en celulares (N6, N7); no hay servidor real con clave (N5). Los
radios de streaming no se cambiaron sin medir (paso 11 del guion). Con la rebanada de 7 trenes,
solo 2 conductores tienen turno a la vez; los demás esperan tren en la terminal.

**Pruebas:** 213 de Lune (11 nuevas) y 48 de datos (2 nuevas) en verde; StyLua y Selene sin avisos;
`rojo build` correcto.

**Para el dueño (§9):** aceptar los objetivos propuestos (45/30 cuadros por segundo en gama
media, 30/20 en gama baja, memoria ≤ 1.2 GB / 800 MB, carga ≤ 25 s, red ≤ 4 KB/s) o cambiarlos
tras la primera medición.
