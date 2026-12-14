# ADN visual de la rebanada de prueba — Metro CDMX: Hora Pico

Ficha visual por estación para la implementación de la rebanada de prueba.
Los valores de esta ficha son los mismos que están en `datos/estaciones.csv`
y `datos/estaciones.json` para los seis registros de la rebanada, aplicados
por `datos/scripts/llenar_adn_rebanada.py`.

Reglas de lectura:

- Los hex de paleta son **estimaciones visuales desde fotografía**, no
  mediciones oficiales. Sirven como color de material de partida.
- Cada afirmación lleva su fuente con URL, qué muestra, licencia si es foto
  y confianza. Lo marcado **provisional** se construye con el valor de
  familia indicado y queda en la lista de pendientes visuales hasta contar
  con foto directa de la estación.
- La iconografía se describe, no se copia como imagen. El arte se recrea
  como panel simplificado inspirado en el motivo, sin copiar la obra como
  textura fotográfica.
- Sin datos de Google Maps ni Street View en ninguna referencia.

Estado por registro: `completo_rebanada` en LA-02, LA-03, L9-01 y L7-08;
`parcial_rebanada` en LA-01 y L4-02 por los provisionales señalados en su
ficha. Los otros 189 registros siguen en `pendiente`.

---

## LA-01 — Pantitlán, Línea A (terminal subterránea)

- **Tipo de andén:** terminal subterránea, dos andenes laterales y dos vías
  centrales. Las dos terminales de la Línea A son las únicas del sistema
  con esa configuración. Confianza alta.
- **Cubierta y espacio:** nave subterránea con techo-lucernario central y
  puente central sobre los andenes; andén porticado con muros retranqueados
  a los costados, intercolumnios ritmados y luz cenital que baja entre las
  trabes preesforzadas. Es la única estación subterránea de la Línea A y
  se lee como calle porticada interior, no como túnel. Confianza alta en
  la geometría.
- **Paleta (provisional):** aplanado claro `#D8D2C4`, señalización morada
  de línea `#981D97`, piso de mármol gris `#6E6A63` / `#9A968E`. Hex
  estimados sin foto directa del andén; confirmar con referencia propia.
  Confianza baja en color, media en materiales.
- **Materiales:** concreto con aplanado, trabes preesforzadas vistas,
  muretes, alfardas y barandales; formas piramidales en los núcleos de
  escaleras; piso de mármol pulido de la familia Línea A.
- **Columnas:** pórticos del andén porticado bajo las trabes; color exacto
  provisional dentro de la paleta clara.
- **Iluminación:** natural cenital por el lucernario más artificial de
  andén. El contraste luz cenital / nave subterránea es su rasgo espacial.
- **Señalización e icono:** icono de dos banderas, en referencia a las
  señales de navegación aztecas en el lago de Texcoco; nombre náhuatl
  «entre banderas». Letreros de correspondencia a líneas 1, 5 y 9.
- **Arte y rasgos:** sin mural verificado en el andén de Línea A. La
  pintura *Alegoría a la Ciudad de México y el Sistema de Transporte
  Colectivo*, de José Luis Elías Jáuregui, está en la entrada de los
  andenes de Línea 5, fuera de esta ficha. El rasgo propio de LA-01 es
  espacial: puente central, lucernario y andén porticado.
- **Vestíbulo y accesos:** vestibulación principal condicionada por el
  nodo de cuatro líneas; salidas por Línea A a Av. Río Churubusco
  (Talleres Gráficos, Guadalupe Victoria). Dos elevadores en Línea A
  según el STC. Torniquetes en el vestíbulo de correspondencia.
- **Entorno exterior:** no visible desde el andén; al salir del tramo
  hacia Agrícola Oriental la vía emerge a superficie junto a la
  Calz. Ignacio Zaragoza y el CETRAM Pantitlán.
