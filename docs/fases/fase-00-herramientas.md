# Fase 00 — Herramientas, repositorio y arnés de pruebas

**Rama:** `fase/00-herramientas` · **Depende de:** nada · **Bloque:** base

## 1. Objetivo

Dejar una base de trabajo donde cualquier sesión de Claude (nube o Windows) construye, prueba y
entrega sin depender de la conversación ni de Studio. Habilita todas las demás fases.

## 1.1 Experiencia de juego

Ninguna todavía. Lo que sí debe poder hacerse al terminar:

- Abrir el lugar vacío en Studio con Rojo y ver la estructura del juego (carpetas de servidor,
  cliente y compartido) sin errores en la consola.
- Ver en la entrega una captura generada en la nube de una escena de prueba: un andén y un tren
  en cajas grises, desde la cámara de cabina. Demuestra que la cadena de evidencia visual
  funciona.

## 2. Alcance

**Dentro:**

- Estructura del repositorio.
- Configuración de Rojo y de herramientas.
- Arnés de Lune.
- Construcción de escena fuera del motor.
- Visor de evidencia.
- CI.
- Script de instalación para la nube.
- Script de entrega por paquetes.

**Fuera:** código de juego. Solo un módulo de ejemplo por nivel de prueba.

## 3. Requisitos

**Estructura y herramientas**

1. **Árbol** según `flujo-de-trabajo.md` §4. `default.project.json` mapea:
   - `src/shared` → `ReplicatedStorage.Compartido`
   - `src/server` → `ServerScriptService.Servidor`
   - `src/client` → `StarterPlayer.StarterPlayerScripts.Cliente`
   - `ReplicatedFirst` vacío
   - `Workspace` con `StreamingEnabled = true` y `ModelStreamingMode` por defecto
2. **`rokit.toml`** fija las versiones de Rojo, Lune, StyLua, Selene y Wally. Antes de fijarlas se
   buscan las últimas estables en sus repositorios y se anotan en `decisiones.md`.
3. **`stylua.toml`:** 4 espacios, 110 columnas.
4. **`selene.toml`:** estándar `roblox` más reglas de proyecto. No se permiten:
   - `wait`;
   - `spawn` ni `delay` (se usa `task.*`);
   - globales nuevos.
5. **Encabezado.** Todo `.luau` empieza con `--!strict`. El análisis de tipos corre en CI con la
   herramienta que se elija en la búsqueda (luau-lsp `analyze` con definiciones de Roblox o
   equivalente vigente).

**Arnés de pruebas con Lune**

6. Arnés en `tests/arnes/`:
   - `Cargador.luau` resuelve `script`, `script.Parent.X` y `require(instancia)` sobre el árbol
     de Rojo leído de `default.project.json`.
   - Inyecta `Vector3`, `CFrame`, `Color3`, `Instance`, `Enum`, `typeof` y `task` desde
     `@lune/roblox` y `@lune/task`.
   - Los módulos de `src/` se cargan sin modificación.
7. **Mini marco de pruebas** en `tests/arnes/Prueba.luau`:
   - `describir`, `probar`, `esperar(x).igual / .cerca(tol) / .verdadero / .lanza`;
   - reporte TAP;
   - código de salida distinto de 0 si algo falla.
   - Antes de escribirlo se busca si existe un marco mantenido compatible con Lune y Roblox; si
     existe se usa ese y se anota.
8. **Comando único:** `lune run tests/correr` ejecuta todas las pruebas N1 y N3.

**Escena y evidencia fuera del motor**

9. **N3:** `tools/escena/construir.luau` (Lune) ejecuta un generador contra un `DataModel` de
   `@lune/roblox` y guarda `build/escena-NN.rbxl`. Ejemplo: `GeneradorPrueba`, que crea un andén
   de 150 m y 3 carros en cajas.
10. **N4, exportación:** `tools/evidencia/exportar.luau` recorre el DataModel y escribe JSON por
    pieza (forma, tamaño, CFrame, color, material, transparencia).
11. **N4, captura:** `tools/evidencia/visor/` (three.js empaquetado localmente desde npm, sin CDN)
    dibuja ese JSON. `capturar.js` (Playwright) toma PNG desde cámaras con nombre definidas en
    JSON.
