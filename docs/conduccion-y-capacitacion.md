# Metro CDMX: Hora Pico — Conducción y capacitación

**Decisión del dueño (2026-12-15):** la experiencia de conducir el Metro es una de las
**prioridades del juego**, con **doble propósito**:

1. **Videojuego:** divertido y accesible en celular y PC.
2. **Simulador de capacitación:** fiel a cómo se conduce realmente cada tren del STC.

No es un simulador genérico: **cada modelo de tren y cada sistema de señalización se conducen
distinto**.

**Precedencia.** Este documento manda sobre la sección 7 de `core-v1.md` y sobre las secciones
6.4, 10.4, 10.7 y 11.3 de los requerimientos en todo lo relativo a conducción. Se integra a
`resolucion-huecos.md` como bloque G.

**Base de evidencia:** `docs/investigacion/conduccion-y-material-rodante.md` (reporte del
2026-12-15) y sus notas en `docs/investigacion/notas-conduccion/`. Los datos llevan su nivel de
confianza: **A** alta, **M** media, **B** baja, **NC** no confirmado.

---

## 1. El hallazgo que define el diseño

En el STC **la conducción la definen el sistema de señalización y el modo de conducción**, más
que el tren:

| Sistema | Líneas | Qué ve el conductor |
|---|---|---|
| PA 135 kHz | 2, 3, 4, 5, 6, 7, 9 | Velocímetro y señales laterales; la velocidad está codificada en la vía |
| SACEM | A, y documentado en B y 8 hacia 2002 | Pantalla VISUCAB de 512 LED con la velocidad objetivo |
| CBTC Siemens Trainguard MT | 1 (desde noviembre de 2025) | Pantalla de conducción (DMI); bloque móvil |
| CBTC Alstom | 12 | Pantalla de servicio; ATP/ATO |

- **Modos jerárquicos:** PA > CMC > CML > CMR > CL-T2 (en SACEM: PA, CMC y MAV). **Toda
  degradación de modo la autoriza el Puesto Central de Control (PCC).**
- **Los choques reales** (1975, 2015, 2020 y 2023) no fueron fallas de dinámica: ocurrieron en
  **transiciones de modo o de condición** (lluvia, pendiente, falta de aire, cables dañados) con
  mala coordinación entre conductor y regulador.

**Consecuencia para el juego.**

- Lo más valioso que puede entrenar no es «la sensación de acelerar»: son los **modos, las
  sanciones automáticas, los procedimientos y la relación con un regulador** que autoriza, niega
  o se equivoca.
- La sensación de conducir sí importa para el videojuego, y sale de reproducir bien cada tren:
  su manipulador, su respuesta, su cabina y su sonido.

---

## 2. Arquitectura: tres capas de datos independientes

Una misma conducción resulta de combinar tres capas. Ninguna va incrustada en otra.

| Capa | Qué define | Ejemplos |
|---|---|---|
| **Tren** (`datos/trenes/<modelo>.json`) | Dinámica, curvas de tracción y freno, masa, mandos, cabina, lógica de puertas y sonidos | FM-86, FE-07, NM-79, MP-82, NM-22 |
| **Sistema de control** (`datos/control/<sistema>.json`) | Modos, límites por modo, indicaciones en cabina, sanciones, lógica de señales | PA 135, SACEM, CBTC Siemens, CBTC Alstom |
| **Línea** (`DatosRed` más segmentos) | Perfil, pendientes, curvas, tramos descubiertos, zonas de maniobra, sistema de control de cada tramo | Línea A: SACEM, inundable entre Pantitlán y Agrícola Oriental |

**Por qué así:**

- El NM-79 corre con PA 135 en las Líneas 3, 7 y 9 y con SACEM en la 8.
- El MP-68R93 corre con PA 135 en la 5 y con SACEM en la B.
- Agregar un tren nuevo, como los de la renovación de 2027 de la Línea 3 y la Línea A, es
  agregar un archivo de tren, no reescribir el simulador.

