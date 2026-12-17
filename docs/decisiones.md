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
- 2026-12-15 · Ciudad de cajas mixta: huellas de OSM donde existen y manzanas sintéticas
  deterministas en el resto · OSM tiene unos 2 800 edificios en los 17 km² del corredor (la
  realidad son decenas de miles); la especificación de la Fase 03 permite manzanas sintéticas ·
  `tools/datos/ciudad.py`, `datos/ciudad/rebanada.json`.
- 2026-12-15 · Cada edificio y vialidad se guarda relativo a su vía de referencia (A o 9): s, l y
  ángulo respecto a la tangente · Así las hipótesis A y B se aplican sin proyectar nada en el
  juego · `src/shared/MapeoCiudad.luau`.
- 2026-12-15 · Hipótesis A: la capa media se comprime desde el borde de la capa cercana
  (l' = R + (|l| − R)/F) para que no haya salto ni traslape entre capas · H-13 no fijaba la
  unión · `MapeoCiudad.lateralJuego`.
- 2026-12-15 · Las vialidades conservan su sección real en ambas hipótesis (son objetos a escala
  de avatar, como los coches); en la B eso las hace pisar edificios comprimidos · Coches de 4.5 m
  no caben en carriles comprimidos · Capturas de la Fase 03.
- 2026-12-15 · En la capa media, las casas sueltas de OSM (< 600 m² y < 12 m) se sustituyen por
  medias manzanas sintéticas · Bajan de 15 781 a unas 9 500 cajas sin cambiar la silueta lejana ·
  `tools/datos/ciudad.py`.
- 2026-12-15 · Entreeje variable en la Traza: las vías se abren a 7.06 m en andenes isla y a
  14.1 m en la terminal de tres vías de Pantitlán 9 (del lado de la cola siguen abiertas) · Con
  3.6 m fijos no cabe un andén isla de 4 m entre carros de 2.9 m · `Traza.entreeje`.
- 2026-12-15 · La Traza se extiende en recta más allá de sus extremos · La cola detrás de la
  terminal de Pantitlán y los carros detenidos ahí colapsaban en un punto (lo encontró la prueba
  de separación de carros) · `Traza.posicion`.
- 2026-12-15 · Fuera de la traza el tipo de segmento es el del extremo más cercano, no
  «superficie» · La cola de Pantitlán A salía como trinchera, con portal de túnel dentro de la
  estación · `GeneradorVia`.
- 2026-12-15 · Túnel cubierto si el techo (riel + 5.5 m + 0.5 m de losa) no sale del suelo; si no,
  trinchera abierta con piso, muros y hueco en el suelo · Con −6 m de riel el túnel de Pantitlán
  queda a ras · `GeneradorVia`.
- 2026-12-15 · El transbordo Pantitlán A → 9 se mide de pie de escalera a pie de escalera · Solo
  caminar del centro del andén a las escaleras ya pasaba de 375 m / F · `GeneradorPasillo`.
- 2026-12-15 · Tren simple: d es el centro del tren y el carro 1 queda siempre del lado de d
  menor; al regresar a Pantitlán por la vía 2 entra por el cruce delantero a la vía 1 (datos de
  `Terminales`) · Al invertir el sentido el tren no cambia de forma y el jugador sigue en su carro
  · `CinematicaSimple`.
- 2026-12-15 · Réplica del tren por UnreliableRemoteEvent solo a la tasa de simulación (10 Hz),
  con menos de 900 bytes · Límite documentado del canal ·
  https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent
- 2026-12-15 · Plataforma móvil del cliente: en `RunService.PreSimulation` se mueven los carros
  con `BulkMoveTo` y se aplica al personaje el delta del carro (nuevo · anterior⁻¹) · Patrón de la
  comunidad para trenes movidos por CFrame (sin documentación oficial; se valida en Studio) ·
  https://devforum.roblox.com/t/jailbreak-train-platform-system/236339 ·
  https://create.roblox.com/docs/reference/engine/classes/WorldRoot
- 2026-12-15 · Tráfico sin estado: la posición de cada vehículo es función del tiempo del
  servidor, con separación largo/cantidad por carril · Todos los clientes ven lo mismo sin red y
  los vehículos no se alcanzan ni al dar la vuelta del carril · `Trafico.luau`.
- 2026-12-15 · Despeje de vías en el mapeo de ciudad: se descarta toda caja a menos de 12 m (más
  su medio tamaño) del eje de A o de 9, y las huellas de OSM del complejo de Pantitlán (140 m) ·
  En el nodo las dos referencias se mapean distinto y un edificio ubicado respecto a la A caía
  sobre el andén de la 9 · `MapeoCiudad.despejar`, `tools/datos/ciudad.py`.
- 2026-12-15 · **Decisión del dueño (cierre de la Fase 03): F = 2, hipótesis de ciudad A, trenes de
  9 carros.** 1.5 y 2.5 se retiran de `EscalasCandidatas`; las cuatro variables quedan «fijo». La
  hipótesis B sigue en el menú de pruebas solo para comparar · Con F = 2 los tramos de la rebanada
  duran 71 y 51 s (objetivo 45–75 s) y no hay tramos inviables en la red; la B amontona cajas
  junto al andén y sobre Zaragoza · `evidencia/fase-03/mediciones.md` y capturas.
- 2026-12-15 · Carro de 16.4 m y 0.1 m entre carros (tren de 148.4 m) · La ficha del FM-86 da
  147.62 m por formación; con 16.6 m el tren no cabía en el andén de 150 m y su cola invadía el
  cruce de Pantitlán · `Config.LongitudCarroMetros`.
- 2026-12-15 · Grafo de vías como aristas con sentido sobre la Traza (d = d0 + sentido · s); la
  continuidad entre aristas se calcula en d (`GrafoVia.entrada`) · `A-sale2` se une a `A-ida`
  pasado el cruce, no en su inicio: el error metía al tren encima del que esperaba en el andén 1 ·
  `GrafoVia.luau`.
- 2026-12-15 · Terminal de Pantitlán A con dos cruces (llegada de vía 2 a vía 1 y salida de vía 2
  a vía 1), como sugieren los dos cruces de OSM en `Terminales` · Con uno solo no hay salida desde
  el andén 2 · `GrafoVia`.
- 2026-12-15 · Reserva de andén en la terminal: el tren elige andén (alternando) al ver el final de
  su arista y lo reserva hasta salir; sin andén libre, su autoridad termina antes del cruce · Sin
  reserva, dos trenes elegían el mismo andén y se bloqueaban en el cruce · `MotorTrenes`.
- 2026-12-15 · Cantones de 400 m reales / F por vía, más un cantón compartido para la zona del
  cruce y uno por andén de terminal; autoridad hasta el primer cantón ocupado menos
  DistanciaSeguridadTrenesMetros / F · H-15 · `GrafoVia`, `MotorTrenes`.
- 2026-12-15 · Cinemática con jerk, regulador con banda de anticipación a²/(2·jerk), conjugación de
  frenos (eléctrico que se neutraliza bajo 6 km/h y neumático con retardo de primer orden),
  adherencia μ·g y resistencia al avance · conduccion-y-capacitacion §2; sin la banda, el jerk
  hacía pasar 2 km/h del límite · `Cinematica.luau`.
- 2026-12-15 · Tablas precalculadas por arista (cantones, pendiente, tramo descubierto cada 4
  studs) · Dos horas simuladas con 6 trenes bajan de minutos a ~20 s · `GrafoVia`.
- 2026-12-15 · Reconstrucción en el cliente sobre d (continuo entre aristas), con predicción que
  no pasa de la detención, corrección en SuavizadoCorreccionSegundos con tope por cuadro y salto
  si el error pasa de DistanciaSaltoDibujoStuds · 8 clientes virtuales con 150 ms y 5 % de
  pérdida: error < 1 stud el 99 % del tiempo · `Reconstruccion.luau`.
- 2026-12-15 · Paquete binario de 9 + 17 bytes por tren a 10 Hz (≈ 1.1 KB/s con 6 trenes) ·
  Formato de la especificación; el factor de escala va como primer argumento del evento ·
  `PaqueteTrenes.luau`.
- 2026-12-15 · Validación de abordaje en el marco local del carro (posición previa en la franja de
  la puerta, puerta abierta de ese lado, posición actual dentro del carro y sin salto imposible) ·
  Independiente del movimiento del tren · `ValidacionAbordo.luau`.
- 2026-12-15 · Otros pasajeros se dibujan con el offset replicado como atributo CFrame del
  personaje (`ABordoTren`, `ABordoCoche`, `ABordoOffset`) en `PreRender` · H-14 punto 4 ·
  `RenderTrenes.client.luau`.
- 2026-12-15 · El portal es la cochera del servicio automático: al entrar, el tren recibe la
  siguiente salida libre de la terminal y se queda fuera hasta la hora en que debe reaparecer
  (salida − vuelta − maniobra), nunca menos que TiempoRecorridoFueraRebanadaSegundos · Así la
  terminal no se satura y los trenes de más en valle esperan fuera de escena · `ServicioAutomatico`.
- 2026-12-15 · Las salidas se generan en tiempo real (del motor) con el intervalo de la franja en
  que cae cada salida según el reloj · Si el menú acelera el reloj, cambian las franjas pero los
  trenes siguen a velocidad real · `Horario.siguiente`.
- 2026-12-15 · Perfil ideal (H-20) simulando un tren solo durante tres ciclos (para pasar por las
  dos llegadas alternadas y la salida del andén 2) · Con un ciclo faltaban tablas de marcha de
  `A-llega2` y `A-sale2` · `Horario.perfil`.
- 2026-12-15 · Llegadas de las pantallas con el perfil ideal (tabla de marcha por arista más
  paradas), calibrado dentro del mismo perfil (`ajusteTramo`, `parada`), y la salida replicada de
  los trenes detenidos (`EstadoServicio.Salidas`) · Un motor por tren en el cliente costaba
  demasiado para celular; sin calibrar había un sesgo de 0.6 s por tramo y 2 s por parada ·
  `Llegadas.luau`.
- 2026-12-15 · Calentamiento del servicio al arrancar el servidor (TiempoCalentamientoServicioSegundos
  = 600) · El primer jugador ve trenes en marcha en ambos sentidos, no recién creados · `ServicioTrenes`.
- 2026-12-15 · Reloj replicado a 1 Hz (minutos, ritmo y franja) e interpolado en el cliente ·
  Atributos baratos y sin tirones en `Lighting.ClockTime` · `Luz.client.luau`.
- 2026-12-15 · ADN de juego estructurado en `datos/adn/juego/<id>.json` (familia, paleta en hex,
  materiales como Enum.Material, cubierta, columnas, piso, ícono, rasgos y provisionales), con los
  hex y rasgos de la ficha de texto · Las fichas de la Fase 01 son descriptivas; el importador
  valida la capa nueva y la pone en `DatosRed.Estaciones[id].adn` · `tools/datos/importar.py`.
- 2026-12-15 · Familias como módulos (`Generacion/Familias/`) sobre la base geométrica de
  `GeneradorAndenes` (andenes, escaleras, vestíbulos, pantallas): la base sigue publicando los
  puntos que usan el pasillo, las pantallas y el abordaje · Evita duplicar la geometría que ya
  probaron las Fases 03 a 05.
- 2026-12-15 · Tipografía de letreros: BuilderSans Bold de Roblox por `FontFace` · Legible y neutra,
  no es la del STC (H-33); la propiedad `Font` está obsoleta y Lune no la serializa bien.
- 2026-12-15 · Mapa de la rebanada con `Frame` en una `SurfaceGui`, no con `EditableImage` ·
  EditableImage exige que el dueño esté verificado con identificación y no se replica del servidor ·
  https://create.roblox.com/docs/reference/engine/classes/EditableImage ·
  https://devforum.roblox.com/t/editableimages-do-not-support-server-to-client-replication/3473981
- 2026-12-15 · Escaleras eléctricas movidas desde el cliente (delta en `PreSimulation`), no con
  `AssemblyLinearVelocity` en una parte anclada · La banda no arrastra bien a un personaje que
  camina ni en pendiente · https://devforum.roblox.com/t/conveyor-belt-issues/866581 ·
  https://devforum.roblox.com/t/help-with-a-sloped-conveyor-belt/2799206
- 2026-12-15 · Barreras: partes con atributo `Barrera` (aviso al tocar) más una zona permitida
  (cajas de estaciones y pasillo) que devuelve a la última posición válida; caer a la vía en una
  estación devuelve al andén · Cubre salidas, bordes del vestíbulo y la ciudad de cajas sin muros
  a mano · `Barreras.luau`.
- 2026-12-15 · Comparativas N4 con la foto de la ficha armadas por `comparar.py`; las fotos las baja
  la sesión de Windows a `evidencia/fase-06/referencias/` · La red de la nube no permite
  `upload.wikimedia.org`.
- 2026-12-15 · Guardado con ProfileStore 1.0.3 (loleris), copiado en `Paquetes/` con su licencia
  Apache 2.0 · Es el estándar vigente, sucesor de ProfileService, con candado de sesión; el
  registro de Wally no responde desde la nube, el código sí está en GitHub ·
  https://devforum.roblox.com/t/profilestore/3190543 · https://github.com/MadStudioRoblox/ProfileStore
- 2026-12-15 · La lógica de sesión (migración y expulsión por sesión duplicada) vive en
  `SesionGuardado`, con el almacén inyectado · Se prueba en Lune con un almacén falso que imita a
  ProfileStore; en el juego se le pasa ProfileStore · `SesionGuardado.luau`.
- 2026-12-15 · **Hora límite = base + n · por estación + intervalo de la franja** (la espera máxima
  del tren), por el multiplicador de franja · Con la fórmula de §6.3 sola solo cabían 71–88 % de
  los viajes en valle; con la espera, el 100 % y el medio usa cerca de la mitad del tiempo (bono
  posible) · `evidencia/fase-07/tiempos-misiones.md`. **Decisión del dueño** (duración de misión).
- 2026-12-15 · Transbordo a Línea 9 (H-30): al llegar al andén de la 9 la misión se completa con
  la mitad del bono y el aviso de H-38; si aborda un tren de la 9 antes de la hora límite recibe la
  otra mitad · Así el pasillo se premia aunque no haya viaje en la 9 dentro de la rebanada.
- 2026-12-15 · Estado de la misión en atributos del jugador (el HUD solo los lee) y avisos y
  resúmenes por EventoJuego · Sin canales nuevos; el cliente nunca decide la misión.
- 2026-12-15 · Asientos: dos `Seat` por banca en el tren local, desactivados hasta «Sentarse»
  (ProximityPrompt con E) · Un Seat activo sienta al jugador al rozarlo al caminar.
- 2026-12-15 · NPC: simulación lógica en el servidor (datos, sin modelo) y dibujo en el cliente con
  muñecos de 6 piezas sin Humanoid, en reserva, movidos con `BulkMoveTo` (FireCFrameChanged), con
  LOD por distancia · Es la forma barata que recomienda la comunidad; sin recursos de animación
  todavía, la animación es por código (AnimationController + Animator cuando haya arte) ·
  https://devforum.roblox.com/t/performance-tips-network-bandwidth-client-framerate-etc-for-custom-npc-replication/4202236 ·
  https://devforum.roblox.com/t/optimizing-hundreds-of-moving-npcs-rendering/3074292
- 2026-12-15 · Réplica de NPC: solo cambios de estado (8 bytes por NPC) a 4 Hz más 1/20 del estado
  completo en cada paso para corregir pérdidas del canal no confiable; las posiciones finas se
  calculan en cada cliente con semilla por id (`PoseNPC`) · 331 B/s por jugador con 300 NPC.
- 2026-12-15 · Densidad de pico 70 por estación (antes 30), tope global 300 (antes 120) y por
  estación 90 (antes 40) · Con los valores de §6.5 el andén de 150 m no se veía lleno en hora pico;
  el costo real en celular se mide en la Fase 18 · `Config`.
- 2026-12-15 · El portal es también la fuente y el destino de los NPC de paso: los trenes que
  salen del portal traen gente que baja en la rebanada y quien va «fuera» sale por el portal; en
  Pantitlán una parte transborda por el pasillo, lo que da la densidad del pasillo saturado.
- 2026-12-15 · **Dinámica por tren (Fase 09):** `DinamicaTren` reemplaza la física de
  `Cinematica.paso` (que ahora delega) con los datos de la ficha: esfuerzo constante hasta 30 km/h
  (FM-86, dato A) y potencia constante después; aceleración nominal a 3/4 de carga, con tope del
  limitador de corriente (1.4 m/s², A); frenado por grado F1–F6 de la señal P; conjugación a
  6 km/h; resistencia de curva de Röckl con el radio de la traza (`GrafoVia:radio`) · El piloto
  automático usa el mismo modelo.
- 2026-12-15 · Con la nueva curva de tracción las pantallas acertaban solo el 91 % (criterio de la
  Fase 05: 95 %). `Horario.perfil` guarda ahora el ajuste de calibración por «arista:estación» y
  `Llegadas` lo usa en lugar del promedio · 96.8 % en la prueba de 2 horas.
- 2026-12-15 · La carga (ocupación de la Fase 08) solo cambia la masa del tren **con conductor**;
  los trenes del servicio automático siguen a la carga de referencia · Así el horario y las
  pantallas (calculados a esa carga) no se desajustan con la gente; el tren del jugador sí siente
  la carga.
- 2026-12-15 · **SACEM del juego** (interpretación de T-SACEM c.2002, confianza B): el VISUCAB
  muestra la curva del piloto (0.8 × frenado de servicio) y SACEM supervisa la de frenado de
  servicio completo; pitido de 1 s al rebasar por más de 2 km/h, FU si al terminar el pitido sigue
  por encima o si rebasa por más de 6 km/h; velocidad de liberación de 8 km/h cerca del punto de
  paro; FU irreversible hasta detenerse con el manipulador en FU · Con margen 0 y sin histéresis el
  propio piloto disparaba pitidos al bajar de límite. Los números viven en `datos/control/sacem.json`.
- 2026-12-15 · Apertura de puertas: con OA dada, se habilita a 6 km/h o menos y abre al detenerse
  alineado (a `ToleranciaAperturaPuertasM` = 6 m del punto de paro); el lado contrario al andén no
  abre y se registra · Abrir en movimiento a 6 km/h no tiene sentido en el juego; la ficha dice
  «apertura ≤ 6 km/h» (modo SMS).
- 2026-12-15 · Frenazo = desaceleración que sienten los pasajeros a lo largo del piso (aceleración
  del tren más la componente de la gravedad en la pendiente) por encima de `UmbralFrenazo`, que
  baja de 1.6 a 1.2 m/s² · Con 1.6 ningún tren de la ficha llegaba (FU del FM-86: 1.27); 1.2 queda
  entre F6 (1.0) y el FU. El frenazo del conductor dispara `EventoJuego{tipo="frenazo"}` (H-31).
- 2026-12-15 · Adherencia de la ficha: seca 0.2, mojada 0.12 (B); la rueda patina o desliza al
  pasar del umbral (`UmbralPatinajeFactor` seco 1.0, mojado 0.8) y el esfuerzo útil cae a 0.8 del
  umbral hasta que se afloja · Con lluvia en tramo descubierto el FM-86 patina en T5 a 3/4 de carga
  y no en T4; frena en F6 desliza, en F3 no.
- 2026-12-15 · FE-07 conducible: al tomar el turno con el FE-07 el tren tomado cambia de ficha
  (dinámica, puertas) y vuelve a la suya al terminar; el modelo 3D y la cabina son los del FM-86,
  rotulados PROVISIONAL · No hay referencia de la cabina del FE-07 (ficha NC).
- 2026-12-15 · Háptica de las muescas: `HapticService:SetMotor` en `Touch` si
  `IsVibrationSupported` lo admite y, si no, en `Gamepad1`, siempre en `pcall` · La documentación
  la admite en móviles, pero el DevForum reporta resultados mixtos; se mide en la Fase 18 ·
  https://create.roblox.com/docs/reference/engine/classes/HapticService ·
  https://devforum.roblox.com/t/2405328
- 2026-12-15 · El turno se toma con un tren detenido con las puertas abiertas en la estación de
  origen (Pantitlán para la ida, Canal de San Juan para el regreso); si no hay, el pedido espera al
  siguiente. La llave C está en PA y el PCC autoriza CMC al tomarlo: girarla es el primer paso del
  conductor · Así el relevo y la toma ocurren siempre en un andén, sin saltos.
- 2026-12-15 · El registro de conducción (`RegistroConduccion`) vive solo en la sesión del servidor
  y no se guarda con el nombre del jugador; al terminar el turno sale únicamente el resumen
  agregado · conduccion-y-capacitacion.md §10.4.
- 2026-12-15 · Análisis de tipos: `luau-lsp analyze` 1.70.0 (la versión de la CI) corre ahora
  también en la nube. Los archivos de la Fase 09 quedan sin errores; quedan errores previos en
  `DatosRed`, `DatosVialidades`, `Textos`, `Red`, `Horario`, `NPC`, `PoseNPC`, `Modulos`,
  `GeometriaRebanada` y clientes de fases anteriores, que la CI de Windows también verá.
- 2026-12-15 · **Arillo de hombre muerto activo por defecto en el modo juego** · Es la mecánica
  central de la conducción; se puede desactivar en Asistencias con tope de calificación de 80
  (`TopeCalificacionSinArillo`) · `Config.AsistenciasPorDefecto`. **Decisión del dueño.**
- 2026-12-15 · **Fase 09B antes que la 10:** la especificación de la 09B depende de la 10 (lluvia,
  objeto, inundación). Por pedido del dueño se hizo primero, con versiones mínimas de esos sucesos
  **acotadas al tren del aprendiz** (lluvia por tren, restricciones por tren, objeto que SACEM no
  ve, tensión de catenaria por tren) · La Fase 10 hará los eventos globales y visibles; los
  escenarios solo cambian la acción del guion.
- 2026-12-15 · Escenarios como datos (`datos/escenarios/c01..c10.json`, generados a
  `DatosEscenarios.luau`, con `--!nocheck` por ser datos heterogéneos) con guion declarativo
  (cuando → acciones) y procedimiento esperado (evento, `tras`, `plazo`, peso, criterio) ·
  Permite agregar escenarios sin código y un editor después de la rebanada.
- 2026-12-15 · Evaluación: puntuación = 1 − Σ pesos de faltas − Σ pesos de pasos que faltan;
  aprobado con ≥ `PuntuacionMinimaAprobado` (0.85), sin falta grave y con los pasos obligatorios.
  Códigos de `datos/faltas.json`: los seis del registrador DAM de SACEM más los del juego · Pesos
  del juego, a ajustar con alguien del STC.
- 2026-12-15 · En PA, SACEM no sanciona sobrevelocidad (conduce el automático); sí el FU por hombre
  muerto o por modo · El piloto rebasaba la supervisión por 2–3 km/h al bajar de límite y el
  escenario C1 terminaba en falta grave sin culpa del aprendiz.
- 2026-12-15 · Con conductor, toda llegada es suya (también en PA, donde el automático detiene el
  tren) · Antes el turno en PA nunca terminaba.
- 2026-12-15 · Pérdida de energía en rampa: sin simular el retroceso (el tren no se mueve hacia
  atrás en la dinámica), detenerse sin freno en pendiente media > 0.2 % es la falta grave
  «Retroceso en CMC». La pendiente se mide como media bajo el tren: en la escala del juego las
  rampas son cortas (≈ 40 m al 8–10 %) y el tren de 148 m las cubre en parte.
- 2026-12-15 · Freno de estacionamiento (`estacionamiento`, tecla N) en la cabina: solo con el tren
  detenido; sostiene el tren y corta la tracción.
- 2026-12-15 · Repetición: el servidor manda la pista del escenario (cuadros cada 0.2 s) y el
  cliente la reproduce con un tren y una cabina locales. La garantía «bit a bit» se prueba
  corriendo otra vez la simulación con las mismas intenciones en los mismos pasos (`Repeticion`).
- 2026-12-15 · Privacidad: el registro de conducción vive en la sesión del servidor y se descarta
  al cerrar el turno; al guardado (ProfileStore) solo van `capacitacion.completados` y
  `capacitacion.mejor` por escenario. El informe vive en el cliente hasta cerrarlo; descargarlo
  queda para cuando haya una forma permitida en Roblox.
- 2026-12-15 · Panel de instructor: en Studio, cualquiera; fuera, solo en servidores privados
  (`game.PrivateServerId`) y para los UserId de `InstructoresCapacitacion`. El mensaje libre se
  filtra con `TextService:FilterStringAsync` y `GetNonChatStringForUserAsync` para el aprendiz,
  que debe estar en el mismo servidor ·
  https://create.roblox.com/docs/reference/engine/classes/TextFilterResult ·
  https://create.roblox.com/docs/ui/text-filtering
- 2026-12-16 · **Frecuencia de eventos (H-32):** `ProbabilidadEventoLluvia` baja de 0.02 a 0.0006 y
  `ProbabilidadObjetoEnVias` de 0.03 a 0.001, por minuto de reloj de juego y por línea · Con el
  día de 40 minutos pasan 36 minutos de juego por minuto real: 0.02 daba lluvia casi siempre.
  0.0006 da lluvia en ≈ 1 de cada 3 sesiones de 20 minutos (recomendación al dueño, Fase 10 §9;
  prueba N1 de frecuencia). **Decisión del dueño (2026-12-16): lluvia en 1 de cada 3 sesiones.**
- 2026-12-16 · Segmento inundable de la Línea A: 575–735 m de juego desde Pantitlán, la trinchera a
  cielo abierto a la salida del túnel (cota −3 m, el punto descubierto más bajo del perfil) y la
  superficie que le sigue · Provisional (`SegmentoInundableLA`); el túnel es más bajo, pero no
  se ve y no es donde se inunda en la realidad (a nivel de Zaragoza).
- 2026-12-16 · La zona de velocidad de la inundación vive en `GrafoVia` (`fijarZona`): afecta al
  límite de todos los trenes que cruzan ese tramo de la traza, en ambos sentidos · El horario y
  las pantallas no la anticipan; por eso las pantallas dicen «Servicio lento por lluvia».
- 2026-12-16 · Objeto en vías: preferentemente delante de un tren en marcha, más allá de 1.5 ×
  su distancia de frenado (+30 m) y de la vista del conductor (200 m); fuera de los andenes y
  nunca encima de un tren · Así el evento se ve (si caía lejos se retiraba antes de que llegara
  nadie). Para el automático es fin de autoridad (frena antes y espera); para el conductor no
  (SACEM no lo ve): lo ve a `VistaObjetoMetros` y, si entra a la zona, el motor dispara la
  emergencia, que no cuenta como frenazo (H-31).
- 2026-12-16 · Agua como piezas de vidrio azul transparentes por tramos sobre la traza, que suben
  hasta `NivelAguaMaxStuds` · El agua de Terrain es cara de animar; se revisa en la fase de arte.
  La lluvia es un `ParticleEmitter` en un volumen sobre la cámara que se apaga con un rayo hacia
  arriba (techo); el sonido queda como gancho vacío para la Fase 16.
- 2026-12-16 · `EstadoServicio.EventoActivo` pasa de una palabra a un JSON
  `{ tipo, linea, fase, t, duracion, nivel, objeto, inicio }` (contrato de la Fase 10 §4); el
  cliente anima agua y trabajador con `inicio` sin más tráfico de red.
- 2026-12-16 · **Subida de mallas (H-36): Importador 3D desde la sesión de Windows**, no
  `EditableMesh` en tiempo de ejecución · `EditableMesh` tiene un presupuesto de memoria por
  cliente (del orden de unas pocas mallas grandes) y su creación puede fallar en dispositivos con
  poca memoria; la ciudad necesita cientos de mallas estáticas. Open Cloud Assets necesitaría una
  clave del dueño y es una cuenta: queda como alternativa si el dueño la quiere ·
  https://create.roblox.com/docs/reference/engine/classes/EditableMesh ·
  https://devforum.roblox.com/t/3644678
- 2026-12-16 · **Contrato de mallas de la ciudad:** OBJ por bloque y material (`<bloque>/<material>_<k>.obj`
  con su `.mtl`), vértices en studs del mundo del juego con la hipótesis A ya aplicada en Python y
  relativos a `centro_studs` del archivo; manifiesto por corredor con
  `{bloque, capa, archivos[{archivo, material, triangulos, centro_studs, sha256}], triangulos,
  materiales, centro_studs}`. El color de fachada va en el nombre del material (`fachada_<hex>`)
  para que la Fase 12 lo aplique sin texturas.
- 2026-12-16 · **Fuentes de edificios:** tres fuentes por Overture (release 2026-11-18.0): OSM,
  Microsoft ML Buildings y Google Open Buildings, ya deduplicadas (cada huella de una sola
  procedencia). INEGI no responde desde la nube. Recomendación técnica: fusión en todos los
  bloques salvo L9-02 y L9-03, donde OSM ya es completo (`evidencia/fase-11/comparacion.md`). La
  elección final por zona es del dueño (§9).
- 2026-12-16 · **Alturas por regla:** casi ninguna huella trae altura (50 de 100 325) ni niveles
  (908). Altura = etiqueta, o niveles × `AlturaNivelMetros`, o regla por zona y área
  (`tools/ciudad/alturas.py`), con azar determinista (sha256 del id) para que sea reproducible.
- 2026-12-16 · **Corredor dueño:** cada edificio y referencia pertenece a un solo corredor (el de
  eje más cercano, `corredores.dueno`), para no duplicar Pantitlán entre LA y L9.
- 2026-12-16 · **Piezas rígidas:** las referencias compactas que caen en la punta de un eje
  (CETRAM Pantitlán) se colocan con su centro mapeado con la hipótesis A y tamaño real × F^−0.5;
  mapear esquinas o filas por separado las deformaba (la proyección se pega al extremo del eje).
  Fuera de la capa cercana la cúpula del Palacio va con radio /√F.
- 2026-12-16 · **Cruces de calles:** banquetas y camellones se cortan en los nodos compartidos por
  dos vialidades (medio ancho mayor + 2.5 m) y el asfalto lleva altura por jerarquía y orden
  (pasos de 4 mm): sin caras coplanares que parpadeen en Roblox.
- 2026-12-16 · **Relieve:** Copernicus DEM GLO-30 (S3 público) en lugar de AWS Terrain Tiles
  (mejor resolución, licencia clara). Es un modelo de superficie: se le aplica una apertura
  morfológica de 90 m sobre la malla de 30 m (quita torres y árboles; con 210 m el Marqués perdía
  80 m de cima) y se pasa a 150 m con el máximo por celda. Altura sobre `COTA_VALLE` = 2 236 m;
  bajo 25 m sobre el valle, plano. La alfombra plana del valle va con 2 triángulos por mosaico.
- 2026-12-16 · **Horizonte:** el mosaico de 2 km sigue siendo la unidad de cálculo, pero se
  exporta en bloques de 5 × 5 mosaicos (10 km) y la banda 3 en bloques de 30 km: un mosaico pesa
  ~200 triángulos y exportarlos sueltos daba 998 archivos. Quedan 97 archivos, ninguno de más de
  7 200 triángulos.
- 2026-12-16 · **Textura de la alfombra urbana** (`assets/ciudad/atlas/alfombra.png`, 1024 px,
  ~48 m por píxel sobre la ciudad): la trama sale de la red de calles de OSM (completa) y no de
  las huellas (completas solo en algunas alcaldías); fuera del extracto BBBike, color urbano medio.
  1024 px por ser el tamaño que Roblox garantiza; se prueba más en la Fase 12.
- 2026-12-16 · **Cielos de respaldo:** 3 variantes de día (oriente, centro y poniente), 3 de
  atardecer y 1 de noche, elegidas por diferencia media de píxeles < 6/255 entre las caras
  laterales renderizadas desde 8 estaciones (`evidencia/fase-11/cielos.json`). La bruma es
  perspectiva aérea en el material (1 − e^(−d/D), D de 9 a 14 km según la franja), para parecerse
  a `Atmosphere` sin el volumen de Cycles.
- 2026-12-16 · **Versionado de assets de ciudad:** se versionan los manifiestos
  (`assets/ciudad/<corredor>/manifiesto.json`), carriles, vehículos, atlas y un bloque de muestra
  (`assets/ciudad/muestra/LA-03-cercana`); las mallas completas (~54 MB) van en un paquete aparte
  (`ciudad-assets-NN.tar.gz`) con cada entrega y se regeneran con `tools/ciudad/` (deterministas:
  mismos sha256 que el manifiesto).
- 2026-12-16 · **Fase 12 · Importación por glTF:** el Importador 3D toma una sola malla por OBJ;
  con glTF importa muchas MeshParts de un archivo. `tools/ciudad/paquetes.py` junta las mallas en
  7 paquetes `.glb` (LA y L9 cercana y media, horizonte banda 2 y 3, vehículos), cada objeto
  nombrado `<bloque>__<material>_<k>` · https://create.roblox.com/docs/art/modeling/3d-importer
- 2026-12-16 · **Las mallas se colocan por nombre, no por cómo las inserte el importador:**
  `IntegracionCiudad` clona cada MeshPart de `ServerStorage.CiudadImportada` (los `.rbxm` que
  guarda Studio en `assets/roblox/ciudad/`, que Rojo sincroniza) y le pone el centro, el tamaño y
  el color del manifiesto. Así no importa la escala ni la posición con que se insertó. Un corredor
  con alguna malla faltante no se integra (se queda la ciudad gris sin huecos).
- 2026-12-16 · **Streaming:** un Model por bloque con `ModelStreamingMode = Atomic`; el horizonte
  `Persistent` (vista-ciudad §6.3, alternativa 2). SLIM sigue en beta de cliente en 2026, así que
  va detrás de `Config.HorizonteSLIM` (apagado) y se mide en la Fase 18 ·
  https://devforum.roblox.com/t/client-beta-introducing-scalable-lightweight-interactive-models-slim/4034709 ·
  https://create.roblox.com/docs/workspace/streaming/slim
- 2026-12-16 · **Reemplazo de las cajas grises:** donde hay mallas (caja de cada bloque + 8 studs)
  se destruyen los edificios y calzadas grises; los puentes grises quedan invisibles para conservar
  su colisión. El suelo gris se queda y la alfombra del horizonte va 0.5 studs abajo (sin caras
  coplanares).
- 2026-12-16 · **Tráfico (TraficoCalle):** simulación con estado en el cliente, solo en los carriles
  dentro de `RadioTraficoStuds`: seguimiento tipo IDM simplificado (hueco mínimo + hueco de
  tiempo), semáforo de dos ejes por rumbo con 3 s de ámbar y todo rojo, línea de alto antes del
  borde de la calle transversal (medio ancho medido con los carriles), conexiones entre carriles y
  reciclaje. Los semáforos usan la hora del servidor: todos los clientes ven las mismas fases sin
  red. Probado con 4 minutos simulados: nadie se encima, cero conflictos entre ejes, menos del 3 %
  cruza en rojo (solo quien no alcanzó a frenar en ámbar).
- 2026-12-16 · **Personas (PersonasCalle):** posiciones como función del tiempo (sin estado, sin red).
  Los pasos peatonales de OSM casi nunca caen junto a un semáforo, así que se generan cruces en
  cada semáforo, a todo lo ancho de cada calle tras sus líneas de alto; se cruza con el verde del
  otro eje y a la velocidad necesaria para terminar antes del ámbar.
- 2026-12-16 · **Calles densificadas cada 20 m** antes de recortarlas al tramo visible: OSM deja
  tramos rectos de cientos de metros y un solo vértice fuera quitaba la calle entera (faltaba un
  arroyo de Zaragoza). LA pasa de 62 903 a 88 063 triángulos, dentro de presupuesto.
- 2026-12-16 · **Ninguna pila ni torre de escalera de puente a menos de 12 m de la vía.**
- 2026-12-16 · **Horizonte sin los edificios de las bandas 0 y 1:** se omiten los edificios altos a
  menos de `RadioCorredorCiudadMediaMetros` de los ejes de la rebanada (ya están en las capas del
  corredor).
- 2026-12-16 · **Ventanas de noche con máscara emisiva de SurfaceAppearance** (publicadas en
  2026): la máscara se pone en Studio (contenido de edición) y el cliente solo cambia
  `EmissiveStrength` (`IntensidadVentanasNoche`, menos de 10 por el aviso del DevForum) ·
  https://devforum.roblox.com/t/emissive-masks-are-now-live-for-published-experiences/4357705 ·
  https://devforum.roblox.com/t/4250112
- 2026-12-16 · **Orientación del Sky:** la documentación no dice a qué eje mira cada cara. Los
  renders usan Ft = norte (−Z), Bk = sur, Lf = oeste, Rt = este; Studio lo comprueba con el cubo
  rotulado `assets/ciudad/cielo-prueba` y fija `OrientacionCieloGrados` ·
  https://create.roblox.com/docs/environment/skybox
- 2026-12-16 · **Fase 13 · Tren de paso sin tocar GrafoVia ni ServicioTrenes** (contrato §4): el
  tren de la Línea 4 en Jamaica es una función determinista del tiempo (`TrenPaso`) con origen fijado
  por el servidor (`EstadoServicio.TrenPasoOrigen`); el cliente lo dibuja con `ModeloTren`. Es
  decorado (no se aborda) y no carga al servidor ni a la red. Perfil de reposo a reposo con
  `AceleracionTren`, `FrenadoServicio` y el límite de elevado; para en el centro del andén y abre a
  la derecha del sentido de marcha (andenes laterales, H-18).
- 2026-12-16 · **Tramo corto de paso** (`GeometriaRebanada.tramoCorto`): mismo contrato que la
  rebanada, con un portal en cada sentido (`portal0`); `GeneradorVia` dibuja el segundo portal y
  `GeneradorAndenes` arma la estación sin cambios de interfaz. 450 m reales de viaducto a cada lado.
- 2026-12-16 · **El corredor JAM se mapea sobre la Línea 4** (antes la 9): la escena de Jamaica
  está sobre el viaducto de la L4 y con la hipótesis A las calles se alinean con su vía de
  referencia; con la 9, Congreso de la Unión se habría corrido al alejarse del cruce. JAM pasa de
  24 mil a 55 mil triángulos (más capa cercana visible desde el elevado), dentro de presupuesto.
- 2026-12-16 · **Prueba del horizonte desde Jamaica:** con los ojos a 13 m (riel a ~10 m sobre
  Congreso de la Unión, andén 1.1 m, persona 1.6 m) se reconocen por encima de las azoteas el perfil
  de Reforma y la Torre Latinoamericana con su antena. Se quedan `AlturaMinimaHorizonteMetros` en
  35 m y los preajustes de `Atmosphere`: con esos valores la silueta ya se reconoce, así que no se
  movieron (no se probaron otros). La comparación con foto con licencia queda para Studio (Commons
  no está en la red de la nube) y es la que decide si se ajustan.
- 2026-12-16 · **Fase 14 · La familia profunda arma sus propios accesos:** `GeneradorAndenes` no pone
  el lucernario, las escaleras a la calle ni las luminarias genéricas cuando la familia es
  `siete_profunda` (atributo `AccesoPropio`); la familia construye la nave (plafón a 7 m sobre el
  riel con hueco sobre las escaleras), el vestíbulo profundo a 8.5 m sobre el riel y el acceso de
  ~100 m hasta Reforma. La profundidad y los tramos de escalera son los reales (fase-14 §3.3); la
  base da −25 m por tipo de construcción (la ficha dice 28-30 m): rotulado como provisional.
- 2026-12-16 · **Muro central con ventanas** de 0.3 m entre las vías (entreeje 3.6 m, carros de 2.9 m:
  quedan 0.2 m por lado). Ventanas entre 1.8 y 3.4 m sobre el riel (a la altura de los ojos desde
  el andén), con montantes cada 4 m.
- 2026-12-16 · **Luz de Auditorio:** solo las luminarias del andén llevan `PointLight` con sombras;
  vestíbulo, pasillos y tramos van con tiras de material Neon (fase-14 §3.6).
- 2026-12-16 · **Arte de Auditorio como paneles de motivo** (bandas de color, sin texto ni copia de las
  obras) y vitrales como vidrio de color con pictogramas propios (colibrí, mazorca, nopal, ajolote).
- 2026-12-16 · **Tren de paso generalizado** (`TrenPaso.ESCENAS`): L4 en Jamaica (6 carros, frentes
  cian) y L7 en Auditorio (9 carros, caja naranja); origen por escena en
  `EstadoServicio.TrenPasoOrigen_<clave>`.
- 2026-12-16 · **Velocidad de la escalera eléctrica** en `Config.VelocidadEscaleraElectricaStuds`
  (2 studs/s = 0.56 m/s); antes fija en 0.75 m/s en `Modulos`. Afecta también a Pantitlán L9 y Jamaica.
- 2026-12-16 · **Fase 15 · Huellas gigantes de Microsoft partidas «como manzana»** (sección 9.2): el
  modelo de Microsoft funde hileras de casas adosadas en polígonos de miles de m²; se recortan con
  una retícula de lotes de 14 m alineada al rectángulo mínimo y cada lote lleva su altura y color.
  Las gigantes de OSM y Google se quedan enteras (mercados, naves, centros comerciales reales) con
  la altura limitada a 9 m. Vale para todos los corredores.
- 2026-12-16 · **Defectos de forma:** se cuentan por fuente y procedencia (`comparacion.md`:
  gigantes, diminutas < 15 m², astillas con compacidad < 0.15, inválidas y traslapes > 20 %) y la
  generación descarta diminutas y astillas.
- 2026-12-16 · **Raleo de la capa cercana con el polígono real** (reducido al 92 %) en lugar de su
  caja alineada a los ejes: con manzanas en diagonal a la vía la caja daba traslapes que no existen
  y vaciaba la colonia (en LB la capa cercana pasa de 1 223 a 1 932 edificios). Vale para todos los
  corredores.
- 2026-12-16 · **Corredor B sin juego** (`Escena15`): vía de superficie de LB-17 a LB-19 con portales,
  estaciones en volumen simple (familia `b_simple`, gris `#B1B3B3` y verde `#00843D`, rotuladas
  PROVISIONAL) y la ciudad de mallas del corredor LB; se llega con «Ir a corredor Línea B ·
  Ecatepec». Los trenes de paso de la Línea B (opcionales, §1.1) no se hicieron: el tren de paso
  actual para en una sola estación; quedan para cuando el corredor tenga juego.
- 2026-12-16 · **Fase 16 · Voz de los anuncios en el motor por defecto (H-37):** Roblox ofrece voz
  sintetizada en el motor, `AudioTextToSpeech` (propiedades `Text`, `VoiceId`, `Speed`, `Pitch`;
  `LoadAsync` y `Play`), que suena por un `Wire` hacia `AudioDeviceOutput` (volcado de la API en
  https://github.com/MaximumADHD/Roblox-Client-Tracker, `API-Dump.json`). Comparación: el motor no
  gasta subidas ni cuota, dice cualquier frase (anuncios nuevos sin regenerar archivos) y su voz es
  neuronal; los archivos funcionan sin depender del servicio. Se usa el motor
  (`Config.VozAnuncios.modo = "motor"`, voz `"102"`) y, si `LoadAsync` falla, la misma frase sale
  del archivo de respaldo. La voz de respaldo se genera con **espeak-ng 1.51 (es-419)**: Piper no
  se pudo descargar (Hugging Face no está en la red de la nube) y MBROLA tiene licencia no
  comercial. Los `VoiceId` en español (101 masculina, 102 femenina) salen del tutorial de Roblox y
  se confirman en Studio; create.roblox.com no está en la red de la nube. La elección final de voz
  es del dueño (fase-16 §9).
- 2026-12-16 · **Efectos por síntesis propia** (`tools/audio/sintetizar.py`, numpy y `wave`): 37
  efectos, CC0 como obra del proyecto; ninguna grabación. La tracción sigue la ficha
  (`conduccion-y-capacitacion.md` §9): FM-86 chopper de 438 Hz; FE-07 VVVF con escalones de
  portadora al arrancar; neumático clásico de tono fijo; MP-82 con progresiones; SACEM pitido de 1 s
  y tono continuo en FU; arillo con dos tonos alternos. Avisos de cierre por modelo según
  `datos/trenes/*.json` → `sonidos.aviso_puertas`: FM-86 tono monofónico, FE-07 aviso digital
  genérico (la ficha no lo describe), neumático con campana. Ninguno copia el aviso real.
- 2026-12-16 · **Modelo en el sonido:** los trenes de servicio no mandan su modelo al cliente (el
  paquete de trenes no cambia), así que en la Línea A suenan a FM-86; el tren que conduce el jugador
  usa el modelo de su cabina (FE-07 con su VVVF y aviso digital).
- 2026-12-16 · **WAV en hojas para la subida:** los 69 sonidos se juntan en 4 archivos
  (`tools/audio/hojas.py`, ≤ 100 s cada uno, medio segundo de silencio entre sonidos) y el cliente
  toca cada uno con `Sound.PlaybackRegion`/`LoopRegion` y `PlaybackRegionsEnabled` (existen en el
  volcado de la API). Motivo: la subida de audio tiene cuota mensual por cuenta y 69 archivos la
  agotarían. Se queda WAV mono de 16 bits a 44.1 kHz porque la nube no tiene codificador OGG/MP3;
  si Studio rechazara WAV, se convierte la hoja a OGG en Windows (Audacity) sin cambiar las
  regiones. Las dos hojas de voz solo hacen falta con `VozAnuncios.modo = "archivos"`.
- 2026-12-16 · **Mezcla (MezclaAudio, puro):** grupos con prioridad voz 4 > efectos 3 > tren 2 >
  ambiente 1; con 24 sonidos (`MaxSonidosSimultaneos`) se corta el más viejo de menor prioridad y
  un ambiente nunca corta una voz. El caso peor de bucles a la vez es 8 (ambiente, murmullo,
  lluvia, escalera, tres capas de rodadura y tracción) y 16 durante un fundido, por debajo del tope.
  Ducking: ambiente a 0.35 y tren a 0.6 (`Config`) mientras habla la voz. Anuncios en cola, uno a la vez.
- 2026-12-16 · **Zonas de ambiente sin volúmenes nuevos:** el cliente decide la zona con lo que ya
  hay (a bordo; profundidad por la altura del jugador respecto a la calle; techo por un rayo hacia
  arriba; estación por partes cercanas llamadas Anden/Vestibulo) y funde en 2 s el volumen
  de cada sonido (`Config.FundidoAudioSegundos`). Ningún mensaje nuevo entre cliente y servidor.
- 2026-12-16 · **Fase 17 · Sistema visual del HUD** (`Cliente/HUD/Tema` y `Componentes`): paleta
  neutra oscura (tarjetas `#111216` al 90 %, borde fino) con acento del color de la línea leído de
  `DatosRed` (Línea A en botones primarios y bordes); tipografía BuilderSans de la Fase 06 (negrita
  en títulos y botones, media en el cuerpo); texto de 15 a 30 pt con tamaño fijo (`TextSize`, no
  `TextScaled`) para que todo se lea igual; botones de al menos 44 × 44 pt
  (`Config.TamanoToqueMinimo`, guías de Apple y Android). Componentes: pantalla, tarjeta, etiqueta,
  botón, fila, aviso, contador y lista desplazable. Los módulos del HUD solo construyen y pintan;
  los scripts conectan eventos. Así cada pantalla se arma en Lune para las pruebas.
- 2026-12-16 · **Área segura:** toda ScreenGui del HUD usa `ScreenInsets = CoreUISafeInsets` (no
  tapa la barra de Roblox ni la muesca). Las tarjetas laterales usan fracción del ancho con tope en
  pt, y las listas largas (ayuda, créditos, misiones, escenarios, informe, menú de pruebas,
  instructor) se desplazan dentro de su tarjeta.
- 2026-12-16 · **Escala en pantallas grandes:** `UIScale` en cada ScreenGui con
  `Tema.escalaPantalla` = mín(ancho/1280, alto/720) limitado a [1, 1.5]: 1 en celular y tableta,
  ~1.4 en PC 1080p (sin ella las tarjetas se veían diminutas). Las funciones `ajustar` reciben el
  área ya en unidades de la interfaz.
- 2026-12-16 · **HUD adaptable:** `HUDPasajero.ajustar` y `HUDConductor.ajustar` reacomodan según el
  área segura: en pantallas de menos de 520 pt de alto la tarjeta de misión deja la ruta y la
  recompensa (siguen en el menú) y la de marcha deja destino y modo (el modo se ve en el VISUCAB);
  la botonera de la cabina tiene una columna en pantallas de menos de 1100 pt de ancho y dos en
  las demás; alarma, avisos, radio y el panel del sistema van en la franja libre entre la tarjeta
  de marcha y la botonera.
- 2026-12-16 · **Siguiente estación en banda inferior:** en el HUD del pasajero, la siguiente
  estación y las restantes van en una banda abajo al centro, entre el control de movimiento y el
  de salto de Roblox en celular; la tarjeta de misión queda arriba a la derecha, corta.
- 2026-12-16 · **Modo vista (§3.7):** el pasajero lo activa con V, el botón «Vista» o la cruceta
  abajo, y se activa solo a bordo con cielo abierto (lo calcula AudioCliente con un rayo hacia
  arriba que ignora el tren): queda la banda con la siguiente estación y la hora límite. El
  conductor ya tenía la vista exterior (C o botón «Exterior»): con ella quedan la velocidad, la
  siguiente estación, la palanca en celular y las alarmas. V en la cabina sigue siendo el VG.
- 2026-12-16 · **Cabina por sistema de control (§3.4b):** el sistema sale de
  `DatosRed.Segmentos[línea][1].sistema_control`. SACEM: VISUCAB en el pupitre 3D (Fase 09).
  PA 135: velocímetro con límite y señal lateral (verde, amarillo si se excede, rojo con objetivo
  0). CBTC: pantalla de conducción genérica rotulada como aproximación. En la rebanada solo se
  conduce la Línea A (SACEM); los otros dos se ven en las capturas de evidencia.
- 2026-12-16 · **Avisos y alarmas son transitorios** y pueden quedar encima de las tarjetas; la
  alarma va arriba de todo (ZIndex 3). La revisión de encimados no los cuenta.
- 2026-12-16 · **Pantallas de andén con tipografía tipo LED** (`Enum.Font.Code` en Pantallas y en
  los letreros del tren): son letreros del mundo, no HUD; se quedan así a propósito.
- 2026-12-16 · **Revisión N4 en la nube** (`tools/hud/exportar.luau` + `tools/hud/render.py`): Lune
  vuelca el árbol de cada pantalla armada para cada dispositivo y Python lo acomoda (UDim2,
  AnchorPoint, UIListLayout, UIGridLayout, UIPadding, UISizeConstraint, AutomaticSize Y,
  ScrollingFrame, UIScale) y lo dibuja con Inter (BuilderSans no está en la nube). Revisa toque
  < 44 pt, salidas del área segura, texto que no cabe y tarjetas encimadas. Es una aproximación:
  la verificación final es el emulador de Studio.
- 2026-12-16 · **Módulos del HUD y Lune:** cargan `Compartido` con `FindFirstChild` antes de
  `WaitForChild` (Lune no tiene `WaitForChild`) y lo convierten al tipo del sourcemap para que
  luau-lsp resuelva los `require`.
- 2026-12-16 · **Fase 18 · Estado de cabina en diferencias** (`EstadoDelta`): el servidor manda el
  estado completo cada `Config.PeriodoEstadoCompletoSegundos` (1 s) y entre medio solo lo que
  cambió desde ese completo (diferencia acumulada, no encadenada: si el canal no fiable pierde un
  paquete, el siguiente lo corrige). Números redondeados (velocidad a 0.1 km/h, manómetros a 0.01).
  Medido con `tools/rendimiento/carga` (JSON como aproximación del tamaño de la tabla en la red):
  cabina de ~6.9 KB/s a ~1.0 KB/s por conductor; total de un conductor ~2.5 KB/s (objetivo ≤ 4).
- 2026-12-16 · **Carga lógica en Lune** (`tests/arnes/CargaServidor`): motor, servicio automático
  de A y 9, NPC, eventos y sesiones de conductor con 30 jugadores virtuales (6 conductores con
  asistencias, 24 pasajeros a bordo al azar). El tiempo de paso es CPU de Luau en Lune: sirve para
  comparar antes y después; el del servidor real se mide en Studio (MicroProfiler). Solo 2
  conductores obtienen turno a la vez: un turno empieza cuando llega un tren a la terminal con
  puertas abiertas y la rebanada tiene 7 trenes; los demás esperan (comportamiento correcto).
- 2026-12-16 · **Presupuestos por bloque** (`tools/rendimiento/presupuestos`): la vía se cuenta por
  celdas de 500 m (como los bloques de la ciudad), no como un solo bloque de varios km. Todos los
  bloques quedan dentro de `Config` (2 000 instancias, 60 000 triángulos, 8 texturas); el más denso
  es LA-06-cercana (31 546 triángulos).
- 2026-12-16 · **Sombras en Auditorio:** solo una de cada `Config.LucesConSombraCadaN` (2)
  luminarias proyecta sombra: de 24 a 12 luces puntuales con sombra en el andén profundo (las
  sombras de luces puntuales son lo más caro de la iluminación Future en gama baja). El efecto en
  cuadros por segundo se mide en Studio (guion de ENTREGA-23).
- 2026-12-16 · **Streaming sin cambios en la nube:** `StreamingEnabled` ya está activo, la ciudad
  importada es Atomic por bloque y el horizonte Persistent (Fase 12). No se cambian
  `StreamingTargetRadius` ni `StreamingMinRadius` sin medir: la comparación (valores por omisión
  contra mínimo de 192 studs, ~5 s de tren a 80 km/h) queda en el guion de Studio.
- 2026-12-16 · **Guardado robusto:** `SesionGuardado` reintenta abrir y cerrar sesión con espera
  1, 2, 4 s (`Config.ReintentosGuardado` = 3; ProfileStore además reintenta por dentro), saca al
  jugador con «No se pudo cargar tu partida…» si no hay perfil (antes usaba el aviso de sesión
  duplicada), marca guardados fallidos como pendientes y `BindToClose` libera todas las sesiones.
- 2026-12-17 · **Fase 19 · Config v1 congelado:** `VersionJuego` 0.19.0. Las 207 variables quedan
  como v1 de la rebanada (tabla en `evidencia/fase-19/config-v1.md`); cualquier cambio posterior se
  anota aquí con su medición.
- 2026-12-17 · **Costo de la red sobre lo visible:** la ciudad se estima sobre los ~78 km de
  superficie, elevado y trinchera de la longitud de servicio (`datos/segmentos.csv`), no sobre los
  226 km (que incluyen maniobras y talleres); el promedio por km usa solo corredores lineales (JAM
  es puntual). Herramienta: `tools/evidencia/costos19.py`.
- 2026-12-17 · **Plano con avance:** `mapa_red.py` lee `evidencia/generacion/estaciones_generadas.json`
  (lo escribe `tools/rendimiento/presupuestos.luau`) y dibuja las zonas con ciudad generada.