- **Se distingue de sus vecinas:** es terminal y subterránea con luz
  cenital, mientras Agrícola Oriental y Canal de San Juan son de
  superficie con bóveda metálica abierta.

Fuentes:

- https://inperfecto.com.mx/2019/10/20/ciudad-en-movimiento-la-linea-a/ —
  análisis arquitectónico de la Línea A: andén porticado, puente central,
  techo-lucernario, muros retranqueados, trabes y escaleras piramidales.
  Confianza alta en geometría.
- https://es.wikipedia.org/wiki/Pantitlán_(estación) — CC BY-SA; única
  subterránea de la Línea A, icono de dos banderas, nodo de cuatro líneas.
- https://es.wikipedia.org/wiki/Línea_A_del_Metro_de_la_Ciudad_de_M%C3%A9xico
  — CC BY-SA; terminales de la línea con dos andenes laterales y dos vías
  centrales.
- https://www.metro.cdmx.gob.mx/la-red/linea-1/pantitlan — STC oficial;
  descripción del icono, salidas y elevadores por línea.

Pendiente visual: foto directa del andén LA-01 para cerrar paleta de
muros, columnas y piso.

---

## LA-02 — Agrícola Oriental, Línea A (superficie)

- **Tipo de andén:** central (isla), un andén y dos vías. Confianza alta.
- **Cubierta:** bóveda de cañón corrido metálica autosoportante sobre todo
  el andén, abierta por los costados, con luminarias cilíndricas
  colgantes en pares sobre la columnata central. Confianza alta.
- **Paleta:** concreto visto `#8A857C`; cerámica esmaltada azul oscuro
  `#1F3A6E` en los muros bajos que cierran la caja del andén; columnas
  tubo rojo vivo `#B3271E`; cubierta oscura `#2E2A26`; señalización
  morada `#981D97`; puentes peatonales de acceso amarillos `#E3B505`;
  piso en damero gris `#7A7A7A` / `#B5B5B0`. Hex estimados desde foto.
  Confianza alta en la combinación, media en el hex exacto.
- **Materiales:** muros de concreto suavizados por cerámica azul,
  columnata en triadas de tubos metálicos rojos, mezzanine apoyada sobre
  trabeación metálica y losacero vistas, piso de mármol pulido brillante
  en damero, bancas bajas de concreto en el eje del andén.
- **Columnas:** tubos metálicos rojos en el eje central del andén isla,
  en triadas, que reciben la bóveda y cargan luminarias y señalización.
- **Iluminación:** natural lateral por los costados abiertos de la
  bóveda; de noche, luminarias cilíndricas colgantes.
- **Señalización e icono:** icono de dos espigas de trigo, por el pasado
  agrícola de la colonia antes de los años cincuenta. Letreros morados
  colgantes con nombre de estación y dirección (Pantitlán / La Paz),
  letreros de salida hacia el mezzanine. Estela exterior con logo,
  icono y letra A.
- **Arte y rasgos:** sin mural verificado. El rasgo es el prototipo de
  estación intermedia de la Línea A: bóveda, tubos rojos, cerámica azul
  y puentes amarillos.
- **Vestíbulo y accesos:** mezzanine-puente peatonal sobre las vías que
  sirve de vestíbulo, conectado a ambas banquetas por puentes metálicos
  amarillos con malla; casetas y torniquetes en el mezzanine. Salidas:
  norte a Calz. Ignacio Zaragoza y Calle 1; sur a Zaragoza casi esquina
  Eje 5 Oriente (Av. Javier Rojo Gómez).
- **Entorno exterior visible:** la Calz. Ignacio Zaragoza a ambos lados
  de la caja de la estación, árboles de la calzada, colonias bajas de
  Agrícola Pantitlán y Agrícola Oriental, catenaria sobre las vías.
- **Se distingue de sus vecinas:** comparte prototipo con Canal de San
  Juan; se reconoce por el icono de espigas, los accesos amarillos y la
  cercanía del Deportivo Leandro Valle.

