# Metro CDMX: Hora Pico — Flujo de trabajo

Adaptado del flujo de FishEvolutionTurbo a este proyecto. Claude trabaja en la nube y no tiene
Roblox Studio, así que hay una pieza nueva: la **sesión Studio** en tu PC con Windows.

Tú intervienes solo en las **puertas de aprobación** (§3). Todo lo demás Claude lo decide, lo
construye, lo prueba y lo documenta solo.

Documentos relacionados:

- [Core V1](core-v1.md): qué es el juego.
- [Requerimientos de la rebanada](requerimientos-rebanada-prueba.md): alcance y textos.
- [Resolución de huecos](resolucion-huecos.md): manda sobre los requerimientos.
- [Plan de fases](plan-de-fases.md): en qué orden.
- [Pruebas en la nube](pruebas-en-la-nube.md): cómo se verifica sin Studio.

---

## 1. Principios

1. **La especificación manda.** Cada fase tiene su especificación técnica escrita antes de
   programar. Si algo no está en la especificación, no se construye. Si la realidad obliga a
   cambiarla, se cambia primero la especificación y queda registrado.
2. **Claude se verifica solo.** Nada se presenta como terminado sin pruebas automáticas que
   pasan, revisión de código propia y evidencia (capturas, renders, registros).
3. **Tú apruebas resultados, no pasos.** Se pide aprobación una vez por fase y en las pocas cosas
   que solo tú puedes decidir o hacer.
4. **Todo queda en el repositorio.** Especificaciones, decisiones, datos, scripts y código viven
   en GitHub. Cualquier sesión nueva retoma el trabajo leyendo el repositorio, sin depender de la
   conversación.
5. **Tú hablas con un solo chat:** el chat maestro.
6. **Buscar en la web antes de adivinar.** Antes de usar una API, librería o límite de Roblox o
   Blender del que no haya certeza, cuando un error no se resuelve al segundo intento y antes de
   elegir una herramienta, se busca en la documentación oficial, el DevForum y GitHub. Es regla
   obligatoria.
7. **La prueba más barata primero.** Lo que se puede probar en la nube no espera a Studio
   (`pruebas-en-la-nube.md`).

## 1.1 Actores

```
                      ┌──────────────┐
                      │      Tú      │
                      └──────┬───────┘
                             │ solo aquí
                      ┌──────▼───────┐
                      │ Chat maestro │  nube: especifica, lanza, coordina, verifica, informa
                      └─┬─────┬────┬─┘
             mensajes ┌─┘     │    └─┐ mensajes
               ┌──────▼─┐ ┌───▼────┐ │
               │ Fase 04│ │ Fase 11│ │     sesiones de fase en la nube, cada una en su rama
               └───┬────┘ └───┬────┘ │
                   │ PR       │ PR   │ issues y comentarios en el PR
                   ▼          ▼      ▼
              ┌─────────────────────────────┐
              │ GitHub: NomarRodriguezH/    │
              │ metrogame                   │
              └──────────────┬──────────────┘
                             │ lee el PR y la sección «Verificación en Studio»
                      ┌──────▼───────┐
                      │ Sesión Studio│  tu PC Windows: Claude Code + MCP de Roblox Studio + Rojo
                      └──────────────┘
```

**Chat maestro (nube).** Esta conversación o la que la sustituya.

- Escribe la especificación de cada fase y te la presenta para aprobar.
- Lanza una **sesión de fase en la nube** por fase, en su rama `fase/NN-nombre`, con una
  instrucción que apunta a su especificación.
- Lanza en paralelo las fases independientes según el mapa del plan, nunca dos que toquen los
  mismos archivos.
- Responde las preguntas técnicas de las fases. Solo te pasa las de §3.2, con su recomendación.
- Cuando una fase dice que terminó, **lo comprueba** (pull request, pruebas, evidencia) antes de
  decírtelo.
- Pide la verificación en Studio cuando la fase la necesita (§6.5).
- Mantiene `docs/estado.md` y te da un resumen corto cada vez que algo cambia de estado.

**Sesiones de fase (nube).**

- Leen `CLAUDE.md`, `docs/estado.md` y su especificación.
- Trabajan solo dentro de su fase.
- Nunca te preguntan a ti: todo va al maestro.
- No cambian el core ni las especificaciones de otras fases; si creen que hace falta, se lo
  proponen al maestro.

