# Metro CDMX: Hora Pico — Ejecución técnica V1

Cómo se construye una copia fiel de las 12 líneas, los interiores de las 195 estaciones y la ciudad exterior visible, con trabajo de IA y rendimiento para celular.

## 1. Principio general: datos primero, modelos después

Nada de la red se coloca a mano estación por estación. Todo nace de una base de datos geográfica y de estaciones, y los modelos se generan por scripts desde esa base. Corregir un dato y regenerar corrige el juego; colocar a mano 195 estaciones y una ciudad entera no se puede corregir ni mantener.

Tres capas de fidelidad, en este orden:

1. **Red fiel:** traza, orden de estaciones, distancias relativas, longitudes de línea, correspondencias, tipo de estación y de tren.
2. **Estación reconocible:** arquitectura, colores, materiales, señalización y rasgos propios de cada estación.
3. **Ciudad reconocible:** lo que se ve desde el tren y los andenes elevados y de superficie se parece a lo que se ve en ese punto de la ciudad, con detalle en los lugares emblemáticos.

## 2. Fuentes de datos

### Red y estaciones
- **SEMOVI / Datos Abiertos CDMX:** GTFS estático y capa geográfica de líneas y estaciones del Metro. Es la fuente oficial de nombres, orden, terminales y coordenadas de estaciones. Ojo con la fecha de los archivos: la capa SHP/KMZ publicada es del 19 de octubre de 2021 y la descripción del GTFS habla de la versión del 31 de octubre de 2022, aunque el portal marque actualizaciones posteriores del conjunto. No se asume que el archivo descargado sea la red vigente: antes de generar nada se valida contra la lista actual de líneas y estaciones del STC y cualquier diferencia de nombre, orden o estado de estación se registra y se corrige en la tabla única.
- **OpenStreetMap:** geometría de vías de metro, calles, avenidas, edificios, parques, mercados y uso de suelo. Sirve para la traza fina de cada línea, el entorno exterior y las referencias de cada zona.
- Las dos fuentes se cruzan: el orden y los nombres mandan desde la fuente oficial validada; la forma de la traza se valida contra la geometría de vías. Las diferencias se registran en un reporte de validación, no se resuelven a ojo.

### Ciudad exterior
- **OpenStreetMap:** huellas de edificios, alturas y niveles cuando están etiquetados, vialidades, parques, cuerpos de agua y nombres de avenidas.
- **Microsoft Global ML Building Footprints:** huellas de edificios detectadas por satélite para rellenar zonas donde OpenStreetMap está incompleto, sobre todo en la periferia y el Estado de México. No se usa a ciegas: en zonas densas tiende a fusionar manzanas enteras en un solo polígono, así que una huella gigante se trata como manzana por subdividir, no como un edificio.
- **INEGI, método de modelo 3D abierto para México:** derivar huellas y alturas desde el modelo digital de superficie de 1.5 m de INEGI menos el modelo de terreno, con manzanas y vialidades del vector topográfico. Investigación publicada en noviembre de 2026, probada en el centro-poniente de la CDMX con código abierto, encontró huellas más fieles que las de Microsoft en zona densa y alturas reales por edificio. Sus límites: la cobertura de alta resolución es parcial, cerca de un tercio de los edificios chicos no se detecta y la vegetación alta puede generar falsos edificios. Entra como candidata a comparar en la rebanada de prueba, no como fuente única.
- **Modelo de elevación del terreno:** INEGI o Copernicus DEM para cerros y relieve: Ajusco, Cerro de la Estrella, Peñón de los Baños, Santa Catarina, Chapultepec y la sierra de fondo.
- **Fotografías de referencia:** Wikimedia Commons y fotos propias para estudiar estaciones y lugares emblemáticos. La foto es referencia para modelar, no textura que se pega en el juego, salvo que su licencia lo permita expresamente.

### Lo que no se usa como fuente
- **Google Maps y Google Earth no son fuente de construcción.** Sus términos prohíben extraer, calcar o crear modelos 3D y contenido derivado de su cartografía e imágenes, y el uso de sus teselas 3D es solo para visualización dentro de sus servicios, con atribución y cobro por uso. Todo lo que entre al juego debe venir de datos abiertos o de modelado propio.

## 3. Sistema de coordenadas y escala

- Cada estación y cada punto de traza se guarda en coordenadas reales y se proyecta a un plano local en metros con origen en el centro de la ciudad.
- La ciudad completa se comprime con un solo factor uniforme. Todas las proporciones reales se conservan: distancia entre estaciones, longitud de cada línea, forma de la traza y posición relativa de cada punto.
- Los módulos jugables —andén, tren, pasillos, torniquetes— se construyen a tamaño jugable para el avatar y se insertan en su nodo real, orientados según el rumbo real de la línea en ese punto. Los túneles y tramos entre estaciones absorben la diferencia entre el tamaño del módulo y la distancia comprimida.
- La altura de edificios exteriores usa un factor de exageración propio, menor que la compresión del suelo, para que la silueta de la ciudad se vea correcta desde el tren y no como maqueta aplastada.
- El factor de compresión se decide con una prueba jugable, no en papel: se construye el tramo Pantitlán – Agrícola Oriental – Canal de San Juan en tres escalas candidatas y se elige por tiempo de viaje entre estaciones, vista exterior, sensación de distancia y rendimiento en celular.

