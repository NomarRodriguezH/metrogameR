# Registro de decisiones técnicas

Formato: fecha · decisión · motivo · fuente.

- 2026-12-14 · La documentación V1 se corrige con `resolucion-huecos.md`, que manda sobre los
  requerimientos · La revisión encontró 38 huecos (proceso, escala, tren, datos, Config, juego) ·
  Revisión del paquete de Muse.
- 2026-12-14 · Escala por defecto F = 2, candidatas 1.5, 2 y 2.5; 3 y 4 descartadas · Con andén
  de 150 m, F = 3 deja 13 tramos inviables y F = 4 deja 52; F casi no cambia el tiempo de viaje ·
  Cálculo sobre `datos/tramos.csv` (H-07).
- 2026-12-14 · Trenes: simulación 1D en el servidor y dibujo en el cliente · Las partes ancladas
  movidas por el servidor dan tirones y no llevan a los personajes · H-14.
- 2026-12-14 · Línea A con trenes de 9 carros · FE-07 de 9 carros y FM-86 convertidos a 9 ·
  https://en.wikipedia.org/wiki/FE-07 ;
  https://grupoanimal.mx/estados/linea-a-metro-fallas-renovacion-2026 ;
  https://www.eluniversal.com.mx/articulo/metropoli/df/2016/01/11/agregan-vagones-convoyes-de-la-linea-del-metro/
- 2026-12-14 · Requires con instancias, no con cadenas · Hay reportes de fallas de
  require-by-string del lado del cliente ·
  https://devforum.roblox.com/t/require-by-string-does-not-work-on-the-client-side/3574459
- 2026-12-14 · Mallas de hasta 20 000 triángulos · Límite de importación citado por personal de
  Roblox; se revalida en la Fase 11 ·
  https://devforum.roblox.com/t/3d-importer-support-for-gltf-files-beta/2320761/15
- 2026-12-14 · Pruebas en el motor real sin clientes con Open Cloud Luau Execution · Roblox la
  documenta para pruebas en CI contra una versión del lugar; sin física ni clientes ·
  https://create.roblox.com/docs/cloud/reference/features/luau-execution
- 2026-12-14 · Las deploy keys no sirven desde la nube · El proxy de la sesión no transporta SSH
  (puerto 22 cerrado; `ssh.github.com:443` cierra la conexión) · Prueba directa en la sesión.
- 2026-12-14 · Modo de entregas por paquetes de git: la nube no se conecta a GitHub y la sesión de
  Windows integra y sube · Decisión del dueño · `flujo-de-trabajo.md` §10.
- 2026-12-14 · Plan de 20 fases aprobado · Decisión del dueño · `plan-de-fases.md`.
- 2026-12-14 · Cada entrega incluye los planos de la red (`red.png`, `vista-ciudad.png` y
  `perfiles.png`) generados desde datos · Pedido del dueño · `tools/evidencia/`.
- 2026-12-14 · Ciudad lejana por bandas: solo edificios altos más alfombra urbana más cielo de
  respaldo; en el horizonte se comprime también la altura para conservar el ángulo real · Copiar
  la ciudad es inviable; la silueta la definen unos cuantos cientos de torres ·
  `vista-ciudad-por-linea.md` §6 y https://create.roblox.com/docs/workspace/streaming/slim
- 2026-12-14 · Clasificación de vista desde el andén (abierta, híbrida, cubierta, trinchera,
  cerrada) y perfil vertical por tipo de construcción · Pedido del dueño (estaciones híbridas
  como las de la Línea 5; alturas como en la Línea 9) · `vista-ciudad-por-linea.md` §2–§3.
- 2026-12-14 · Tráfico *low poly* en el cliente, sin servidor ni física · Pedido del dueño
  (exterior vivo) · `vista-ciudad-por-linea.md` §4.