**Dinámica longitudinal propia, por script, determinista** (amplía H-14 de
`resolucion-huecos.md`).

1. **Esfuerzo.** Sale de la posición del manipulador, convertida a «señal P» de 0 a 100 mA como
   en el tren real:

   | Posición | T5 | T4 | T3 | T2 | T1 | N | F1 | F2 | F3 | F4 | F5 | F6 | FU |
   |---|---|---|---|---|---|---|---|---|---|---|---|---|---|
   | mA | 100 | 94 | 88 | 82 | 76 | 70 | 62.5 | 55 | 47.5 | 40 | 32.5 | 25 | 0 |

   Luego pasa por la curva de esfuerzo del tren y se limita por adherencia.
2. **Resistencias.** Masa con carga (sensor de carga), resistencia al avance, pendiente y
   curva.
3. **Adherencia.** Depende de la rodadura y el clima: neumático contra acero, y seco contra
   lluvia en tramos descubiertos, con patinaje y deslizamiento.
4. **Frenado.** Combinación de freno eléctrico y neumático con umbrales de velocidad.
   - Neumático clásico: F1–F3 solo eléctricos por encima de 12 km/h, y el eléctrico se
     neutraliza por debajo de 6 km/h.
   - FU solo neumático.
5. **Jerk.** Limitado a menos de 1.0 m/s³ en servicio.
6. **Física de Roblox:** solo para lo visual. La simulación vive en el servidor (H-14) y es
   determinista para poder evaluar y reproducir sesiones.

---

## 3. Trenes del juego: qué se modela y en qué orden

| Prioridad | Tren | Línea y sistema | Por qué | Calidad de datos |
|---|---|---|---|---|
| **1** | **FM-86** (Concarril, chopper 438 Hz, pantógrafo 750 V) | A, SACEM | Es el tren de la rebanada y el **mejor documentado** de la red | Dinámica A, cabina A, SACEM y VISUCAB A |
| **2** | **FE-07** (CAF, VVVF IGBT Mitsubishi) | A, SACEM | La otra flota de la Línea A; contraste chopper contra VVVF | Dinámica M (posible copia de cifras), cabina NC |
| 3 | Neumático clásico (NM-79 como plantilla, variantes NM-83, NC-82, NE-92) | 9 (andén de Pantitlán en la rebanada), PA 135 | Base de casi toda la red; pupitre y modos documentados (SIMCAB) | A |
| 4 | MP-82 | 8, SACEM | Única especificación de frenado por grado (F1 0.3 · F4 1.2 · F6 1.8) y sonido de progresiones documentado | A |
| 5 | NM-22 / NM-16 | 1, CBTC Siemens | Tiene simulador oficial Lander, pero es el **peor documentado públicamente** | Aproximación declarada hasta tener datos oficiales |
| 6 | FE-10 | 12, CBTC Alstom, 1 500 V | Cabinas en remolques, 7 carros y 2.80 m de ancho | B |
| — | MP-68 R93/R96B, NM-73 AR/BR, NM-02 | 5, 4, 6, 7, B, 2 | Fuera de la rebanada | M |

**En la rebanada:**

- **FM-86 completo** en la Línea A, con 9 carros. Los de 6 carros quedan como variante de datos.
- **FE-07 como segunda flota**, con los datos M marcados como provisionales y la cabina
  provisional (H-03) hasta tener referencia.
- **Neumático clásico** en el tren de la Línea 9 del andén de Pantitlán. En la rebanada lo
  conduce solo la IA, pero queda listo para conducirse.
- **Ficha por modelo** en `datos/trenes/` con cada valor, su fuente y su confianza.

**Parámetros de partida.** Del reporte, Tabla 2; se ajustan solo con evidencia.

