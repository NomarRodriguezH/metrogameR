# Metro CDMX: Hora Pico — Cómo se prueba en la nube

Claude trabaja en una máquina Linux en la nube, donde Roblox Studio no corre. Este documento dice
qué se puede verificar ahí, con qué herramienta y qué queda para la sesión de Studio o para ti.

La regla es empujar cada prueba al nivel más barato que la pueda hacer. Lo que se puede probar
sin el motor se prueba sin el motor. Para eso el código se escribe separando la lógica pura
(cinemática, misiones, calificación, escala, traza) de lo que toca instancias de Roblox.

---

## Niveles de prueba

| Nivel | Dónde corre | Qué prueba | Herramienta |
|---|---|---|---|
| **N0 Estático** | Nube y CI | Formato, análisis y tipos estrictos | StyLua, Selene, analizador de tipos de Luau |
| **N1 Lógica pura** | Nube y CI | Cinemática del tren, cantones, horarios, misiones, calificación, eventos, guardado y migraciones, `Config` | Lune |
| **N2 Datos** | Nube y CI | Base de datos, factibilidad de escala, ADN con esquema, textos | Python con pytest |
| **N3 Escena fuera del motor** | Nube y CI | Los generadores construyen la escena sin errores; conteos de instancias; proporciones; lado de puertas; presupuestos por bloque; `rojo build` | Lune con `@lune/roblox`: genera un DataModel y lo guarda como `.rbxl` |
| **N4 Evidencia visual** | Nube | Capturas de la geometría generada: cenital, cabina, andén, y comparación lado a lado con fotos de referencia | three.js en Chromium sin pantalla (Playwright); renders de Blender sin interfaz para la ciudad |
| **N5 Motor real sin clientes** | Servidores de Roblox | Que el código de generación y de servidor funcione con la API real del motor | Open Cloud Luau Execution |
| **N6 Motor con clientes** | Windows (sesión Studio) | Física, red, varios clientes, render real, cuadros por segundo, emulador de celular | Roblox Studio por MCP |
| **N7 Persona** | Tu celular | Sensación, legibilidad, rendimiento en hardware real | Tú |

### N1 · Lógica pura con Lune

- Cada módulo de lógica es puro: recibe estado y devuelve estado, sin servicios de Roblox.
- Un **arnés de carga** hace que Lune lea los módulos exactamente como los requiere Roblox
  (`require(script.Parent.Modulo)`), emulando el árbol de Rojo. Así el mismo archivo corre en
  Roblox y en las pruebas sin cambios.