- 2026-12-15 · La conducción es pilar del juego con doble propósito (videojuego y capacitación);
  conducción distinta por modelo de tren y por sistema de señalización · Decisión del dueño ·
  `conduccion-y-capacitacion.md`.
- 2026-12-15 · Arquitectura de tres capas (tren, control, línea); dinámica por ficha con señal P
  de 0–100 mA · El NM-79 y el MP-68 corren bajo dos sistemas distintos; la señal P es común al
  parque clásico y al FM-86 · Tesis UNAM 0344816 y TES01000781499.
- 2026-12-15 · FM-86 como tren principal de la rebanada; FE-07 como segunda flota provisional ·
  El FM-86 es el mejor documentado (aceleración 1.0, servicio 1.0, FU 1.27 m/s²; chopper de
  438 Hz) · Tesis UNAM TES01000192567.
- 2026-12-15 · Línea A con SACEM (PA, CMC y MAV) y VISUCAB · Tesis UNAM TES01000300564 (c. 2002);
  vigencia en 2026 por confirmar.
- 2026-12-15 · Modo capacitación con evaluación por procedimiento (plantilla del registrador
  DAM), regulador del PCC (IA o instructor) y registro local sin datos nominales · Reporte de
  investigación, Olsson et al. 2023, ISO 23019:2022.
- 2026-12-15 · Hosts permitidos en el entorno para investigación: es.wikipedia.org,
  en.wikipedia.org, metro.cdmx.gob.mx, www.metro.cdmx.gob.mx, ru.dgb.unam.mx y
  tesiunamdocumentos.dgb.unam.mx. El sitio del STC no responde desde la nube (bloqueo
  geográfico) · Aprobado por el dueño en pantalla.
- 2026-12-15 · Versiones fijadas: Rojo 7.7.1, Lune 0.11.2, Selene 0.33.0, StyLua 2.7.0 y
  luau-lsp 1.70.0 · Últimas estables en crates.io (2026-12-15); la de luau-lsp sale del listado de
  Chocolatey y se confirma en la primera corrida de CI · crates.io y
  https://community.chocolatey.org/packages/luau-lsp
- 2026-12-15 · En la nube las herramientas se compilan desde crates.io (`tools/nube/instalar.sh`);
  en CI se instalan con la acción `CompeyDev/setup-rokit@v0.1.2` · Las descargas de releases de
  GitHub están bloqueadas en la red de la nube · https://github.com/CompeyDev/setup-rokit
- 2026-12-15 · Arnés de Lune propio (`tests/arnes/Cargador.luau`): construye el árbol de Rojo
  como instancias de `@lune/roblox` y ejecuta cada módulo con `luau.load` y un entorno con
  `script`, `require(instancia)`, `game`, `workspace` y los tipos de Roblox · Así los módulos de
  `src/` corren sin cambios en Lune y en Roblox · Código fuente de lune-std-luau 0.4.1
  (`environment` e `injectGlobals`) y de lune-std-roblox 0.4.2.
- 2026-12-15 · Mini marco de pruebas propio con salida TAP (`tests/arnes/Prueba.luau`) en lugar
  de una librería · Ninguna librería mantenida corre igual en Lune y en Roblox sin adaptadores;
  el marco cabe en 80 líneas · Revisión propia.
- 2026-12-15 · Tipos con `luau-lsp analyze` más sourcemap de Rojo solo en CI · luau-lsp es C++ y
  no se puede instalar en la nube sin releases de GitHub · https://github.com/JohnnyMorganz/luau-lsp
- 2026-12-15 · Visor de evidencia: three.js 0.187.0 servido localmente (sin CDN) y Chromium de
  Playwright con SwiftShader · Capturas reproducibles sin GPU · npm (three) y el Playwright del
  entorno.
- 2026-12-15 · Selene en la nube con un estándar ligero (`roblox-nube.yml` y `selene-nube.toml`)
  y en CI con el estándar completo de Roblox · En la nube `selene generate-roblox-std` falla
  porque su cliente HTTP (ureq con certificados fijos) no confía en el certificado del proxy; no
  se desactiva TLS · Prueba directa en la sesión.
