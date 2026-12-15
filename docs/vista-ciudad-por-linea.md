# Dónde se ve la ciudad, a qué altura va el tren y cómo se ve viva

Investigación del 2026-12-14 sobre la red real, para decidir dónde se construye ciudad exterior,
cómo se ve desde el andén y desde el tren, y cómo se mueve. Complementa la sección 9 de los
requerimientos y H-13 de `resolucion-huecos.md`.

**Imágenes de apoyo** (las regenera `tools/evidencia/` en cada entrega):

- `evidencia/mapa/red.png`: plano de las 12 líneas.
- `evidencia/mapa/vista-ciudad.png`: tramos con vista de ciudad.
- `evidencia/mapa/perfiles.png`: perfil vertical de las 12 líneas.

---

## 1. Cuánta red deja ver la ciudad

Kilómetros oficiales por tipo, de `datos/lineas.csv` (STC):

| Línea | Superficie | Elevado | Subterráneo | % con vista | Dónde se ve la ciudad |
|---|---:|---:|---:|---:|---|
| 1 | 0.9 | 0.0 | 16.8 | 5 % | Llegada a Observatorio, terminal de superficie |
| 2 | 9.5 | 0.0 | 12.6 | 43 % | San Antonio Abad → Tasqueña: 10 estaciones en el camellón de Calz. San Antonio Abad y Calz. de Tlalpan |
| 3 | 4.4 | 0.0 | 18.1 | 20 % | Norte: Indios Verdes, Deportivo 18 de Marzo y Potrero, sobre Insurgentes Norte; sur: llegada a Universidad (CU) |
| 4 | 1.3 | 9.4 | 0.0 | 100 % | Toda la línea: viaducto sobre Congreso de la Unión y Av. Ferrocarril Hidalgo; Candelaria y Martín Carrera a nivel de calle |
| 5 | 10.7 | 0.0 | 5.0 | 68 % | 9 de 13 estaciones en superficie: Politécnico → La Raza y Consulado → Oceanía, más Pantitlán; en túnel: Misterios, Valle Gómez, Terminal Aérea y Hangares |
| 6 | 1.1 | 0.0 | 11.9 | 9 % | Salida de El Rosario, terminal de superficie |
| 7 | 0.6 | 0.0 | 17.8 | 4 % | Salida de El Rosario; el resto es túnel profundo |
| 8 | 5.1 | 0.0 | 14.3 | 26 % | Coyuya, Iztacalco, Apatlaco y Aculco en superficie, más la terminal Constitución de 1917 |
| 9 | 0.0 | 4.9 | 9.5 | 34 % | Pantitlán → Velódromo elevada sobre Viaducto Río de la Piedad; baja a túnel antes de Mixiuhca |
| A | 15.2 | 0.0 | 2.0 | 88 % | Todo salvo Pantitlán: Calz. Ignacio Zaragoza hasta La Paz |
| B | 12.7 | 4.2 | 5.4 | 76 % | San Lázaro → Oceanía elevada; Deportivo Oceanía → Ciudad Azteca en superficie por Av. Central |
| 12 | 1.7 | 11.5 | 11.4 | 54 % | Culhuacán → Zapotitlán elevada sobre Av. Tláhuac; Tlaltenco y Tláhuac en superficie |
| **Red** | **63.3** | **30.1** | **124.7** | **43 %** | |

**Para el juego:** cerca de 93 km de vía tienen ciudad visible. La ciudad exterior no es un
adorno de una línea: es casi la mitad de la red. Eso confirma que la ciudad debe generarse por
datos (Fase 11) y que su costo por kilómetro es una métrica clave de la Fase 19 para planear la
red completa.

**Lo que corrige de la memoria inicial** («toda la A, parte de la 2, de la 9, de la B y de la 4»):

- La **4** no es "parte": es la única línea completamente visible.
- Faltaban la **12** (más de la mitad, elevada), la **5** (dos tercios), la **3** (norte y
  Universidad) y la **8** (Iztacalco).
- Las terminales de superficie Observatorio (L1) y El Rosario (L6 y L7) también tienen vista.

**Confirmaciones en la web:**