**Sesión Studio (tu PC Windows).** Tu Claude Code local cuando está libre.

- No tiene que estar disponible todo el tiempo: el trabajo en la nube sigue sin ella, y lo que
  necesita Studio se acumula en la cola de verificación.
- Cuando la abres, le dices «Haz la verificación de Studio pendiente». Ella:
  1. Lee `docs/estado.md` y los pull requests con la etiqueta `verificar-en-studio`.
  2. Sincroniza la rama con Rojo.
  3. Sigue los pasos de la sección «Verificación en Studio» de la especificación.
  4. Publica la evidencia como comentario en el pull request (capturas, mediciones, resultado de
     cada paso).
  5. Quita la etiqueta.
- Si encuentra un error, abre un issue con la etiqueta `error-studio`, con los pasos para
  reproducirlo. Solo arregla ella misma lo que es exclusivamente de Studio (por ejemplo, la
  configuración del lugar); el código lo arregla la sesión de fase.

**El canal entre la nube y Studio es GitHub** (pull requests, comentarios, issues y etiquetas).
Así ninguna de las dos depende de que la otra esté encendida.

## 2. Herramientas

| Herramienta | Dónde | Para qué |
|---|---|---|
| GitHub + GitHub Actions | Todos | Repositorio, ramas, pull requests, issues, CI |
| Rojo | Nube (build) y Studio (sincronizar) | Pasar el código del repositorio a Studio |
| Rokit | CI y Studio | Fijar versiones de Rojo, Lune, StyLua, Selene y Wally |
| Lune (con `@lune/roblox`) | Nube y CI | Pruebas de lógica y construcción de escena fuera del motor |
| StyLua + Selene + Luau `--!strict` | Nube y CI | Formato, análisis y tipos |
| Wally | Todos | Paquetes de Luau |
| Python (pytest) | Nube y CI | Base de datos, importador y validadores |
| Blender sin interfaz (`bpy`) | Nube | Pipeline de ciudad (Fase 11) |
| Chromium + Playwright + three.js | Nube | Capturas de evidencia de la geometría generada |
| Open Cloud Luau Execution | Nube y CI | Pruebas en el motor real sin clientes |
| MCP de Roblox Studio (integrado en Studio) | Sesión Studio | Ejecutar, inspeccionar, capturar y probar con varios clientes |

## 3. Puertas de aprobación: lo único que necesita de ti

### 3.1 Una vez por fase

| Puerta | Qué apruebas | Cómo |
|---|---|---|
| **Especificación** | La especificación técnica de la fase | El maestro te muestra un resumen de una pantalla; respondes sí o pides cambios |
| **Cierre de fase** | El resultado | El maestro te presenta el informe de cierre ya comprobado, con la evidencia de la nube y de Studio; juegas la rama si la fase tiene sensación de juego; fusionas el pull request a `main` o se lo pides al maestro |

Las especificaciones de varias fases seguidas pueden aprobarse juntas para que Claude no se
detenga entre fases. Recomendación: aprobar juntas las de 00, 01 y 02, que no tienen sensación
de juego.

### 3.2 Solo cuando aparecen

| Tipo | Ejemplos en este proyecto |
|---|---|
| **Sensación y estilo** | Escala, tiempo entre estaciones, ir de pie en el tren, conducir, reconocimiento de estaciones y ciudad |
| **Cambio del diseño** | Una regla del core o de los requerimientos no funciona jugando |
| **Cuentas y dinero** | Experiencia de pruebas en Roblox, claves de Open Cloud, subir mallas y audio, publicar |
| **Instalación y acceso** | Acceso de la nube al repositorio, hosts de red, Rojo y MCP en tu PC |
| **Prueba en dispositivo real** | Tu celular; pruebas con otras personas |
| **Legal y marca** | Nombre, pictogramas y créditos antes de publicar (H-33) |

### 3.3 Lo que Claude decide solo

Arquitectura, nombres, estructura del código, librerías, cómo se implementa cada requisito,
pruebas, refactorizaciones, ajustes de valores de `Config` dentro de los rangos de la
especificación, scripts del pipeline, correcciones de errores y orden de las tareas dentro de la
fase. Cada decisión no obvia se anota en `docs/decisiones.md` con su motivo.

