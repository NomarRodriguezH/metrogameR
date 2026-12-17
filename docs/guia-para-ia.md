# Guía para la IA que continúe el proyecto

Cómo trabajó Claude en las Fases 00–18 y cómo seguir sin perder calidad. Léela después de
`CLAUDE.md` y antes de tocar código. Complementa a `docs/flujo-de-trabajo.md` (flujo con el
dueño) y `docs/arquitectura.md` (mapa del código).

---

## 1. Orden de lectura al empezar una sesión

1. `CLAUDE.md` (reglas obligatorias).
2. `docs/estado.md` (qué fase sigue, qué espera al dueño, sección «Cómo continuar»).
3. `docs/arquitectura.md` (dónde está cada cosa).
4. La especificación de la fase: `docs/fases/fase-NN-*.md`.
5. Lo que la especificación cite: `docs/resolucion-huecos.md` (manda), requerimientos,
   `docs/conduccion-y-capacitacion.md`, `docs/vista-ciudad-por-linea.md`, `docs/adn-rebanada.md`.
6. Las últimas entradas de `docs/decisiones.md` (para no contradecir decisiones ya tomadas).

No leas archivos generados enteros (`DatosRed.luau` tiene ~15 000 líneas; `DatosCiudadMallas`,
`Config` 2 200): busca con `grep -n`.

## 2. Preparar el entorno (nube Linux)

```bash
git clone https://github.com/NomarRodriguezH/metrogameR metrogame && cd metrogame
bash tools/nube/instalar.sh          # Lune 0.11.2, Rojo 7.7.1, Selene 0.33, StyLua 2.7 (compila con cargo)
export PATH="$HOME/.metrogame-tools/bin:$PATH"
python3 -m pip install pytest numpy pillow   # pruebas de datos y renders
```

Para la ciudad hace falta además Blender como módulo (`bpy` 5.0.1 con `numpy<2`, `shapely`,
`osmium`) en un venv aparte; ver `tools/ciudad/README.md`. Para luau-lsp (análisis de tipos) se
necesita el binario y `globalTypes.d.luau`; si no está, Selene y las pruebas bastan.

Comprobaciones completas (lo mismo que corre `tools/nube/entregar.sh`):

```bash
stylua --check src tests tools/escena
selene --config selene-nube.toml src tests      # sin avisos: un aviso hace fallar la entrega
lune run tests/correr                           # N1 y N3 (filtro opcional: lune run tests/correr fase17)
python3 -m pytest -q tests/datos                # N2
rojo build default.project.json -o build/metrogame.rbxl
```

Análisis de tipos (opcional pero recomendado en archivos nuevos):

```bash
rojo sourcemap default.project.json --output sourcemap.json
luau-lsp analyze --sourcemap=sourcemap.json --definitions=globalTypes.d.luau --base-luaurc=.luaurc src
rm sourcemap.json
```

Hay errores de tipos anteriores en `Modulos.luau`, `Luz.client`, `NPCCliente`, `Pantallas`,
`RenderTrenes` y `DatosRed`; solo se corrigen los de archivos que tocas.

## 3. Ciclo de una fase

1. **Rama:** `git checkout -b fase/NN-nombre` desde la rama de la fase anterior (cada fase sale de
   la anterior; la más nueva contiene todo).
2. **Plan:** lista de tareas (criterios de aceptación de la especificación → tareas).
3. **Construir** respetando: datos primero, `Config`, `Textos`, lógica pura separada, servidor
   autoridad. Cada número nuevo va a `Config` con propósito, unidad, rango y nota.
4. **Probar en el nivel más barato** (N1 → N2 → N3 → N4). Cada criterio dice su nivel.
5. **Evidencia** en `evidencia/fase-NN/` (capturas, renders, mediciones, reportes generados por
   herramientas en `tools/`).
6. **Documentar:** `docs/decisiones.md` (cada decisión técnica no obvia, con motivo y fuente),
   `docs/atribuciones.md` si entra una fuente o licencia, `docs/estado.md`.
7. **Entrega:** `entregas/ENTREGA-NN.md` con: qué trae, mensaje para la sesión de Windows,
   verificación en Studio paso a paso, informe de cierre (tabla de criterios con estado y nivel,
   qué se construyó, pruebas, decisiones para el dueño, deuda conocida). Usa las anteriores como
   plantilla.
8. **Regenerar planos** (`CLAUDE.md` lo exige en cada entrega) y commit.
9. **Subir:** `git push -u origin fase/NN-nombre`. (Antes de tener GitHub se usaban paquetes:
   `bash tools/nube/entregar.sh NN <carpeta>` crea `entrega-NN.bundle`.)
10. Una fase entra a `main` solo con aprobación del dueño. No fusionar por tu cuenta.

Commits en español con prefijo (`feat:`, `fix:`, `datos:`, `arte:`, `docs:`, `test:`,
`refactor:`, `perf:`).

## 4. Autonomía y qué escalar

