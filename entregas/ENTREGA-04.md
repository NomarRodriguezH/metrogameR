# Entrega 04 — Fase 00: herramientas, arnés de pruebas y evidencia

**Fecha:** 2026-12-15 · **Paquete:** `entrega-04.bundle` (todas las ramas) · **De:** Claude en la
nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `main` | Original de Muse | Sin cambios |
| `revision/plan-v2` | Documentación (entregas 01–03) | Sin cambios desde la 03 |
| `fase/00-herramientas` | **Fase 00 completa en la nube:** proyecto Rojo, Rokit, StyLua, Selene, arnés de Lune, pruebas, escena fuera del motor, visor de evidencia, CI y scripts de la nube | Subir y abrir un PR **hacia `revision/plan-v2`** (o hacia `main` si ya fusionaste la revisión), con el informe de abajo. Etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-04.bundle` en https://github.com/NomarRodriguezH/metrogame:
> trae la rama `fase/00-herramientas` del paquete y súbela con mi deploy key. Abre un PR de
> `fase/00-herramientas` hacia `revision/plan-v2` (o hacia `main` si ya fusioné la revisión), con
> la sección «Informe de cierre» de `entregas/ENTREGA-04.md` como descripción, y ponle la etiqueta
> `verificar-en-studio`. No lo fusiones.
>
> Después haz la verificación en Studio de la Fase 00 (sección «Verificación en Studio» de
> `entregas/ENTREGA-04.md`). Guarda las capturas en `evidencia/fase-00/studio/`, escribe el
> resultado de cada paso en `evidencia/fase-00/studio/resultado.md`, haz commit en la rama
> `fase/00-herramientas` («test: verificación en Studio de la Fase 00») y súbela.
>
> Revisa también si la CI de GitHub Actions corrió en el PR y anota en el mismo `resultado.md`
> si pasó, y si no, qué paso falló con su mensaje.
>
> Al terminar, crea `vuelta-04.bundle` con `git bundle create vuelta-04.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

1. En la carpeta del repositorio: `rokit install` (instala Rojo, Lune, StyLua, Selene y luau-lsp
   según `rokit.toml`). Instala el plugin de Rojo en Studio (`rojo plugin install`).
2. `rojo serve`. En Studio, conecta el plugin de Rojo y confirma este árbol:
   - `ReplicatedStorage.Compartido` con `Config` y `Util.Tabla`;
   - `ServerScriptService.Servidor` con `Arranque` y `Generacion.GeneradorPrueba`;
   - `StarterPlayer.StarterPlayerScripts.Cliente` con `Arranque`.
3. **Play.** En la consola deben aparecer, sin errores:
   - `[metrogame] Config.validar OK · arnés OK`
   - `[metrogame] Escena de prueba de la Fase 00 generada`
   - `[metrogame] cliente OK · 0.28 m/stud`
4. Con el Play activo, captura la escena de prueba (andén gris, línea amarilla, 3 carros morados)
   desde una vista parecida a `evidencia/fase-00/fase00-anden.png`, para comparar con la captura
   de la nube.
5. Abre `build/escena-00.rbxl` (generado en la nube con `lune run tools/escena/construir 00`) y
   confirma que contiene la misma escena.
6. **MCP de Studio:** pide por MCP el árbol de `Workspace` durante el Play y confirma que responde.
7. Escribe el resultado de cada paso (OK, o error con su mensaje) en
   `evidencia/fase-00/studio/resultado.md`.

## Informe de cierre de la Fase 00

**Criterios de aceptación** (`docs/fases/fase-00-herramientas.md` §6):

