# Arquitectura técnica — Metro CDMX: Hora Pico

Mapa del código para personas y para IA. Explica **qué hay, dónde está, cómo se conecta y por
qué**. El detalle de cada decisión está en `docs/decisiones.md`; el alcance, en
`docs/requerimientos-rebanada-prueba.md` y `docs/resolucion-huecos.md` (este último manda).

Estado: rebanada de prueba hasta la Fase 18 (ver `docs/estado.md`). Repositorio:
https://github.com/NomarRodriguezH/metrogameR

---

## 1. Qué es

Juego de Roblox con doble propósito:

- **Videojuego:** ser pasajero (misiones de ruta, transbordos, objeto perdido) o conductor (turnos
  con calificación) en el Metro de la Ciudad de México.
- **Simulador de capacitación** (no oficial): escenarios C1–C10 con evaluación por procedimiento,
  instructor y repetición.

La **rebanada de prueba** cubre: Línea A (Pantitlán → Agrícola Oriental → Canal de San Juan),
Pantitlán Línea 9 con pasillo de transbordo, tres arquetipos (Jamaica L4 elevada, Auditorio L7
profunda, corredor B en Ecatepec), ciudad generada desde datos abiertos, NPC, eventos (lluvia e
inundación, objeto en vías), audio, HUD y guardado.

## 2. Principios que explican el código

| Principio | Consecuencia en el código |
|---|---|
| **Datos primero** | Ningún nombre, coordenada, distancia, color o tipo de la red se escribe a mano: todo sale de `src/shared/DatosRed.luau` (generado). Lo mismo para la ciudad (`DatosCiudadMallas`, `DatosCarriles`, `DatosCielos`), los escenarios (`DatosEscenarios`), los trenes (`DatosTrenes`) y el audio (`Audio/Ids`). |
| **Config único** | Todo número de ajuste vive en `src/shared/Config.luau`, cada uno con propósito, unidad, rango, nota y estado. Se lee como `Config.v.Nombre`. |
| **Textos únicos** | Todo texto visible vive en `src/shared/Textos.luau` (sección 11 de requerimientos y H-38). Plantillas con `{clave}`; se llenan con `Textos.f`. Una prueba N1 revisa que ninguna pantalla tenga cadenas sueltas. |
| **Lógica pura separada** | La lógica (cinemática, motor, misiones, calificación, eventos, NPC, guardado, mezcla de audio, HUD) va en módulos sin servicios de Roblox para probarla con Lune. Los servicios (`src/server/Servicio*.luau`) y scripts del cliente solo envuelven y conectan. |
| **Servidor autoridad** | El cliente manda intenciones por `Intencion`; el servidor valida todo. |
| **Trenes H-14** | Simulación 1D en el servidor (`MotorTrenes`) a `TasaSimulacionServidorHz` (10 Hz); el cliente dibuja e interpola (`RenderTrenes`, `Reconstruccion`). Nunca física libre. |
| **Escala** | F = 2 (decisión del dueño), `MetrosPorStud` 0.28, hipótesis de ciudad A. Mundo: X = x / F / mps, Z = −y / F / mps (x al oriente, y al norte, metros reales desde el Zócalo). `Escala.luau` hace las conversiones. |

## 3. Estructura del repositorio

```
src/
  shared/        → ReplicatedStorage.Compartido   (módulos puros y datos generados)
  server/        → ServerScriptService.Servidor    (servicios y generadores de escena)
  client/        → StarterPlayer.StarterPlayerScripts.Cliente (scripts y HUD)
Paquetes/        → ServerScriptService.Paquetes    (ProfileStore, Apache 2.0)
assets/roblox/   → mallas importadas (.rbxm) de ciudad y vehículos (ServerStorage / ReplicatedStorage)
assets/audio/    → catálogo de sonidos, frases, hojas e ids (los WAV no van al repositorio)
assets/ciudad/   → muestras y cielos de prueba
datos/           → datos fuente (CSV/JSON), ADN de estaciones, fichas de trenes, control, escenarios
tools/           → generadores e importadores fuera de Roblox (Python, Lune, Blender)
tests/           → pruebas N1/N3 (Lune) y N2 (pytest)
evidencia/       → capturas, renders, mediciones y reportes por fase
docs/            → especificaciones, decisiones, estado, guías
entregas/        → ENTREGA-NN.md: instrucciones y informe de cierre de cada entrega
default.project.json → árbol de Rojo
```