El dueño pidió autonomía técnica (2026-12-16): decide lo técnico sin preguntar, anótalo en
`docs/decisiones.md` y pasa a la siguiente fase cuando la anterior esté completa y entregada.
Escala solo lo que no es técnico: cuentas, dinero, marca, revisión legal, sensación o estilo que
la especificación deje al dueño (§9 de cada fase). Siempre con una recomendación.

Lo que la nube no puede verificar (Studio, celular, personas) **no se da por hecho**: se marca
como pendiente en el informe con el paso exacto para la sesión de Windows.

## 5. Restricciones que no se negocian

- No poner secretos en el chat ni en el repositorio; las claves van por el formulario seguro.
- No desactivar TLS ni quitar el proxy de la nube.
- No usar Google Maps ni Google Earth como fuente.
- No usar grabaciones ni voces oficiales del STC (audio: síntesis propia y TTS).
- Nombres, logotipos e iconografía genéricos (H-33); créditos con «Proyecto de fans no afiliado al
  Sistema de Transporte Colectivo».
- No guardar registros nominales de capacitación sin revisión legal (el informe vive en memoria).
- Datos personales del dueño (correo) nunca a servicios externos; User-Agent genérico
  «metrogame-datos/1.0 (herramienta de datos del juego)».
- MBROLA no se usa (licencia no comercial).
- No poner identificadores de modelo de IA en commits ni en el repositorio.
- Atribuir las fuentes abiertas (`docs/atribuciones.md`): OSM y Overture (ODbL), Microsoft y Google
  (vía Overture), Copernicus DEM, SGIRPC.

## 6. Técnicas que funcionaron

- **Construir separado de conectar.** Módulos que solo crean instancias y funciones puras que
  calculan; los scripts conectan eventos. Así todo se arma en Lune y se prueba (HUD, escenas).
- **Arnés `Cargador`.** Reconstruye el árbol de Rojo y ejecuta los módulos con `require(instancia)`
  igual que Roblox. Úsalo en vez de copiar lógica a las pruebas.
- **Evidencia con herramientas, no a mano.** Cada reporte (`presupuestos.md`, `carga.md`,
  `revision.md` del HUD, renders) lo escribe una herramienta en `tools/` y una prueba pytest revisa
  el resultado versionado.
- **Revisión automática del HUD** (`tools/hud`): exporta el árbol de cada pantalla por dispositivo
  y lo acomoda y dibuja en Python; detectó botones chicos, textos cortados y tarjetas fuera del
  área segura antes de Studio.
- **Medir antes y después** cada optimización (Fase 18: estado de cabina 6.9 → 1.0 KB/s).
- **Determinismo.** Semillas fijas en NPC, eventos, tráfico y pipeline de ciudad: dos corridas dan
  lo mismo, así las pruebas no fallan al azar.

## 7. Errores que ya pasaron (no repetirlos)

| Síntoma | Causa | Solución |
|---|---|---|
| Error en Lune: `WaitForChild is not a valid member` | Lune no tiene `WaitForChild` | `X:FindFirstChild(n) or X:WaitForChild(n)` y convertir al tipo del sourcemap |
| Error en Lune con `Position` | `@lune/roblox` no expone `Position` en partes | `p.CFrame.Position` |
| luau-lsp: tablas mixtas en `--!strict` | tablas con texto y número | usar registros `{ campo = … }` |
| `require` sin tipo (todo `any`) | require con función auxiliar | `require(Compartido.Modulo)` con `Compartido` convertido al tipo del sourcemap |
| `entregar.sh` falla al final | capturas regeneradas o un aviso de Selene | commit de todo y Selene sin avisos |
| pytest falla con lista vacía | Lune serializa `{}` vacío como objeto | comparar con `not x` |
| Muestra de ciudad desactualizada | se regeneró la malla y no la muestra | recopiar `build/ciudad/LA/LA-03-cercana` a `assets/ciudad/muestra/` |
| Bloque «fuera de presupuesto» falso | la vía completa contada como un bloque | agrupar por celdas de 500 m |
| Hosts bloqueados (create.roblox.com, huggingface.co) | red de la nube con lista de permitidos | usar el volcado de la API en GitHub (MaximumADHD/Roblox-Client-Tracker) |

## 8. Limitaciones conocidas de la nube

- No hay Roblox Studio: cuadros por segundo, memoria, carga, física de personajes, sonido y
  apariencia final se verifican en Windows (N6).
- Sin clave de Open Cloud no hay N5 (servidor real) ni subida de assets.
- La tipografía de las capturas del HUD es Inter (BuilderSans no está en Linux).
- Los WAV de audio y los .glb de la ciudad no van al repositorio (pesan): se regeneran con
  `tools/audio` y `tools/ciudad`.

## 9. Qué sigue

`docs/estado.md` → «Siguiente» y «Esperando al dueño». Tras la Fase 19 (cierre de la rebanada),
el plan de la red completa está en el reporte de la Fase 19 (`docs/reporte-rebanada.md`).