| # | Criterio | Nivel | Estado | Evidencia |
|---|---|---|---|---|
| 1 | `lune run tests/correr` pasa con pruebas N1 y N3 | N1, N3 | **Cumplido en la nube** | 11 pruebas, 0 fallas: Config (6), escena de prueba (4), árbol igual al de Rojo (1) |
| 2 | Un módulo con `require(script.Parent.X)` corre igual en Lune que en Studio | N1, N6 | Lune: **cumplido**. Studio: pendiente | Arnés; pasos 2–3 de Studio |
| 3 | StyLua, Selene y tipos sin avisos | N0 | **StyLua y Selene sin avisos en la nube** (Selene con el estándar ligero, ver decisiones). El estándar completo de Selene y los tipos de luau-lsp: en CI | Salida local; CI en la vuelta |
| 4 | `rojo build` produce un `.rbxl` que abre en Studio | N3, N6 | Nube: **cumplido** (`build/metrogame.rbxl`). Studio: pendiente | Paso 5 de Studio |
| 5 | Captura de cabina generada en la nube | N4 | **Cumplido** | `evidencia/fase-00/*.png` |
| 6 | `instalar.sh` idempotente | — | **Cumplido:** la segunda corrida no recompila | Registro |
| 7 | `entregar.sh` produce paquete y plantilla | — | Probado en esta sesión | Este paquete |
| 8 | CI de GitHub Actions en verde | N0–N3 | **Pendiente:** la primera corrida será al subir | Resultado en la vuelta |

**Qué se construyó:**

- `default.project.json` (Rojo) con `StreamingEnabled`, `rokit.toml` (versiones fijadas),
  `stylua.toml`, `selene.toml` con el estándar `metrogame.yml` (prohíbe `wait`, `spawn` y
  `delay`), `.luaurc` en modo estricto y `.gitignore`.
- `src/shared/Config.luau`: estructura completa (definición con propósito, valor, rango, nota y
  estado; acceso de solo lectura; error con nombre desconocido; `validar()`), con las primeras
  variables. La Fase 02 lo completa.
- `src/shared/Util/Tabla.luau`, `src/server/Arranque.server.luau`,
  `src/server/Generacion/GeneradorPrueba.luau` y `src/client/Arranque.client.luau`.
- `tests/arnes/Cargador.luau`: construye el árbol de Rojo como instancias de `@lune/roblox` y
  ejecuta los módulos con `script` y `require(instancia)`. Prohíbe `require` por texto.
- `tests/arnes/Prueba.luau` (marco TAP) y `tests/correr.luau`.
- `tools/escena/construir.luau`: escena fuera del motor → `build/escena-NN.rbxl` más JSON.
- `tools/evidencia/`: visor three.js, `capturar.js`, `camaras-00.json` y `todo.py` (planos y
  capturas en un solo comando).
- `.github/workflows/ci.yml`: StyLua, Selene, luau-lsp, Lune, pytest y `rojo build`, con
  artefactos.
- `tools/nube/`: `instalar.sh`, `entregar.sh` y `retomar.sh`.
- `tests/nube/luau_execution.py` y `n5.luau`: N5 listo e inactivo hasta que haya clave.
- `tests/datos/test_base.py`: 4 pruebas N2.

**Errores encontrados por las propias pruebas:** la prueba del árbol contra Rojo detectó que el
arnés creaba `StarterPlayerScripts` como `Folder`. Se corrigió con la misma regla de Rojo: el
nombre es la clase si es una clase válida.

**Lo no verificado en la nube:**

- Studio (criterios 2 y 4, y el MCP).
- La CI en GitHub (criterio 8).
- Los tipos con luau-lsp (criterio 3), que solo corren en CI.

**Decisiones:** ver `docs/decisiones.md` (2026-12-15): versiones, Rokit en CI, arnés propio, marco
TAP, luau-lsp solo en CI y visor three.js.

**Deuda conocida:**

- El script de configuración del entorno de la nube todavía no se guardó: se propone al dueño al
  cerrar la fase, porque compilar las herramientas tarda unos 15 minutos por sesión.
- La versión 1.70.0 de luau-lsp se confirma en la primera CI.