- Instituto del Petróleo de la Línea 5 se construyó a nivel de calle y su andén de Línea 6 es
  subterráneo ([Wikipedia](https://www.wikipedia.com/wiki/Metro_Instituto_del_Petr%C3%B3leo)).
- Indios Verdes y Potrero son estaciones a nivel de calle
  ([Indios Verdes](https://Www.Wikipedia.org/wiki/Metro_Indios_Verdes),
  [Potrero](https://wikipedia.com/wiki/Metro_Potrero)).
- La Línea 2 va a nivel de calle por Calz. San Antonio Abad y Calz. de Tlalpan hasta Tasqueña
  ([Wikipedia](https://Www.wikipedia.org/wiki/Mexico_City_Metro_Line_2)).
- Coyuya, Iztacalco, Apatlaco y Aculco de la Línea 8 son de superficie
  ([Wikipedia](https://Www.wikipedia.org/wiki/Mexico_City_Metro_Line_8)), y en junio de 2025 una
  tormenta inundó ese tramo ([N+](https://www.nmas.com.mx/ciudad-de-mexico/que-paso-linea-8-metro-cdmx-asi-esta-servicio-estaciones-cerradas-hoy-30-de-junio-2025/)):
  candidato para un evento de inundación propio de la Línea 8.
- El tramo elevado de la Línea 12 mide 11.53 km con 9 estaciones elevadas
  ([transparencia L12](https://transparencialinea12.cdmx.gob.mx/storage/app/media/291221l12rehabilitacionc9.pdf)).

**Novedad que cambia la vista:** la **Calzada Flotante** (parque elevado de 10 m de ancho) se
construyó en 2026 sobre las vías de la Línea 2 entre Tlaxcoaque y Chabacano
([Chilango](https://www.chilango.com/noticias/parque-elevado-de-calzada-tlalpan-asi-esta-quedando-fotos/),
[La Jornada](https://www.jornada.com.mx/2026/06/08/capital/033n1cap)). En ese tramo el tren pasa
bajo una cubierta: la vista lateral existe, pero el cielo queda tapado. La segunda etapa,
Chabacano → Tasqueña, no tiene fecha. La Fase 01 registra el tramo como «superficie cubierta».

**Por confirmar en la Fase 01** (la búsqueda no lo resolvió):

- Qué tramos «de superficie» van en **trinchera** entre muros, donde la vista se reduce. Los
  candidatos son los tramos de la 5 y la 8.
- El nivel real de cada estación y dónde empiezan y terminan las rampas. Se segmentará con las
  vías de OSM (`tunnel`, `bridge`, `layer`) y se validará contra los kilómetros oficiales.
- Si Pantitlán de la Línea 1 es subterránea, como dice la base, o de superficie.

---

## 2. Cómo se ve la ciudad desde el andén: estaciones abiertas, híbridas y cerradas

No basta con saber si la estación es de superficie. Muchas son **híbridas**: estás dentro de la
estación, bajo techo y entre muros bajos o ventanales, esperando el tren, pero ves el exterior.
Es el caso de la Línea 5 y de buena parte de las de superficie y elevadas.

**Clasificación por estación**, nuevo campo `vista_desde_anden` en la base (Fase 01):

| Clase | Qué ve el jugador en el andén | Ejemplos de partida | Qué construye el juego |
|---|---|---|---|
| `abierta` | Ciudad directa, sin muros a la altura de la vista | L9 Pantitlán (costados abiertos según ADN) | Capa cercana completa a la vista del andén |
| `hibrida` | Techo y muros bajos, ventanales o rejas; la ciudad se ve por encima o a través | L5 en superficie, L4 (paneles bajos y lucernarios), L2 sur, Línea A (bóveda abierta por los costados), L8 Iztacalco | Andén cerrado y jugable, con aberturas que enmarcan la ciudad; capa cercana visible por las aberturas |
| `cubierta` | Vista lateral con cielo tapado | L2 bajo la Calzada Flotante | Losa superior y vista lateral |
| `trinchera` | Muros altos de contención; solo cielo y edificios altos | Por confirmar (L5, L8) | Muros, cielo y la silueta de edificios altos |
| `cerrada` | Sin exterior | Subterráneas | Sin ciudad |

**Por línea:**

- **Valor por defecto:** sale de la familia constructiva.
- **Valor propio:** cada estación lo confirma en su ADN (`datos/adn/<id>.json`), con foto de
  referencia. Mientras no tenga foto, queda «por confirmar».

**Regla de juego:**

- En estaciones `hibrida`, la geometría de las aberturas (alto del muro bajo, ventanas, rejas)
  forma parte de la familia constructiva.
- La ciudad cercana se genera **solo en el cono que se ve por esas aberturas**. Así se ahorra
  rendimiento sin que se note.

---

## 3. Alturas: el perfil vertical de cada línea

**Problema.** El juego no puede tratar la vía como plana. Por ejemplo, la Línea 9 va elevada de
Pantitlán a Puebla, Ciudad Deportiva y Velódromo, y antes de Mixiuhca baja a túnel. El tren
tiene que subir y bajar con rampas reales, y la vista cambia con la altura: desde el viaducto se
ven las azoteas; a nivel de calle, el tráfico de frente.

**Modelo de alturas (Fase 01: datos; Fase 02: `Traza`):**

1. **Nivel del riel por estación** (`nivel_riel_m`), relativo a la calle. Valores provisionales
   por tipo de construcción hasta tener uno mejor (OSM `layer`, fichas técnicas, fotos):

   | Construcción | Nivel provisional |
   |---|---:|
   | Túnel profundo | −25 m (Auditorio: 28–30 m según su ADN) |
   | Subterráneo y túnel profundo | −18 m |
   | Cajón subterráneo | −6 m |
   | Superficie | 0 m |
   | Elevada o viaducto | +9 m |
   | Sobre-elevada (Periférico Oriente, L12) | +15 m |

2. **Perfil por tramo** (`datos/segmentos.csv`): puntos de cambio de nivel sobre el cadenamiento,
   desde OSM. Mientras no los haya, la rampa va centrada entre las dos estaciones, con pendiente
   máxima de **7 % en rodadura neumática** y **4 % en férrea** (provisionales; la Fase 01 los
   busca en fuentes técnicas). Los andenes van planos.
3. **La altura no se comprime.** F comprime la distancia horizontal, no la vertical (H-07: se
   comprime la distancia, no los objetos). Como la rampa no cabe igual en un tramo comprimido,
   la generación valida que cada rampa quepa con pendiente ≤ `PendienteMaximaJuego` (propuesto:
   el 1.5 × de la real). Si no cabe, nombra el tramo.
4. **Altura del terreno.** El relieve real (Copernicus DEM) se usa para los cerros lejanos y para
   el nivel general de cada zona. La vía y su ciudad cercana van sobre un plano local por zona,
   para no meter pendientes de terreno que el tren no tiene.
5. El tren aplica la pendiente a su rumbo (cabeceo) y el cliente dibuja los coches siguiendo la
   curva vertical.

**Para la rebanada:**

- Pantitlán A: cajón subterráneo, −6 m.
- Rampa de salida a superficie antes de Agrícola Oriental, en `FraccionPortalTunelLA0102` hasta
  que la Fase 01 la ubique.
- Pantitlán L9: viaducto, +9 m.
- El pasillo de transbordo sube unos 15 m entre ambos andenes, con escaleras y escaleras
  eléctricas.

---

## 4. La ciudad tiene que verse viva

El exterior no es una maqueta quieta. En los tramos con vista, el jugador debe ver la ciudad
moverse.

### 4.1 Tráfico en las avenidas

**Vehículos.** Cascarones *low poly*, sin interior, sin física y sin colisión. Un juego de mallas
compartidas:

| Tipo | Triángulos | Variación |
|---|---:|---|
| Auto compacto | ≤ 150 | Color de carrocería por material |
| Sedán | ≤ 150 | Color de carrocería por material |
| Taxi | ≤ 150 | Rosa y blanco genéricos, sin logotipos |
| Microbús | ≤ 250 | Verde y blanco genéricos |
| Autobús | ≤ 300 | |
| Camión de carga | ≤ 250 | |
| Motocicleta | ≤ 80 | |

**Rutas.** Salen de la geometría real de las avenidas de OSM (`highway` primario, secundario y
troncal) dentro del corredor visible, una spline por carril y sentido. En la rebanada:
Calz. Ignacio Zaragoza en ambos sentidos, el Anillo Periférico en Canal de San Juan (incluido el
puente) y las calles que cruzan a la vista.

**Movimiento.**

- Lo calcula el **cliente**: es decorado, no estado del juego. No pasa por el servidor ni por la
  red.
- Velocidad por tipo de vía.
- Separación entre vehículos con un modelo simple de seguimiento.
- Paradas en cruces con semáforo por ciclos de tiempo, sin semáforos visibles al principio.
- Densidad por franja horaria: más en hora pico, con embotellamiento en Zaragoza; menos de
  noche.

**Rendimiento.**

- Hay una reserva fija de vehículos por cliente (`CantidadTraficoVisible`); solo hay coches a
  menos de `RadioTraficoStuds` del jugador.
- Los vehículos se reciclan al salir del radio y se dibujan como piezas ancladas movidas por
  CFrame en lote.
- Las luces delanteras y traseras son materiales emisivos de noche, sin luces reales.

**Lluvia.** Con lluvia el tráfico va más lento y los coches usan material mojado. Es barato y le
da vida al evento.

### 4.2 Personas en la calle

Igual que los coches, las personas del exterior son **decorado calculado solo por el cliente**:
no pasan por el servidor ni por la red, y no interactúan con el juego.

**No son los pasajeros NPC.** Los pasajeros NPC de andenes y trenes (Fase 08) los lleva el
servidor, porque cuentan para la ocupación y el abordaje. Las personas de la calle nunca entran
al sistema: las salidas están cerradas en la V1.

**Dónde aparecen:** en la capa cercana, a la vista del tren o del andén.

- Banquetas de las avenidas.
- Cruces peatonales, que esperan el semáforo y cruzan con el mismo ciclo que los coches.
- Paraderos y el CETRAM: filas esperando el microbús.
- Afuera de las salidas cerradas de cada estación.
- Puestos y mercados: Mercado de Jamaica, puestos de comida en Zaragoza.
- Puentes peatonales: el puente amarillo de Agrícola Oriental.

**Modelo:**

- Personas *low poly* de 150 a 300 triángulos, sin Humanoid, con 6 a 10 variaciones de ropa por
  color de material.
- Animaciones compartidas: caminar, esperar, sentarse y cargar bolsa.
- A más de `DistanciaImpostorPersonasStuds`, se dibujan como impostor plano o se omiten.

**Movimiento:**

- Rutas sobre la red peatonal de OSM (`footway`, `crossing`) o sobre la banqueta generada.
- Velocidad variable y esperas en puntos de interés.
- Densidad por franja horaria y por zona: mucha gente en Pantitlán y el mercado, poca de noche.
- Con lluvia caminan más rápido y algunos llevan paraguas (variación de malla).

**Rendimiento:**

- Reserva fija por cliente (`CantidadPersonasVisibles`) que se recicla al salir del radio.
- Actualización por lotes, a menor frecuencia cuando están lejos.
- La Fase 18 mide su costo junto con el tráfico.

### 4.2b Otros detalles vivos (baratos)

- Ropa tendida y tinacos en azoteas; anuncios genéricos sin marcas; árboles del camellón que se
  mueven con el viento.
- Luz del día por franja horaria y ventanas que se encienden de noche en la capa media
  (emisivos por bloque).
- Cielo y lluvia del evento visibles en toda la vista exterior.
- Cabinas del Cablebús en movimiento en Santa Marta; aviones en aproximación cerca de Oceanía
  (§5).

### 4.3 Dónde entra en el plan

| Fase | Qué aporta |
|---|---|
| 01 | Avenidas del corredor desde OSM (carriles, sentidos, cruces) |
| 03 | Tráfico en gris (cajas en movimiento) para juzgar la escala con la ciudad en movimiento |
| 11 | Mallas *low poly* de vehículos y personas en Blender sin interfaz; splines de carril y rutas peatonales |
| 12 | Tráfico y personas en Línea A y Pantitlán L9, con densidad por franja |
| 13 y 15 | Tráfico en Congreso de la Unión (Jamaica) y en Av. Central (Ecatepec) |
| 18 | Costo medido del tráfico en celular de gama baja; `CantidadTraficoVisible` ajustado |

---

## 5. Lugares reconocibles desde los tramos con vista

Lo que hace que el jugador diga «¡ahí está!». Cada referencia se modela individualmente en
*low poly*, con su silueta, en la capa que le toca por distancia.

**Confianza:**

- **C:** una fuente confirma que está junto al tramo o que se ve desde él.
- **P:** probable. Se verifica en la Fase 01 con las coordenadas de OSM y una prueba de línea de
  visión desde la vía (DEM más alturas de edificios); se descarta si no se ve.

| Línea y tramo | Referencia | Conf. | Nota para el juego |
|---|---|---|---|
| **9** Pantitlán → Velódromo (elevada) | Palacio de los Deportes: domo geodésico de cobre | C | La postal de la línea; silueta del domo con material cobre envejecido. La estación Velódromo da servicio al Palacio ([CDMX](https://mexicocity.cdmx.gob.mx/venues/metro-velodromo/?lang=fr)) |
| 9 | Ciudad Deportiva Magdalena Mixhuca: mucha arboleda y campos | C | Masa de árboles que se ve desde el viaducto; árboles instanciados por bloque |
| 9 | Velódromo Olímpico Agustín Melgar | C | Junto a la estación que lleva su nombre |
| 9 | Autódromo Hermanos Rodríguez y Estadio GNP Seguros | P | Capa media, hacia el sur |
| 9 | Viaducto Río de la Piedad bajo el viaducto del metro | P | Tráfico denso abajo; buen lugar para el tráfico low poly |
| **A** Pantitlán → La Paz | Calz. Ignacio Zaragoza en ambos lados | C | Avenida principal del tráfico de la rebanada |
| A | Puente del Anillo Periférico en Canal de San Juan | C | Referencia obligatoria en la rebanada (ficha ADN) |
| A | CETRAM Pantitlán y paraderos | C | Microbuses y autobuses low poly estacionados y saliendo |
| A | Deportivo Leandro Valle, junto a Agrícola Oriental | C | Ficha ADN |
| A | Peñón del Marqués (Peñón Viejo): el tren pasa junto al cerro | C | Relieve cercano con DEM ([CDMX](https://mexicocity.cdmx.gob.mx/venues/metro-penon-viejo/?lang=en)) |
| A | Cablebús Línea 2 en Santa Marta | C | Cabinas moviéndose: detalle vivo barato ([CDMX](https://mexicocity.cdmx.gob.mx/venues/metro-zaragoza/?lang=en)) |
| A | Sierra de Santa Catarina al sur | P | Silueta lejana |
| **B** San Lázaro → Oceanía (elevada) | TAPO, la terminal de autobuses de oriente | C | Conexión en San Lázaro ([Wikipedia](https://wikipedia.com/wiki/Mexico_City_Metro_Line_B)) |
| B | Palacio Legislativo de San Lázaro | P | Volumen grande y reconocible |
| B, superficie | Bosque de Aragón | C | Masa de árboles y lago |
| B, Ecatepec | Av. Central Carlos Hank González y Center Plaza junto a Olímpica | C | Ficha ADN, corredor de la Fase 15 |
| **12** Culhuacán → Zapotitlán (elevada) | Cerro de la Estrella, visible hacia el norte desde Tezonco | C | [CDMX, Lomas Estrella](https://mexicocity.cdmx.gob.mx/venues/metro-lomas-estrella/?lang=es) y [Tezonco](https://mexicocity.cdmx.gob.mx/venues/metro-tezonco/) |
| 12 | Sierra de Santa Catarina | C | Misma fuente: vistas panorámicas en días despejados |
| 12 | Av. Tláhuac bajo el viaducto | C | Tráfico denso; usuarios lo mencionan |
| **4** (elevada) | Mercado de Jamaica | C | Ficha ADN; capa cercana de la Fase 13 |
| 4 | Palacio Legislativo de San Lázaro junto a Candelaria | P | La estación aparece como «Candelaria/Palacio Legislativo» en Wikipedia |
| 4 | Basílica de Guadalupe y Cerro del Tepeyac hacia Martín Carrera | P | Silueta al norte |
| **5** (superficie) | Central de Autobuses del Norte | P | Volumen y autobuses |
| 5 | Instituto Mexicano del Petróleo e IPN Zacatenco | P | Junto a Instituto del Petróleo y Politécnico |
| 5 y B cerca de Oceanía | Aviones aproximándose al aeropuerto | P | Detalle vivo de alto impacto: aviones low poly en la senda de aproximación real |
| **2** sur (superficie) | Calz. de Tlalpan y la Calzada Flotante (2026) | C | Cubierta sobre la vía entre Tlaxcoaque y Chabacano |
| 2 | Terminal Central de Autobuses del Sur en Tasqueña | P | |
| **3** norte | Monumento a los Indios Verdes | P | Por verificar si se ve desde el andén |
| 3 | Sierra de Guadalupe y Cerro del Tepeyac al norte | P | Silueta lejana |
| 3 sur | Ciudad Universitaria en Universidad | P | |
| Lejanas, en días despejados (A, 12, B) | Popocatépetl e Iztaccíhuatl | P | Silueta lejana opcional según el clima de juego |

**Datos (Fase 01).** `datos/referencias_visuales.csv`:

| Campo | Contenido |
|---|---|
| `id`, `nombre` | Identificador y nombre |
| `lineas_tramos` | Tramos desde donde se ve |
| `lat`, `lon`, `x_m`, `y_m` | Posición |
| `altura_m` | Altura del objeto |
| `capa` | Cercana, media o lejana |
| `confianza` | C o P |
| `fuente` | Procedencia |
| `visible_desde` | Tramos donde la prueba de línea de visión salió positiva |

El plano de vista de ciudad las dibuja como íconos.

**Eventos que sugiere la investigación:**

- La Línea 9 y la Línea B tuvieron hundimientos diferenciales de hasta 80 cm en su tramo
  elevado, con renivelación en 2023–2024
  ([El Universal](https://www.eluniversal.com.mx/metropoli/estamos-cerca-de-la-reapertura-metro-realiza-pruebas-en-l9-cerrado-por-obras-de-renivelacion/),
  [Excélsior](https://www.excelsior.com.mx/comunidad/concluye-renivelacion-metro-cdmx-linea-b-en-breve-abrira-linea-9-y-1/1671841)).
  Candidato a evento de línea: «marcha lenta por hundimiento».
- La Línea 8 se inundó entre La Viga e Iztacalco en junio de 2025: candidato a evento de lluvia
  propio de esa línea.

---

## 6. El horizonte lejano: ver toda la ciudad sin copiarla

**El caso.** Desde varias estaciones elevadas, sobre todo de la Línea 4 (Fray Servando, Morelos,
Canal del Norte, Consulado, Bondojito y Talismán) y del viaducto de la B y la 12, se ve
prácticamente toda la ciudad: el Centro con la Torre Latinoamericana y, a lo lejos, el corredor
Reforma con los edificios más altos. Construir eso en *low poly* parece exigir una copia de la
ciudad. **No hace falta**: lo que el ojo reconoce a varios kilómetros es la **silueta**, y la
silueta de la CDMX la forman unos cuantos cientos de edificios altos, el relieve y la bruma.

### 6.1 Bandas por distancia

Las distancias son reales; en el juego se comprimen con F.

| Banda | Distancia a la vía | Qué se construye | Costo |
|---|---|---|---|
| 0 · Cercana | 0–300 m | Capa cercana detallada (Fase 11 §3.3), solo en el corredor con vista | Alto, pero acotado al corredor |
| 1 · Media | 300 m – 1.5 km | Manzanas fusionadas por bloque y material, altura por zona; solo dentro de los conos de vista de los tramos visibles | Medio |
| 2 · **Horizonte urbano** | 1.5–12 km | **Solo los edificios altos** (≥ `AlturaMinimaHorizonteMetros`, propuesto 35 m), los íconos con silueta propia y una **alfombra urbana** de relieve y color | Muy bajo, y **compartido por toda la red** |
| 3 · Lejana | > 12 km | Sierras y volcanes desde el DEM como anillo de mallas, más un **cielo propio** renderizado desde nuestra escena | Casi nulo |

### 6.2 Cómo se hace la banda 2, el horizonte urbano

1. **Edificios altos.** Se toman de OSM (`height` y `building:levels`) y se completan con una
   lista curada `datos/rascacielos.csv` (nombre, coordenadas, altura y fuente), con los íconos
   del horizonte:
   - Torre Latinoamericana;
   - Torre Reforma;
   - Torre BBVA;
   - Torre Mayor;
   - Mitikah;
   - Torre Insignia;
   - torres de Santa Fe;
   - World Trade Center.

   Las alturas se verifican con fuente en la Fase 01.
2. **Forma.**
   - Los íconos llevan silueta propia: de 40 a 150 triángulos, con la forma reconocible de la
     corona.
   - El resto son prismas extruidos de su huella simplificada: de 12 a 30 triángulos.
   - De noche, un atlas de ventanas emisivas da el «mar de luces» sin luces reales.
3. **Alfombra urbana.**
   - Una malla de terreno muy simple que sigue el DEM, con una textura generada desde la
     densidad de edificios: patrón de azoteas y colores por zona.
   - Así el suelo entre torres no queda vacío.
   - Con la bruma, se lee como ciudad continua.
4. **Bruma.** La atmósfera de Roblox (`Atmosphere`: densidad y bruma) desvanece la distancia. En
   la CDMX la bruma es realista, así que se ajusta por franja y por evento: tras la lluvia, aire
   limpio y volcanes visibles.
5. **Regla geométrica clave.** En las bandas 2 y 3 se comprime **también la altura** con el mismo
   F. Desde un punto de vista comprimido, un objeto lejano comprimido en distancia y en altura se
   ve **con el mismo ángulo que en la vida real**. Es decir: el horizonte desde Consulado se ve
   con las proporciones reales. Las bandas 0 y 1, cercanas al tren, siguen la hipótesis A o B
   (H-13), porque ahí el tamaño de avatar importa.
6. **Una sola vez para toda la red.** El horizonte se genera una vez para toda la ciudad, en
   mosaicos de 2 km por 2 km. Cada mosaico es una o dos mallas de hasta 20 000 triángulos. No
   depende de la línea.

**Estimación de costo, a confirmar en la Fase 11.** Si la zona metropolitana tiene del orden de
2 000 a 3 000 edificios de 35 m o más, el horizonte completo queda en el orden de 50 000 a
100 000 triángulos, contra los millones de una copia de la ciudad. Es la diferencia entre
inviable y barato.

### 6.3 Cómo se dibuja lejos en Roblox

- **El problema.** Con `StreamingEnabled`, lo que está fuera del radio de streaming no se carga.
- **SLIM.** Roblox tiene un sistema para mostrar modelos lejanos fuera de ese radio: `SLIM`, que
  se activa con la propiedad `Model.LevelOfDetail`. Muestra una versión ligera y conserva la
  silueta con más fidelidad que el antiguo `StreamingMesh`. Funciona con modelos estáticos, sin
  cambios en tiempo de ejecución ni animación
  ([documentación de SLIM](https://create.roblox.com/docs/workspace/streaming/slim),
  [anuncio](https://devforum.roblox.com/t/client-beta-introducing-scalable-lightweight-interactive-models-slim/4034709)).
  El horizonte es estático: encaja. **Estado a verificar:** se anunció como beta de cliente.
  - **Alternativa 1:** el `StreamingMesh` antiguo, que es grueso y sin texturas
    ([enum](https://create.roblox.com/docs/reference/engine/enums/ModelLevelOfDetail)).
  - **Alternativa 2:** como el horizonte completo es pequeño, marcarlo `ModelStreamingMode =
    Persistent` para que siempre esté cargado. Se mide cuál conviene en la Fase 18.
- **Celulares de gama baja.** Roblox reduce la calidad y la distancia de dibujo en esos
  dispositivos. Como respaldo, el **cielo** (`Sky`, seis caras) lleva pintado el horizonte,
  renderizado en Blender desde **nuestra propia escena**, no desde fotos. Así no hay problema de
  derechos y la luz coincide.
  - Hay una variante por franja: día, atardecer y noche.
  - El límite de resolución por cara es incierto (la documentación de texturas cita hasta 4096 y
    hay reportes de 1024; [especificaciones](https://create.roblox.com/docs/art/modeling/texture-specifications)).
    Se prueba en la Fase 12.
  - Si el dispositivo no dibuja la banda 2, el jugador igual ve el horizonte en el cielo. A esa
    distancia el paralaje es mínimo y casi no se nota que es plano.

### 6.5 Relieve: cerros y sierras (agregado el 2026-12-15, pedido del dueño)

El relieve es parte de la silueta que reconoce el jugador y no siempre está lejos. Distancias
medidas con OSM (cimas `natural=peak`) y el plano local de la base:

| Relieve | Altura | Se ve desde | Distancia | Banda |
|---|---:|---|---:|---|
| Cerro del Marqués (Peñón Viejo) | 2 400 m | Línea A: Guelatao, Peñón Viejo; desde Canal de San Juan al oriente | 1.0 km de Guelatao; 6.5 km de Canal de San Juan | 1 en Guelatao, 2 en la rebanada |
| Peñón de los Baños | 2 350 m | Líneas 5 y B (Oceanía); Pantitlán | 0.6 km de Oceanía; 3.0 km de Pantitlán | 1 y 2 |
| Cerro de la Estrella | 2 460 m | Líneas 8 y 12; desde Agrícola Oriental y Canal de San Juan al sur | 1.4 km de Cerro de la Estrella (L8); 7.0 km de Canal de San Juan | 1 y 2 |
| Cerro del Tepeyac | 2 275 m | Líneas 4 y 6 (Martín Carrera, La Villa) | 1.0 km de Martín Carrera | 1 |
| Sierra de Santa Catarina | ~2 700 m | Línea A al oriente (Tepalcates–La Paz) | a confirmar con el DEM | 2 |
| Sierra de Guadalupe | ~3 000 m | Norte de la red (Líneas 4, 6, B) | a confirmar | 2 y 3 |
| Ajusco | ~3 900 m | Sur: Universidad (L3) y estaciones altas del sur | ~15 km de Universidad (cima aproximada) | 3 |
| Popocatépetl e Iztaccíhuatl | > 5 000 m | Días claros, desde el oriente | > 60 km | 3 (y cielo) |

**Cómo se construye.**

1. **Fuente: DEM.** Los «Terrain Tiles» públicos de AWS (elevación derivada de SRTM y otras
   fuentes abiertas, con atribución) responden desde la red de la nube; la tesela de la CDMX va
   de 2 223 m en el valle a 2 932 m en los cerros cercanos. Se descargan con el pipeline de la
   Fase 11, nunca a mano. No se usa Google Earth.
2. **Una sola malla de relieve para toda la red,** igual que el horizonte: mosaicos de terreno
   con la altura **sobre el fondo del valle** (cota de referencia de la base), así el suelo de la
   ciudad sigue plano y los cerros se levantan de él.
3. **Compresión.** En las bandas 2 y 3 se comprimen distancia y altura con el mismo F (mismo
   ángulo que en la realidad, §6.2.5). En la banda 1 (el Marqués junto a Guelatao, el Tepeyac
   junto a Martín Carrera) el cerro está casi encima de la vía: se comprime su posición como la
   ciudad (hipótesis A) y su altura con F, y se revisa con capturas que no tape la vía ni quede
   como un montículo. Es decisión visual del dueño en la Fase 12.
4. **Las faldas urbanizadas** (el Marqués, la Estrella y el Tepeyac tienen casas hasta media
   ladera) se cubren con la alfombra urbana de §6.2.3 sobre el relieve, no con edificios sueltos.
5. **Referencias visuales.** Los cerros entran a `datos/referencias_visuales.csv` con su cima y
   el tramo desde donde se ven (el Peñón ya está desde la Fase 01).

### 6.4 Dónde entra en el plan

| Fase | Qué aporta |
|---|---|
| 01 | `rascacielos.csv` verificado y DEM de la zona metropolitana |
| 11 | Generación del horizonte global por mosaicos, alfombra urbana y renders de cielo por franja |
| 12 | Integración con SLIM o alternativa, bruma por franja y cielo de respaldo; capturas desde L9 y desde Canal de San Juan |
| 13 | **Prueba fuerte en Jamaica (L4 elevada):** captura hacia el Centro y Reforma comparada con una foto de referencia con licencia |
| 18 | Medición del horizonte en gama baja: con SLIM, con Persistent y solo cielo |