## 4. Cómo se genera cada línea

1. La traza de la línea es una polilínea de puntos reales, suavizada en curvas donde la vía real curva.
2. Sobre esa traza se genera el riel fijo del tren: el tren avanza sobre la traza con aceleración, frenado y paradas controladas; nunca depende de física libre.
3. Cada tramo entre estaciones se clasifica: túnel, superficie o elevado, según la realidad de ese tramo. El túnel se genera como tubo con iluminación y señalización; el tramo de superficie lleva balasto, malla, muros y catenaria cuando la línea es férrea; el elevado lleva viaducto, columnas y barandal.
4. Las estaciones se insertan en sus nodos con su módulo de andén orientado al rumbo de la traza.
5. En correspondencias, los módulos de cada línea se conectan con el pasillo de transbordo caminable, con la señalización de colores de ambas líneas.
6. Los trenes automáticos y los conducidos por jugador usan la misma traza y las mismas reglas de parada.

Validación automática de la red: conteo de estaciones por línea, orden contra la fuente oficial, correspondencias completas, longitud de cada línea y distancia entre estaciones comparadas en proporción contra los valores reales, y reporte de diferencias antes de construir modelos.

## 5. Interiores de estación: el ADN de cada estación

Las estaciones cambian mucho entre sí en arquitectura y color, así que no existe una plantilla única. El sistema tiene tres piezas:

### 5.1 Base de datos de ADN por estación
Un registro por cada estación de cada línea, con estos campos:

- Línea, nombre, orden, tipo: subterránea, elevada o de superficie.
- Andén central o lateral, profundidad o altura, forma de la bóveda o cubierta.
- Paleta real: color de muros y azulejo, franja de línea, columnas, piso, techo.
- Materiales: azulejo, mármol, concreto aparente, mosaico, metal, vidrio.
- Señalización e iconografía de la estación.
- Arte y rasgos propios: mural, vitral, mosaico, pieza arqueológica, escultura, fuente, jardín interior.
- Vestíbulo, torniquetes, escaleras y escaleras eléctricas, pasillos de correspondencia y salidas.
- Iluminación: natural por lucernarios o artificial, tono de luz.
- Referencias fotográficas de andén en ambos sentidos, vestíbulo y acceso.

La IA llena estos campos desde fotografías de referencia y datos de la línea; los campos de estaciones insignia y correspondencias grandes se revisan a mano.

### 5.2 Familias constructivas por línea y época
Cada línea tiene su familia de módulos con su lenguaje arquitectónico: la caja de azulejo de las primeras líneas, la estación profunda de caverna de la Línea 7, la elevada prefabricada de las Líneas 4 y 12, la de superficie con cubierta de las Líneas A, 5 y B, los mosaicos de la Línea 8, y así con cada una. Dentro de la familia, el ADN de la estación cambia paleta, materiales, cubierta, arte y detalles, de modo que dos estaciones de la misma línea se reconocen como hermanas sin ser idénticas, igual que en la realidad.

Módulos reutilizables de cada familia: andén, vías, muros, columnas, cubierta, vestíbulo, torniquetes, taquillas, escaleras, pasillo, señalización, bancas, anuncios genéricos, panel de arte y acceso.

### 5.3 Estaciones insignia a mano
Un conjunto reducido de estaciones se modela con detalle manual desde referencias: Pantitlán, Zócalo/Tenochtitlan, Bellas Artes, Hidalgo, Chapultepec, Auditorio, Universidad, Indios Verdes, Tasqueña, Cuatro Caminos, La Paz, Ciudad Azteca, Tláhuac, Mixcoac, El Rosario, Martín Carrera, Santa Anita, Garibaldi/Lagunilla, Constitución de 1917 y Buenavista. Son las que el jugador fotografía y comparte; el resto alcanza reconocimiento por familia más ADN.

El arte de las estaciones se recrea como paneles simplificados inspirados en el original, con la paleta y el motivo general, sin copiar la obra como textura fotográfica.

## 6. La ciudad exterior: corredor de vista, no ciudad entera

Fuera del Metro no se juega en la V1, así que la ciudad solo necesita existir donde se ve: el corredor alrededor de tramos elevados y de superficie, y el entorno de accesos. Bajo tierra no hay ciudad que construir. Eso reduce el trabajo a una fracción manejable.

Capas por distancia a la vía:

- **Capa cercana:** huellas reales de edificios extruidas a su altura, avenidas con banquetas y camellones, árboles, postes, mallas, mercados, paraderos y señalización genérica. Es lo que se ve pasar junto al tren.
- **Capa media:** manzanas simplificadas y fusionadas, con color y altura por zona: baja y densa en la periferia, alta en Reforma, Polanco, Santa Fe y los corredores de oficinas.
- **Capa lejana:** silueta de la ciudad y los cerros como mallas fusionadas de muy baja poligonización, con la luz y la neblina haciendo el resto.