- 2026-12-15 · Fuente OSM: extracto BBBike «MexicoCity» (descarga verificada con MD5) en lugar
  de Overpass · Overpass no responde desde la red de la nube (el túnel se cierra a mitad del
  intercambio); BBBike sí · https://download.bbbike.org/osm/bbbike/MexicoCity/
- 2026-12-15 · Segmentación por línea: vías OSM asignadas por cercanía y paralelismo a la traza
  SGIRPC, voto por tramos de 10 m y conciliación con la base tramo por tramo; donde OSM contradice
  la cifra oficial y el tipo de las estaciones, manda la base y se anota · OSM tiene errores de
  etiquetado (L2, L3, L8) y huecos (L1) · `tools/datos/segmentar.py`, `datos/reporte-validacion.md`.
- 2026-12-15 · Validación por proporción por tipo (±10 puntos), no por km · El STC suma la
  longitud de operación (con vías de maniobra) y la traza mide la de servicio · `lineas.csv`.
- 2026-12-15 · Portal del túnel de la Línea A a 1 120 m de Pantitlán (72 % del tramo), en lugar
  del 0.5 provisional · OSM `layer=-1` hasta 1 120 m y trinchera hasta 1 260 m ·
  `datos/segmentos.csv`.
- 2026-12-15 · Pasillos A–9 y 4–9 siguen provisionales · La red peatonal de OSM no modela los
  pasillos interiores; el resultado de 61 m sin escaleras en Pantitlán se descartó por
  implausible · `datos/pasillos.csv`.
- 2026-12-15 · `covered=yes` sobre la vía se interpreta como techo de estación (vista híbrida),
  no como cubierta que tapa el cielo · Uso de la etiqueta en el extracto · `tools/datos/enriquecer.py`.
- 2026-12-15 · Pasillo Pantitlán A–9 de 375 m · Dato del dueño: unos 5 minutos caminando,
  convertido a 1.25 m/s; sustituye al provisional de 317 m · `datos/pasillos.csv`.
- 2026-12-15 · StyLua compilado con la característica `luau` · El StyLua de crates.io sin esa
  característica solo entiende Lua 5.1 y daba un falso «sin avisos» en las Fases 00 y 01; con la
  característica, ese código necesitó reformatearse (corregido en la rama de la Fase 02) ·
  `tools/nube/instalar.sh`.
- 2026-12-15 · Traza: planta con la geografía comprimida y cadenamiento d reajustado por nudos
  en las estaciones (cada tramo mide exactamente distancia_traza_m / F) · Así la proporción es
  exacta por construcción sin deformar la planta · `src/shared/Traza.luau`.
- 2026-12-15 · Criterio de rumbo continuo: el giro cada 5 m de juego no supera el del radio
  mínimo configurado, en lugar de «2°» fijos · La curva real de salida de Pantitlán gira 2.2° cada
  5 m (radio de unos 130 m de juego): es curva, no salto · Prueba N1.
- 2026-12-15 · Perfil: andenes planos de 150 m de juego (±75·F m reales en la traza), nivel por
  tipo de segmento, túneles interpolados entre estaciones subterráneas y rampas suaves de largo
  1.5·Δh/pendiente · Con perfil suave la pendiente máxima es 1.5 veces la media ·
  `src/shared/Perfil.luau`.
- 2026-12-15 · El tipo de andén se lee del ADN buscando «lateral» antes que «isla» o «central» ·
  «dos andenes laterales y dos vías centrales» (Pantitlán A) caía como isla · Prueba N1.
- 2026-12-15 · Los generadores de escena no tocan servicios; el constructor N3 los llama
  directamente y el Arranque los usa en Roblox · Lune no implementa eventos ni RunService ·
  `tools/escena/construir.luau`.