## 4. Flujo de datos

```
OSM / SGIRPC / Overture / Copernicus DEM            datos/crudos (no todo va al repo)
        │ tools/datos/*.py (importar, segmentar, enriquecer, pasillos)
        ▼
datos/*.csv, *.json  ──tools/datos/importar.py──►  src/shared/DatosRed.luau (con hashDatos)
datos/adn/*.json (ADN por estación) ──────────────► familias de estación (src/server/Generacion/Familias)
datos/trenes/*.json, datos/control/*.json ───────► DatosTrenes / FichaTren / SACEM
datos/escenarios/*.json, datos/faltas.json ──────► DatosEscenarios / Textos.faltas

Huellas de edificios + DEM ──tools/ciudad (Blender bpy)──► build/ciudad/*.glb + manifiestos
        │ prueba_ciudad → datos_luau → paquetes → presupuestos
        ▼
src/shared/DatosCiudadMallas.luau, DatosCarriles.luau, DatosCielos.luau
        │ Studio: Importador 3D → assets/roblox/ciudad/*.rbxm (MeshParts por nombre)
        ▼
IntegracionCiudad coloca cada MeshPart por nombre «<bloque>__<material>_<k>» con centro/tamaño/color del manifiesto

tools/audio: frases.luau → sintetizar.py → hojas.py → ids_luau.py → src/shared/Audio/Ids.luau
```

Los archivos generados dicen «GENERADO por … no editar» en su cabecera. Para cambiarlos se cambia
la fuente y se regenera.

## 5. Servidor (`src/server`)

`Arranque.server.luau` valida `Config` y datos, crea los canales (`Red.luau`), genera escenas y
arranca los servicios en este orden:

| Servicio | Qué hace | Núcleo puro |
|---|---|---|
| `ServicioTrenes` | Paso fijo del motor a 10 Hz; manda `PaqueteTrenes` (binario) por `EstadoTrenes` (no fiable) a todos; reloj del día y anuncios. | `MotorTrenes`, `GrafoVia`, `ServicioAutomatico`, `Horario`, `Reloj`, `Piloto`, `Cinematica` |
| `ABordoServidor` | Valida que un jugador va a bordo (marco local del tren). | `ValidacionAbordo` |
| `ServicioNPC` | NPC lógicos a 4 Hz; réplica de cambios por `EstadoNPC`. | `NPC`, `PoseNPC` |
| `ServicioPasajero` | Roles, ofertas, misiones de ruta y objeto perdido, pagos, guardado. | `Mision`, `Rutas`, `Guardado` |
| `ServicioGuardado` | ProfileStore con reintentos y `BindToClose`. | `SesionGuardado`, `Guardado` (esquema v1) |
| `ServicioConductor` | Turnos, cabina, SACEM, PCC simulado, capacitación, instructor; estado de cabina en diferencias por `EstadoConductor`. | `SesionConductor`, `Conductor`, `DinamicaTren`, `SACEM`, `PuertasConductor`, `ReguladorPCC`, `Turnos`, `Calificacion`, `Escenario`, `EvaluacionProcedimiento`, `Repeticion`, `EstadoDelta` |
| `ServicioEventos` | Lluvia con inundación en la A y objeto en vías. | `Eventos` |
| `ServicioTrenPaso` | Origen determinista de los trenes de paso de los arquetipos. | `TrenPaso` |
| `Barreras` | Bordes y salidas cerradas de la rebanada. | — |
| `Pruebas` | Menú de pruebas (Studio o `Config.AdministradoresPrueba`). | — |