| Tren | Vmáx diseño / operativa | Aceleración | Frenado de servicio | FU | Masa vacío | Notas |
|---|---|---|---|---|---|---|
| FM-86 | 95–100 / por confirmar en SACEM | 1.0 m/s² hasta 30 km/h; limitador a 1.4 | 1.0 m/s² (3/4 de carga) | 1.27 m/s² | Unas 232–238 t (9 carros) | Regenerativo más reóstato más disco; motores CC de 128/138 kW |
| FE-07 | 85 / 80 | 1.2 (M) | 1.1 (M) | 1.3 (M) | 238–242 t | VVVF IGBT; regenerativo con chopper de frenado |
| Neumático clásico | 80 / 70 + 10 % en PA y CMC | 1.2 | F1–F6 con la curva del MP-82 | 2.0 (solo neumático) | 231.7 t | Zapatas de madera sobre ruedas de seguridad |

---

## 4. Cabina y mandos

### 4.1 Cabina del FM-86 (prioridad 1)

| Elemento | Real | En el juego |
|---|---|---|
| **Manipulador** | Palanca rotativa de 13 posiciones (T1–T5 / N / F1–F6 / FU) con topes en T1 y F6; si se suelta en tracción, un resorte la lleva al freno equivalente | Pasos con tope táctil y visual; vuelta automática al freno al soltar |
| **Arillo de hombre muerto** | **FU 3 s después de soltarlo** | Hay que mantenerlo apretado mientras se conduce (ver §4.3) |
| **Llave C** | PA / CMC / MAV | Selector de modo; el cambio requiere autorización del PCC (§5) |
| **VISUCAB (SACEM)** | Matriz de 512 LED sobre el velocímetro | Velocidad objetivo con marco verde; marco naranja y pitido de 1 s al excederla; marco amarillo con velocidad; «0» sin marco; triángulo rojo al FU; sonido continuo en FU; 6 alarmas rojas (por ejemplo «No salida») |
| **Botón VG amarillo** | Solo en CMC: franquear señales al alto, DBO y límites, con autorización. **No es hombre muerto** | Igual |
| **Puertas** | T1/T2 (lado) → OA (preparación, solo por debajo de 24 km/h; enciende la lámpara LOP) → apertura automática a 6 km/h o menos (SMS) → **V** (anuncio de partida y aviso sonoro) → **FD** (cierre) | Secuencia completa en el modo capacitación; asistida en el modo juego |
| **Pantógrafo** | Conmutador | Subir y bajar; sin pantógrafo arriba no hay tracción |
| **Instrumentos** | Velocímetro de aguja, manómetros MF y ME, voltímetro | Pupitre analógico, legible en celular |
| **Otros** | Bocina, timbre, freno de mano con manivela, cofre de fallas con lámparas («PA no disponible», «Freno de mano aplicado»…) | Bocina y cofre de fallas; freno de mano en escenarios de rampa |

### 4.2 Otras cabinas

- **Neumático clásico (PA 135):** el mismo manipulador y arillo; llaves C, DN, T1, OA y VR;
  botones V y FD. **Sin velocidad en pantalla:** velocímetro y señales laterales.
- **FE-07:** el manipulador CAF es distinto al del FM-86 y su forma no está confirmada. Hasta
  tener referencia, va el manipulador del FM-86 rotulado PROVISIONAL y la caja LS de SACEM.
- **NM-22 (CBTC):** DMI genérica de CBTC, rotulada como aproximación.

### 4.3 Cómo se traducen los mandos a cada dispositivo

