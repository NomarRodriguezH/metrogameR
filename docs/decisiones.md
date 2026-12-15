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