Fuentes:

- https://commons.wikimedia.org/wiki/File:MetroAgricolaOrientalPlatform.JPG
  — dominio público, 2008; andén central, columnas rojas, cerámica azul,
  bóveda, piso damero, letreros morados.
- https://commons.wikimedia.org/wiki/File:Metro_Agricola_Oriental_04.JPG
  — CC BY-SA 3.0, 2013; acceso amarillo con malla y estela con icono de
  espigas.
- https://inperfecto.com.mx/2019/10/20/ciudad-en-movimiento-la-linea-a/ —
  estaciones intermedias prototipo: cerámica azul, triadas de tubos
  rojos, bóveda de cañón corrido, mezzanine, puentes amarillos,
  señalización magenta/morada.
- https://es.wikipedia.org/wiki/Agr%C3%ADcola_Oriental_(estaci%C3%B3n) —
  CC BY-SA; un andén, dos vías, icono y salidas.

---

## LA-03 — Canal de San Juan, Línea A (superficie)

- **Tipo de andén:** central (isla), un andén y dos vías. Confianza alta.
- **Cubierta:** misma bóveda de cañón corrido metálica autosoportante del
  prototipo intermedio, abierta por los costados, con luminarias
  cilíndricas colgantes en pares. Confianza alta.
- **Paleta:** concreto visto `#8A857C`; cerámica esmaltada azul oscuro
  `#1F3A6E`; columnas tubo rojo vivo `#B3271E`; cubierta oscura
  `#2E2A26`; señalización morada `#981D97`; piso damero gris `#7A7A7A` /
  `#B5B5B0`; puente vehicular amarillo del Periférico al fondo
  `#E3B505`. Hex estimados desde foto. Confianza alta en la combinación.
- **Materiales:** muros de concreto con cerámica azul, columnata de tubos
  rojos, mezzanine sobre trabeación metálica, piso de mármol pulido en
  damero gris, malla y barandales en accesos.
- **Columnas:** tubos metálicos rojos en el eje del andén isla, en
  triadas, con luminarias y señalización.
- **Iluminación:** natural lateral; la foto de 2026 muestra el andén en
  día nublado/lluvia con piso mojado y reflejos, útil para el evento de
  lluvia de la rebanada.
- **Señalización e icono:** icono de la proa de una canoa azteca
  navegando sobre una corriente de agua, por el antiguo canal que unía
  Texcoco con Xochimilco. Letreros morados de nombre y dirección,
  señalización de área exclusiva y de salida al mezzanine.
- **Arte y rasgos:** sin mural verificado. Rasgo exterior distintivo: el
  puente elevado del Anillo Periférico, en su tramo Av. Canal de San
  Juan, cruzando sobre la Calz. Ignacio Zaragoza junto a la estación;
  es la postal del lugar y debe modelarse como referencia visible.
- **Vestíbulo y accesos:** mezzanine-puente sobre las vías con
  torniquetes; salidas norte a Zaragoza casi esquina Anillo Periférico
  Calle 7 y sur a Zaragoza, Retorno Sur 10 y Periférico.
- **Entorno exterior visible:** cruce Zaragoza–Periférico, árboles y
  camellones, colonias bajas de Agrícola Oriental/Pantitlán en el límite
  Iztacalco–Iztapalapa, tráfico de la calzada a ambos lados.
- **Se distingue de sus vecinas:** mismo prototipo que Agrícola Oriental;
  se reconoce por el icono de la canoa y por el puente del Periférico.

Fuentes:

- https://commons.wikimedia.org/wiki/File:MetroCanalSanJuanPlatform.JPG
  — dominio público, 2008; andén central y familia Línea A completa.
- https://commons.wikimedia.org/wiki/File:Metro_Canal_de_San_Juan_(2026)_2.jpg
  — CC BY-SA 4.0, 2026; andén, bóveda, entorno arbolado y vialidad,
  estado actual.