| Mando real | PC (teclado y ratón) | Celular | Control (gamepad) |
|---|---|---|---|
| Manipulador de 13 posiciones | W/S suben y bajan un paso; tope en T1 y F6 que hay que «empujar» para pasar a N o a FU | **Palanca vertical en pantalla con muescas** y vibración háptica en cada paso | Gatillos o stick con pasos |
| **Arillo de hombre muerto** | **Mantener Espacio** mientras se conduce; al soltar, alarma y FU a los 3 s | **Mantener el pulgar sobre la palanca**: tocarla es empuñar el arillo; al levantar el dedo, alarma y FU a los 3 s | Mantener un botón de hombro |
| Freno de urgencia directo | Llevar la palanca a FU (S repetido) | Deslizar la palanca al fondo | Gatillo al fondo |
| Llave C (modo) | Menú de cabina con solicitud al PCC | Botón de modo, que abre la solicitud | Menú |
| Puertas (T1 → OA → apertura → V → FD) | Q (izquierda) / E (derecha) seleccionan el lado; R prepara (OA); F da el anuncio de partida (V); G cierra (FD) | Botones por lado, preparación, anuncio y cierre, agrupados | Cruceta y botones |
| VG (vigilancia) | V | Botón amarillo | Botón |
| Bocina | H | Botón | Botón |
| Pantógrafo | P | Botón | Menú |
| Radio con el PCC | T (hablar o elegir mensaje) | Botón de radio | Botón |
| Cámaras | C | Botón | Botón |

El arillo es la mecánica central de la conducción, en el juego y en la capacitación: obliga a
estar atento.

- **Modo juego:** se puede desactivar en «Asistencias» (accesibilidad), lo que baja la
  calificación máxima.
- **Modo capacitación:** siempre activo.

---

## 5. El regulador del PCC

Es la pieza que más falta en los juegos existentes y la que más enseña.

**Regulador simulado (IA).** Lo lleva el servidor:

- Asigna el tren.
- Autoriza o niega degradaciones de modo: «PCC autoriza CMC hasta Canal de San Juan».
- Impone el **Despacho Bajo Orden** (DBO, «No salida» en el VISUCAB).
- Declara la **marcha de seguridad** por lluvia: CMR a 35 km/h en recta y 15 km/h en curva; en
  SACEM, MAV.
- Ordena detenerse, retroceder o esperar.
- Exige reportes («informe al centro de mando»).

**Regulador jugado por un instructor.** En un servidor privado, una persona toma el puesto del
PCC desde un panel con:

- mapa del tramo y posición de trenes;
- autorizaciones;
- inyección de fallas;
- cambio de clima;
- obstáculos;
- pausa;
- repetición.

Es el equivalente al puesto de instructor de los simuladores profesionales.

**Radio.** Mensajes predefinidos y respuestas del conductor por menú, sin voz libre: es Roblox
y hay menores. Hay fraseología de partida («Tren 05 en CMC, solicito salida»), con texto exacto
en `Textos`. La fraseología real no es pública: la del juego se rotula como propia, no oficial.

**Errores del regulador.** En el modo capacitación avanzado, el regulador puede equivocarse a
propósito, para entrenar la reacción correcta. Por ejemplo: ordenar avanzar cuando el
procedimiento exige estacionamiento en rampa, como pasó en Tacubaya.

---

## 6. Dos modos de juego

| | **Modo juego** | **Modo capacitación** |
|---|---|---|
| Para quién | Cualquier jugador | Quien quiera aprender a conducir como el STC; instructores |
| Modo de conducción inicial | **CMC autorizado por el PCC** (el jugador conduce con la protección de SACEM y el VISUCAB) | **PA**, como en el servicio real; las degradaciones las pide el escenario o el PCC |
| Asistencias | Puertas asistidas, arillo desactivable, guía visual de parada, tolerancias amplias | Ninguna |
| Errores | Penalizan la calificación; se puede seguir | **Rebasar una señal al alto o un FU por causa del conductor termina el escenario**, con repaso |
| Evaluación | Calificación del turno (sección 6.4 de los requerimientos), pesos y progresión | **Evaluación por procedimiento** (§7) con informe y repetición |
| Progresión | Desbloquea líneas, trenes y libreas | Escenarios por nivel; constancia de práctica **no oficial** |
| Cabina | Cabina real con HUD de apoyo | Cabina real sin HUD extra; vista de cabina obligatoria |