## 4. Repositorio

```
metrogame/
├─ CLAUDE.md                      Reglas para cada sesión de Claude
├─ default.project.json           Proyecto de Rojo
├─ rokit.toml  wally.toml  selene.toml  stylua.toml
├─ docs/
│  ├─ core-v1.md  ejecucion-tecnica-v1.md  requerimientos-rebanada-prueba.md  adn-rebanada.md
│  ├─ resolucion-huecos.md        Manda sobre los requerimientos
│  ├─ plan-de-fases.md  flujo-de-trabajo.md  pruebas-en-la-nube.md
│  ├─ decisiones.md               Registro de decisiones técnicas
│  ├─ estado.md                   Tablero: fase actual, tareas, bloqueos, cola de Studio
│  ├─ atribuciones.md             Licencias de datos, fotos y audio
│  └─ fases/
│     ├─ _plantilla.md
│     └─ fase-NN-nombre.md
├─ datos/                         Base de datos de la red, ADN y fuentes crudas
├─ src/
│  ├─ server/   client/   shared/
│  └─ shared/DatosRed.luau        Generado por el importador; no se edita a mano
├─ tests/                         Lune (N1, N3), pytest (N2), Open Cloud (N5)
├─ tools/
│  ├─ datos/                      Importador y validadores
│  ├─ ciudad/                     Pipeline Python + Blender
│  ├─ evidencia/                  Visor three.js y capturas
│  └─ nube/                       Instalación de herramientas en la sesión de la nube
├─ assets/                        Mallas exportadas y audio
├─ evidencia/                     Capturas y mediciones por fase (las pesadas van en el PR)
└─ .github/workflows/             CI
```

## 5. Ramas, commits y pull requests

- **`main`:** siempre funciona. Solo entra una fase terminada y aprobada.
- **`fase/NN-nombre`:** rama de cada fase, creada desde `main`.
- **`tarea/NN-nombre/tarea`:** ramas cortas por tarea. Claude las fusiona solo a la rama de la
  fase cuando la CI pasa y su revisión de código no encuentra problemas.
- **Pull request de la fase → `main`:** lo abre la sesión de fase con el informe de cierre y lo
  comprueba el maestro. **Se fusiona solo con tu aprobación.**
- **Commits** en español, cortos, con prefijo: `feat:`, `fix:`, `datos:`, `arte:`, `docs:`,
  `test:`, `refactor:`.
- **Nunca se suben claves, tokens ni configuración personal.**

## 6. Ciclo de una fase

```
1. Especificación ─► 2. Aprobación ─► 3. Lanzamiento ─► 4. Construcción ─► 5. Verificación ─► 6. Comprobación ─► 7. Cierre
   (maestro)          (tú)            (maestro)         (fase, nube)        (nube + Studio)     (maestro)          (tú)
```

1. **Especificación.** El maestro escribe `docs/fases/fase-NN-*.md` con la plantilla:
   - requisitos numerados;
   - contratos entre módulos;
   - datos;
   - criterios de aceptación, cada uno con su nivel de prueba (N0–N7);
   - sección «Verificación en Studio»;
   - guía de celular cuando aplica.
2. **Aprobación.** Respondes sí o pides cambios. Si ya aprobaste un bloque, este paso se salta.
3. **Lanzamiento.** El maestro abre la sesión de la fase en la nube y lo anota en
   `docs/estado.md`.
4. **Construcción.** La fase trabaja por tareas, con CI en cada pull request de tarea y revisión
   propia antes de fusionar a la rama de la fase.
5. **Verificación.**
   1. **Nube:** N0 a N5 completos, con evidencia en el pull request.
   2. **Studio:** si la especificación lo pide, el pull request recibe la etiqueta
      `verificar-en-studio` y entra a la cola de `docs/estado.md`. La fase no se queda parada:
      avanza en lo que no dependa de eso, o el maestro lanza otra fase.
   3. El **informe de cierre** en el pull request lista cada criterio con su evidencia, lo que no
      se pudo verificar, las decisiones y la deuda conocida.
6. **Comprobación.** El maestro revisa el pull request, las pruebas, la evidencia de la nube y los
   comentarios de Studio contra la especificación. Si algo falta, lo devuelve.