### Generación de escenas (`src/server/Generacion`)

| Escena | Contenido |
|---|---|
| `Escena03` | Vía de A y 9, andenes por familia (ADN), pasillo A–9, ciudad de cajas o de mallas (`IntegracionCiudad`), aparición. |
| `Escena13` | Jamaica L4: viaducto, vestíbulo, ciudad JAM, tren de paso. |
| `Escena14` | Auditorio L7: estación profunda (−25 m), acceso de ~100 m, tren de paso. |
| `Escena15` | Corredor B: vía de superficie, 3 estaciones volumen simple, ciudad LB. |

Piezas: `GeneradorVia`, `GeneradorAndenes`, `GeneradorPasillo`, `GeneradorCiudad`, `Cajas`,
`Marcadores` y las familias (`Familias/*.luau`, con `Modulos.luau` reutilizable). Una familia
recibe el ADN de la estación y construye su volumen; `GeometriaRebanada` da trazas y portales.

## 6. Cliente (`src/client`)

| Script | Qué hace |
|---|---|
| `RenderTrenes` | Dibuja trenes desde el paquete (interpola), sube y baja al jugador, letreros. Llena `EstadoCliente`. |
| `Pasajero` | Pantalla inicial, HUD de pasajero, menú de misiones, mapa, correr, sentarse, modo vista. |
| `Conductor` | Cabina 3D (`ModeloCabina`), VISUCAB, mandos (PC, táctil, mando), cámara, HUD de cabina. |
| `Informe`, `Instructor` | Informe y repetición de capacitación; panel del instructor. |
| `MenuPruebas` | Menú de pruebas. |
| `NPCCliente`, `PersonasCliente`, `TraficoCliente` | NPC del andén (red); personas y tráfico de calle (sin red, deterministas). |
| `Luz` | Hora del día, cielo por zona, bruma, ventanas. |
| `Pantallas`, `EscaleraElectrica`, `EventosCliente`, `TrenPasoCliente` | Pantallas de andén, escaleras, visuales de eventos, trenes de paso. |
| `AudioCliente` + `Audio` | Ambientes por zona, trenes, voz (TTS del motor o archivos), cabina. Mezcla en `MezclaAudio`. |

**HUD (`src/client/HUD`)**: `Tema` (paleta, tipografía, escala), `Componentes` (pantalla, tarjeta,
etiqueta, botón ≥ 44 pt, fila, aviso, contador, desplazable) y pantallas que **solo construyen**
(`Inicio`, `ComoJugar`, `Creditos`, `HUDPasajero`, `HUDConductor`, `InformeCapacitacion`,
`PanelInstructor`, `MenuPruebas`). Los scripts conectan eventos. Funciones `ajustar` reacomodan
según el área segura; `Componentes.escalar` aplica `UIScale` en pantallas grandes.

`EstadoCliente.luau` es el estado compartido entre scripts del cliente (trenes, a bordo, cabina,
lluvia, cielo abierto, modo vista).

## 7. Red (canales en `Red.luau`)

| Canal | Tipo | Contenido | Ritmo |
|---|---|---|---|
| `Intencion` | RemoteEvent cliente→servidor | intenciones `{tipo=…}` (validadas) | a demanda |
| `EventoJuego` | RemoteEvent servidor→cliente | avisos, anuncios, misiones, mensajes del conductor, estados completos | a demanda |
| `EstadoTrenes` | UnreliableRemoteEvent | `PaqueteTrenes` binario | 10 Hz |
| `EstadoNPC` | UnreliableRemoteEvent | cambios de NPC (binario) | 4 Hz |
| `EstadoConductor` | UnreliableRemoteEvent | estado de cabina (completo cada 1 s, diferencias entre medio) | 10 Hz |
| `EstadoServicio` | Folder con atributos | reloj, franja, evento activo, salidas, señales | 1–2 Hz |