- https://es.wikipedia.org/wiki/Canal_de_San_Juan_(estaci%C3%B3n) —
  CC BY-SA; un andén, dos vías, icono de canoa, salidas.
- https://mexicocity.cdmx.gob.mx/venues/metro-canal-de-san-juan/ —
  Gobierno CDMX; puente elevado del Periférico visible desde la estación
  e historia del canal.

---

## L9-01 — Pantitlán, Línea 9 (terminal elevada de correspondencia)

- **Tipo de andén:** terminal elevada, dos andenes isla y tres vías; única
  terminal de la red con esa configuración sobre viaducto elevado. La
  foto de andenes de 2025 muestra el andén isla entre vía y tren.
  Confianza alta en la configuración, media en el detalle de cada cara.
- **Cubierta:** cubierta plana de estación elevada con plafón metálico
  perforado oscuro y luminarias fluorescentes lineales; costados
  abiertos a la vista de la ciudad con barandales y malla en accesos.
- **Paleta:** paneles blancos/gris claro `#E8E8E6` / `#9AA0A3` en muros y
  muretes; piso de mármol en damero gris oscuro `#3A3A3C` / `#8B8B88`;
  señalización café de línea `#512F2E` y amarilla de correspondencia
  `#F2C500` con franjas de color de las líneas A, 5 y 1; guía podotáctil
  amarilla `#E8C832`. Hex estimados desde foto. Confianza alta en la
  combinación.
- **Materiales:** estructura de viaducto elevado de concreto, plafón
  metálico perforado, paneles claros, piso de mármol restituido y guía
  podotáctil renovados en la rehabilitación 2023–2024, malla ciclónica
  en accesos regulados.
- **Columnas:** apoyos de concreto del viaducto y del vestíbulo, en gris
  claro; sin columnata de color como en Línea A.
- **Iluminación:** natural lateral en andenes; fluorescente lineal bajo
  plafón en vestíbulo y pasillos.
- **Señalización e icono:** icono de dos banderas. Letrero grande de
  correspondencia con franjas morada (A), amarilla (5) y rosa (1) y
  destinos La Paz, Politécnico y Observatorio; señalización a CETRAM,
  Metrobús, Trolebús, RTP y Mexibús en el vestíbulo.
- **Arte y rasgos:** placas/mosaicos conmemorativos de Isabel Tecuichpo
  (Isabel Moctezuma) y de Cuauhtémoc en las instalaciones de Línea 9,
  documentados en foto de 2025. Vitrinas culturales en el conjunto de
  Pantitlán según el STC. Rasgo espacial: terminal elevada abierta con
  vista a colonias bajas, árboles y el CETRAM.
- **Vestíbulo y accesos:** vestíbulo de correspondencia con piso de
  mármol damero, accesos regulados con malla para área de mujeres y
  niños en hora pico, escaleras y rampas entre niveles de las cuatro
  líneas.
- **Entorno exterior visible:** desde el andén elevado se ven las
  colonias bajas del oriente, arbolado, vialidades y la zona del
  CETRAM; es la vista exterior de referencia de la correspondencia.
- **Se distingue de sus vecinas:** es terminal elevada abierta de tres
  vías, frente a la nave subterránea con lucernario de LA-01 en el mismo
  nodo; el contraste subterráneo/elevado es el corazón visual del
  transbordo de la rebanada.

Fuentes:

- https://commons.wikimedia.org/wiki/File:Estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_21.jpg
  — CC BY-SA 4.0, 2025; andenes de Línea 9, letrero de correspondencia,
  plafón perforado, guía táctil amarilla, vista exterior.
- https://commons.wikimedia.org/wiki/File:Estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_17.jpg
  — CC BY-SA 4.0, 2025; señalización de correspondencia y piso de
  mármol damero.
