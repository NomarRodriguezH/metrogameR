# Entrega 21 — Fase 16: Audio

**Fecha:** 2026-12-16 · **Paquetes:** `entrega-21.bundle` (todas las ramas; incluye 04 a 20) y
`audio-21.tar.gz` (los WAV generados: 69 sonidos sueltos y 4 hojas; no va al repositorio) · **De:**
Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/15-corredor-b` | Igual que en las entregas 04 a 20 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-20.md` |
| `fase/16-audio` | **Fase 16 en la nube:** el Metro suena. Voz de los anuncios con la voz sintetizada de Roblox (`AudioTextToSpeech`) y respaldo con archivos; rodadura por capas según la velocidad (férrea en la A, neumática en la 9, 4, 7 y B), tracción por modelo (FM-86, FE-07, neumático), frenado, puertas y aviso de cierre por modelo, claxon, torniquete, escalera eléctrica, pasos y murmullo según la gente; ambientes de túnel, estación subterránea, superficie, elevada e interior del tren con fundidos; lluvia a la intemperie, sobre techo y sobre el tren; en la cabina, el tono de FU, el pitido de SACEM y la alarma del arillo. Mezcla en 4 grupos con ducking y tope de 24 sonidos | Subir, abrir un PR **hacia `fase/15-corredor-b`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-21.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/16-audio`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 20, hazlos primero.
> - Abre un PR de `fase/16-audio` hacia `fase/15-corredor-b` con la sección «Informe de cierre»
>   de `entregas/ENTREGA-21.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Descomprime `audio-21.tar.gz` fuera del repositorio y sube las hojas como dice el paso 1 de
>   «Verificación en Studio». Pon los ids en `assets/audio/ids.json`, corre
>   `python tools/audio/ids_luau.py` y haz commit de `ids.json` y `src/shared/Audio/Ids.luau`
>   en `fase/16-audio`.
> - Haz la verificación en Studio de la Fase 16 (sección de abajo). Graba con sonido. Guarda
>   capturas, videos (o su enlace) y resultados en `evidencia/fase-16/studio/` (con
>   `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-21.bundle` con `git bundle create vuelta-21.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/16-audio`, `rojo serve` y Play. Usa audífonos.

1. **Subir el audio.** En Studio, *Window → Asset Manager → Bulk Import* (o el Creator Dashboard)
   y sube `audio/hojas/hoja_efectos_1.wav` y `hoja_efectos_2.wav` a la cuenta o grupo del juego.
   Las hojas de voz (`hoja_voz_1.wav` y `hoja_voz_2.wav`) **solo** si la voz del motor no funciona
   (paso 2). Copia cada id numérico en `assets/audio/ids.json`
   (`{"hoja_efectos_1": "1234…", …}`) y corre `python tools/audio/ids_luau.py`. Si Studio
   rechaza WAV, exporta la hoja a OGG con Audacity (mismo nombre, sin recortar ni normalizar: las
   regiones dependen de los segundos exactos). Anota si alguna hoja quedó en moderación.
2. **Voz del motor.** En la barra de comandos:
   ```lua
   local t = Instance.new("AudioTextToSpeech", game.SoundService); t.Text = "Siguiente estación: Agrícola Oriental"; t.VoiceId = "102"; local o = Instance.new("AudioDeviceOutput", t); local w = Instance.new("Wire", t); w.SourceInstance = t; w.TargetInstance = o; t:LoadAsync(); t:Play()
   ```
   Repite con `VoiceId = "101"`. Anota si suena, si es español de México o neutro y cuál se
   entiende mejor. Si ninguna funciona, cambia `Config.VozAnuncios.modo` a `"archivos"` y sube las
   hojas de voz.
3. **Pasajero en hora pico con lluvia.** Menú de pruebas → hora pico y lluvia. Recorre:
   calle → torniquete → escalera eléctrica → andén de Pantitlán A (murmullo, pasos, tren llegando
   con rechinido férreo y «Tren llegando», puertas y aviso de cierre) → a bordo hasta Agrícola
   Oriental (rodadura que cambia con la velocidad, «Siguiente estación: Agrícola Oriental», cambio
   de túnel a superficie, lluvia sobre el techo del tren) → bajar y salir a la calle (lluvia a la
   intemperie). Repite en Pantitlán 9 (frenado neumático), Jamaica (elevada: viento y tráfico) y
   Auditorio (subterránea profunda).
4. **Conductor.** Un turno con FM-86 y otro con FE-07: tracción de cada uno (el FE-07 con los
   escalones del VVVF al arrancar), aviso de cierre distinto, pitido de SACEM al pasarte de la
   velocidad, tono continuo en FU y alarma al soltar el arillo.
5. **Límite de sonidos (criterio 4):** en hora pico con lluvia, en el andén de Pantitlán con dos
   trenes, escucha si algo se corta de golpe. En la consola del cliente:
   `require(game.Players.LocalPlayer.PlayerScripts.Cliente.Audio).activos()` (debe quedar ≤ 24).
6. **Celular** (guía §8): con audífonos, ¿suena a Metro? ¿se entiende la voz?
7. Anota cualquier error de consola con su mensaje completo.

## Informe de cierre de la Fase 16

**Criterios de aceptación** (`docs/fases/fase-16-audio.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Todas las frases de la sección 11.4 y los anuncios generados, con licencia registrada | **Cumplido (N2)**: 32 frases (las 8 de §11.4 y «Tren llegando», «Próximo tren dirección …» por terminal, «Siguiente estación» y «Estación …» por estación desde `DatosRed`, «Correspondencia con Línea N»), cada una con su archivo de respaldo, fuente, licencia y sha256 | `assets/audio/frases.json`, `assets/audio/catalogo.json`, `tests/datos/test_audio.py` |
| 2 | Ninguna grabación ni voz oficial del STC | **Cumplido (revisión y N2)**: todos los efectos son síntesis propia (numpy) y la voz es la del motor de Roblox o espeak-ng; la prueba falla si una fuente no es «síntesis propia» o «espeak-ng» | `tools/audio/sintetizar.py`, `docs/atribuciones.md` |
| 3 | Recorrido con todos los ambientes y transiciones | N1: zonas, capas y lluvia **cumplido**; N6: **pendiente de Studio** (paso 3) | `tests/compartido/fase16.prueba.luau` |
| 4 | Sin cortes por límite de sonidos en hora pico con lluvia | N1: tope con prioridad **cumplido** (caso peor: 8 bucles, 16 durante un fundido, contra 24); N6: **pendiente de Studio** (paso 5) | `tests/compartido/fase16.prueba.luau`, `docs/decisiones.md` |

**Qué se construyó:**

- **Herramientas** (`tools/audio/`): `frases.luau` (Lune: frases desde `DatosRed` y `Textos`),
  `sintetizar.py` (37 efectos y 32 voces de respaldo con espeak-ng), `hojas.py` (4 hojas para
  subir 4 archivos en lugar de 69) e `ids_luau.py` (genera `src/shared/Audio/Ids.luau`).
- **Juego:** `MezclaAudio` (puro: ambiente por zona, rodadura por capas, sonido por línea y
  modelo, lluvia, ducking, tope con prioridad, murmullo según gente); `Audio` en el cliente
  (`Audio.reproducir(clave, contexto)` y `Audio.voz(texto)` con cola); `AudioCliente`
  (anuncios del tren en el que vas y avisos de eventos, ambientes con fundido, trenes, cabina).
  Config nuevas: `VolumenesPorGrupo`, `MaxSonidosSimultaneos` (24), `DuckingAmbienteVoz`,
  `DuckingTrenVoz`, `VozAnuncios`, `FundidoAudioSegundos`, `RadioZonaAudioStuds`,
  `DistanciaAudioTrenStuds`, `VelocidadAvisoLlegadaKmh`, `EsperaAvisoLlegadaSegundos`,
  `RetrasoCierrePuertasSegundos`. Cero mensajes nuevos entre cliente y servidor.

**Lista de sonidos, fuentes y licencias** (efectos: síntesis propia, CC0; voz: motor de Roblox, o
espeak-ng 1.51 es-419 de respaldo):

| Clave | Grupo | Bucle | Duración | Qué es | Hoja |
|---|---|---|---:|---|---|
| `traccion_fm86` | tren | sí | 3.8 s | FM-86: chopper de tiristores 438 Hz (2 × 219 Hz) | hoja_efectos_1 |
| `traccion_neumatico` | tren | sí | 3.8 s | Neumático clásico: chopper de tono fijo | hoja_efectos_1 |
| `traccion_fe07_arranque` | tren | no | 4.5 s | FE-07: VVVF IGBT, secuencia de modulación al arrancar | hoja_efectos_1 |
| `traccion_fe07` | tren | sí | 3.8 s | FE-07: VVVF en crucero | hoja_efectos_1 |
| `traccion_mp82` | tren | sí | 4.0 s | MP-82: progresiones audibles | hoja_efectos_1 |
| `sacem_pitido` | efectos | no | 1.0 s | SACEM: pitido de 1 s por sobrevelocidad | hoja_efectos_1 |
| `sacem_fu` | efectos | sí | 2.75 s | SACEM: tono continuo en FU | hoja_efectos_1 |
| `arillo_alarma` | efectos | sí | 1.95 s | Arillo: alarma de hombre muerto | hoja_efectos_1 |
| `rodadura_ferrea_baja` | tren | sí | 5.75 s | Rodadura férrea (Línea A), baja velocidad | hoja_efectos_1 |
| `rodadura_ferrea_media` | tren | sí | 5.75 s | Rodadura férrea, velocidad media | hoja_efectos_1 |
| `rodadura_ferrea_alta` | tren | sí | 5.75 s | Rodadura férrea, alta velocidad | hoja_efectos_1 |
| `rodadura_neumatica_baja` | tren | sí | 5.75 s | Rodadura neumática (9, 4, 7), baja | hoja_efectos_1 |
| `rodadura_neumatica_media` | tren | sí | 5.75 s | Rodadura neumática, media | hoja_efectos_1 |
| `rodadura_neumatica_alta` | tren | sí | 5.75 s | Rodadura neumática, alta | hoja_efectos_1 |
| `frenado_ferreo` | tren | no | 3.0 s | Frenado de servicio férreo: rechinido | hoja_efectos_1 |
| `frenado_neumatico` | tren | no | 3.0 s | Frenado de servicio neumático | hoja_efectos_1 |
| `frenado_emergencia_ferreo` | tren | no | 3.5 s | Frenado de emergencia férreo | hoja_efectos_1 |
| `frenado_emergencia_neumatico` | tren | no | 3.5 s | Frenado de emergencia neumático | hoja_efectos_1 |
| `puertas_abrir` | efectos | no | 1.6 s | Apertura de puertas | hoja_efectos_1 |
| `puertas_cerrar` | efectos | no | 1.6 s | Cierre de puertas | hoja_efectos_1 |
| `aviso_cierre` | efectos | no | 1.44 s | Aviso de cierre (genérico, no el del STC) | hoja_efectos_1 |
| `aviso_cierre_fm86` | efectos | no | 1.6 s | Aviso de cierre FM-86: tono monofónico (síntesis desde la ficha) | hoja_efectos_1 |
| `aviso_cierre_fe07` | efectos | no | 1.2 s | Aviso de cierre FE-07: aviso digital (síntesis genérica) | hoja_efectos_1 |
| `aviso_cierre_neumatico` | efectos | no | 1.65 s | Aviso de cierre neumático: campana (síntesis desde la ficha) | hoja_efectos_1 |
| `claxon` | tren | no | 1.2 s | Claxon | hoja_efectos_1 |
| `torniquete` | efectos | no | 0.7 s | Torniquete | hoja_efectos_1 |
| `escalera_electrica` | ambiente | sí | 4.75 s | Escalera eléctrica | hoja_efectos_2 |
| `paso` | efectos | no | 0.09 s | Paso | hoja_efectos_2 |
| `murmullo` | ambiente | sí | 9.5 s | Murmullo de andén (se mezcla según los NPC) | hoja_efectos_2 |
| `ambiente_tunel` | ambiente | sí | 11.5 s | Túnel | hoja_efectos_2 |
| `ambiente_subterranea` | ambiente | sí | 11.5 s | Estación subterránea | hoja_efectos_2 |
| `ambiente_superficie` | ambiente | sí | 11.5 s | Estación de superficie con ciudad | hoja_efectos_2 |
| `ambiente_elevada` | ambiente | sí | 11.5 s | Estación elevada: viento y tráfico abajo | hoja_efectos_2 |
| `ambiente_interior_tren` | ambiente | sí | 11.5 s | Interior de tren | hoja_efectos_2 |
| `lluvia_intemperie` | ambiente | sí | 7.5 s | Lluvia a la intemperie | hoja_efectos_2 |
| `lluvia_techo` | ambiente | sí | 7.5 s | Lluvia sobre bóveda o cubierta | hoja_efectos_2 |
| `lluvia_tren` | ambiente | sí | 7.5 s | Lluvia sobre el techo del tren | hoja_efectos_2 |

Voz de respaldo: 32 frases (`voz_*`), 93 s en total, hojas `hoja_voz_1` y `hoja_voz_2`.

**Pruebas:** 195 de Lune (9 nuevas) y 45 de datos (7 nuevas, con revisión de que ningún WAV
recorta ni está en silencio) en verde; StyLua y Selene sin avisos; `rojo build` correcto;
luau-lsp sin errores nuevos.

**Para el dueño (§9, sin bloquear):**

- **Voz:** recomendada la voz del motor `102` (femenina en español) si en Studio se oye bien; la
  de espeak-ng es entendible pero robótica.
- **Subida:** recomendado que la sesión de Studio suba las 2 hojas de efectos (no hace falta clave
  de Open Cloud). Si se prefiere que Claude suba por Open Cloud, hace falta una clave de API con
  permiso de assets, que se pide con el formulario seguro (nunca en el chat).

**Deuda conocida:** los trenes de servicio de la Línea A suenan a FM-86 (el cliente no recibe su
modelo); el aviso de cierre del FE-07 es genérico (la ficha no lo describe); los efectos son
síntesis y se pueden afinar con grabaciones de campo propias del dueño, si las hay (§3 1b).
