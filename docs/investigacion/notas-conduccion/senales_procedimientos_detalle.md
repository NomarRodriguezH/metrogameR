# Señalización, modos de conducción y procedimientos del conductor del Metro de la Ciudad de México (STC): segunda pasada con fuentes completas (estado a diciembre de 2026)

> **Nota metodológica.** Esta pasada completa y corrige `conduccion_senalizacion_procedimientos.md`.
>
> **Qué se leyó completo:**
> - Siete tesis de la UNAM, descargadas en PDF de tesiunamdocumentos.dgb.unam.mx y ru.dgb.unam.mx:
>   - 2017, FI: PA 135 kHz.
>   - c. 2002, FES Cuautitlán: SACEM, PA 135 y señalización. El año de la portada sale ilegible en el OCR («20~»).
>   - 2000, FES Cuautitlán: tarjetas del PA, con un capítulo de modos.
>   - 2019, FES Aragón: cabina simuladora SIMCAB.
>   - 1993, FI: maniobras en terminal y talleres.
>   - 2006, FI: simulación del STC.
>   - 2005, FES Aragón: patinaje en Línea 2.
>
>   También se consultaron tres tesis de 2017 y 2024 sobre evacuación, fallas y desempeño profesional.
> - Artículos de Wikipedia en español e inglés (texto fuente): Metro, Líneas 1, 12 y A, las colisiones de 1975, 2015, 2020 y 2023, el colapso de 2021 y el incendio del PCC de 2021.
>
> **Qué no se pudo leer** (fuera de la red permitida): metro.cdmx.gob.mx (geobloqueado), amf.org.mx (presentación «El CBTC en Línea 1 del Metro CDMX»), expansion.mx, jornada.com.mx y tesis.ipn.mx. Lo que proviene de ellos se apoya solo en fragmentos del buscador y se marca así.
>
> **Escala de confianza:**
> - **alta:** documento técnico leído completo y coherente con otra fuente, o dictamen oficial citado textualmente.
> - **media:** una sola tesis o fuente fiable leída completa.
> - **baja:** fragmento de buscador, tesis estudiantil con afirmaciones no técnicas, o inferencia.
>
> **Advertencia de vigencia.** Las tesis describen la práctica de 2000 a 2019. Donde no hay una fuente de 2024 a 2026 que lo confirme, se rotula como **«práctica documentada hasta 20xx»**.

---

## 1. Señalización por línea: qué sistema tiene cada línea y cómo funciona

### Takeaway
En el STC conviven cuatro familias de control de trenes, que un simulador debe modelar por separado:
1. **PA de 135 kHz** de origen francés, por cable autocruzado o «tapiz» en la vía, en las **Líneas 2, 3, 4, 5, 6, 7 y 9** (y en la 1 hasta su modernización).
2. **SACEM**, con señalización en cabina y control continuo por transmisión en riel, en las **Líneas A, B y 8** según una tesis de c. 2002.
3. **CBTC Alstom Urbalis** en la **Línea 12**.
4. **CBTC Siemens Trainguard MT** en la **Línea 1** modernizada, completa desde el 16-nov-2025.

Las tres primeras se apoyan en **circuitos de vía (CDV) y semáforos laterales de espaciamiento con «sección tapón»**: un tren queda protegido por dos señales al rojo.

### Cited Findings