Los dos modos comparten el **mismo motor**: mismo tren, mismo sistema de control, misma línea.
Solo cambian las reglas y las asistencias. Así se garantiza que lo que se juega sea lo que se
entrena.

---

## 7. Evaluación por procedimiento

**Plantilla.** Los códigos del registrador DAM de SACEM documentados en tesis muestran qué mide
el propio STC, y el juego los adopta como base:

- «Ausencia de H.M. en PA»
- «Retroceso en CMC»
- «Sobrepaso y no reducción del punto meta»
- «Tren se para 2 m después de la señal»
- «Conmutación PA–CMC»
- «FU debido al conductor»

**Registro.** Cada acción queda en un **registro de eventos con marca de tiempo**: posición del
manipulador, modo, autorizaciones, puertas, señales y velocidades. Sirve para la calificación,
para el informe y para repetir la sesión.

**Criterios del modo capacitación:**

| Criterio | Ejemplos |
|---|---|
| Parada | En el punto normal de paro, ±`ToleranciaParadaCapacitacionM` |
| Puertas | Secuencia completa y lado correcto; no arrancar con una puerta abierta |
| Velocidad | Sin rebasar la velocidad objetivo ni el límite del modo; respuesta a los pitidos del VISUCAB |
| Modos | Ningún cambio de modo sin autorización; salir de PA cuando el PCC lo ordena (Oceanía) |
| Señales | No franquear una señal al alto sin VG autorizado |
| Incidentes | Procedimiento correcto: estacionamiento en rampa ante pérdida de energía o aire en pendiente (Tacubaya); detenerse y reportar ante ocupación intempestiva; CMR o MAV en marcha de seguridad |
| Comunicación | Reportes al PCC cuando el procedimiento lo pide |
| Suavidad | Jerk y frenazos, como en la sección 6.4 de los requerimientos |

**Informe final.**

- Línea de tiempo con los errores marcados.
- Velocidad contra objetivo en una gráfica.
- Repetición desde la cabina y desde fuera.

---

## 8. Escenarios de capacitación de la rebanada (Línea A, FM-86)

Inspirados en hechos reales, **sin reproducir nombres, números de tren ni víctimas**.

| # | Escenario | Qué entrena |
|---|---|---|
| C1 | Servicio normal en PA de Pantitlán a Canal de San Juan | Cierre de puertas, anuncio de partida y DBO |
| C2 | Servicio en CMC con autorización | Manipulador, parada precisa, puertas y VISUCAB |
| C3 | Lluvia: el PCC declara marcha de seguridad | Pasar a MAV o CMR, límites de 35/15 km/h y adherencia baja |
| C4 | Inundación entre Pantitlán y Agrícola Oriental | Marcha lenta y detención según el PCC |
| C5 | DBO y «No salida» | No arrancar sin autorización |
| C6 | Ocupación intempestiva de un circuito de vía | Detenerse, reportar, esperar y avanzar en manual |
| C7 | Pérdida de energía en rampa (salida del túnel de Pantitlán) | Estacionamiento de emergencia en rampa y freno de mano |
| C8 | Objeto en la vía | Frenar a tiempo y reportar |
| C9 | Pantógrafo abajo o falta de tensión | Diagnóstico con instrumentos y cofre de fallas |
| C10 | Regulador que se equivoca (avanzado) | Rechazar una orden que viola el procedimiento |

**Lo que queda abierto.** Procedimientos que no son públicos: palanca de emergencia de
pasajeros, persona en la vía, evacuación, cambio de cabina completo y fraseología de radio. Hasta
tener una fuente se modelan como «procedimiento del juego», rotulado como tal. La vía para
cerrarlos es una colaboración con el INCADE (§10).

---

## 9. Sonido por tren

Lo detalla la Fase 16.

