# Dinámica, tracción, frenado, cabina y sonidos por modelo de tren del Metro CDMX (STC), estado a dic. 2026: ronda de relleno de huecos

> **Método.** En esta ronda **sí se pudieron leer completas** las fuentes de es.wikipedia.org y en.wikipedia.org (wikitexto en bruto) y **seis tesis UNAM** descargadas en PDF y extraídas con `pdftotext`. En las tesis también se revisaron las figuras del pupitre y del manipulador. El sitio metro.cdmx.gob.mx no se intentó abrir (geobloqueado). Tampoco abrieron otros dominios: chilango.com, politica.expansion.mx, clusterindustrial.com.mx y amf.org.mx no están permitidos en la red de la sesión. Habría que permitirlos para leer la nota del "tururú" del NM-22, la del simulador de 2025 y la presentación de Siemens sobre el CBTC de la L1.
>
> **Tesis leídas completas (fuentes primarias técnicas, escritas con manuales del STC y entrevistas a personal del STC):**
> - **[T-FM86-2018]** U. F. Padrón Solís, *Actualización del sistema de tracción-frenado en trenes del STC FM-86 al VVVF*, FES Aragón, 2018. Se escribió con manuales técnicos de Material Rodante del STC y con entrevistas a un conductor de la Línea A — [PDF](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf)
> - **[T-FM86-1993]** I. Morado Lozano, *Control de tracción y frenado en los motores del metro férreo a base de la señal patrón*, FES Cuautitlán, 1993. Recoge las especificaciones del fabricante del FM-86 — [PDF](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf)
> - **[T-STC-2004]** A. García Vinay, *La ingeniería aplicada al Sistema de Transporte Colectivo (Metro)*, FES Cuautitlán, c. 2004. Cubre el PA 135 kHz, los modos de conducción y el material neumático con chopper — [PDF](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf)
> - **[T-SACEM]** A. Varela López, *Sistema de ayuda a la conducción, explotación y mantenimiento en el STC Metro*, FES Cuautitlán, c. 2001–2003 (el año sale ilegible en el escaneo). Trata el SACEM de las Líneas A y 8 — [PDF](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf)
> - **[T-MP82-2010]** A. García Lozano, *Modernización del sistema tracción-frenado para trenes MP-82 del STC*, FES Aragón, 2010. Reproduce la especificación técnica del contrato STC-CNCS-157/2006 con Alstom — [PDF](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000661855/3/0661855_A1.pdf)
> - **[T-SIM-2019]** A. Sánchez Pérez y J. L. Ortiz Leyva, *Desarrollo e implementación de una interfaz hardware-software sobre una cabina de simulación para la capacitación de conductores del STC*, FES Aragón, 2019. Describe la cabina SIMCAB (réplica de cabina neumática clásica) — [PDF](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000786339/3/0786339.pdf)
>
> **Escala de confianza.** **Alta**: tesis con especificación de fabricante o manual del STC, o varias fuentes independientes que coinciden. **Media**: una sola tesis sin cita de especificación, o Wikipedia con referencia identificable. **Baja**: Wikipedia sin referencia, cifras copiadas entre artículos, o inferencias.
> **Advertencia sobre Wikipedia en español:** las fichas de los modelos repiten de forma mecánica "261 t", "150 m", "4 065 kW", "1 471 plazas" y las mismas aceleraciones (1.2/1.1/1.3 m/s²) para modelos distintos (FE-07, FE-10, FM-95A, MP-68). **Esas cifras repetidas no deben usarse sin contraste.**

---

## 1. FM-86 (Línea A, Concarril, chopper): dinámica, tracción, frenado, cabina y sonidos

### Takeaway
El FM-86 es un tren **férreo de catenaria a 750 V CC con chopper de tiristores SCR "japonés"**. Frecuencia de recorte: **438 Hz** (2 fases × 219 Hz). Lleva motores CC serie de **128 kW continuos / 138 kW unihorarios** y **frenado eléctrico regenerativo con reóstato de respaldo**, conjugado con freno neumático de disco. Según la especificación del fabricante (tesis de 1993), acelera a **1.0 m/s²** y frena a **1.0 m/s²** en servicio y **1.27 m/s²** en emergencia. La cabina es **analógica**: manipulador rotativo de una sola palanca **T1–T5 / N / F1–F6 / FU** con **arillo de hombre muerto**, velocímetro de aguja, manómetros MF/ME, voltímetro y, encima del velocímetro, el **VISUCAB del SACEM** (matriz LED con velocidad objetivo y modo **PA / CMC / MAV**).

### Cited Findings