**Qué sistema tiene cada línea**
- **(alta)** Según una tesis de 2017, el STC tiene «tres tipos de PA, los cuales son Pilotaje SACEM, CBTC y Pilotaje 135 kHz», este último «el de mayor antigüedad». El PA de 135 kHz está «implementado desde 1975 en las Líneas 1, 2, 3, 4, 5, 6, 7 y 9». — [Hernández Melchor y Valentín Barraza, *Control y supervisión del Pilotaje Automático 135 para el STC Metro*, tesis FI-UNAM, 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(media-alta)** SACEM está «en servicio en la línea A del RER de París, así como en las **líneas A, B y 8** de la Ciudad de México». — [Varela López, *Sistema de Ayuda a la Conducción, Explotación y Mantenimiento en el STC Metro*, tesis FES Cuautitlán-UNAM, c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
  - *Corrige la nota anterior*, que asignaba el PA de 135 kHz a «Líneas 1 a 9, A y B».
  - **No se confirmó** si las Líneas 8 y B siguen con SACEM en 2026.
- **(alta)** El PA de 135 kHz se instaló a raíz del choque de Viaducto (20-oct-1975, Línea 2): 31 muertos según Wikipedia ES (31 a 39 según Wikipedia EN). En ese choque, el tren 10 (MP-68) embistió a unos 70 km/h al tren 8 detenido; el conductor alegó no haber oído la orden de detenerse. — [Wikipedia ES, Colisión de 1975](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_1975); [Wikipedia EN, Mexico City Metro](https://en.wikipedia.org/wiki/Mexico_City_Metro); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)

**Organización técnica del STC**
- **(alta)** La «Coordinación de Automatización y Control» del STC tiene tres áreas:
  - **Señalización (SÑ):** CDV, semáforos llamados **«Controles Ópticos» (KO)**, relevadores, agujas, cerrojos y tableros de control geográfico. Genera la sección tapón y el «Comando de Itinerario» (CI).
  - **Mando Centralizado (MC):** PCC. Muestra la posición e identificación de los trenes y gestiona el **«Despacho Bajo Orden» (DBO)**, que «inhibe la salida anticipada del tren».
  - **Pilotaje Automático (PA).**

  — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)

**Aspectos de las señales laterales de espaciamiento** (práctica documentada hasta c. 2002–2006)
- **(alta)** Son semáforos de **dos, tres o cuatro lentes** circulares, superpuestos o yuxtapuestos, en **verde, rojo o amarillo**. Fuera del bloque hay una lente pequeña de **luz blanca, la «lámpara piloto»**, normalmente encendida, que permite ubicar la señal aunque sus lentes se apaguen. Junto a la señal hay **«placa de referencia»** y **«placa de emplazamiento»**. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** Las señales reciben estos nombres según su posición:
  - **señal de entrada**, a la entrada de la estación;
  - **señal de salida**, a la salida de la estación;
  - **señal intermediaria**, en la interestación.

  En la tesis de 2017, las señales de una estación de la Línea 4 se nombran **S, I, E, EP, I1, I2** y números (10, 12, 22A, 23). — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2017, anexos de entradas KO](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(alta)** Funcionamiento de las señales:
  - Son automáticas. Los CDV se delimitan con juntas aislantes y se alimentan en CA por su extremo delantero. El relevador está excitado si el CDV está libre.
  - La señal **se pone al alto cuando la primera escobilla de tierra del tren** (o el primer par de ruedas metálicas) entra al CDV. **Permanece al alto hasta que se liberan los dos CDV de adelante.**
  - «Sobre las vías principales, un tren está normalmente protegido por **dos señales de espaciamiento al alto**.»
  - **En terminales y en estaciones con maniobras**, la protección puede limitarse a **una señal al alto precedida de una señal de entrada permisiva «EP» al amarillo**.

  — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** La **sección tapón** hace que «la distancia entre trenes sea mínimo de **2 semáforos contiguos**». Ningún programa de PA se alimenta dentro de la sección tapón. — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
  - Una tesis de 2005 dice lo mismo: «un tren siempre tendrá detrás de él dos semáforos en rojo», y antes de avanzar deben cumplirse «23 parámetros o condiciones de seguridad». — [Alavez Tapia y Gómez Compean, tesis FES Aragón, 2005](https://tesiunamdocumentos.dgb.unam.mx/pdtestdf/0351061/0351061.pdf)
- **(media)** Una tesis de 2006, que reproduce un texto institucional del STC, distingue dos tipos de señalización:
  - **De espaciamiento**: «sección tapón» igual o mayor que la distancia de frenado de urgencia tras franquear un semáforo restrictivo. Semáforos con luz roja restrictiva y verde permisiva, «complementados con indicadores diversos».
  - **De maniobra, de «tránsito rígido»**: protege la punta de aguja, el tope de fin de vía o la circulación a contrasentido. Usa **tres indicadores: rojo, verde y ámbar**. El ámbar indica «vía libre, pero con una restricción de velocidad anunciada en los indicadores asociados al semáforo».

  Describe además un **«paro automático»**: un **bucle inmediatamente después de cada semáforo** que, con la señal en rojo, provoca frenado de urgencia. — [Mendoza Flores, *Simulación del STC (Metro)*, tesis FI-UNAM, 2006](https://tesiunamdocumentos.dgb.unam.mx/pd2006/0606887/0606887.pdf)
- **(alta)** Las señales de maniobra tienen **tres estados**, tal como se representan en el pupitre del puesto de maniobra:
  - permisivo («señal en amarillo»), indicador **verde** en el pupitre;
  - **«alto total»**, indicador **rojo**;
  - **«alto espaciamiento»**, indicador **blanco**.

  En el pupitre, los CDV se ven en **blanco si están libres y en rojo si están ocupados**. — [Gómez de Velasco y Segura Vences, tesis FI-UNAM, 1993](https://tesiunamdocumentos.dgb.unam.mx/pmig2016/0193654/0193654.pdf); [Barreto González, tesis FES Cuautitlán, 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf) («aspecto que presentan las señales de maniobra (permisivo, alto espaciamiento, alto total)»)
- **(alta)** Existe un **«Control de Puenteo»**, o secuencia de validación de CDV, que verifica la ocupación y liberación secuencial y por tanto el sentido correcto de marcha.
  - Su memoria se inicializa automáticamente antes del servicio con un contactor horario, y **«debe confirmarse manualmente para cada vía desde el P.C.C. o el P.M.L. antes de la salida del primer tren»**. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
  - Un CDV no validado activa un programa rojo. Se valida de dos formas: con la «Inicialización» desde MC, o «haciendo pasar un tren en modo de conducción libre» sobre el tramo.
  - **El circuito de validación «fue removido»** en años recientes por fallas de las tarjetas, según la tesis de 2017. Los autores lo reimplementaron por PLC en la estación Morelos (L4) en enero de 2016. — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)

**PA de 135 kHz: códigos y cómo llega la velocidad al tren**
- **(alta)** Principio de transmisión:
  - El «programa de marcha» es un **cable autocruzado** alojado en una canaleta sobre la **barra guía derecha** (a veces la izquierda). Donde no hay barra guía, va sobre soportes de madera en los durmientes.
  - Se alimenta con una portadora de **135–135,5 kHz** (80 mA según la tesis de c. 2002; 90 mA según la de 2017), modulada por **bajas frecuencias (BF)** de unos 1,1 a 2,5 kHz.
  - La **distancia entre cruzamientos («segmento») fija la velocidad ordenada: V = L / 0,3 s**. L va de 0,3 a 7 m (mínimo 0,32 m según la tesis de 2017), lo que da de ≈3,6 a ≈84 km/h (cálculo propio).
  - Esa velocidad corresponde a la posición en que **la cabina delantera está 67 m adelante del segmento**, porque los captores están en el remolque central «PR».

  — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf); [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(alta)** Tabla de BF documentada en la tesis de c. 2002:

  | Código | Significado | Frecuencia | Se usa en |
  |---|---|---|---|
  | AM | Autorización de Marcha | 1140 Hz | PA y CMC |
  | OG | Autorización de apertura de puertas izquierdas | 1824 Hz | PA y CMC |
  | OD | Autorización de apertura de puertas derechas | 1680 Hz | PA y CMC |
  | SL | Seguridad Larga | 1356 Hz | PA y CMC |
  | VM | Velocidad Máxima de 50 km/h | 1260 Hz | PA y CML |
  | AUR | Autorización de Recuperación | 2112 Hz | PA y CMC, para recuperar desde CML y CMR |

  La tesis de 2017 dice que hay 12 BF disponibles y que se usan 7: SE, AM, VM, SL, **ZR (zona de rearme)**, OD y OG. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(alta)** Tipos de programa:
  - **Verdes**: marcha en interestación a la velocidad del programa, en PA y CMC.
  - **Rojos**: reducir y detenerse ante una señal al alto. El tren se detiene **a unos 15 m de la señal**.
  - **Paro en estación**: solo en PA. «En los otros modos de conducción **el Conductor tiene la responsabilidad en la exactitud del paro**.»
  - **Maniobra**: recorrer un itinerario establecido, con la señal de maniobra permisiva.
  - **Transferencia.**
  - **Rearme**: inician el enlace vía-tren y están antes de cada señal, en zonas de maniobra y junto al punto normal de paro.
  - **Amarillos** (tesis de 2017): zonas de maniobra y servicio provisional. Requieren además el CI y el control de aguja.

  Un programa verde solo se alimenta si el KO está en verde o amarillo y el CDV siguiente tiene programa. Si falla un amplificador (pérdida de la «condición de re-copia»), se activa el programa rojo de la sección anterior **aunque la señal esté en verde**. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(alta)** Equipo embarcado del PA 135:
  - 4 captores de alta frecuencia en el remolque PR;
  - 2 captores de baja frecuencia bajo las motrices M;
  - rueda fónica;
  - un **block PA-CMC** y un **block CML-CMR**;
  - 9 amplificadores locales de desfrenado (ALD).

  **Toda interrupción del enlace vía-tren de más de 0,5 s provoca frenado de urgencia (FU).** La pérdida de la señal de «desfrenado» de 23 kHz hacia los ALD también provoca FU. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(alta)** **Tipos de marcha.** Desde el PCC se ordena un «tipo de marcha» por vía, que fija la aceleración o el perfil del tren. Se codifica en la portadora (135 a 135,5 kHz). El PCC también envía el DBO y el mando de inicialización a los armarios de PA de cada estación. — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf); [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)

**Cantones y longitudes**
- **(media)** No se encontró una tabla de longitudes de cantón. Datos útiles:
  - Los segmentos del tapiz miden de 0,3 a 7 m.
  - Los trenes miden **99,08 m (6 carros) o 147,62 m (9 carros)**, y la tesis menciona CDV «más largos que la longitud del tren».
  - En SACEM, el tramo de estación se subdivide en «subcantones» y las balizas de relocalización están a unos 500 m de la de inicialización.

  — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)

**Terminales y enclavamientos**
- **(alta)** Las maniobras «V» y «O» de las terminales están equipadas con programa de PA. **En vías de garaje y sus peines**, en cambio, hay un **cable de «paro automático» en el patín de los rieles de seguridad a 4,8 kHz**, que permite circular en **CML con FU** por sobrevelocidad o por franqueo de señal al alto. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(media)** Puesto de Maniobra de Terminal (PMT) en la zona de talleres (tesis de 1993):
  - Los itinerarios se mandan desde el **PMT**, a cargo del **«jefe del PMT»**, o con botones junto a las señales de maniobra.
  - El indicador del itinerario **parpadea al registrarse y queda fijo al establecerse**.
  - Hay dos formas de destruir un itinerario:
    - **destrucción ordenada (DO)**, inmediata si el CDV de aproximación está libre;
    - **destrucción de urgencia (DU)**, que destruye el itinerario **30 s después** si el CDV de aproximación está ocupado y avanza un contador.
  - Hay un **botón de autorización (BA)** en la vía de destino, que acciona el agente que recibe el tren.
  - Los movimientos terminal–garajes van por las vías **U o X** «previo acuerdo del PCC».

  — [tesis 1993](https://tesiunamdocumentos.dgb.unam.mx/pmig2016/0193654/0193654.pdf)
- **(media)** «El regulador de cada línea está auxiliado por un **controlador en cada terminal**, mediante un tablero de control óptico local, desde el cual se programa la entrada y salida de los trenes.» Según la misma tesis, el sistema permite un intervalo mínimo de 105 s. — [tesis 2006](https://tesiunamdocumentos.dgb.unam.mx/pd2006/0606887/0606887.pdf)

**SACEM (Líneas A, B y 8): señalización en cabina** (práctica documentada hasta c. 2002)
- **(alta)** Funcionamiento general:
  - Trabaja por **distancia objetivo**, con ATP y ATO.
  - Transmite de forma continua por el riel: **35 kHz en vía 1 y 40 kHz en vía 2**.
  - Usa balizas de inicialización (dos tapetes separados 19,20 m), de relocalización, **SILEC** (zonas sin SACEM) y **DAM**.
  - Hace un **control de energía cíclico cada 312 ms**.
  - Con el control de velocidad activo, **se enciende la señalización en cabina y el tren ordena la anulación de la señal lateral**. Así puede entrar a la estación aunque el tren anterior no haya salido del todo (subcantonamiento).

  — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** El **«visucab» (AFF)** es una matriz de 512 LED (16 × 32) **sobre el velocímetro**, con tres zonas:
  - **Velocidad objetivo**: dos dígitos. Marco **verde** si se va a la velocidad autorizada o por debajo; marco **naranja con un sonido de 1 s** si se excede.
  - **Modo**: letras verdes PA, CMC o MAV, seleccionadas con la **llave «C»**.
  - **Seis alarmas rojas**: «P.A. fuera de servicio», «CMC fuera de servicio», «Silec fuera de servicio», «Franq silec», «No salida» y «T DAM fuera de servicio».

  — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** Indicaciones del visucab **en CMC**:
  - **marco verde + velocidad**: vía libre hasta esa velocidad;
  - **marco amarillo + velocidad máxima**: mantenerse en ella;
  - **marco amarillo + 30 km/h**: frenar hasta 30 km/h para respetar el punto de paro;
  - **cero sin marco**: debe detenerse;
  - **triángulo rojo sin marco**: sobrevelocidad, SACEM mandó FU.

  **En PA y en MAV (marcha a la vista) no se muestra velocidad ni color.** Toda indicación restrictiva suena con alarma y en caso de FU el sonido es continuo. Ante una señal al rojo se muestra «CMC 00», y el tren se bloquea si la franquea. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** El **«Botón de Vigilancia» (VG)** es **amarillo**, está en el pupitre a la izquierda (junto a «AR1») y **solo funciona en CMC**. Sirve para inhibir el bloqueo (triángulo rojo) y para **franquear señales al alto, el DBO y los límites de maniobra** en servicios provisionales. Las **balizas SILEC** autorizan **15 o 35 km/h** en garajes, vía de pruebas, vía Z y vía de enlace. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** Códigos de evento del registrador DAM relevantes para evaluar al conductor:
  - «Ausencia de H.M. [hombre muerto] en PA»;
  - «Retroceso en CMC» y «Retroceso en PA»;
  - «Sobrepaso y no reducción del punto meta en CMC»;
  - «Franqueamiento baliza SILEC»;
  - «Tren se para 2 m después de la señal»;
  - «Conmutación PA-CMC»;
  - «Exceso de energía y no reducción del punto normal de paro»;
  - «FU debido a los conductores».

  — [tesis c. 2002, tabla 1 del DAM](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)

**Línea A y Líneas 1 y 12**
- **(media)** **Línea A**: rodadura férrea y **catenaria a 750 Vcc**. Trenes de 6 carros (M-R-N-N-PR-M), modelos FM-86 y FM-95A. Inaugurada el 12-ago-1991. Usa SACEM con modos MAV, CMC y PA. — [Wikipedia ES, Línea A](https://es.wikipedia.org/wiki/L%C3%ADnea_A_del_Metro_de_la_Ciudad_de_M%C3%A9xico); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **Línea 1 modernizada**:
  - CBTC Siemens Trainguard MT en 18,6 km, con 29 NM-22 y 10 NM-16, intervalo mínimo de 100 s y contrato de mantenimiento de 16 años.
  - El tramo Observatorio–Chapultepec reabrió el 16-nov-2025 y completó la modernización.

  — [Railway Technology](https://www.railway-technology.com/news/siemens-mobility-cbtc-installation-mexico-city-metro-line-1/); [Wikipedia EN, Line 1](https://en.wikipedia.org/wiki/Line_1_(Mexico_City_Metro))
- **(baja)** Fragmentos de prensa sobre la Línea 1 tras la reapertura:
  - El CBTC fue «certificado por la empresa SGS» (fragmento de buscador).
  - La Jornada (16-mar-2026) reportó **unas 107 fallas en cuatro meses, «la mayoría relacionadas con el sistema de pilotaje automático»** (fragmento; no se pudo leer).

  — [La Jornada, 16-mar-2026](https://www.jornada.com.mx/2026/03/16/capital/028n2cap); [Chilango](https://www.chilango.com/noticias/linea-1-del-metro-estrena-nuevo-piloto-automatico-esto-explican-sus-exdirectores/)
- **(media)** **Línea 12**:
  - CBTC Alstom Urbalis con ATO desde oct-2012 (dato de la nota anterior).
  - Velocidad máxima de 85 km/h según la ficha de Wikipedia ES.
  - Al reabrir tras el cierre de 2014–2015 se anunciaron «velocidades de contingencia (35 km/h y 50 km/h)».
  - Reapertura completa el 30-ene-2024.

  — [Wikipedia ES, Línea 12](https://es.wikipedia.org/wiki/L%C3%ADnea_12_del_Metro_de_la_Ciudad_de_M%C3%A9xico); [Publimetro, 30-ene-2024](https://www.publimetro.com.mx/noticias/2024/01/30/cdmx-gobierno-capitalino-reabre-por-completo-la-linea-12-del-metro/)

### Inferences
- **Modelo de señal lateral para el simulador (líneas con PA 135):**
  - Un semáforo con rojo, verde y, en las señales de entrada con maniobra o de maniobra, amarillo.
  - Lámpara piloto blanca siempre encendida.
  - Placa de identificación con la letra de la señal: E de entrada, S de salida, I intermediaria, EP de entrada permisiva.
  - Se pone al rojo cuando el tren entra al CDV inmediato y vuelve a verde cuando se liberan dos CDV adelante.
  - La EP al amarillo anuncia una señal al alto o una maniobra en la terminal.

  *El color exacto de cada lente por tipo de señal y su disposición vertical u horizontal no se confirmaron con imagen.*
- **El conductor no recibe la velocidad del PA 135 en un display**: el código va en el tapiz y se aplica automáticamente. En CMC y CML, lo que ve el conductor es la señal lateral y el velocímetro, y el equipo sanciona con FU. Solo las líneas con SACEM (A, B y 8) y con CBTC (1 y 12) tienen **velocidad objetivo en cabina**.
- Una velocidad máxima de diseño de ≈84 km/h en el tapiz es coherente con los 80 km/h de diseño de la rodadura neumática que da Wikipedia EN.

### Gaps
- No se obtuvo ningún documento sobre las **pantallas del CBTC de la Línea 1 (Trainguard MT, DMI)** ni del **CBTC Urbalis de la Línea 12** (modos, indicaciones, velocidades). La presentación de AMF y el Modelo Operativo están en hosts bloqueados.
- No se confirmó si **SACEM sigue en las Líneas 8 y B** en 2026, ni si la Línea B usa SACEM con rodadura neumática (la tesis solo la enumera).
- No hay fotos ni normas que confirmen la **disposición física de los lentes** ni los «indicadores asociados» de velocidad de las señales de maniobra (números o letras).
- No se encontró una tabla de **longitudes de CDV o cantones** por línea.

---

## 2. Modos de conducción: comportamiento exacto, límites y autorización

### Takeaway
Las tesis técnicas del STC confirman **cinco modos jerárquicos** en las líneas con PA 135. **CML y CMR son modos distintos** (la nota anterior no lo había confirmado):

| Modo | Nombre | Comportamiento |
|---|---|---|
| **PA** | Pilotaje Automático | Modo normal de servicio. |
| **CMC** | Conducción Manual Controlada | Manual con toda la protección del PA. Modo preferente si no hay PA. |
| **CML** | Conducción Manual Limitada | Topes de 50, 25 y 15 km/h con protección ante señal al alto. |
| **CMR** | Conducción Manual Restringida | 35 km/h **sin protección ante señal al alto**, con FU por sobrevelocidad. |
| **CL-T2** | Conducción Libre limitada a tracción T2 | 35 km/h, sin protecciones. Último recurso. |

**Toda degradación de modo debe autorizarla el PCC.** La **marcha de seguridad** que fijó la Fiscalía en 2023 consiste en CMR a 35 km/h en recta y 15 km/h en curva, sin cambiar de modo sin autorización.

### Cited Findings
- **(alta)** «En los trenes equipados con el Sistema de Pilotaje Automático existen los siguientes modos de conducción, cuyo **orden prioritario** es: PA, CMC, CML, CMR, CL-T2.» «Los modos PA, CMC y CML **solamente pueden ser obtenidos en zonas equipadas** con el Sistema de Pilotaje Automático que se encuentre en funcionamiento.» «**Cualquier degradación de modo de conducción debe ser autorizada por el Puesto Central de Control.**» — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(alta)** **PA.** «Es en el que normalmente deben circular los trenes durante todo el servicio.» Realiza automáticamente la salida, la marcha entre estaciones y el paro, «respetando la seguridad de espaciamiento… y la protección en las maniobras en las terminales».
  - «La intervención por parte del conductor se centra en: **cierre de puertas** y **orden de partida**. Esta orden no puede ser dada si el dispositivo de regulación **DBO (Despacho Bajo Orden)** lo prohíbe.»
  - **El lado de apertura de puertas lo valida la BF OD u OG** del modo **SAS (Servicio Automático de Estación)**.

  — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(alta)** **CMC.** El conductor asigna con el manipulador los grados de tracción y frenado, pero el equipo de PA «sigue vigilando todas las seguridades». Si se supera la velocidad del programa o se franquea una señal al alto, el tren se detiene automáticamente.
  - Al acercarse a una señal al alto **sin alta frecuencia en los captores delanteros**, se usan los traseros. **La tracción queda limitada a T1** para llegar al pie de la señal, y **está prohibido arrancar en T2–T5 frente a una señal al alto**.
  - Para **rearmar** el piloto, el captor delantero derecho debe quedar sobre la zona con BF **ZR (Zona de Rearme)** cuando la señal pase a permisiva. La ZR está **al pie de cada señal y en cada estación**.
  - CMC es el modo en que «normalmente deberán intentar circular los trenes de viajeros cuando no sea posible obtener el modo P.A.».

  — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **CML.** Tiene protección ante el acercamiento a una señal al alto y ante su franqueo, con tres umbrales de sobrevelocidad:
  - **50 km/h** si se capta alta frecuencia más la BF VM;
  - **25 km/h** si solo se capta alta frecuencia;
  - **15 km/h** en vías secundarias con BF de 4,8 kHz.

  Se usa con trenes de viajeros cuando no hay PA ni CMC, con trenes que no dan servicio en una o varias estaciones y con trenes desalojados. — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **CMR.**
  - Velocidad máxima de **35 km/h**, «sin protección del frenado de urgencia al franqueamiento de señales al alto, pero manteniendo la **protección por sobrevelocidad con un frenado de urgencia**».
  - Solo puede tomarse «en caso de **ausencia de Alta Frecuencia (HF) y BF 4,8 kHz**, habiéndose **desarmado previamente el piloto**».
  - Requiere el **«accionamiento permanente de la llave DN (Conducción Restringida)»** y la autorización previa del PCC.

  — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **CL-T2.** Tracción limitada a la posición T2 del manipulador, máximo 35 km/h, «no contándose con las protecciones… para el franqueamiento de señales al alto».
  - Es «el último recurso… solamente debe ser tomado si la falla es tal que ninguno de los modos PA, CMC, CML y CMR estén disponibles, **bajo previa autorización del PCC**».
  - Rebasar la velocidad máxima ocasiona **FU en PA, CMC y CMR**, y en CL-T2 un **frenado F6**. «En todos los demás casos el FU es irreversible.»

  — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(media)** La tesis de 2017 describe el modo más degradado como aquel en que «el conductor… puede **ignorar SÑ [la señalización]** y regular la velocidad a su criterio, sin sobrepasar un límite de **35 km/h**». También menciona pasar un tren en «modo de conducción libre» para revalidar CDV. — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(media)** Una visita técnica al Taller Zaragoza en 2023, recogida en una tesis de 2024, enumera los modos tal como los explicó el personal:
  - «**PA** Piloto automático (está regulado a **70 km/h en recta**)»;
  - CMC;
  - «**CML** Conducción manual limitada (**se utiliza en caso de lluvia**)»;
  - CMR;
  - «**CLT2**… limitada a **35 km/h**».

  También dice: «solamente en casos de lluvia o de que se autorice la degradación… puede cambiarse el modo». — [Ochoa Morán, tesis de maestría FI-UNAM, 2024](https://tesiunamdocumentos.dgb.unam.mx/ptd2024/jul_sep/0862215/0862215.pdf)
- **(baja-media)** Una tesis de 2019 sobre la cabina SIMCAB indica que el selector ofrece «Neutro, CMC, PA y **Conducción Manual (CM)**» y que el PA tiene una «velocidad máxima total como medida de seguridad de **65 km/h**». Sobre la CM dice que permite abrir puertas en cualquier momento y retroceder, que «no respeta ningún sistema de seguridad» y que «es requerido respetar las señales». — [Sánchez Pérez y Ortiz Leyva, tesis FES Aragón, 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
  - *Hay conflicto con la tesis de 2024 (70 km/h) y con Wikipedia EN (80 km/h de diseño)*. La cifra de 65 km/h se toma como la del simulador o la de un material concreto; **velocidad máxima comercial no confirmada**.
- **(alta)** **SACEM (Línea A).** Ofrece tres modos: **Marcha a la vista (MAV)**, **CMC** y **PA**, elegidos con la llave «C». En CMC el sistema penaliza la sobrevelocidad con un frenado reversible y bloquea el tren si franquea un rojo. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **Línea 1 con CBTC.** El STC (2023) nombra tres modos: CMR («permite supervisar el límite de velocidad»), CMC («se supervisan las distancias y el rendimiento») y PA. — fuente en la nota anterior: [STC vía Proceso, 2023](https://www.proceso.com.mx/nacional/cdmx/2023/9/6/prueban-automatizacion-de-pilotaje-en-l1-del-metro-cdmx-ante-su-pronta-reapertura-313354.html)
- **(alta)** **Marcha de seguridad (protocolo vigente en 2023).** Consiste en «adoptar **conducción manual restringida**… velocidad máxima de **15 km/h en curva y 35 km/h en línea recta**, además de que **no podrán cambiar a otro modo de conducción sin previa autorización del PCC**». — [Wikipedia ES, Colisión de 2023, cita de la FGJCDMX](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2023)
- **(media)** **Lluvia.** Las fuentes nombran el modo de distinta manera:
  - En Oceanía 2015, «todos los trenes debían cambiar el modo de pilotaje de Automático a Manual, implementando la **marcha de tren en caso de lluvia**». — [Wikipedia ES, Colisión de 2015](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2015)
  - Wikipedia EN dice que el protocolo exige conducir en manual con lluvia porque se circula a velocidad reducida. — [Wikipedia EN, Oceanía](https://en.wikipedia.org/wiki/Ocean%C3%ADa_metro_station)
  - La tesis de 2024 dice que la CML «se utiliza en caso de lluvia». — [tesis 2024](https://tesiunamdocumentos.dgb.unam.mx/ptd2024/jul_sep/0862215/0862215.pdf)
  - **No hay acuerdo explícito entre las fuentes sobre si en lluvia se usa CML o CMR.**

### Inferences
- **Corrección a la nota anterior:** CML y CMR son modos **distintos**. La aparente contradicción de Tacubaya 2020 («conducción manual limitada… no cuenta con dispositivo de seguridad») no cuadra con la tesis, según la cual la CML sí protege ante la señal al alto. Hay dos explicaciones posibles:
  1. La Fiscalía o la prensa confundieron CML con CMR o CL-T2.
  2. La protección de la CML no actúa en marcha atrás o sin programa.

  *No resuelto.*
- **Lógica de modos para el simulador.** Si se pierde la alta frecuencia (programa no alimentado), PA y CMC no están disponibles; queda CML a 25 km/h con alta frecuencia sola, o CMR a 35 km/h sin alta frecuencia. Cada degradación exige:
  1. llamada al PCC;
  2. autorización;
  3. cambio de llave o selector;
  4. para CMR, mantener accionada la llave DN.

  La recuperación hacia PA o CMC requiere pasar por una zona ZR o AUR con la señal en permisivo.
- La marcha de seguridad (CMR a 35 km/h, 15 en curva) y la marcha por lluvia probablemente son la **misma consigna operativa** aplicada por distintas causas: cables dañados, lluvia o vía en mal estado. *Inferencia.*

### Gaps
- No se encontró el **Reglamento o Manual de conducción** oficial del STC con estos modos para 2024–2026, ni la equivalencia exacta de los modos en el CBTC de las Líneas 1 y 12 (por ejemplo, si hay un modo RM o «marcha a la vista» en el Trainguard).
- Velocidad máxima comercial por línea: 65, 70 u 80 km/h según la fuente, sin confirmación oficial.
- No se confirmó si la marcha de seguridad por lluvia se ejecuta en CML o en CMR.

---

## 3. Controles de cabina e indicadores (material neumático clásico)

### Takeaway
La tesis de la cabina simuladora SIMCAB (STC, 2019) da el inventario más detallado disponible del pupitre clásico:
- **manipulador T1–T5, neutro, F1–F6 y FU**, con **arillo de hombre muerto** (soltarlo provoca **FU a los 3 s**);
- **llave C** de mandos y **selector de modo**;
- **llave T1 de selección de lado de puertas**, **llave OA de apertura/anulación de puertas**, **llave VR de marcha adelante/atrás**;
- botones de anuncio de cierre (azul), de cierre de puertas (amarillo) y de anuncio de partida (V);
- bocina, timbre y un **cofre de fallas con lámparas**.

### Cited Findings
- **(media-alta)** Controles de la cabina simuladora SIMCAB, «réplica exacta de una cabina de los trenes que aún están activos»:
  - **Palanca o llave T1**: selecciona puertas izquierdas, derechas o **ambas**; en neutro no abre ninguna. Tiene un LED de disponibilidad.
  - **Palanca de conducción**: Neutro, CMC, PA, CM.
  - **Interruptor de apertura de puertas.**
  - **Interruptor de marcha** (llave VR): adelante o atrás.
  - **Manipulador**: T1 a T5, neutral, F1 a F6 y FU, con **arillo de hombre muerto**. «El conductor coloca su mano sobre el manipulador y jala hacia arriba el arillo. En caso de que lo suelte, **después de 3 segundos** se activa… el freno de emergencia.»
  - **«Botón azul para el anuncio de cierre de puertas y botón amarillo para el cierre de puertas»**, junto a la puerta de la cabina.

  — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
- **(media-alta)** Tabla de entradas cableadas del simulador:
  - Llave **C** (auxiliar de mandos de conducción); llave **T1** (selección de puertas).
  - **Botón V, «Anuncio de partida»**; **botón FD, «Cierre de puertas/seguridad»**.
  - Llave **OA, «Apertura/Anulación puertas»**; llave **VR, «Marcha atrás/adelante»**.
  - **Bocina («silbato primario»)** y **timbre («silbato secundario»)**.
  - Auxiliar para definir el modo **CM**.

  — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
- **(media-alta)** Lámparas del cofre de fallas y avisos:
  - «Todos los carros desbloqueados» y «Todos los carros bloqueados»;
  - «1er … 6to carro motor inactivo»;
  - **«Programa no alimentado»** y **«Pilotaje automático no disponible»**;
  - «No carga batería» y «No autorización de recuperar»;
  - **«Punto maniobra»**;
  - «Carro motor fuera» y «Corriente cortada»;
  - **«Freno de mano aplicado»**;
  - «Mando continuo fuera» y «No desbloqueado»;
  - «ADL en falla (lámpara VAI)»;
  - «Convertidor en falla» y «Compresor en falla»;
  - «Ocupación de T1» y «Testigo T2»;
  - **«Lámpara de apertura preparada (LOP)»**, «Preparación de apertura» y **«Mantenimiento de cierre»**.

  Según la tesis, «para la solución de estas fallas se debe realizar un procedimiento específico para cada lámpara, ya sea accionar ciertas palancas e **informar al centro de mando**». — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
- **(baja-media)** «Para poder avanzar… el tren no podrá avanzar hasta que las puertas estén completamente cerradas; cuando el sensor detecta una **apertura mayor a 1 cm** el tren no puede avanzar.» — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
- **(alta)** En los trenes con PA 135, el **conmutador «C»** en posición PA activa los dos captores delanteros, y la **llave DN** se mantiene accionada en CMR. En SACEM (Línea A) hay **llave «C»** (PA, CMC o MAV), **llave T-2 en posición «SAS»** para el paro y la apertura automática del lado correcto, y el **botón VG** amarillo. — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** Cada carro de pasajeros (tipo M, N o R) tiene **8 puertas de servicio**, **palancas de emergencia** (10 en el M, 8 en el N y el R), **1 escalera de emergencia**, 6 lámparas de emergencia y 2 puertas de intercomunicación. El freno de seguridad es de zapata sobre las ruedas de seguridad a un máximo de **4,5 bar**. Los ALD averiados presentan «bloqueo a 4,5 bar». — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(media)** Simuladores del STC:
  - Hasta 2019 había dos: la **cabina de la Línea 12 hecha por CAF** y el **SIMCAB**, construido por el propio STC. — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
  - En dic-2025 se entregaron **cuatro simuladores de la Línea 1** (CBTC) en el Instituto de Capacitación y Desarrollo. Según las notas, reproducen arranque, frenado y escenarios de falla y emergencia «basados en réplicas de incidentes reales»; el Instituto capacita a más de 4600 trabajadores al año. (Fragmentos de buscador; Expansión no se pudo leer.) — [Publimetro, 22-dic-2025](https://www.publimetro.com.mx/noticias/2025/12/22/brugada-presenta-simuladores-para-mejorar-la-conduccion-del-metro-mediante-replicas-de-incidentes-reales/); [La Razón, 22-dic-2025](https://www.razon.com.mx/ciudad/2025/12/22/brugada-entrega-simuladores-de-operacion-para-capacitar-a-trabajadores-del-metro/)

### Inferences
- **Corrección a la nota anterior:** sí hay vigilancia de hombre muerto **temporizada a 3 s** en el arillo del manipulador. Además, el SACEM registra «Ausencia de H.M. en PA», lo que indica que el hombre muerto **también se vigila en PA**. *La segunda parte es una inferencia a partir del código DAM.*
- Para el simulador, la secuencia mínima de mandos en estación sería:
  1. llave T1 al lado de andén;
  2. apertura;
  3. botón azul (anuncio de cierre);
  4. botón amarillo/FD (cierre);
  5. botón V (anuncio de partida u orden de partida);
  6. en PA, el arranque es automático si hay AM y no hay DBO; en manual, el conductor tracciona.

  *El orden exacto entre el botón V y el arranque no está documentado.*

### Gaps
- No se encontró la disposición ni el inventario de cabina de **NM-16, NM-22 (CBTC), FE-07/FE-10 (L12) ni FM-95A (Línea A)**, incluidos los mandos de pantógrafo.
- No se confirmó si la apertura de **ambos lados** es una opción normal en servicio o solo de maniobra (el incidente de Xola de la nota anterior sugiere que es posible).

---

## 4. Procedimientos del conductor documentados

### Takeaway
Las fuentes completas permiten documentar estos procedimientos:
- en PA, el conductor **cierra puertas y da la orden de partida** si el DBO lo permite;
- en manual, **es responsable de la precisión del paro**;
- ante **ocupación intempestiva de un CDV**: parar, **comunicar al regulador**, esperar confirmación y avanzar en manual;
- ante un tren **inmovilizado en rampa**: **estacionamiento de emergencia en rampa** (freno manual con calzas en cada carro) y **desalojo**;
- toda degradación de modo **con autorización del PCC**;
- toda comunicación con el PCC **queda grabada**.

No se encontró en fuentes leídas la fraseología de radio, los anuncios a pasajeros ni la lista de verificación de salida.

### Cited Findings

**Paro, puertas y salida**
- **(alta)** En PA, la intervención del conductor se limita al **cierre de puertas** y la **orden de partida**, que se bloquea si el **DBO** lo prohíbe. El paro y la apertura del lado correcto los valida el PA (BF OD u OG, modo SAS). — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(alta)** Los «programas de paro de estación» detienen en el **«punto normal de paro» (PNP)** a los trenes en PA. En los demás modos, el conductor es responsable de la exactitud del paro. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(media)** Con **lluvia en tramos descubiertos** (Línea 2) hay **patinaje** al arrancar y **deslizamiento** al frenar: «el tren se pasa una fracción [de la estación] y **el conductor tiene que retroceder el tren** para que quede en el lugar establecido». — [tesis FES Aragón, 2005](https://tesiunamdocumentos.dgb.unam.mx/pdtestdf/0351061/0351061.pdf)
- **(alta)** El DBO es un indicador que el PCC controla **en cada estación** «para detener la salida de trenes en caso requerido». En la Línea A con SACEM, el visucab muestra **«No salida»**. — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf); [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)

**Comunicación con el PCC**
- **(alta)** Funciones del regulador en el PCC (tesis de 2000):
  - representar la posición y el número de circulación de cada tren;
  - controlar la energía de las vías y las agujas;
  - ver el aspecto de las señales de maniobra;
  - accionar el **corte de urgencia** y el **«tramo de protección»**;
  - establecer y destruir itinerarios;
  - **controlar el DBO**;
  - «enlazar telefónicamente a todos los trenes por medio del **teléfono de alta frecuencia**, **grabándose en permanencia todas las comunicaciones**»;
  - gestionar la regulación automática (horarios de salida por terminal, estacionamientos y maniobras);
  - recibir alarmas;
  - inicializar el PA y ordenar los «tipos de marcha».

  — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(media)** «El Metro cuenta con **tres Puestos Centrales de Control**», con comunicación permanente con todos los conductores y desde donde se puede cortar la energía en un tramo o en toda la red. — [tesis 2005](https://tesiunamdocumentos.dgb.unam.mx/pdtestdf/0351061/0351061.pdf)
- **(media)** En el peritaje de Tacubaya 2020 se analizó la **«radio tetra»**. Esto confirma TETRA como radio tren–PCC en la Línea 1 en 2020. (Fragmento de buscador de la nota de Expansión.) — [Expansión Política](https://politica.expansion.mx/cdmx/2020/03/31/el-choque-en-tacubaya-fue-por-un-error-humano-determina-la-fiscalia)

**Incidentes y fallas**
- **(alta)** **Ocupación intempestiva de un CDV** (falsa ocupación): «El procedimiento que deben seguir los trenes una vez que se detienen… es: **comunicar al regulador de vía en MC, recibir respuesta para confirmar** que se trata de esta clase de percance y finalmente se procederá a **avanzar en modo de conducción manual**. Esta acción será ejecutada por cada tren que transite por este tramo.» — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(alta)** **Tren detenido en pendiente o sin aire** (Tacubaya, 2020):
  - Según la Fiscalía, el protocolo establecía frenar «**mediante la maniobra de estacionamiento de emergencia en rampa**», realizar el **frenado manual** y **desalojar** el tren.
  - Los manuales indicaban poner «el **freno manual con calzas en cada vagón** y desalojarse el tren».

  — [Wikipedia ES, Colisión de 2020](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2020); [Animal Político](https://www.animalpolitico.com/2020/03/choque-trenes-metro-tacubaya-omisiones-conductor-reguladora-fiscalia) (fragmento)
- **(media)** **Trenes desalojados.** Circulan en **CML**. La tesis de 2000 incluye una figura titulada «Tren desalojado por problemas de pilotaje automático». — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(media)** **Incidencia en la línea**: el regulador «puede **seccionarla y proporcionar servicios parciales** hasta las estaciones de correspondencia». Las maniobras de servicio provisional usan programas amarillos y límites de maniobra. — [tesis 2006](https://tesiunamdocumentos.dgb.unam.mx/pd2006/0606887/0606887.pdf); [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(media)** **Operación degradada sin PCC** (incendio del PCC I, 9-ene-2021): seis líneas suspendidas (1 a 6). Se montó un **PCC de emergencia sin piloto automático**, con **control por radio**, menos trenes y mayor intervalo. — [Wikipedia ES, Incendio del PCCI 2021](https://es.wikipedia.org/wiki/Incendio_del_PCCI_del_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2021)
- **(baja)** **Evacuación a vía.** La única tesis encontrada (2017) **propone** medidas tomadas de los metros de Santiago, BART y Tokio; no describe el procedimiento del STC. Propone que «el conductor debe ejecutar su protocolo de actuación», explique el procedimiento por audio, que se coloquen **escaleras de emergencia** y que se camine «únicamente sobre los durmientes». *No usar como práctica del STC.* — [Vera Morales, tesis de maestría FI-UNAM, 2017](https://ru.dgb.unam.mx/server/api/core/bitstreams/77fe3fd7-52c9-4fdd-b05d-8cfecd90615e/content)
- **(media)** **Línea 12, 2021** (testimonio del conductor): al sentir que el tren «se levantaba», **bloqueó el tren**, vio movimientos bruscos de la catenaria y, en la **pantalla de servicio de la cabina**, que el tren estaba sin corriente. Al salir vio humo y **llamó al centro de control**. — [Wikipedia ES, Accidente de 2021](https://es.wikipedia.org/wiki/Accidente_del_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2021)

### Inferences
- **Secuencia de entrenamiento derivada de las fuentes** (inferencia):
  - **Llegada**: en PA, paro automático en el PNP. En manual, frenar con F1–F6 hasta el PNP. Si se rebasa por deslizamiento, retroceder con la llave VR en marcha atrás, que exige coordinarse con el PCC.
  - **Puertas**: T1 al lado del andén, abrir, anuncio azul, cierre con el botón amarillo/FD.
  - **Salida**: comprobar que no haya DBO ni «No salida», con la señal de salida en verde, y dar la orden de partida.
  - **Falla**: identificar la lámpara del cofre, avisar al PCC, aplicar el procedimiento de esa lámpara y degradar de modo solo con autorización.

### Gaps
- No se encontraron en fuentes leídas:
  - **fraseología de radio** con el PCC;
  - formato de **identificación del tren** (número de tren o de circulación);
  - anuncios del conductor a pasajeros;
  - procedimiento de **cambio de cabina en terminal**: quién lo hace, tiempos, prueba de frenos;
  - procedimiento ante **palanca de emergencia** de pasajero, **objeto o persona en vía**, **falla de puertas** (uso de la llave OA de «anulación») o **inundación**;
  - **evacuación del STC** a vía o túnel.
- No se pudo confirmar el uso actual de TETRA en todas las líneas ni el canal o los protocolos.

---

## 5. Lecciones de accidentes convertidas en procedimiento

### Takeaway
Los cuatro choques (1975, 2015, 2020 y 2023) son fallas de **coordinación conductor–regulador** y de **gestión de modo o velocidad en condiciones degradadas**: lluvia, pendiente, falta de aire o cables dañados. El colapso de 2021 fue estructural. Las fuentes completas añaden datos que corrigen o precisan la nota anterior.

### Cited Findings
- **(alta)** **Viaducto, 1975.** Origen del PA: un tren sin protección automática alcanzó a otro detenido a unos 70 km/h, y el conductor dijo no haber oído la orden de detenerse. — [Wikipedia ES, Colisión de 1975](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_1975)
- **(alta)** **Oceanía, 4-may-2015 (Línea 5).**
  - **Contexto:** granizada; el STC había ordenado a todos los trenes pasar de automático a manual («marcha de tren en caso de lluvia»).
  - **Tren 04:** estaba **detenido al final del andén de Oceanía** porque su conductor reportó **una tabla de triplay obstruyendo la vía**.
  - **Tren 05:** salió de Terminal Aérea **con el PA activado pese a la instrucción** y se deslizó en la pendiente (≥7 %).
  - **Datos del registrador:** **54,66 km/h**; el conductor frenó hasta 49,7 km/h, pero volvió a 53,6 km/h por la vía mojada.
  - **Conductor:** intentó desactivar el PA y pidió al PCC cortar la corriente; **saltó de la cabina** antes del impacto.
  - **Conclusión del STC:** «doble error humano». Falló el conductor, que no desactivó el PA, y el despachador del PCC, **que nunca ordenó detener al tren 05** aunque el tren 04 había avisado que pararía.
  - **Después:** se techaron unos 800 m de vía.

  — [Wikipedia EN, Oceanía](https://en.wikipedia.org/wiki/Ocean%C3%ADa_metro_station); [Wikipedia ES, Colisión de 2015](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2015)
  - *Nota:* la nota anterior daba un impacto de 31,8 km/h (La Jornada). Puede ser compatible: 54 km/h máximos en la pendiente y 31,8 km/h en el impacto. **No resuelto.**
- **(alta)** **Tacubaya, 10-mar-2020 (Línea 1).**
  - **Origen:** el tren 33 sufrió un **corte de energía en Observatorio** (alumbrado de emergencia encendido) tras una maniobra de estacionamiento allí.
  - **Error:** el conductor no hizo el estacionamiento de emergencia en rampa y la reguladora no lo ordenó. Durante 8 minutos entraron varias personas a la cabina, **se perdió la presión de aire del freno**, y el tren **retrocedió casi 1 km por la pendiente** Observatorio–Tacubaya.
  - **Impacto:** chocó con el tren 38, **que ya había sido desalojado**. 1 muerto y 41 heridos, todos en el tren 33.
  - **Velocidad:** la Fiscalía dijo **51 km/h**; Wikipedia EN da 70 km/h (cifra sindical).

  — [Wikipedia ES, Colisión de 2020](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2020); [Wikipedia EN, Tacubaya](https://en.wikipedia.org/wiki/Tacubaya_metro_station); [Wikipedia EN, Mexico City Metro](https://en.wikipedia.org/wiki/Mexico_City_Metro)
- **(alta)** **Potrero–La Raza, 7-ene-2023 (Línea 3).**
  - **Antecedente:** el 6-ene a las 20:00, el PCC recibió el reporte de falla. Se hallaron **48 m de cable y 1200 empalmes** quemados y cortados (señalización, comunicaciones y PA). A las 00:07 del 7-ene, el STC decidió **operar en marcha de seguridad** en vez de suspender el servicio.
  - **Tren 24:** salió de Potrero a las 09:05 en CMR, **rebasó el límite y «el sistema lo detuvo de inmediato»**. Luego se registró un **cambio a PA** y alcanzó **45 km/h** hasta el impacto. «**No existe evidencia de que el conductor realizara frenado de emergencia.**»
  - **Testimonios de operadores:** el sitio es una **transición túnel–superficie con visibilidad parcial**, y el material de la L3 **no tiene faros** para alumbrar el túnel.
  - *Discrepancia horaria:* 09:06 o 09:16 según la fuente.

  — [Wikipedia ES, Colisión de 2023](https://es.wikipedia.org/wiki/Colisi%C3%B3n_de_trenes_en_el_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2023); [Wikipedia EN, 2023 crash](https://en.wikipedia.org/wiki/2023_Mexico_City_Metro_train_crash)
- **(media)** **Línea 12, 3-may-2021.** El dictamen de DNV fue estructural (pernos Nelson y pandeo de vigas). DNV concluyó que «la línea operaba en condiciones normales, de acuerdo a protocolos». En lo operativo, la reacción del conductor fue bloquear el tren, verificar la pantalla, salir y llamar al centro de control. — [Wikipedia ES, Accidente de 2021](https://es.wikipedia.org/wiki/Accidente_del_Metro_de_la_Ciudad_de_M%C3%A9xico_de_2021)

### Inferences
- **Escenarios de evaluación que el simulador debería incluir**, cada uno con su regla derivada:
  1. **Lluvia o granizo en pendiente descubierta**: hay que pasar a manual (CML o CMR) por orden del PCC. El PA **no** debe mantenerse; ver Oceanía.
  2. **Tren detenido o en falla en la estación siguiente**: el regulador debe ordenar el alto al tren de atrás, y el conductor no entra a una estación ocupada; ver Oceanía y Viaducto.
  3. **Pérdida de energía o aire en rampa**: estacionamiento de emergencia en rampa, freno manual con calzas en cada carro, desalojo y nadie en la cabina sin necesidad; ver Tacubaya.
  4. **Marcha de seguridad por cables dañados**: CMR a ≤35 km/h en recta y ≤15 en curva, prohibido pasar a PA sin autorización, y frenar de emergencia ante un obstáculo con visibilidad reducida; ver la Línea 3.
  5. **Falsa ocupación de CDV**: alto, llamada al regulador, confirmación y avance en manual.
  6. **PCC degradado sin PA**: control por radio con intervalos largos.

  *Son reglas derivadas de dictámenes y tesis, no el texto literal de un manual.*

### Gaps
- No se leyeron los dictámenes oficiales completos (el anexo de Oceanía y el informe de TÜV Rheinland están en metro.cdmx.gob.mx, que está bloqueado), ni se sabe qué cambios formales de procedimiento hizo el STC después de cada accidente (circulares, reentrenamiento).

---

## 6. Correcciones explícitas a la nota anterior (`conduccion_senalizacion_procedimientos.md`)

### Takeaway
Las tesis completas corrigen cinco puntos de la nota anterior:
1. qué líneas tienen PA 135 y cuáles SACEM;
2. que CML y CMR son modos distintos;
3. que existe un quinto modo, CL-T2;
4. que hay vigilancia de hombre muerto temporizada;
5. que las señales laterales **sí** están documentadas.

### Cited Findings
- **(alta)** **PA 135 kHz** en las Líneas **1, 2, 3, 4, 5, 6, 7 y 9**, no en la A ni la B. — [tesis 2017](https://tesiunamdocumentos.dgb.unam.mx/ptd2017/mayo/0759404/0759404.pdf)
- **(media-alta)** **SACEM** en las Líneas **A, B y 8** (c. 2002). La nota anterior, a partir de un resumen de la tesis de la UACM, decía que SACEM «reemplazó» al PA. En realidad, **SACEM se instaló en líneas nuevas**; el PA 135 siguió en las líneas antiguas. — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf)
- **(alta)** **CML y CMR son modos distintos**, y hay un quinto modo, **CL-T2**. — [tesis 2000](https://tesiunamdocumentos.dgb.unam.mx/pd2000/287204/287204.pdf)
- **(media-alta)** **Hombre muerto**: arillo del manipulador con FU a los 3 s de soltarlo. — [tesis 2019](https://tesiunamdocumentos.dgb.unam.mx/ptd2019/marzo/0786339/0786339.pdf)
- **(alta)** **Señales laterales:** están documentadas en tesis (colores, lámpara piloto, entrada/salida/intermediaria, EP al amarillo, alto total o alto espaciamiento en las de maniobra). — [tesis c. 2002](https://tesiunamdocumentos.dgb.unam.mx/ppt2002/0300564/0300564.pdf); [tesis 1993](https://tesiunamdocumentos.dgb.unam.mx/pmig2016/0193654/0193654.pdf)

### Inferences
- La frase de Wikipedia EN «after the crash, automatic signals were incorporated to all lines» (1975) simplifica los hechos: la señalización lateral ya existía, y lo que se añadió fue el PA con su protección automática. *Inferencia basada en la tesis de 2006, que habla de la señalización «desde su concepción inicial».*

### Gaps
- La tesis de la UACM sobre el PA de 135 kHz (repositorioinstitucionaluacm.mx) sigue sin leerse; el host no está en la lista permitida.