- https://commons.wikimedia.org/wiki/File:Estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_15.jpg
  — CC BY-SA 4.0, 2025; acceso regulado con malla y paneles claros.
- https://commons.wikimedia.org/wiki/File:Mosaico_de_Isabel_Tecuichpo_en_la_estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_03.jpg
  — CC BY-SA 4.0, 2025; placa conmemorativa en instalaciones Línea 9.
- https://es.wikipedia.org/wiki/Pantitlán_(estación) — CC BY-SA; única
  terminal elevada de dos andenes y tres vías, icono, nodo de 4 líneas.

---

## L7-08 — Auditorio, Línea 7 (arquetipo profunda)

**Estado visual adoptado: la remodelación reabierta el 18 de mayo de
2026.** Las fotos de Wikimedia Commons de enero de 2025 muestran el
estado anterior (concreto claro, piso de loseta rojiza en accesos) y se
usan solo como referencia de geometría del túnel y los accesos, no de
acabados. Toda la paleta de esta ficha es la de 2026.

- **Tipo de andén:** laterales, dos andenes y dos vías, separados por
  muro/columna central con ventanas que dejan ver el otro sentido.
  Confianza alta.
- **Cubierta y espacio:** estación de túnel profundo, a unos 28–30 m,
  sección compuesta de gran diámetro con columna central; en el andén
  remodelado el techo lleva estructura decorativa de apariencia de
  madera con luminarias lineales de luz cálida. Accesos largos con
  escaleras y escaleras eléctricas desde Reforma y Parque Lira.
- **Paleta 2026:** granito/mármol negro `#1C1C1E` y gris `#6F7276` en
  muros, piso y escaleras; madera del techo `#8A5A33`; señalización
  naranja de línea `#E87722`; vitrales multicolor en accesos. Hex
  estimados desde prensa y foto. Confianza alta en la combinación.
- **Materiales:** granito gris y negro, plafones negros marmoleados,
  celosía/vigas de madera, torniquetes automáticos de puertas abatibles
  tipo Línea 2, pantallas digitales y señalización renovada.
- **Columnas:** columna/muro central del túnel entre vías, con ventanas
  entre sentidos; estructura de escaleras entre andenes pintada de negro
  con plafones grises en la remodelación.
- **Iluminación:** artificial cálida en andenes y pasillos; los vitrales
  de los accesos de Reforma meten color en la zona de entrada.
- **Señalización e icono:** icono de la fachada lateral del antiguo
  Auditorio Nacional, anterior a su remodelación de 1991. Señalización
  bilingüe español/inglés tras la remodelación.
- **Arte y rasgos:** mural conservado de Jorge Flores Manjarrez,
  *Urbanhistorias del rock mexicano* / *Un viaje por el rock and roll*,
  con figuras musicales; murales nuevos de 2026 con deidades
  prehispánicas junto a las escaleras que conectan ambos andenes;
  vitrales nuevos en accesos junto al Auditorio Nacional con colibrí,
  mazorca de maíz, nopal y ajolote; imágenes de ajolotes en espacios
  publicitarios del andén. El arte se recrea como panel simplificado de
  motivo y paleta, sin copiar la obra.
- **Vestíbulo y accesos:** accesos sobre Paseo de la Reforma junto al
  Auditorio Nacional y por Calz. Chivatito/Parque Lira; torniquetes
  automáticos nuevos; al reabrir en mayo de 2026 aún había obras en
  algunos pasillos y accesos, dato de estado, no de diseño.
- **Entorno exterior:** no visible desde el andén; en superficie, el
  Auditorio Nacional, Reforma y el Bosque de Chapultepec. Para la
  rebanada solo entra el interior profundo.
- **Se distingue de sus vecinas:** es el arquetipo opuesto a la Línea A:
  profundidad, oscuridad de granito, madera y arte, frente a superficie
  abierta con bóveda y tubos rojos.

Fuentes:

- https://www.mexicodesconocido.com.mx/metro-auditorio-remodelacion.html
  — 2026; granito gris y negro, vigas de madera, luz cálida, murales y
  vitrales con colibrí/mazorca/nopal/ajolote, reapertura 2026-05-18.
- https://www.elgrafico.mx/al-dia/2026/05/19/ya-abrieron-la-estacion-auditorio-de-la-linea-7-del-metro-cdmx-como-se-ve-despues-de-la-remodelacion/
  — 2026; plafones negros marmoleados, techo de madera, murales de
  deidades, torniquetes automáticos, mural musical conservado.
- https://es.wikipedia.org/wiki/Auditorio_(estaci%C3%B3n_del_Metro_de_Ciudad_de_M%C3%A9xico)
  — CC BY-SA; túnel profundo, dos andenes y dos vías, icono, mural de
  Jorge Flores Manjarrez, cierre 2025-12-28 y reapertura 2026-05-18.
- https://commons.wikimedia.org/wiki/File:Metro_Auditorio_2025_14.jpg —
  CC BY-SA 4.0, 2025; túnel de acceso de Parque Lira en estado previo:
  geometría de bóveda, escaleras eléctricas y señalización naranja.

Pendiente visual: foto con licencia libre del andén ya remodelado para
cerrar hex exactos de granito y madera; la combinación de colores está
confirmada por dos fuentes de prensa de 2026.

---

## L4-02 — Jamaica, Línea 4 (arquetipo elevada)

- **Tipo de andén:** laterales, dos andenes y dos vías, según la familia
  elevada de la Línea 4 documentada en foto de estación hermana.
  **Provisional:** no se localizó foto libre directa del andén de Jamaica
  en Línea 4; confirmar con referencia propia. Confianza media.
- **Cubierta (provisional de familia):** cubierta elevada con franjas
  translúcidas/lucernarios que dejan pasar luz natural sobre las vías y
  luminarias fluorescentes sobre los andenes, sobre viaducto de concreto
  en el eje de Av. Congreso de la Unión.
- **Paleta (provisional de familia):** paneles naranja `#D96C1E` en muros
  bajos del andén, banda de señalización cian `#6BBBAE` de la línea,
  concreto y estructura gris `#9A9A96`, cubierta translúcida clara
  `#D9E2DE`, piso gris `#8E8E8A`. Hex estimados desde la foto de Fray
  Servando, estación hermana de la misma línea y época.
- **Materiales:** viaducto elevado de concreto, estructura metálica de
  cubierta, paneles de cerramiento naranja, piso de loseta gris. El
  pasillo de correspondencia hacia Línea 9, documentado en foto de
  2025, lleva muros de mármol beige, columnas grises, piso de mármol
  gris pulido y barandal central.
- **Columnas:** apoyos del viaducto y de la cubierta en el eje de la
  avenida; en el pasillo de correspondencia, columnas rectangulares
  grises.
- **Iluminación:** natural por lucernarios y costados, con fluorescente
  de apoyo; la estación es conocida por filtraciones de lluvia por
  ventilas en tormentas, dato útil para el evento de lluvia.
- **Señalización e icono:** icono de una mazorca de maíz, por la venta
  de maíz en la zona del Mercado de Jamaica y las antiguas fiestas
  llamadas jamaicas. Banda cian de línea en letreros de salida y
  dirección.
- **Arte y rasgos:** escultura exterior abstracta junto a la estación:
  dos formas verticales grises de concreto que enmarcan cinco tubos
  rojos, sobre base roja, documentada en foto de 2013. Vitrinas
  culturales y cibercentro en la correspondencia según el STC. Sin mural
  verificado en el andén de Línea 4. Entorno de mercado de flores hacia
  el sur, por los accesos de Línea 9 sobre Av. Morelos.
