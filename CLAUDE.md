# CLAUDE.md — Metro CDMX: Hora Pico

Reglas para toda sesión de Claude que trabaje en este repositorio.

## Al empezar

Lee, en este orden:

1. Este archivo.
2. `docs/estado.md`.
3. `docs/guia-para-ia.md` (cómo se trabaja: entorno, comprobaciones, ciclo de fase, errores ya
   vistos) y `docs/arquitectura.md` (mapa del código).
4. La especificación de tu fase en `docs/fases/`.

Si eres el chat maestro, lee además `docs/plan-de-fases.md`, `docs/resolucion-huecos.md` y los
issues abiertos.

## Qué manda

1. `docs/resolucion-huecos.md` (y, en conducción, `docs/conduccion-y-capacitacion.md`)
2. La especificación de la fase
3. `docs/requerimientos-rebanada-prueba.md`
4. `docs/adn-rebanada.md`
5. `docs/core-v1.md` y `docs/ejecucion-tecnica-v1.md`

El flujo completo está en `docs/flujo-de-trabajo.md`.

## Reglas de código

- Luau en `--!strict`. Formato con StyLua y análisis con Selene, sin avisos.
- **Datos primero.** Ningún valor de la red (nombres, orden, coordenadas, distancias, colores,
  tipos, correspondencias) se escribe a mano en el código del juego. Todo sale de
  `src/shared/DatosRed.luau`, que genera el importador y no se edita a mano.
- **Config.** Todo número de ajuste vive en `src/shared/Config.luau`, con propósito, valor y nota.
- **Textos.** Todo texto visible vive en `src/shared/Textos.luau`, idéntico a la sección 11 de los
  requerimientos y a H-38.
- **Lógica pura separada.** La lógica (cinemática, misiones, calificación, eventos, guardado) va
  en módulos que no usan servicios de Roblox, para probarla con Lune.
- **Requires con instancias:** `require(script.Parent.Modulo)`, no `require("./Modulo")`.
- **Servidor autoridad.** El cliente solo envía intenciones; el servidor valida todo.
- **Trenes** según H-14: simulación 1D en el servidor y dibujo en el cliente. Nunca física
  libre, ni partes ancladas movidas por el servidor.

## Pruebas

- Nada se da por terminado sin pruebas que pasan y evidencia (ver `docs/pruebas-en-la-nube.md`).
- Cada criterio de aceptación dice su nivel de prueba (N0–N7). Lo que no se pudo verificar en la
  nube se marca así en el informe de cierre y va a la cola de Studio.

## Evidencia en cada entrega

Regenera los planos de la red (`python3 tools/evidencia/mapa_red.py`, con `--capa vista` y con
`--recorte rebanada`, y `perfiles.py`) y mándalos al dueño con cada entrega.

## Búsqueda web (obligatoria)

Busca en la documentación oficial de Roblox, el DevForum, GitHub o la documentación de Blender:

- antes de usar una API, librería o límite de la plataforma sin certeza;
- cuando un error no se resuelve al segundo intento;
- antes de elegir una herramienta.

Cita la fuente en `docs/decisiones.md` cuando la búsqueda decide algo.

## Git

- Ramas `fase/NN-nombre` y `tarea/NN-nombre/tarea`. Commits en español con prefijo (`feat:`,
  `fix:`, `datos:`, `arte:`, `docs:`, `test:`, `refactor:`).
- Las ramas de tarea se fusionan solas a la rama de fase con CI en verde y revisión propia.
- Una fase entra a `main` solo con aprobación del dueño.
- Nunca subir claves, tokens ni configuración personal.

## Repositorio y entregas (modo vigente desde 2026-12-17)

- El repositorio vive en GitHub: https://github.com/NomarRodriguezH/metrogameR (público). Cada
  fase trabaja en su rama `fase/NN-nombre`, que sale de la rama de la fase anterior, y se sube con
  `git push -u origin fase/NN-nombre`.
- Cada entrega lleva `entregas/ENTREGA-NN.md` con las instrucciones para la sesión de Windows
  (verificación en Studio) y el informe de cierre.
- Antes, sin GitHub, se entregaban paquetes `entrega-NN.bundle` (`tools/nube/entregar.sh`); el
  script sigue sirviendo para correr todas las comprobaciones antes de subir.

## Decisiones y estado

- Toda decisión técnica no obvia va a `docs/decisiones.md`, con motivo y fuente.
- El maestro mantiene `docs/estado.md`. Las sesiones de fase informan al maestro, no al dueño.
- Las decisiones de §3.2 del flujo (sensación, diseño, cuentas, acceso, dispositivo, marca) se
  escalan al dueño a través del maestro, con una recomendación.

## Sesión Studio (Windows)

Si eres la sesión con Roblox Studio:

1. Atiende los pull requests con la etiqueta `verificar-en-studio`.
2. Sigue la sección «Verificación en Studio» de su especificación.
3. Publica la evidencia como comentario en el pull request y quita la etiqueta.
4. Los errores van a issues con la etiqueta `error-studio`. No cambies código de juego salvo
   configuración exclusiva de Studio.
