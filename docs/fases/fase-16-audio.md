# Fase 16 — Audio

**Rama:** `fase/16-audio` · **Depende de:** 05 (anuncios) y 10 (eventos) · **Bloque:** audio

## 1. Objetivo

Que el Metro suene a Metro sin usar grabaciones ni voces oficiales (sección 12 de los
requerimientos).

## 1.1 Experiencia de juego

- En el andén se oye el murmullo según cuánta gente hay, pasos y el torniquete.
- Al llegar el tren, el rechinido de frenado: férreo en la Línea A, neumático en la 9, la 4 y la
  7.
- Suenan las puertas y el aviso de cierre.
- Dentro del tren, el ruido de rodadura cambia con la velocidad y al pasar de túnel a superficie.
- La voz anuncia «Siguiente estación: Agrícola Oriental».
- Con lluvia se oye el agua sobre la bóveda y sobre el techo del tren.
- En el andén elevado se oyen el viento y el tráfico de abajo.

## 2. Alcance

**Dentro:** anuncios por voz, sonidos de tren y estación, ambientes por zona, lluvia y mezcla.

**Fuera:** música.

## 3. Requisitos

1. **Voz (H-37).**
   - Se generan fuera de Roblox, con un sintetizador de licencia abierta (por ejemplo, Piper con
     una voz en español de licencia compatible), todas las frases de la sección 11.4 y los
     anuncios de llegada.
   - Antes de elegir, se busca si Roblox ofrece voz sintetizada en el motor y se comparan
     calidad y costo.
   - Las frases con nombre de estación se generan por estación desde `DatosRed`, una frase por
     estación y tipo.
1b. **Sonido de tracción por tren** (`conduccion-y-capacitacion.md` §9). Se sintetiza desde la
    ficha:
    - **FM-86:** chopper de tiristores de 438 Hz (2 × 219 Hz) modulado por la corriente.
    - **FE-07:** VVVF IGBT con su secuencia de modulación.
    - **Neumático clásico:** chopper de tono fijo.
    - **MP-82:** progresiones audibles.
    - **SACEM:** pitido de 1 s por sobrevelocidad y tono continuo en FU.
    - Arillo: alarma de hombre muerto.
    - Avisos de puertas por modelo.

    Si el dueño puede aportar grabaciones de campo propias, se usan como referencia para ajustar
    la síntesis.
2. **Efectos:**
   - generados por síntesis (Python con numpy o scipy, o Blender) o tomados de bibliotecas con
     licencia CC0 o equivalente, registrada;
   - rodadura por velocidad (capas mezcladas por velocidad), frenado de servicio y de
     emergencia, puertas, aviso de cierre, claxon, torniquete y escalera eléctrica.
3. **Ambientes por zona:**
   - túnel;
   - estación subterránea;
   - estación de superficie con ciudad;
   - elevada con viento y tráfico;
   - interior de tren.

   Cambio por zonas con `SoundGroup` y transición suave.
4. **Lluvia** por fase del evento, distinta bajo techo y a la intemperie.
5. **Mezcla:**
   - grupos (voz, tren, ambiente, efectos);
   - ducking de ambiente cuando habla la voz;
   - límites de sonidos simultáneos para celular.
6. **Subida de audio.** La sesión Studio importa los archivos, o Claude los sube por Open Cloud
   con clave (decisión del dueño). Los IDs quedan en `src/shared/Audio/Ids.luau`, generado.
7. **Licencias** en `atribuciones.md`.

## 4. Contratos

`Audio.reproducir(clave, contexto)` en el cliente, disparado por `EventoJuego` y por el estado
del tren.

## 5. Datos y Config

Nuevas: `VolumenesPorGrupo`, `MaxSonidosSimultaneos` (propuesto 24).

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Todas las frases de la sección 11.4 y los anuncios generados, con licencia registrada | N2 | Lista más archivos |
| 2 | Ninguna grabación ni voz oficial del STC | — | Revisión |
| 3 | Recorrido con todos los ambientes y transiciones | N6 | Video con audio |
| 4 | Sin cortes por límite de sonidos en hora pico con lluvia | N6 | Video |

## 7. Verificación en Studio

Recorrido completo con audio como pasajero y como conductor, con lluvia. Grabar con sonido.

## 8. Guía de celular

Con audífonos: ¿suena a Metro? ¿Se entiende la voz?

## 9. Decisiones del dueño

- Elegir la voz.
- Camino de subida del audio.

## 10. Informe de cierre

Lista de sonidos, fuentes y licencias.