Medido (Fase 18): ~1.5 KB/s por pasajero, ~2.5 KB/s por conductor (objetivo ≤ 4 KB/s).

## 8. Pruebas (`docs/pruebas-en-la-nube.md`)

| Nivel | Qué | Dónde |
|---|---|---|
| N1 | Lógica pura en Lune con el árbol de Rojo reconstruido (`tests/arnes/Cargador.luau`) | `tests/compartido/*.prueba.luau` |
| N2 | Datos y pipelines (pytest) | `tests/datos/*.py` |
| N3 | Escenas generadas en Lune (instancias reales de `@lune/roblox`) | `tests/escena/*.prueba.luau` |
| N4 | Renders y capturas fuera de Studio | `tools/escena`, `tools/ciudad/render*.py`, `tools/hud` |
| N5 | Servidor real (Open Cloud, con clave) | `tests/nube/` (no se ha usado: falta clave) |
| N6 | Studio (sesión de Windows) | sección «Verificación en Studio» de cada `ENTREGA-NN.md` |
| N7 | Celular real / personas | guía de celular de cada fase |

Arneses: `Cargador` (require por instancia como en Roblox), `Prueba` (TAP), `BotCapacitacion`
(conductor virtual), `PantallasHUD` (todas las pantallas por dispositivo), `CargaServidor`
(30 jugadores virtuales).

Limitaciones de Lune: no hay `WaitForChild` (usar `FindFirstChild` primero), ni eventos de
instancias (`:Connect`), ni `Position` en partes (usar `CFrame.Position`). Por eso los módulos que
se prueban no conectan eventos.

## 9. Generados y cómo regenerarlos

| Archivo | Comando |
|---|---|
| `src/shared/DatosRed.luau` | `python3 tools/datos/importar.py` |
| `src/shared/DatosCiudadMallas.luau`, `DatosCarriles.luau`, `DatosCielos.luau` | `tools/ciudad`: `generar.py` (×4 corredores) → `prueba_ciudad.py` → `datos_luau.py` → `paquetes.py` → `presupuestos.py` (ver `tools/ciudad/README.md`) |
| `src/shared/Audio/Ids.luau` | `lune run tools/audio/frases` → `python3 tools/audio/sintetizar.py` → `hojas.py` → `ids_luau.py` |
| Planos de la red | `python3 tools/evidencia/mapa_red.py --salida evidencia/mapa/red --capa red` (también `--capa vista` y `--recorte rebanada`) y `perfiles.py --salida evidencia/mapa/perfiles` |
| Capturas del HUD | `lune run tools/hud/exportar` → `python3 tools/hud/render.py` |
| Rendimiento | `lune run tools/rendimiento/carga` y `lune run tools/rendimiento/presupuestos` |

## 10. Dónde tocar para…

| Quiero… | Archivo |
|---|---|
| cambiar un número de ajuste | `src/shared/Config.luau` (con nota y motivo) |
| cambiar un texto visible | `src/shared/Textos.luau` |
| agregar una estación | ADN en `datos/adn/`, familia en `src/server/Generacion/Familias/`, escena que la use |
| agregar una línea a la simulación | `GrafoVia` (aristas), `Horario.perfil`, `ServicioAutomatico:poblar` |
| cambiar la física del tren | `DinamicaTren`, fichas en `datos/trenes/` |
| agregar un escenario de capacitación | `datos/escenarios/` + `tools/datos/importar.py` + `Escenario.luau` |
| agregar un sonido | `tools/audio/sintetizar.py` (efecto) y regenerar hojas e ids |
| agregar una pantalla | `src/client/HUD/<Pantalla>.luau` + entrada en `tests/arnes/PantallasHUD.luau` |