Identidad de la ciudad en los detalles baratos que se repiten: tinacos en azoteas, antenas, colores de fachada por zona, anuncios genéricos sin marcas, microbuses y tráfico simple en las avenidas grandes visibles, puestos de mercado cerca de estaciones.

### Lugares emblemáticos
Los puntos que se reconocen desde el tren se modelan individualmente en baja poligonización con detalle en su silueta: Ángel de la Independencia y la Torre Latinoamericana desde el centro, Bellas Artes, la Catedral y el Zócalo, el Castillo de Chapultepec, el Auditorio Nacional, la Basílica de Guadalupe, la Biblioteca Vasconcelos, la terminal y torre del aeropuerto, el Peñón de los Baños, el Palacio de los Deportes y el Velódromo, las Torres de Satélite hacia Cuatro Caminos, el World Trade Center, el Cerro de la Estrella, la sierra de Santa Catarina y el Ajusco al fondo. La lista final se hace por línea, según lo que realmente se ve desde cada tramo.

No se usan imágenes fotográficas como fondo: una foto plana se rompe al moverse el tren, no recibe la luz del juego y trae problemas de derechos. La ciudad es geometría baja en polígonos, como en la captura de referencia, con mejor paleta y silueta.

## 7. Herramientas y división del trabajo de la IA

- **Scripts de datos en Python:** descarga y limpieza de GTFS, capa oficial y OpenStreetMap, cruce de fuentes, proyección de coordenadas, validación de la red y generación de la tabla única de estaciones y tramos.
- **Blender sin interfaz, por scripts:** generación de la ciudad exterior por tramos, extrusión de edificios, fusión de mallas por capa y material, lugares emblemáticos paramétricos y exportación de mallas optimizadas.
- **Roblox Studio por scripts:** traza y riel fijo, túneles, viaductos, módulos de estación desde el ADN, trenes, señalización, NPC y toda la lógica de juego. Lo jugable e interactivo vive en Studio con piezas y mallas reutilizadas; lo exterior decorativo entra como mallas fusionadas sin colisión.
- **Revisión visual:** comparaciones lado a lado entre captura del juego y foto de referencia por estación insignia y por tramo exterior, con lista de correcciones por paleta, silueta y rasgos faltantes.

## 8. Rendimiento en celular

- La ciudad y las estaciones se dividen en bloques por tramo entre estaciones. Solo se carga el bloque del jugador y los vecinos, con la silueta lejana siempre presente en versión simplificada.
- Mallas fusionadas por bloque y material para la ciudad; nada de miles de piezas sueltas decorativas.
- Sin colisión, sin sombra y sin consultas físicas en todo lo exterior decorativo.
- Texturas compartidas en atlas por familia de estación y por tipo de edificio; la variación de color va en el material, no en texturas nuevas por estación.
- Presupuesto por bloque con límites de triángulos, instancias y texturas, verificado en automático al generar y en prueba real en celular en los tramos más densos: Pantitlán, el centro y la Línea B elevada.

## 9. Prueba de concepto antes de las 12 líneas

Antes de generar la red completa se construye una rebanada vertical que prueba todo el sistema:

1. **Pantitlán – Agrícola Oriental – Canal de San Juan** en Línea A: superficie, catenaria, ciudad exterior, lluvia e inundación, y la correspondencia de Pantitlán con un andén de otra línea. Es el tramo de la captura que originó la idea.
2. **Una estación profunda de Línea 7** y **una elevada de Línea 4**: prueban las familias constructivas opuestas.
3. **Un tramo de Línea B en Ecatepec:** prueba la ciudad exterior densa de periferia con datos de edificios incompletos.
4. **Comparación de fuentes de ciudad en el mismo corredor:** OpenStreetMap, Microsoft e INEGI se generan sobre el mismo tramo y se elige por conteo de edificios, huellas fusionadas, alturas y parecido visual contra foto de referencia. La fuente ganadora puede variar por zona; la tabla registra cuál se usó en cada tramo.

Si la rebanada se ve fiel, corre en celular y el tiempo entre estaciones se siente bien, el mismo sistema genera las 12 líneas cambiando datos, no rehaciendo el trabajo. Si algo falla, falla en tres tramos y no en 195 estaciones.

## 10. Orden de ejecución

1. Base de datos de red y estaciones, con reporte de validación contra la fuente oficial.
2. ADN de estaciones de la rebanada de prueba y referencias fotográficas.
3. Generadores: traza y riel, túnel/superficie/elevado, módulos de estación, ciudad por capas.
4. Rebanada de prueba jugable con tren automático, tren conducido y misión de ruta corta.
5. Ajuste de escala, paleta y rendimiento con comparaciones visuales.
6. Generación de las 12 líneas por datos, familia por familia.
7. Estaciones insignia y lugares emblemáticos a mano.
8. Eventos, misiones, economía y pulido de lanzamiento.