| Tren | Sonido |
|---|---|
| FM-86 | Chopper de tiristores a 438 Hz (2 fases de 219 Hz), base del zumbido; tono monofónico de puertas |
| FE-07 | VVVF IGBT con su secuencia de modulación, hasta unos 700 Hz (inferencia) |
| MP-82 | Chopper francés con sonido de progresiones al arrancar (documentado) |
| NM-22 | Tono intermitente agudo de cierre (sustituyó al «tururú»); bocinas de 2 voces |
| SACEM | Pitido de 1 s por sobrevelocidad y tono continuo en FU |

Los sonidos de tracción **se sintetizan** desde estos parámetros. Las grabaciones de campo son
una tarea del dueño, opcional y recomendada: no hay sonidos de tracción publicados con licencia.

---

## 10. Riesgos, límites y camino oficial

1. **No sustituye la capacitación oficial.** Aviso visible al entrar al modo capacitación y en
   cada constancia: «Este simulador no sustituye la formación del INCADE ni autoriza a operar
   trenes del STC». Sin «certificaciones».
2. **Seguridad.** Ha habido personas ajenas en cabinas reales. El juego **no publica**
   procedimientos sensibles, como acceso a cabina, aislamientos o anulaciones del pilotaje, con
   más detalle del necesario para conducir en el simulador.
3. **Marcas.** «CDMX» está registrada ante el IMPI. El logotipo del Metro en Commons tiene
   licencia de archivo, no de uso de marca. Nombres, iconografía y libreas van genéricos hasta
   tener autorización (H-33). Los nombres de modelo de tren (FM-86, FE-07) son descriptivos.
4. **Datos personales.** Si el modo capacitación se usa con aspirantes o trabajadores, el
   desempeño registrado es un dato personal, y en Roblox hay menores.
   - Por defecto el registro es **local a la sesión** y solo se guarda el agregado anónimo.
   - Guardar registros nominales exige revisión legal y decisión del dueño.
5. **Accidentes reales.** Escenarios **inspirados**, sin nombres, números de tren, fechas
   exactas ni víctimas.
6. **Vigencia.** Las tesis describen la práctica de 1993 a 2019. Lo que no se confirma para 2026
   se rotula «práctica documentada hasta 20xx» en la ficha del tren o del sistema.
7. **Camino oficial.**
   - Hay un precedente: el IPN hizo en 2026 un simulador de tráfico para el INCADE.
   - Una colaboración académica o institucional con el INCADE daría manuales, fraseología,
     cabinas del NM-22 y del FE-07, sonidos y legitimidad.
   - **Decisión del dueño:** si y cuándo buscarla. El juego no debe depender de ella.

---

## 11. Qué cambia en el plan

| Dónde | Cambio |
|---|---|
| `core-v1.md` §7 | La conducción pasa a pilar con doble propósito; remite a este documento |
| `resolucion-huecos.md` | Bloque G (H-39 a H-46) |
| Fase 01 | `datos/trenes/` y `datos/control/` con fichas y esquema; sistema de control por tramo |
| Fase 04 | Dinámica longitudinal por tren con señal P, curvas, adherencia, jerk y conjugación de frenos; puertas con su lógica real |
| Fase 09 | Conductor reescrito: cabina del FM-86, SACEM, VISUCAB, modos, arillo, puertas reales, PCC simulado, mandos por dispositivo |
| **Fase 09B (nueva)** | **Modo capacitación:** evaluación por procedimiento, escenarios C1–C10, regulador instructor, informe y repetición |
| Fase 10 | Marcha de seguridad declarada por el PCC; obstáculos y lluvia conectados a los procedimientos |
| Fase 16 | Sonidos de tracción por tren |
| Fase 17 | HUD de cabina por sistema; textos de radio y PCC |
| Fase 19 | Reporte: qué tan cerca está el modo capacitación de un uso real; datos que faltan del STC |