**Prestaciones y masas**
- Especificación del FM-86 por carro: 750 V CC por pantógrafo (máx. 900 V, mín. 400 V). Formación de 6 carros M-R-N-N-R-M, con 4 unidades de control (carros motores) por tren; formación de 9 carros M-R-N-N-R-N-N-R-M, con 6 unidades de control. Pesos: M 29 500 kg, N 28 700 kg, R 21 500 kg. **Aceleración máxima 1.0 m/s² (hasta 30 km/h). Desaceleración 1.0 m/s² en operación normal a 3/4 de carga y 1.27 m/s² en emergencia a 4/4 de carga.** Rueda de 1 005 mm. Control AVF (campo variable automático) por chopper con freno regenerativo y dinámico. Freno en "combinación continua de frenado dinámico regenerativo y neumático". Control alimentado a 220 V CA / 72 V CC. Confianza **alta**: especificación de fabricante transcrita — [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf).
- Pesos en vacío según la tesis del SACEM: M 28 244 kg, N 28 364 kg, R 20 754 kg. A 4/4 de carga: 40 144 / 40 264 / 32 654 kg. A 5/4: 43 119 / 43 239 / 35 629 kg. Capacidad de 170 pasajeros por carro (38 sentados y 132 de pie). Ruedas de 860 mm de diámetro de rodadura y 888 mm de ceja. Frenos de disco con balatas de material compuesto a 4.5 bar como máximo, presión que "corresponde al frenado de urgencia". Confianza **alta** — [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf).
- La tesis de 2018 da M 28 244 kg, N 26 363 kg y R 20 754 kg; carros M de 17.18 m y N/R de 16.18 m; ancho de 2.5 m; altura de 3.6 m; ruedas de acero de 860 mm. Confianza **alta**, salvo el peso del N, que contradice a las otras dos tesis — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- Velocidad: la tesis de 2004 dice que los trenes de la Línea A son férreos, alimentados por catenaria y con **velocidad máxima de 100 km/h** — [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf). La tabla de la tesis del MP-82 da 100 km/h de máxima y 42.5 km/h de comercial para el material férreo — [T-MP82-2010](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000661855/3/0661855_A1.pdf). La comparación SACEM/135 kHz dice que la velocidad desarrollada en el metro férreo llega **hasta 95 km/h**, contra 70 km/h en el neumático — [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf). **Contradicción:** la ficha de es.wikipedia dice "vmax 93 km/h" en la infobox y "Velocidad máxima 70 km/h, de servicio 60 km/h" en el cuerpo, sin referencias — [es.wiki FM-86](https://es.wikipedia.org/wiki/FM-86). Confianza: 95–100 km/h **media-alta**; los 70/60 de Wikipedia, **baja**.

**Tracción**
- Motores: CC serie con devanados AVF, 4 polos, autoventilados. **128 kW continuos (360 V, 395 A, 2 000 rpm) y 138 kW en régimen de 1 hora (360 V, 426 A, 1 950 rpm)**. Razón mínima de variación de campo: 35 %. Conexión 2S2P permanente en tracción y en frenado (campo cruzado). Chopper "de frecuencia constante". **Frecuencia de corte de 438 Hz (219 Hz × 2 fases)**. Tiristores FR600AX/FR600AW (2 500 V, 400 A) y diodos FD-1000A. Condensador de filtro de 2 × 1 200 µF; reactor de filtro de 2.5 mH / 680 A. Confianza **alta** — [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf). La tesis del SACEM confirma 128/138 kW — [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf). **Contradicción:** la tesis de 2018 da 400 A de arranque, 750 V, "152 HP (114 kW a 41 % de campo) / 144 HP (108 kW a 100 % de campo)" y reductor de doble reducción 1/9.2285 — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- La tesis de 2018 llama **"chopper japonés"** al del FM-86 y dice que es el mismo tipo que equipa a NM-79, NC-82, NM-83 y NE-92. Al MP-82 le atribuye un chopper **francés**. Cada carro motor (FM, FN) lleva 4 motores, 2 por carretilla en serie, y las carretillas van en paralelo. El chopper fija la corriente "de acuerdo al mando establecido por el pilotaje automático o manipulador". La lógica de control incluye un **detector de aceleración que limita la corriente de tracción si la aceleración supera 1.4 m/s²**, antipatinaje/antideslizamiento por microprocesador y **sensor de carga** que corrige la corriente de tracción y la presión de freno según la carga — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- Los grados del manipulador se transmiten como **"señal P" (señal patrón)**, una corriente de 0–100 mA: T5 = 100, T4 = 94, T3 = 88, T2 = 82, T1 = 76, N = 70, F1 = 62.5, F2 = 52 (o 55), F3 = 47.5, F4 = 40, F5 = 32.5, F6 = 25 y FU = 0 mA. El generador de señal P es redundante (canal 1 y canal 2). En el modo **CLT2** la señal se fija en T2. La **llave KFS** fuerza F6 y solo actúa por debajo de 15 km/h — [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf); [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- La tesis de 2018 cuenta 19 FM-86, 13 de ellos asignados en 2017–2018 (7 en servicio y 6 fuera). Registró **1 582 averías de tracción-frenado en 11 meses de 2017**, contra **3 del FE-07** en el mismo periodo, y estima unos 10 000 km/mes por tren — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **media-alta** (datos de la Dirección de Material Rodante citados por el autor). Relevante para modelar averías: "carro motor inactivo a la tracción o al frenado eléctrico" es la falla más común.

**Frenado**
- El carro motor tiene tres frenos. **Mecánico:** freno de mano en la carretilla delantera, accionado con manivela desde la cabina. **Neumático:** balatas sobre disco en cada eje. **Eléctrico:** recuperación de energía, con "un reóstato limitado para disipar el calor" en caso de falla. Los remolques FR/FPR solo tienen freno neumático y un **freno automático de estacionamiento**, que se acciona con un conmutador en cabina y **actúa solo cuando la tubería de equilibrio baja de 4 bar**. El FN tiene volante de freno de mano bajo la caja. Hay antideslizamiento con válvulas por eje — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- Neumática: tanque principal de 2 000 L por remolque, válvula de seguridad a 9.2 bar y tubería de equilibrio (CE) continua con llaves XE. Al desacoplarse dos carros se abre el circuito de seguridad y el tren frena hasta detenerse. El motocompresor es de **aspas deslizantes**, alimentado a 750 V CC — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- La justificación de la tesis de 2018 afirma que en el frenado la energía "va a perderse en forma de calor en un banco de resistencias". Matiza lo anterior: en la práctica el FM-86 disipa en reóstato cuando la catenaria no es receptiva — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza media.

**Captación**
- El pantógrafo está en la parte delantera del techo de los carros FM y FN y funciona neumáticamente. **Se maneja con un conmutador en el panel delantero derecho o con el conmutador de aislamiento del pantógrafo en el tabique de la cabina.** El FN alimenta al FR por el acoplador H (compresor y convertidor estático CES). Las carretillas motoras tienen previsión para escobillas positivas "como en el tren sobre neumáticos", que "no se usarán salvo en casos excepcionales". Hay un **teléfono de alta frecuencia de 95 kHz que usa la catenaria como medio conductor**. El cableado de baja tensión prevé alimentación "por trole o por escobillas" — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- La catenaria compuesta es de 7 hilos — [es.wiki FM-86](https://es.wikipedia.org/wiki/FM-86) (media). La terminal Pantitlán de la Línea A es **cajón subterráneo**; el resto de la línea va en superficie — [es.wiki Línea A](https://es.wikipedia.org/wiki/L%C3%ADnea_A_del_Metro_de_la_Ciudad_de_M%C3%A9xico) (media). Esto resuelve un hueco de las notas anteriores.

**Cabina y mandos (pupitre FM-86, figura 1.33 de [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf); confianza alta)**
- Disposición de izquierda a derecha según el diagrama "Pupitre de conducción FM-86":
  - **Panel izquierdo:** bocina VOG, timbre "S", mandos, sentido de marcha, control, indicadores de convertidor en falla (SFC), interruptores automáticos, alumbrado (LTN), bucle de seguridad, ventilación (LTV), conmutador VR, bocina AR1, **"Conducción limitada KCL"**, **botón de vigilancia (BV)**, conmutador "C" (modo/servicio de cabina), conmutador "T1" (lado de puertas) e indicador "Servicio de puertas disponible".
  - **Centro:** caja "BS" de señalizaciones, conmutadores D/DR/TE, teléfono de alta frecuencia, voceo a carros, micrófono de interfono y **"Bloque visualizador"** (VISUCAB; en el dibujo muestra "75" y "CMC").
  - **Debajo del visualizador:** **velocímetro** de aguja, botones de voceo automático a usuarios y comunicación entre cabinas.
  - **Derecha:** lámpara "LOP", conmutador "OA", **manómetro de cilindro de frenos "MF"**, **manómetro de tubería de equilibrio "ME"**, **voltímetro "V"**, botón de limpiadores, **manipulador con "arillo hombre muerto"**, conmutador de alimentación directa "KAD", bocina del sonotren, testigo de motocompresor en falla "MCF", conmutador de socorro por descompostura "S.D", apertura directa de puertas "IDO", bocinas ACL y AR2, y timbre "S".
- Neutralización: solo la cabina donde se ponen en servicio los conmutadores C y T1 puede conducir y abrir puertas; los relevadores RNT/RNC neutralizan la otra cabina. Circuito de seguridad (hilos 56 y 67): en conducción manual alimenta al manipulador; en PA, el pilotaje solo autoriza la marcha si hay continuidad — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- **Puertas:**
  - **T1** elige el lado: derecha, izquierda o "Ambas".
  - **T2** elige operación manual o automática (posición "SMS").
  - **OA** hace la "preparación de apertura", que **solo se logra a menos de 24 km/h**, y enciende fija la lámpara **LOP**.
  - En SMS las puertas **abren solas al llegar a ≤ 6 km/h**.
  - Botón **V** (anuncio de partida, el aviso sonoro de cierre) y botón **FD** (cierre).
  - **KMF** tiene las posiciones "Cierre sostenido" y "Puertas libres". **IDO** sirve para apertura directa en caso de falla.
  - Las lámparas ámbar **BKP** de los costados se apagan con todas las puertas cerradas.
  - Fuente: [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- **Manipulador (tipo del FM-86, 1993):**
  - Posiciones **T1, T2, T3, T4, T5, N, F1–F6 y FU**, de **mando continuo**.
  - Tiene **topes detectores táctiles en T1, T5, N, F6 y FU**.
  - **Si el conductor lo suelta desde una posición de tracción, un resorte lo lleva a la posición de frenado equivalente (de T4 a F4).**
  - El FU corta la señal patrón y frena hasta el paro.
  - Fuente: [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf). Confianza **alta**.
  - La tesis de 2018 propone conservar este manipulador en una eventual conversión a VVVF, porque "es más cómodo y fácil de operar" que el del FE-07 — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- **SACEM a bordo del FM-86:** captores de transmisión continua (CT) detrás del barre pistas; AFF/VISUCAB en cabina; botón BG/VG; antena vía-retorno (AN), sensores de baliza Silec (CBS) y rueda fónica (RPh) en el remolque FPR — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf); [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf). Confianza **alta**.

**SACEM en la Línea A: modos y pantalla en cabina ([T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf); confianza alta para c. 2002, vigencia en 2026 sin confirmar)**
- Modos del metro férreo con SACEM: **PA** (pilotaje automático), **CMC** (conducción manual controlada) y **MAV (marcha a la vista)**. MAV equivale al CMR del neumático, con 15 y 35 km/h según las balizas Silec. **No existen CML ni CLT2 en la lista SACEM**, aunque el pupitre del FM-86 sí tiene el conmutador "KCL" de conducción limitada.
- **VISUCAB (AFF):** matriz de **512 LED (16 × 32)** "sobre el velocímetro", dividida en tres zonas:
  1. **Velocidad objetivo** en dos dígitos, enmarcada en **verde** mientras la velocidad es igual o menor a la autorizada. Si se rebasa, el marco pasa a **naranja** con **un pitido de 1 segundo**.
  2. **Letras verdes del modo** elegido con la llave "C": PA, CMC o MAV.
  3. **Seis avisos rojos:** "P.A. fuera de servicio", "CMC fuera de servicio", "Silec fuera de servicio", "Franq. Silec", "No salida" y "T DAM fuera de servicio".
- En CMC suena **un pitido de 1 s en cada cambio restrictivo** de velocidad, y **un sonido continuo mientras dura un frenado de urgencia (FU)**.
- **Botón de Vigilancia (VG):** botón **amarillo** en el lado izquierdo del pupitre, junto a AR1. **No es un dispositivo de hombre muerto.** Sirve para "inhibir el bloqueo del tren", que el VISUCAB señala con un **triángulo rojo** en lugar de la velocidad objetivo, y permite franquear señales de alto, DBO y límites de maniobra **solo en CMC**.
- El SACEM recalcula el control de energía **cada 312 ms** para asegurar la parada en el punto de paro, en señales cerradas y en límites de maniobra. Muestra la información restrictiva "lo más tarde posible" y la permisiva "lo más pronto". Las balizas Silec dan 15 o 35 km/h en zonas de maniobra.

### Inferences
- La frecuencia de recorte de 438 Hz (con componente de 219 Hz por fase) es la base física del **zumbido característico del FM-86 en arranque y frenado**. Para el audio del simulador, un tono de unos 438 Hz con armónicos, modulado en amplitud según la corriente, es un punto de partida razonable. Confianza media: es inferencia física; ninguna fuente describe el sonido.
- Con 24 motores en 9 carros, la potencia continua sería de unos **3.1 MW** (24 × 128 kW) y de unos 3.3 MW en régimen de 1 h. En 6 carros, 16 motores darían unos 2.0–2.2 MW. La cifra de "3 400 kW" de es.wikipedia parece copiada del FE-07. Inferencia aritmética.
- Masa en vacío de un tren de 9 carros (2M + 4N + 3R): **unas 232 t** con las cifras de la tesis del SACEM, o 238 t con las de 1993. A 4/4 de carga: unas 330 t. El "261 t" de es.wikipedia no cuadra con ninguna tesis.
- Para el simulador, el modelo de mando más fiel del FM-86 es una sola palanca de 13 posiciones discretas con retorno por resorte a Fn, arillo de hombre muerto y llave C (PA / CMC / MAV), más el pantógrafo por conmutador.

### Gaps
- No se encontró la desaceleración del FU del FM-86 a 3/4 de carga ni la tasa de jerk.
- No se resolvió la contradicción del motor del FM-86 (128/138 kW frente a 108/114 kW) ni la de la rueda (1 005 mm nueva frente a 860 mm). Es posible que la de 1 005 mm sea la cota de rueda nueva o un error de OCR.
- No se encontró la temporización exacta del arillo de hombre muerto del FM-86 (cuántos segundos hasta el FU).
- No se encontró descripción escrita de los sonidos del FM-86: chopper, compresor de aspas o aviso de puertas. La única descripción es la de es.wikipedia: "aviso de cierre de puertas con tono monofónico similar a los trenes neumáticos".
- No se confirmó si en 2026 la Línea A sigue con SACEM ni el estado del VISUCAB.

---

## 2. FE-07 (Línea A, CAF, VVVF IGBT)

### Takeaway
El FE-07 es un tren CAF de 9 carros (FM-FR-FN-FN-FPR-FN-FN-FR-FM) con **VVVF de IGBT Mitsubishi** (de 2 niveles según en.wiki) y unidad de control de compuerta tipo **RP-21**. Lleva motores asíncronos (Mitsubishi MB-5135-A según es.wiki) de unos 135 kW, **freno regenerativo con chopper de frenado y resistencia**, y freno neumático de disco. Sus prestaciones publicadas son **1.2 m/s² de aceleración y 1.1 / 1.3 m/s² de frenado de servicio / emergencia**, con 85 km/h de máxima y 80 km/h de servicio. Estas cifras vienen de Wikipedia y coinciden con las de la fuente CAF citada en en.wiki, así que su confianza es media. La cabina usa la **misma caja de señalización LS del SACEM**, un **manipulador distinto al del FM-86** y aire acondicionado.

### Cited Findings
- Datos de construcción según es.wiki: **sistema de tracción "motores asíncronos VVVF"**, **aceleración de servicio 1.2 m/s²**, **deceleración de servicio 1.1 m/s²**, **deceleración de emergencia 1.3 m/s²**, potencia total 4 065 kW, potencia de tracción continua 3 400 kW, 85 km/h de máxima y 80 km/h de máxima de servicio. Motores **Mitsubishi MB-5135-A de 135 kW** (referencia a una licitación del STC de motores de 2022). Peso de 242 t (infobox). Capacidad de 1 750 personas. Anchura de 2 500 mm en el cuerpo y 2 800 mm en la infobox (contradicción interna). "Aire acondicionado en cabina", "Registrador de tren", "Sistema de control y supervisión (vigilancia)" y "Sistema Wi-Fi de comunicación tren-tierra" — [es.wiki FE-07](https://es.wikipedia.org/wiki/FE-07). Confianza **media**. El conjunto 1.2/1.1/1.3 aparece idéntico en FM-95A y FE-10, lo que hace sospechar una copia.
- en.wiki: tracción **"Mitsubishi (2-level IGBT-VVVF Inverter)"**, 4 065 kW, 85 km/h, 238 t (citando la *Revista Vector* de ICA, 2012), capacidad de 1 750, "ATP-ATO automatic driving system", CCTV y ventilación de cabina. En especificaciones: "Average acceleration 1.2 m/s²; Maximum braking normal steady state 1.1 m/s²". Primer tren férreo del STC con pasillos de intercomunicación — [en.wiki FE-07](https://en.wikipedia.org/wiki/FE-07). Confianza **media**.
- La tesis de 2018 confirma, con manuales del STC, que el **FE-07 usa VVVF con motores de CA**. El inversor propuesto para convertir el FM-86 se toma "análogo" al del FE-07: **fabricante Mitsubishi Electric**, inversor PWM de fuente de tensión, entrada de 750 V CC, **salida de 0–535 V CA y 0–140 Hz**, 525 kVA. La **unidad de control es del tipo RP-21, "análoga a la que poseen los trenes Bombardier/CAF FE-07"** (tarjetas RP21-MRY, BUF, SCP, MPU, MIF, EXT y NF). La tesis incluye una foto del inversor de un FE-07 bajo bastidor — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **media-alta**: la tesis no transcribe la ficha del FE-07, pero se basa en sus manuales.
- Funcionamiento del VVVF descrito en la misma tesis:
  - Dos inversores de 6 IGBT por caja, cada uno para los 2 motores de una carretilla. Todos los carros motores reciben la misma "señal P" del manipulador y dan el mismo esfuerzo.
  - Freno **regenerativo**. Si la línea no es receptiva, un **chopper de frenado (2 módulos IGBT) se activa cuando la tensión del condensador de filtro supera 825 V CC** y disipa en una resistencia dimensionada para el 50 % de la energía máxima de frenado.
  - Modulación PWM en tres modos: **asíncrono → 3 pulsos → 1 pulso**, con la conmutación de los IGBT limitada a **700 Hz**.
  - Antipatinaje y antideslizamiento por monitoreo de las revoluciones del motor.
  - Fuente: [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **media**. El capítulo describe el VVVF "del STC" con escobillas y barra guía, es decir, parece mezclar texto del NM-02 con el del FE-07.
- **Cabina:** la tesis de 2018 propone instalar en el FM-86 convertido "la nueva caja LS… del tipo instalada en los trenes… FE-07". Define la caja LS como "la pantalla de señalización al interior de la cabina". Sobre el mando dice que "el manipulador no se sustituirá por uno tipo FE-07", porque el original es "más cómodo y fácil de operar". De ahí se desprende que el FE-07 tiene un manipulador de diseño CAF distinto — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **media**.
- Fiabilidad: el FE-07 tuvo 3 averías de tracción-frenado entre enero y noviembre de 2017 — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- Construcción: "extremadamente parecida al NE-92" según el autor de 2018. Frenos de disco con guarniciones semimetálicas de aire comprimido. Pantógrafo con patín de carbón. Pilotaje automático en el carro FPR (5.º) — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf); [es.wiki FE-07](https://es.wikipedia.org/wiki/FE-07).

### Inferences
- Las cifras de 1.2 / 1.1 / 1.3 m/s² son plausibles para un EMU CAF de 2007 en una línea con SACEM. Que el FU dé solo 1.3 m/s² (contra 2.0 m/s² en el neumático) es coherente con la adherencia acero-acero. Confianza media.
- El sonido de tracción del FE-07 sería el típico de un VVVF IGBT Mitsubishi: tono de portadora en modo asíncrono que pasa a modos sincrónicos (3 pulsos y luego 1 pulso) al subir la velocidad, con el límite de 700 Hz. Confianza baja-media: deducido de la descripción técnica, no de grabaciones.
- El FE-07 probablemente lleva el mismo VISUCAB/SACEM que el FM-86, porque la línea opera con SACEM. La tesis dice que la caja LS del FE-07 es el modelo a replicar.

### Gaps
- No se encontraron fotos ni descripciones del pupitre del FE-07: forma del manipulador, existencia de TCMS con pantalla, ubicación de los mandos de pantógrafo y puertas.
- No se encontró el tipo de dispositivo de vigilancia del FE-07, más allá de "sistema de control y supervisión (vigilancia)".
- No se encontró ficha del fabricante (CAF) para confirmar 1.2 / 1.1 / 1.3 m/s². caf.net no se intentó por la restricción de red.
- Hay conflicto de masa: 238 t (en.wiki/Vector) frente a 242 t (es.wiki).

---

## 3. NM-22 y NM-16 (Línea 1, CBTC Siemens Trainguard MT)

### Takeaway
- **NM-22 (CRRC Zhuzhou):** 9 carros **RC-N-N-N-PR-N-N-N-RC**; las cabinas van en **remolques**, con 6 carros motores. VVVF asíncrono de CRRC Zhuzhou Electric, 80 km/h, ATP/ATO, frenos antibloqueo y aviso de cierre de puertas con **"tono intermitente agudo"**.
- **NM-16 (CAF):** VVVF con frenos ABS; antes llevaba PA135 y se reconvirtió a CBTC. Tiene CCTV para el conductor y aviso de puertas de "tono intermitente" similar al de la serie 8000 del Metro de Madrid.
- **Señalización de la L1:** Siemens Mobility instaló **Trainguard MT** (CBTC de bloque móvil). Equipo a bordo: OBCU, DMI, radar, antenas de baliza y OPG. No se encontraron aceleraciones ni frenadas publicadas para ninguno de los dos modelos.

### Cited Findings
- NM-22: "Motores asíncronos VVVF de corriente alterna protegidos contra descargas y variaciones (CRRC Zhuzhou Electric)". 750 V CC, 150 m, 3.6 m de altura, **80 km/h**, sistema de pilotaje CBTC, ATP y ATO, "Sistema de frenos antibloqueo". **"Sistema de aviso de cierre de puertas: Tono intermitente agudo similar a algunos trenes CSR Mitsubishi"** de las líneas Mitre y Sarmiento de Buenos Aires. "Bocinas de aire de 2 voces", "Advertidor sonoro electrónico" y anuncio de próxima estación con voz pregrabada. Formación **RC-N-N-N-PR-N-N-N-RC**; RC significa remolque cabina, "no tiene motores de tracción en los extremos". Series de carros con cabina RC0001 a RC0058 — [es.wiki NM-22](https://es.wikipedia.org/wiki/NM-22). Confianza **media** (artículo de aficionados con referencias escasas).
- NM-16: VVVF asíncrono, 750 V CC y 70 km/h (infobox). Pilotaje automático "actualmente CBTC (anteriormente… PA135)", un pilotaje analógico de 135 kHz instalado por compatibilidad con la línea antigua. "Sistema de videovigilancia en tiempo real para el conductor, tanto para exterior como interior del tren". Frenos ABS, bocinas de aire, faros halógenos, control de tránsito por Wi-Fi. Aviso de puertas con "tono intermitente (similar a los trenes Serie 8000 del Metro de Madrid) acompañado con luces automáticas". Formación M-R-N-N-PR-N-N-R-M. Apodo "El Toro" por el frontal. Su tracción se compara con la de los NS-2007/NS-2012 de Santiago y la serie 3000 de Madrid — [es.wiki NM-16](https://es.wikipedia.org/wiki/NM-16). Confianza **media**.
- L1 CBTC: "In April 2023, Siemens Mobility claimed that they would install CBTC on Line 1". Cita la presentación de Siemens Mobility "El CBTC en Línea 1 del Metro CDMX" (AMF, 2023) y la nota de Rail Journal "Siemens completes Mexico City CBTC installation" (26-nov-2025). La L1 quedó completa el 16-nov-2025. En la infobox: 80 km/h de máxima y 36 km/h de promedio — [en.wiki Line 1](https://en.wikipedia.org/wiki/Line_1_(Mexico_City_Metro)). Confianza **alta** en que el proveedor es Siemens. **Esto corrige la contradicción de las notas previas (Thales/Siemens/Alstom): el proveedor es Siemens.**
- Según los resúmenes del buscador (no se pudieron abrir las páginas), la plataforma es **Trainguard MT**, con bloque móvil, hasta un 15 % más de capacidad e intervalos mínimos de 100 s. El equipo a bordo de **29 NM-22 y 10 NM-16** incluye "OBCU, DMI, radar, antenas de baliza y OPG" — [railway-technology](https://www.railway-technology.com/news/siemens-mobility-cbtc-installation-mexico-city-metro-line-1/); [globalmasstransit](https://globalmasstransit.net/siemens-completes-cbtc-installation-on-line-1-of-mexico-city-metro/). Confianza **media** (solo fragmento).

### Inferences
- Con Trainguard MT, la cabina tendrá una **DMI (pantalla de cabina)** con velocidad permitida y objetivo, modo y estado ATO. Los modos del STC descritos en 2023 (PA = ATO, CMC = ATP manual supervisado, CMR = manual restringido) encajan con los modos genéricos de Trainguard MT. Confianza media-baja: no se leyó la documentación del STC ni la de Siemens.
- Al llevar las cabinas en remolques, el NM-22 tiene los motores repartidos en 6 carros N, igual que el FE-10. Esto afecta la distribución de ruido de tracción por carro (la cabina sería silenciosa en tracción).

### Gaps
- No se encontraron aceleración ni frenadas (servicio y FU) del NM-22 ni del NM-16, ni la potencia de sus motores. Las prescripciones técnicas de la licitación de la L1 están en metro.cdmx.gob.mx, que está bloqueado.
- No se encontraron el tipo de manipulador del NM-22 (palanca única o separada) ni el dispositivo de vigilancia o la disposición de DMI y TCMS. Tampoco cómo suena el nuevo "tururú": chilango.com no está permitido.
- No se encontró el semiconductor (IGBT, presumible) del NM-16 ni del NM-22.

---

## 4. FE-10 (Línea 12, CAF, 1 500 V)

### Takeaway
El FE-10 es un tren CAF de 7 carros **FR1-FN1-FN2-FN3-FN4-FN5-FR2**: las cabinas van en **remolques** y los 5 carros intermedios son motores, con bogies bimotores. Toma **1 500 V CC por catenaria** con pantógrafos en los carros motores y usa **VVVF IGBT Mitsubishi** de 2 niveles según en.wiki. Lleva ATP/ATO (CBTC), **radio TETRA**, sistema de control y monitorización (TCMS) y CCTV. Las prestaciones publicadas son contradictorias: **1.2 m/s² de aceleración** coincide en ambas Wikipedias; la frenada aparece como 1.1 / 1.3 m/s² (es.wiki) o "2 m/s²" (en.wiki); la máxima, como 85 o 90 km/h.

### Cited Findings
- es.wiki:
  - Construcción y alimentación: 1 500 V CC por catenaria y pantógrafo con patín de carbón. "Todos los bogies de los coches FN son bimotores", con reductor de doble etapa. Freno de disco autoventilado montado en la rueda y pinzas. Suspensión secundaria neumática.
  - Prestaciones: **aceleración de servicio 1.2 m/s², deceleración de servicio 1.1 m/s², emergencia 1.3 m/s²** (idénticas al FE-07). Tracción "motores asíncronos VVVF". 85 km/h de máxima y 80 km/h de servicio. 280 t (infobox).
  - Equipo: **"Radiotelefonía TETRA"**, "Sistema de protección y conducción automática ATP-ATO", "Sistema de Pilotaje Automático: CBTC Grado GoA1", LED verdes que indican qué puertas se abrirán, CCTV y aire acondicionado en cabina.
  - En Commons hay un archivo de audio "Aviso de cierre de puertas del FE-10".
  - Fuente: [es.wiki FE-10](https://es.wikipedia.org/wiki/FE-10). Confianza **media-baja** (posible copia del FE-07). "GoA1" es dudoso si el tren tiene ATO.
- en.wiki, con referencias a CAF y Vector: **"Mitsubishi 2-level IGBT-VVVF"**, 1 500 V CC por catenaria y pantógrafo, **90 km/h** (CAF), "Average acceleration of 1.2 m/s²", "Maximum braking normal steady state 2 m/s²", 4 065 kW, 238 t (Vector), 1 471 pasajeros. "vehicle control and monitoring system, ATP-ATO automatic driving system". En 2015 TÜV recomendó cambios por desgaste excesivo de rueda y riel. Hay datos raros: 2.40 m de ancho y 126.4 t, que parecen de otro tren — [en.wiki FE-10](https://en.wikipedia.org/wiki/FE-10_(Mexico_City_Metro)). Confianza **media**.
- es.wiki (material rodante): el FE-10 tiene "compatibilidad energética… de cinco pantógrafos", alimentación de 1.5 kV CC, "los coches remolques contienen las cabinas, mientras que el resto hacen la función de motores con pantógrafo" — [es.wiki Material rodante](https://es.wikipedia.org/wiki/Material_rodante_del_Metro_de_la_Ciudad_de_M%C3%A9xico). Confianza media.
- Existe un **simulador de cabina de la Línea 12 elaborado por CAF**, además del SIMCAB del STC — [T-SIM-2019](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000786339/3/0786339.pdf). Confianza media-alta.
- Velocidades de contingencia en la historia de la L12: 35 km/h ("marcha de seguridad", 2014) y 35 y 50 km/h tras la reapertura de 2015 — [es.wiki Línea 12](https://es.wikipedia.org/wiki/L%C3%ADnea_12_del_Metro_de_la_Ciudad_de_M%C3%A9xico) (media; estado pasado).

### Inferences
- Para el simulador: 1.2 m/s² de tracción, unos 1.1 m/s² de servicio y una emergencia entre 1.3 y 2.0 m/s². El "2 m/s²" de en.wiki probablemente es el valor de emergencia. Confianza baja.
- Con 5 pantógrafos (uno por carro motor) habría que simular arcos y sonidos de pantógrafo distintos a los de la Línea A, donde hay un pantógrafo por carro motor FM/FN.

### Gaps
- No se encontraron el proveedor ni el nombre comercial del CBTC de la L12 (Alstom, presumiblemente Urbalis) ni los modos de conducción oficiales.
- No se encontró la cabina del FE-10: manipulador, DMI o TCMS.
- Hay conflicto de masa y potencia (4 065 kW aparece repetido en varios artículos).

---

## 5. Neumáticos clásicos con PA 135 kHz (NM-73, NM-79, NM-83 A/B, NC-82, NE-92, MP-68 R93/R96B, MP-82): dinámica, frenado, cabina y modos

### Takeaway
Todos comparten el **diseño funcional derivado del MP-68**:
- Elementos de 3 carros M-R-N y tren de 9 carros M-R-N-N-PR-N-N-R-M.
- 4 motores CC serie por carro motor.
- **Captación por escobillas positivas sobre barra guía a 750 V CC** y retorno por escobillas negativas en los rieles de seguridad.
- **Mismo manipulador T1–T5 / N / F1–F6 / FU con arillo de hombre muerto.**
- **Freno eléctrico (regenerativo o reostático) conjugado con freno neumático de zapatas de madera sobre las ruedas metálicas de seguridad.**
- FU puramente neumático.

Especificación general del material neumático: **aceleración máxima de 1.2 m/s² (3/4 de carga), deceleración de 2.0 m/s² (4/4 de carga), velocidad máxima de diseño de 80 km/h** y límite de modo PA/CMC de 70 km/h + 10 %. Lo que cambia entre modelos es la electrónica de tracción:
- **JH** (levas y reóstato): MP-68 y NM-73 originales.
- **Chopper "japonés" SCR**: NM-79, NC-82, NM-83, NE-92.
- **Chopper francés**: MP-82, sustituido por **chopper IGBT Alstom** desde el contrato de 2006.
- **Chopper IGBT**: NM-73 y MP-68 modernizados, según es.wiki.

### Cited Findings

**Prestaciones comunes del material neumático ([T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf); confianza alta)**
- Por carro (M/N/R): 38/39/39 sentados y 132/131/131 de pie (170 por carro y 1 530 por tren). Peso promedio de 28 930 / 27 830 / 20 837 kg; **231 691 kg por tren vacío y 338 791 kg a 4/4 de carga** (70 kg por pasajero). Longitud entre enganches de 17.18 / 16.18 / 16.18 m (147.62 m el tren). Escobillas por carro: positivas 4/4/0, negativas 2/2/0, de tierra 2/2/4.
- **Velocidad comercial de 36 km/h y máxima de 80 km/h.** Desarrollo de rueda portadora de 3.04 m y rendimiento de transmisión del 92 %. **Aceleración máxima a 3/4 de carga: 1.2 m/s². Deceleración a 4/4 de carga: 2.0 m/s².** Tipos de frenado: "Reostático (Eléctrico) y/o Neumático". Ancho de 2.50 m y altura riel-techo de 3.60 m.
- **Contradicción con Wikipedia:** las fichas de es.wiki de NM-73, NM-79, NM-83, NC-82, NE-92 y MP-82 dan todas "261 t" y "70 km/h" — [es.wiki NM-79](https://es.wikipedia.org/wiki/NM-79). Los 70 km/h corresponden al límite operativo de PA/CMC, no a la máxima de diseño. Las 261 t no coinciden con los 231.7 t en vacío de la tesis.

**Frenado del material neumático con chopper ([T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf); confianza alta)**
- Freno eléctrico regenerativo o reostático solo en los carros motores; los remolques R y PR solo frenan con aire. El **freno eléctrico entra al pedir un grado de frenado por encima de unos 20 km/h**. El **neumático** entra por la electroválvula moderable de desfrenado **EMD** en cuatro casos: (a) por encima de 12 km/h si el eléctrico no basta; (b) si no se puede recuperar energía; (c) en **grados superiores a F3**; (d) por debajo de **6 km/h**, donde el freno eléctrico se neutraliza.
- Hay **6 grados normales (F1–F6)**. Por encima de 12 km/h, **F1–F3 se dan solo con freno eléctrico**. La "conjugación" reparte el complemento neumático por igual entre motrices y remolques.
- El **FU** se aplica cuando se quita la alimentación del hilo 55, sea por el manipulador en FU o por el PA, y **es puramente neumático**.
- La EMD trabaja con **lógica inversa**: sin corriente aplica el bloqueo máximo de **4.5 bar**.
- Hay un cilindro por rueda, con timonería y **zapatas de madera sobre la rueda metálica de seguridad**.
- Si la línea es parcialmente receptiva, la regeneración se anula hacia unos **900 V** de línea.
- Aire: tanque principal de 250 L y compresor de pistón de dos etapas (4.5 bar en la etapa baja).

**Manipulador y "señal P" ([T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf); [T-SIM-2019](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000786339/3/0786339.pdf); [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf))**
- Manipulador de "mando continuo". **"El paso del manipulador por T1 es apreciablemente sentido por el conductor, lo mismo para F6."** Señal P: N = 70 mA, T1 = 76, T2 = 82, T3 = 88, T4 = 94, T5 = 100, F1 = 62.5, F2 = 55, F3 = 47.5, F4 = 40, F5 = 32.5, F6 = 25 y FU = 0 mA — [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf). Confianza **alta**.
- Manipulador **JH** (MP-68 y NM-73 originales): 13 posiciones (5 de tracción, 6 de frenado + FU y neutro). Un **muelle lo devuelve a neutro o a las primeras posiciones de frenado** si se suelta en tracción. Lleva "dispositivo de vigilia automática", el **"arillo de hombre muerto"**. La foto muestra una placa GEC Alsthom con el arco Fu–F6…F1–N–T1…T5 y las rotulaciones "TRACCIÓN" y "FRENADO" — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta**.
- **Simulador SIMCAB del STC**, réplica de una cabina neumática clásica. Su lista de mandos es esta:
  - Manipulador T1–T5, N, F1–F6 y FU, con **arillo de hombre muerto que el conductor "jala hacia arriba"; si lo suelta, "después de 3 segundos se activa de forma automática… el freno de emergencia"**.
  - **Llave C**, palanca que selecciona el modo de conducción: Neutro, **CMC, PA y CM**.
  - **Llave T1** (selector de puertas: izquierdas, derechas o ambas, con LED de disponibilidad) y **llave VR** (marcha adelante o atrás).
  - **Llave OA** (apertura o anulación de puertas), **botón V azul** (anuncio de partida) y **botón FD amarillo** (cierre de puertas), los dos junto a la puerta de la cabina.
  - **Bocina** (silbato primario) y **timbre** (silbato secundario).
  - El **"cofre de fallas"** reúne las lámparas: carro motor inactivo (1.º a 6.º), programa no alimentado, PA no disponible, todos los carros bloqueados o desbloqueados, no carga batería, no autorización de recuperar, punto de maniobra, corriente cortada, freno de mano aplicado, mando continuo fuera, convertidor en falla y compresor en falla.
  - Según la tesis, en PA el tren no arranca si una puerta tiene una apertura mayor de 1 cm. Da una velocidad máxima de PA de "65 km/h"; este dato es de baja confianza.
  - Fuente: [T-SIM-2019](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000786339/3/0786339.pdf). Confianza **media-alta**.
- Llave **KFS** (frenado de seguridad): comanda F6 y el paro; solo actúa por debajo de 15 km/h. Modo **CLT2**: tracción limitada a T2 — [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf); [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf).
- Registrador de eventos RPE en el carro PR, con odómetro-velocímetro digital (OVD) en el pupitre de los carros M. Registra el modo de conducción, la velocidad, la posición de KAD, el lado de apertura, el bucle de seguridad, KFS, carro motor inactivo, **"FU X Manipulador" y "FU X Dispositivo de hombre muerto"** — [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf). Confianza **alta**.

**Modos de conducción con PA 135 kHz ([T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf); coincide con [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf); confianza alta para c. 2004)**
- Orden de prioridad: **PA → CMC → CML → CMR → CLT2**. Tabla de velocidades:

  | Modo | Límite |
  |---|---|
  | PA | 70 km/h + 10 % |
  | CMC | 70 km/h + 10 % |
  | CML | 50 km/h + 10 %; el texto da límites de 50, 25 y 15 km/h. Con la información VM presente se circula a 50 km/h, y sin ella a 25 km/h |
  | CMR | 35 km/h + 10 % (en otro pasaje, 35 km/h o 10 km/h) |
  | CLT2 | grado T2, unos 35 km/h, sin protección |

- Cualquier degradación de modo requiere autorización del PCC.
- El exceso de velocidad provoca un **FU irreversible** en PA, CMC, CML y CMR; en CLT2 aplica F6. Las **L1, L2 y L3** tenían **"Frenado de Urgencia Reversible" (FUR)** en PA y CMC.
- Una pérdida de la información AM (Autorización de Marcha) de más de 0.5 s causa FU.
- Las zonas OG/OD de apertura de puertas miden unos **8 m** alrededor del punto de paro y desfrenan el tren 4 s después de captarse.
- La portadora va de **135 a 135.5 kHz**; 135.5 kHz es la marcha de tiempo mínimo.
- Hay cronometría de **"tiempo seco" y "tiempo lluvia"**: la presencia o ausencia de la información SE en la estación determina cuál se aplica.

**Por modelo (tracción y sonido)**
- **MP-68 (R93/R96B):** según la tesis de 2018, los 54 rehabilitados por Bombardier (R93 y R96) **conservaron el JH**. Solo 4 trenes convertidos por CAF de JH a chopper forman los MP-68R96C — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf) (alta para 2018). es.wiki dice "Chopper IGBT (antes sistema reostático JH)" y que Alstom ganó en 2015 la licitación para renovar la tracción y el frenado. También dice que los R93/R96 tienen SACEM en la Línea B y PA135 en la Línea 5, y "controles inteligentes de velocidad por medio de radioseñal" — [es.wiki MP-68](https://es.wikipedia.org/wiki/MP-68). **No se confirmó qué trenes MP-68 tienen ya IGBT en 2026.**
  - El JH arranca en 15 puntos serie de campo completo más 3 de puenteo, y luego 12 puntos serie-paralelo más 3 de puenteo; cada punto es una vuelta de servomotor. El frenado reostático va por puntos y se sustituye por el neumático hacia 12 km/h. F1–F3 son solo reostáticos; F4–F6 suman aire. La corriente media de arranque es de 500 A por motor — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza alta.
- **NM-73:** la serie A (11 trenes, 1974–76) y la B (26 trenes, 1976–77) llevaban JH; según la tesis de 2018 la B podía devolver parte de la energía a la barra guía (frenado regenerativo). El único NM-73C (1978) era un prototipo JH + chopper ("kesar"), convertido por CAF en un NE-92 en 1995. En la Línea 4 circulan NM-73B con cabinas CAF tipo NE-92, motrices M0552–M0581 — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Hoy: "Chopper IGBT. Anteriormente… Jeaumont Hiedmann (JH)", PA135, rehabilitación 2004–2009 con "velocímetros digitales en trenes de 6 carros" y cabinas restauradas o de origen CAF, "vibradores con tonos agudos" en el aviso de puertas y "campana eléctrica" como advertidor — [es.wiki NM-73](https://es.wikipedia.org/wiki/NM-73) (media).
- **NM-79:** chopper; según la tesis de 2018 es el "chopper japonés". Tiene "un arranque y paro más suave" que los NM-73 — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). es.wiki: SACEM en la Línea 8 y PA135 en el resto; aviso de puertas de tono monofónico (algunos con bocinas Eltec, de tono similar al MP-82); campana eléctrica — [es.wiki NM-79](https://es.wikipedia.org/wiki/NM-79) (media).
- **NM-83 A/B:** "Chopper SCR japonés de Mitsubishi" y PA135 según es.wiki — [es.wiki NM-83](https://es.wikipedia.org/wiki/NM-83) (media). La tesis de 2018 dice que el NM-83A es idéntico al NM-79 "con algunas leves mejoras en el sistema de tracción-frenado" — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Advertidor sonoro: digital en la serie A y campana en la serie B.
- **NC-82:** chopper y PA135. Algunos tienen el aviso de puertas distorsionado y por eso los llaman "borrachos" — [es.wiki NC-82](https://es.wikipedia.org/wiki/NC-82) (media). La tesis de 2018 dice que su tornillería es métrica y que difiere del NM-79 "en la alarma de cierre de puertas" — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- **NE-92:** chopper y PA135. Aviso de cierre con "tono monofónico con repetición múltiple tipo código morse de puntos". Desde 2023 circula en la L3 — [es.wiki NE-92](https://es.wikipedia.org/wiki/NE-92) (media). La tesis de 2018 lo incluye entre los de chopper japonés.
- **MP-82:**
  - Chopper **francés**, "más lento en las progresiones que el japonés, y tiene la característica de emitir un sonido al arranque del tren conforme se llevan a cabo aquellas". Su cabina difiere en la disposición de algunos controles — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf). Confianza **alta** para el dato sonoro, que es la única descripción de sonido de tracción encontrada.
  - **Modernización del contrato STC-CNCS-157/2006 con Alstom:** chopper con IGBT, autómata Alstom MDC y reutilización de los motores CC **Alstom 4 EXH 2524 A** (136 kW continuos y 142 kW unihorarios; 24 motores por tren; pico de unos 175 kW por motor, 4.2 MW de tracción y 4.44 MW tomados de la línea).
  - Prestaciones exigidas: **aceleración máxima de 1.4 m/s²** (ajustable de 0.8 a 1.4 en pasos de 0.1) e independiente de la carga hasta 3/4. Frenado eléctrico de ≥ 1.2 m/s² desde 80 km/h. Desaceleraciones por grado: **F1 = 0.3 m/s²** (eléctrico), **F4 = 1.2 m/s²** (solo eléctrico), **F6 = 1.8 m/s²** (conjugado) y **FU = 2.0 m/s²** a 4/4 (solo neumático), con control continuo y proporcional entre F1 y F6.
  - **Jerk menor de 1.0 m/s³** en servicio y menor de 1.4 m/s³ en emergencia. El freno eléctrico se sustituye por el neumático por debajo de 6 km/h sin que se note. La resistencia de frenado disipa al menos el 50 %, con una regeneración de ≥ 40 % de la energía de tracción en la L8. Hasta F4 frenan solo las motrices.
  - El freno neumático tiene prioridad cuando actúan la seguridad, el PA, el manipulador, el **arillo de hombre muerto**, la palanca de emergencia o la apertura del bucle de seguridad.
  - Hay un **conmutador "KNR" de "tiempo lluvia"** que alimenta el hilo de tren 88. El **"manipulador de la cabina es del tipo rotativo"**. Está previsto un "frenado de servicio" (FS = F6) activable por los pasajeros mediante RFS.
  - Fuente: [T-MP82-2010](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000661855/3/0661855_A1.pdf). Confianza **alta**: es una especificación contractual, aunque no confirma la implantación en toda la flota.
  - es.wiki lo da como "Chopper IGBT" con SACEM en la L8 y añade "bocinas de radio en la cabina de conducción" en la rehabilitación — [es.wiki MP-82](https://es.wikipedia.org/wiki/MP-82) (media).

### Inferences
- Para el simulador, los valores neumáticos genéricos defendibles son: **1.2 m/s² de aceleración** (los MP-82 modernizados, hasta 1.4), **F1 ≈ 0.3, F4 ≈ 1.2, F6 ≈ 1.8 m/s²** y **FU ≈ 2.0 m/s²** (solo neumático). La curva intermedia sería lineal con la posición del manipulador. Confianza media: viene de la especificación del MP-82, coherente con la general de la tesis de 2004.
- Sonidos por familia:
  - JH: "clac" de contactores y avance escalonado del servomotor (unos 30 puntos), con saltos de esfuerzo.
  - Chopper japonés: tono fijo (el FM-86 trabaja a 438 Hz; no está confirmado que los neumáticos usen la misma frecuencia).
  - Chopper francés MP-82: sonido que evoluciona con las progresiones.
  - IGBT Alstom: PWM agudo.
  - Confianza baja-media salvo en el MP-82, cuyo sonido está descrito por la tesis.

### Gaps
- No se encontró la frecuencia de recorte de los choppers de NM-79, NC-82, NM-83 y NE-92.
- No se pudo confirmar el estado de la tracción en 2026 (JH, chopper o IGBT) de cada lote de MP-68 y NM-73.
- No se confirmó si en 2026 sigue el FUR en las L2 y L3, ni los límites exactos de CMR (35 o 15 km/h).
- No hay grabaciones ni descripciones verificadas del sonido de compresores o advertidores; solo las de es.wiki para los avisos de puertas.

---

## 6. NM-02 (Líneas 2 y 7) y FM-95A (Línea A, retirado)

### Takeaway
El NM-02 (Bombardier/CAF, 2002–2006) es un tren neumático con **VVVF de motores asíncronos**, 80 km/h y **1.35 m/s²** de aceleración según en.wiki. Usa SACEM en la L2 y PA135 en la L7, lleva ABS y una **terminal de monitorización de cabina**. El FM-95A fue el primer tren VVVF del STC (1998) y no tiene relevancia para el servicio de 2026.

### Cited Findings
- NM-02:
  - en.wiki: 9 carros "Mc+T+M+M+T+M+M+T+Mc", 150.9 m, 261 t, **80 km/h**, **aceleración de 1.35 m/s²**, tracción **VVVF**, 750 V CC por barra guía y frotador. Equipo: "Onboard computer system with cab monitoring terminal and light signal box", radioteléfono, registradores de eventos y "emergency brake handles" — [en.wiki NM-02](https://en.wikipedia.org/wiki/NM-02_(Mexico_City_Metro)) (media; cita a CAF y a la ficha del STC).
  - es.wiki: 70 km/h, "Motores asíncronos VVVF", **SACEM en la Línea 2 y PA135 en la Línea 7**, ATP/ATO, "sistema de frenos antibloqueo", aviso de cierre con tono monofónico, bocinas de aire de 2 voces y advertidor electrónico. 7 trenes en la L7. Repintado de 2026 con motivo del Mundial — [es.wiki NM-02](https://es.wikipedia.org/wiki/NM-02) (media).
  - La tracción asíncrona del STC "apenas se empleó… en 1998 en los trenes FM-95A de la línea A, y más recientemente en los NM-02 y FE-07" — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf) (alta).
- Hay una tesis de la UAM-Xochimilco sobre el rediseño de la cabina del NM-02, que según el buscador identifica un problema en el mando de conducción. No se pudo abrir: dominio no verificado y no intentado.
- FM-95A: según es.wiki, "todas las formaciones se encuentran guardadas en los talleres de La Paz ya que se encuentran dados de baja" (servicio en la Línea A de 1998 a 2020). Sus cifras (1.2 / 1.1 / 1.3 m/s², 85 km/h) son idénticas a las del FE-07 — [es.wiki FM-95A](https://es.wikipedia.org/wiki/FM-95A) (baja).

### Inferences
- Para el NM-02 en la L2 con SACEM, la cabina sería análoga a la del FM-86 en señalización (VISUCAB) pero con VVVF. Confianza baja.

### Gaps
- No se encontraron la potencia, la frenada ni la descripción del pupitre del NM-02. No se encontró el semiconductor (GTO o IGBT); la tesis de 2018 describe un VVVF IGBT con barra guía, que podría ser el del NM-02, pero no lo dice explícitamente.
- El estado del FM-95A en 2026 es contradictorio: La Jornada (oct. 2026) seguía mencionando su umbral de kilometraje, según las notas previas.

---

## 7. Correcciones a las notas anteriores y síntesis transversal

### Takeaway
Las fuentes completas corrigen varios puntos de las notas previas:
1. **El proveedor del CBTC de la L1 es Siemens (Trainguard MT)**, no Thales.
2. El "botón de vigilancia" de la Línea A **no es un hombre muerto**: es un inhibidor del bloqueo SACEM. El hombre muerto es el **arillo del manipulador** (3 s hasta el FU, según la tesis del simulador).
3. Las **aceleraciones y frenadas sí están publicadas** en las tesis UNAM.
4. Pantitlán, en la Línea A, es **subterránea (cajón)**.
5. Los **70 km/h y 261 t** de Wikipedia para los neumáticos son un límite operativo y una cifra copiada, no datos de diseño.
6. El FM-86 tiene **frecuencia de chopper de 438 Hz** y freno **regenerativo con reóstato**; no es solo neumático.

### Cited Findings
- Notas previas: "Proveedor de CBTC: contradicción (Thales/Siemens/Alstom)". **Corrección:** Siemens Mobility; en.wiki cita la presentación de Siemens en la AMF de 2023 y Rail Journal (26-nov-2025) — [en.wiki Line 1](https://en.wikipedia.org/wiki/Line_1_(Mexico_City_Metro)).
- Notas previas: "Aceleración/deceleración: no publicado" para todos los modelos. **Corrección:**
  - FM-86: 1.0 / 1.0 / 1.27 m/s² — [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf).
  - Neumáticos genéricos: 1.2 / 2.0 m/s² — [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf).
  - MP-82 modernizado: 1.4 / F1 0.3 / F4 1.2 / F6 1.8 / FU 2.0 m/s² — [T-MP82-2010](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000661855/3/0661855_A1.pdf).
  - FE-07 y FE-10: 1.2 / 1.1 / 1.3 m/s² según Wikipedia (media).
- Notas previas: "FM-86 frenado: aire comprimido con zapatas semimetálicas; eléctrico no confirmado". **Corrección:** freno eléctrico de recuperación con reóstato limitado de respaldo, más disco neumático, freno de mano y freno de estacionamiento automático en los remolques — [T-FM86-2018](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000781499/3/0781499.pdf).
- Notas previas: "FM-86 masa 261 t". **Corrección:** unas 232–238 t en vacío para 9 carros, calculadas con los pesos por carro de [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf) y [T-FM86-1993](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000192567/3/0192567.pdf).
- Notas previas: "Pantitlán L.A subterránea o superficie: no confirmado". **Corrección:** cajón subterráneo — [es.wiki Línea A](https://es.wikipedia.org/wiki/L%C3%ADnea_A_del_Metro_de_la_Ciudad_de_M%C3%A9xico).
- Notas previas: "Nombre del pilotaje automático de la Línea A (SACEM u otro): no confirmado". **Corrección:** SACEM desde 1990–1991 (PA, CMC y MAV) — [T-SACEM](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000300564/3/0300564.pdf); [es.wiki SACEM](https://es.wikipedia.org/wiki/SACEM_(sistema_ferroviario)) (que lo da también para las Líneas 8 y B). Vigencia en 2026 no confirmada.
- Notas previas: "Captación del neumático a 750 V por barra guía: no verificado". **Confirmado:** escobillas positivas (FP) sobre la barra guía, fusibles de 750 V / 800 A, retorno por escobillas negativas (FN) sobre los rieles de seguridad y escobillas de masa. En talleres se alimenta por trole (toma PAT) con el conmutador **KFP** de escobillas o trole — [T-STC-2004](https://tesiunamdocumentos.dgb.unam.mx/ptb2005/11126/0344816/0344816.pdf); [T-MP82-2010](https://ru.dgb.unam.mx/bitstream/20.500.14330/TES01000661855/3/0661855_A1.pdf). Confianza **alta**.

### Inferences
- **Mando común en todo el STC clásico (neumático y FM-86):** una palanca rotativa de 13 posiciones con arillo de hombre muerto, llave C de modo, llaves T1/VR/OA, botones V/FD y KFS. Es plausible que los CAF/CRRC modernos (FE-07, FE-10, NM-16, NM-22) mantengan la lógica T/N/F por compatibilidad con la señal P y las líneas de tren, pero no está confirmado.

### Gaps
- Para cerrar los huecos de cabina de FE-07, FE-10, NM-16 y NM-22 harían falta los manuales de conducción del STC, las prescripciones técnicas de la licitación de la L1 (metro.cdmx.gob.mx, bloqueado) o fotos o videos de cabina, que no se consultaron.
- No se encontraron fuentes escritas sobre el sonido del "tururú" del NM-22. Para avisos de puertas solo existen las descripciones de es.wiki y el archivo WAV del FE-10 en Commons, que no se escuchó.