12. **Herramientas de plano ya existentes:** `tools/evidencia/mapa_red.py`, `perfiles.py` y
    `svg_a_png.js` se integran al comando de evidencia: `python3 tools/evidencia/todo.py` genera
    plano, vista de ciudad, perfiles y capturas.

**CI y nube**

13. **`.github/workflows/ci.yml`** en cada push y pull request:
    - StyLua `--check`;
    - Selene;
    - análisis de tipos;
    - Lune (N1 y N3);
    - pytest (N2);
    - `rojo build`.

    Artefactos: `.rbxl` y PNG de evidencia.
14. **`tools/nube/instalar.sh`:**
    - compila Lune y Rojo desde crates.io con caché en `~/.cargo`;
    - instala StyLua y Selene por crates.io o npm según disponibilidad;
    - instala dependencias de Python (`requirements.txt`) y de npm (`tools/evidencia/package.json`).

    Es idempotente. Al terminar la fase se propone como script de configuración del entorno.
15. **`tools/nube/entregar.sh NN`:**
    - corre todas las pruebas;
    - regenera la evidencia;
    - crea `entrega-NN.bundle` (`git bundle create --all`);
    - copia la plantilla `entregas/ENTREGA-NN.md` con las ramas, los commits y la verificación de
      Studio pendiente ya llenos;
    - falla si algo no pasa.
16. **`tools/nube/retomar.sh <bundle>`:** reconstruye el repositorio desde un paquete de vuelta o
    de entrega y deja la rama activa en la fase en curso según `docs/estado.md`.

**Pruebas de Open Cloud (N5), preparación**

17. **`tests/nube/luau_execution.py`:**
    - publica `build/*.rbxl` en el lugar de pruebas;
    - lanza una tarea de Luau Execution con un script de prueba;
    - espera el resultado;
    - imprime los registros.

    Se deja listo pero **inactivo** hasta que exista la clave (variable `ROBLOX_API_KEY` en el
    entorno, nunca en el repositorio).

## 4. Contratos

- **Prueba de Lune:** archivo `tests/**/*.prueba.luau` que devuelve una función
  `(t: Prueba) -> ()`.
- **Generador:** módulo con `generar(padre: Instance, opciones: {[string]: any}): Model`. No toca
  servicios. Lo usan las Fases 03 en adelante.
- **Cámara de evidencia:** JSON `{nombre, posicion: [x,y,z], mira: [x,y,z], fov}` en studs.

## 5. Datos y Config

No crea variables de `Config`, salvo `Config.luau` vacío con su estructura (`definiciones`, `valores`)
para que el arnés lo pruebe.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | `lune run tests/correr` pasa con al menos una prueba de ejemplo N1 y una N3 | N1, N3 | Salida TAP |
| 2 | Un módulo con `require(script.Parent.X)` corre igual en Lune que en Studio | N1, N6 | Prueba más captura de Studio |
| 3 | StyLua, Selene y tipos sin avisos | N0 | Salida de CI |
| 4 | `rojo build` produce `.rbxl` que abre en Studio sin errores | N3, N6 | Archivo más captura |
| 5 | La captura de cabina de la escena de prueba se genera en la nube | N4 | PNG |
| 6 | `instalar.sh` corre dos veces seguidas sin error en un contenedor nuevo | — | Registro |
| 7 | `entregar.sh 02` produce paquete y `ENTREGA-02.md` completos | — | Archivos |
| 8 | La CI de GitHub Actions corre en verde al subir la rama | N0–N3 | Enlace o captura que trae la vuelta |

## 7. Verificación en Studio

1. Instalar Rokit (`rokit install`) en el repositorio y el plugin de Rojo.
2. `rojo serve`, conectar desde Studio y comprobar el árbol (`Compartido`, `Servidor`,
   `Cliente`).
3. Darle Play: la consola no muestra errores. El módulo de ejemplo imprime «arnés OK».
4. Abrir `build/escena-00.rbxl` y capturar la cámara de cabina para compararla con el PNG de la
   nube.
5. Confirmar que el MCP de Studio responde. Por ejemplo, pedir el árbol de `Workspace` por MCP.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

Ninguna. Al cerrar, aprobar el script de configuración del entorno de la nube (aparece como
aprobación en pantalla).

## 10. Informe de cierre

En el pull request de la fase: cada criterio con su evidencia, lo no verificado, decisiones y
deuda conocida.