- Usamos ese estilo de `require` y no el de cadenas (`require("./Modulo")`), porque el de cadenas
  tiene reportes de fallas del lado del cliente en Roblox
  ([DevForum](https://devforum.roblox.com/t/require-by-string-does-not-work-on-the-client-side/3574459)).
- **Simulación multijugador lógica:** un servidor simulado con N clientes virtuales que mandan
  intenciones con latencia y pérdida configurables. Prueba la autoridad del servidor, la
  validación de abordaje, el relevo de conductor y el ancho de banda de réplica estimado.

### N3 · Escena fuera del motor

- `@lune/roblox` crea instancias, `Vector3`, `CFrame` y `Color3`, y guarda archivos `.rbxl` y
  `.rbxm`.
- Los generadores de vía, estaciones y ciudad corren contra ese DataModel, y las pruebas revisan:
  - que existan las piezas esperadas, con nombre por tramo o estación;
  - la proporción por tramo dentro de 0.5 studs;
  - el lado de puertas por estación;
  - los conteos por bloque contra `PresupuestoInstanciasPorBloque`;
  - los triángulos estimados de las mallas contra `PresupuestoTriangulosPorBloque`;
  - que no haya una sola malla con más de 20 000 triángulos.
- El `.rbxl` resultante se adjunta al pull request: la sesión Studio lo abre directo si quiere
  ver la escena sin regenerarla.

### N4 · Evidencia visual en la nube

- Los generadores exportan su geometría (cajas, cilindros, mallas) a un JSON sencillo, y un
  visor three.js la fotografía en Chromium sin pantalla desde cámaras definidas en la
  especificación de cada fase. Ejemplos: cabina saliendo del túnel, andén de Agrícola Oriental,
  vista cenital del nodo Pantitlán.
- No es el render de Roblox (no tiene su iluminación ni sus materiales), pero basta para revisar
  forma, proporción, color, silueta y composición, y para comparar las tres escalas y las dos
  hipótesis de ciudad.
- La ciudad se revisa además con renders de Blender, que es donde se genera.

### N5 · Open Cloud Luau Execution

Roblox permite ejecutar un script Luau en un servidor real de un lugar publicado, a través de
una API
([documentación](https://create.roblox.com/docs/cloud/reference/features/luau-execution),
[anuncio en el DevForum](https://devforum.roblox.com/t/beta-open-cloud-engine-api-for-executing-luau/3172185)).
El caso de uso que Roblox nombra es justamente correr pruebas automáticas en CI contra una
versión del lugar
([proyecto de ejemplo](https://github.com/Roblox/place-ci-cd-demo)).

**Flujo:**

1. `rojo build` produce el lugar.
2. Se publica como versión nueva del **lugar de pruebas**, una experiencia privada aparte.
3. Se lanza una tarea con el script de pruebas.
4. Se leen el resultado y los registros.

**Límites que conocemos** (se revalidan en la Fase 00 porque la documentación los da
contradictorios):

- 5 minutos por tarea y scripts de hasta 4 MB.
- Una tarea por servidor nuevo.
- **No corre la física.**
- Los scripts del lugar no arrancan solos.
- No hay clientes.

**Sirve para:** probar que los generadores y los módulos del servidor funcionan con la API real
del motor (no solo con la emulación de Lune), medir conteos reales de instancias y triángulos, y
probar guardado en DataStore de pruebas.

**No sirve para:** física, red con clientes, render ni rendimiento visual. Eso es N6.

**Lo que necesita de ti, una sola vez:**

- Crear una experiencia privada de pruebas y darle a Claude su universe id y place id.
- Crear una clave de API de Open Cloud limitada a esa experiencia, con permisos de publicar
  lugar y de ejecutar Luau. La guardas tú en el formulario seguro de secretos del entorno; nunca
  en el chat.
- Aprobar que el entorno permita el host `apis.roblox.com`.

### N6 · Sesión Studio

La sesión de Claude Code en tu PC con Windows, con el MCP de Studio, hace lo que solo el motor
con clientes puede hacer:

- servidor local con varios clientes y latencia simulada;
- física y personajes;
- render real y capturas;
- MicroProfiler y emulador de dispositivos.

Cada especificación de fase trae una sección **«Verificación en Studio»** con pasos numerados y
la evidencia que debe devolver. Así esa sesión no necesita contexto de la conversación: lee la
especificación y el pull request.

### N7 · Tu celular

Cada fase con sensación de juego trae una guía de un minuto: qué recorrer, qué observar y qué
anotar. Tu respuesta entra al informe de cierre.

---

## Qué corre en cada pull request

En **GitHub Actions** (máquina con internet completo, sin las restricciones de red de la sesión
en la nube):

1. N0: formato, análisis y tipos.
2. N1: todas las pruebas de Lune.
3. N2: validación de datos, factibilidad de escala y esquema del ADN.
4. N3: generación de escena y presupuestos; `rojo build`.
5. N5: solo en el pull request de cierre de fase, si existe la clave de Open Cloud.

En la **sesión de la nube**, antes de cada entrega (ver `flujo-de-trabajo.md` §10): N0 a N4 completos y N5 cuando
aplique. Las capturas de N4 van en la entrega y de ahí al pull request.

---

## Red y herramientas en la sesión de la nube

- **GitHub:** el contenedor de la nube solo llega a GitHub por HTTPS a través del proxy de la
  sesión, y solo a repositorios conectados a la sesión con la app de GitHub de Claude. SSH y las
  deploy keys no pasan por ese proxy (ver `flujo-de-trabajo.md` §10).
- **Herramientas:** Lune y Rojo se compilan desde crates.io, porque las descargas de releases de
  GitHub no están permitidas en esta red; se guarda un script de configuración del entorno para
  no recompilar en cada sesión. En GitHub Actions se instalan normal con Rokit.
- **Hosts que se pedirán, solo cuando la fase los necesite:**

  | Host | Fase | Motivo |
  |---|---|---|
  | `apis.roblox.com` | N5 | Open Cloud |
  | Espejos de OpenStreetMap (Overpass o extractos) | 01 y 11 | Datos de vías y edificios |
  | Microsoft Building Footprints | 11 | Huellas de edificios |
  | INEGI | 11, si su cobertura alcanza | Huellas y alturas |

  Copernicus DEM está en `*.amazonaws.com`, que ya está permitido.
- **Búsqueda web:** Claude busca en la documentación de Roblox, el DevForum, GitHub y la
  documentación de Blender antes de adivinar una API o un límite, y cuando un error no se
  resuelve al segundo intento. Es regla obligatoria en `CLAUDE.md`.