- **Vestíbulo y accesos:** salidas de Línea 4 a Congreso de la Unión
  esquina José María Roa Bárcenas, lados oriente (Mixiuhca) y poniente
  (Sevilla); escaleras eléctricas; correspondencia caminable a la
  estación subterránea de Línea 9, cuyo andén queda bajo Av. Morelos
  junto al mercado.
- **Entorno exterior visible:** desde el andén elevado, la Av. Congreso
  de la Unión en ambos sentidos, colonias bajas de Mixiuhca y Sevilla,
  comercio y el rumbo del Mercado de Jamaica hacia el sur.
- **Se distingue de sus vecinas:** es el arquetipo elevado urbano sobre
  avenida, con paneles naranja y banda cian, frente a la superficie en
  calzada de la Línea A y la profundidad de Auditorio.

Fuentes:

- https://commons.wikimedia.org/wiki/File:Metro_Jamaica_02.JPG —
  CC BY-SA 3.0, 2013; escultura exterior gris con tubos rojos y entorno
  de mercado.
- https://commons.wikimedia.org/wiki/File:Transbordo_de_la_estaci%C3%B3n_Jamaica_del_Metro_de_la_Ciudad_de_M%C3%A9xico.jpg
  — CC BY-SA 4.0, 2025; pasillo de correspondencia con mármol beige y
  gris.
- https://commons.wikimedia.org/wiki/File:PlatformFrayServandoDF.JPG —
  dominio público; andén elevado familia Línea 4: andenes laterales,
  paneles naranja, banda cian, lucernarios, piso gris.
- https://www.metro.cdmx.gob.mx/la-red/linea-4/jamaica — STC oficial;
  icono de mazorca, salidas, escaleras eléctricas, vitrinas y
  cibercentro.

Pendiente visual: foto directa del andén elevado de Jamaica para cerrar
tipo de andén, paleta y cubierta sin depender de la familia.

---

## Corredor B Múzquiz – Ecatepec – Olímpica (solo ciudad exterior)

Sin ADN de interior: en la rebanada este corredor solo prueba generación
de ciudad. Entorno verificable: las tres estaciones son de superficie en
Ecatepec, sobre el eje de la Av. Central Carlos Hank González, en tejido
urbano denso de colonias de vivienda baja y comercio de avenida; junto a
Olímpica, el lado oriente de la avenida lo ocupa el complejo comercial
Center Plaza en un tramo largo hacia Ecatepec. La generación debe
producir avenida ancha con camellón y la vía en superficie, manzanas
bajas densas, comercio de planta baja y el volumen comercial grande
junto a Olímpica. Confianza media; el detalle fino de fachadas queda
para la comparación de fuentes de ciudad de la rebanada.

Fuentes:

- https://es.wikipedia.org/wiki/L%C3%ADnea_B_del_Metro_de_la_Ciudad_de_M%C3%A9xico
  — CC BY-SA; Múzquiz, Ecatepec y Olímpica de superficie en Ecatepec.
- https://mexicocity.pre.cdmx.gob.mx/?p=17040 — Gobierno CDMX; Olímpica
  sobre Av. Central y complejo Center Plaza al oriente de la avenida.

---

## Provisionales que quedan en la lista de pendientes visuales

1. LA-01: paleta exacta de muros, columnas y piso del andén subterráneo;
   falta foto directa con licencia libre o propia.
2. L4-02: tipo de andén, paleta y cubierta del andén elevado de Jamaica;
   hoy son valores de familia Línea 4 desde Fray Servando.
3. L7-08: hex exactos del granito y la madera de la remodelación 2026;
   falta foto libre posterior a la reapertura.
4. Iconografía de las seis estaciones: descrita en texto; su dibujo
   definitivo requiere referencia verificada y revisión de derechos,
   porque el STC registra iconografía y tipografía.
5. Arte: murales, vitrales y placas se recrean como paneles simplificados
   de motivo y paleta; ninguna obra se copia como textura.