7. **Cierre.** Revisas, juegas si hace falta y apruebas. Se fusiona a `main`, el maestro
   actualiza `docs/estado.md` y lanza las fases que esta desbloquea.

## 7. Bloqueos

1. La sesión de fase se lo pregunta al maestro por mensaje, con opciones y su recomendación.
2. El maestro responde solo si es técnico o está cubierto por el core, los requerimientos, la
   resolución de huecos o la especificación.
3. Si es de §3.2, el maestro te lo pregunta en este chat en una sola pregunta con su
   recomendación, y abre un issue con la etiqueta `necesita-aprobacion` o `necesita-accion`.
4. **Nadie se detiene sin motivo:** la fase sigue con lo que no dependa del bloqueo, y el maestro
   puede adelantar especificaciones u otras fases.
5. Todo queda anotado en `docs/estado.md`.

## 8. Cómo se verifica Claude sin ti

Ver `pruebas-en-la-nube.md`. En resumen:

| Qué | Cómo |
|---|---|
| Lógica (tren, misiones, calificación, eventos, guardado) | Lune (N1) en CI, con simulación de clientes virtuales |
| Datos y escala | Validadores en CI (N2) |
| Generadores de escena | Lune con DataModel y `.rbxl` (N3); motor real por Open Cloud (N5) |
| Lo visual | Capturas de la geometría en la nube (N4) y capturas reales de Studio (N6) |
| Física, red con clientes, rendimiento | Sesión Studio (N6) |
| Sensación y celular real | Tú (N7), marcado así en el informe de cierre |

## 9. Retomar el trabajo en una sesión nueva

Cualquier sesión empieza leyendo, en este orden:

1. `CLAUDE.md`
2. `docs/estado.md`
3. su especificación de fase

Un maestro nuevo lee además el plan de fases, la resolución de huecos y los issues abiertos.

## 10. Preparación necesaria (una sola vez)

| # | Quién | Qué |
|---|---|---|
| 1 | Tú | **Dar acceso de la nube al repositorio** (ver abajo) |
| 2 | Tú | Aprobar este flujo, el plan de fases y la resolución de huecos |
| 3 | Tú | Elegir el modo de permisos **Auto** al lanzar sesiones en la nube, para que no pidan confirmación en cada comando |
| 4 | Claude | Guardar el script de configuración del entorno (Lune, Rojo, Python, Blender) al terminar la Fase 00, con tu aprobación en pantalla |
| 5 | Tú, en tu PC | Instalar Git, Rokit y el plugin de Rojo en Studio; activar el MCP integrado de Studio (Assistant → menú de los tres puntos → Manage MCP Servers); clonar el repositorio |
| 6 | Tú, Fase 03 o antes | Crear una experiencia privada de pruebas en Roblox y una clave de Open Cloud limitada a ella, guardada en el formulario seguro de secretos del entorno, y aprobar el host `apis.roblox.com` |
| 7 | Tú | Autorización permanente del flujo: las sesiones crean ramas, hacen commits, suben y fusionan ramas de tarea a la rama de fase sin preguntar; el maestro lanza fases sin preguntar una vez aprobada su especificación; los pull requests de fase a `main` se fusionan solo con tu aprobación |

**Sobre el acceso al repositorio.** Las sesiones de Claude en la nube llegan a GitHub solo por
HTTPS a través del proxy de la sesión. El proxy deja pasar únicamente repositorios conectados con
la app de GitHub de Claude. Una deploy key no funciona aquí: es SSH, y el proxy no transporta SSH
(se probó el 2026-12-14: el puerto 22 está cerrado y `ssh.github.com:443` cierra la conexión).
Hay dos opciones:

- **A (recomendada):** instalar la app de GitHub de Claude **solo en el repositorio `metrogame`**
  (en la instalación se elige «Only select repositories»). El alcance es el mismo que el de una
  deploy key con escritura y se puede revocar en cualquier momento. Con esto el flujo funciona
  completo y autónomo.
- **B (sin conectar):** la nube no ve el repositorio. Cada entrega sale como un paquete
  (`git bundle` más un zip) que tu sesión Studio integra y sube con tu deploy key. Funciona, pero
  la nube no puede abrir fases sola, ni leer pull requests, ni ver la verificación de Studio:
  cada vuelta pasa por ti.
