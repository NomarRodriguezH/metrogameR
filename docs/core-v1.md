# Metro CDMX: Hora Pico — Core V1

## 1. Concepto en una frase

Simulador jugable de la red completa del Metro de la Ciudad de México: las 12 líneas reales, con sus estaciones, correspondencias, distancias y entorno exterior reconocible, donde el jugador es pasajero con misiones o conductor con turnos, y la ciudad se ve desde el tren y las estaciones elevadas y de superficie, aunque en la V1 solo se juega dentro del sistema del Metro.

## 2. La regla de fidelidad

La red es una copia fiel de la real en todo lo que define al Metro:

- Las 12 líneas: 1, 2, 3, 4, 5, 6, 7, 8, 9, A, B y 12, cada una con su color, terminales y sentido reales.
- Las 195 estaciones con su nombre, orden, iconografía de referencia y correspondencias reales.
- La traza real de cada línea sobre el mapa de la ciudad: la línea pasa por donde pasa en la ciudad, gira donde gira y cruza a las demás líneas donde las cruza en la realidad.
- Las distancias entre estaciones y la longitud total de cada línea guardan la proporción real entre sí: un tramo largo en la ciudad es largo en el juego, un tramo corto es corto, y la Línea 2 completa es más larga que la Línea 4 completa en la misma relación que en la realidad.
- Cada estación es del tipo que es en la realidad: subterránea, elevada o de superficie, con andén central o lateral según corresponda.
- Los trenes son del tipo de cada línea: rodadura neumática en las líneas 1 a 9 y B, rodadura férrea con catenaria y pantógrafo en las líneas A y 12, con la librea y los colores propios de cada línea.
- El exterior visible es la ciudad real en silueta y referencias: las avenidas que sigue cada línea, los cruces, los cerros, el bosque de Chapultepec, el aeropuerto, los mercados, las zonas de edificios altos y bajas, y los puntos de referencia de cada zona se reconocen desde el tren y desde los andenes elevados y de superficie.

La escala absoluta de la ciudad se comprime de forma uniforme para que el juego sea jugable en sesiones normales y funcione en celular. La compresión es una sola para toda la red, de modo que todas las proporciones reales se conservan: distancias entre estaciones, longitud de cada línea, posición relativa de cada estación y forma de la traza.

## 3. La red V1

| Línea | Color | Terminales | Estaciones | Carácter en el juego |
|---|---|---|---|---|
| 1 | Rosa | Observatorio – Pantitlán | 20 | La clásica, Chapultepec y el centro |
| 2 | Azul | Cuatro Caminos – Tasqueña | 24 | La más larga en estaciones, Zócalo y Bellas Artes |
| 3 | Verde olivo | Indios Verdes – Universidad | 21 | Norte a sur, la Villa y Ciudad Universitaria |
| 4 | Cian | Martín Carrera – Santa Anita | 10 | Corta y elevada, Jamaica y el mercado |
| 5 | Amarilla | Politécnico – Pantitlán | 13 | Superficie, Oceanía y el aeropuerto |
| 6 | Roja | El Rosario – Martín Carrera | 11 | El norte, Lindavista y la Basílica |
| 7 | Naranja | El Rosario – Barranca del Muerto | 14 | La profunda, Polanco y Auditorio |
| 8 | Verde | Garibaldi/Lagunilla – Constitución de 1917 | 19 | Mariachis, centro e Iztapalapa |
| 9 | Café | Tacubaya – Pantitlán | 12 | El eje oriente-poniente, Velódromo, Jamaica y Tacubaya |
| A | Morada | Pantitlán – La Paz | 10 | Superficie, Zaragoza, lluvia e inundación |
| B | Verde y gris | Ciudad Azteca – Buenavista | 21 | Ecatepec, Nezahualcóyotl y San Lázaro |
| 12 | Dorada | Mixcoac – Tláhuac | 20 | Mixta: subterránea al poniente y elevada al oriente, Periférico Oriente y Tláhuac |

Pantitlán es el gran nodo de la red con cuatro líneas, como en la realidad. Los transbordos reales son parte del juego: bajar, caminar el pasillo de correspondencia y subir a la otra línea es una acción jugable, no un teletransporte.

## 4. Qué se juega y qué no en la V1

Se juega dentro del sistema del Metro:

- Andenes, vestíbulos, torniquetes, taquillas, pasillos de correspondencia, escaleras y el interior completo de los trenes.
- El exterior de la ciudad se ve y se reconoce, y forma parte de la experiencia en líneas elevadas y de superficie, pero las salidas a la calle están cerradas en la V1: el jugador permanece dentro del sistema.
- La ciudad exterior es escenario vivo en silueta: edificios, avenidas con tráfico de fondo, cerros y referencias de cada zona, construidos en baja poligonización para rendimiento en celular.

## 5. La red está viva sin depender de la población

- Trenes automáticos circulan en las 12 líneas en ambos sentidos con intervalos regulares, así el juego funciona igual con un jugador que con un servidor lleno.
- Pasajeros NPC suben, bajan y llenan los andenes con densidad según la estación y la hora del juego: terminales y correspondencias grandes se llenan en hora pico, estaciones de paso tranquilas se mantienen calmadas.
- El reloj del juego recorre el día de servicio: apertura, hora pico de la mañana, valle, hora pico de la tarde y cierre, con la luz exterior cambiando en líneas de superficie y elevadas.
- Cuando un jugador conductor toma un tren, ese tren pasa a su control; cuando abandona o se desconecta, el tren vuelve a operación automática sin interrumpir el servicio.

## 6. Rol Pasajero

El pasajero es el rol de entrada: cualquier jugador nuevo puede jugar de inmediato.

### Misiones de ruta
La misión central es llegar: el juego da un origen, un destino y una hora límite, y el jugador decide la ruta usando el mapa real de la red, con sus transbordos. La recompensa crece con la distancia, los transbordos bien hechos y llegar antes de la hora límite. Ejemplos de encargo con sabor de la ciudad:

- Llegar a clases a Universidad saliendo de Indios Verdes.
- Entregar un paquete de Pantitlán a Cuatro Caminos antes de que cierre la oficina.
- Ir de Ciudad Azteca a Tasqueña con un solo transbordo bien elegido.
- Llegar al Auditorio desde La Paz en plena hora pico.

### Misiones secundarias dentro del sistema
- Objeto perdido: encontrar en qué estación quedó y recogerlo.
- Encuentro: llegar a una estación y encontrar a un personaje que espera en el andén.
- Compra encargada: comprar algo a un vendedor del andén o del tren y entregarlo en otra estación.
- Ayuda: acompañar a un personaje mayor en un transbordo largo.
- Colección de estaciones: cada estación visitada se sella en el álbum del jugador; completar una línea entera y completar las 195 estaciones son metas de largo plazo con recompensa y título.

### Decisiones del pasajero
- Esperar el siguiente tren o meterse en el que viene lleno.
- Bajar y transbordar en la correspondencia corta o seguir hasta la correspondencia cómoda.
- Caminar el pasillo rápido en hora pico entre la multitud NPC.
- Aprovechar un retraso anunciado para cambiar de ruta.

## 7. Rol Conductor

> **Actualización 2026-12-15 (decisión del dueño):** la conducción es un **pilar del juego con
> doble propósito**, videojuego y simulador de capacitación. Cada modelo de tren y cada sistema de
> señalización se conducen distinto, con modo juego y modo capacitación. Lo que sigue se
> conserva como visión general; manda `conduccion-y-capacitacion.md`.

El conductor toma turnos por línea. Empieza en líneas cortas y desbloquea líneas más largas y complejas conforme sube de nivel, hasta conducir cualquier línea de la red.

### El turno, paso a paso
1. El jugador elige línea y sentido disponibles y toma el tren en la terminal o en relevo en una estación.
2. Sale de la terminal con el anuncio de destino correcto en el tren.
3. En cada estación: frena alineado con el andén, abre puertas del lado correcto, espera el abordaje, cierra con aviso y sale.
4. Entre estaciones: respeta la velocidad del tramo, responde a señales y a los eventos de la vía.
5. En la terminal: cierra el recorrido, cambia de sentido o entrega el tren y recibe su calificación del turno.

### Calificación del turno
- Precisión al parar alineado con el andén.
- Puertas abiertas del lado correcto y tiempo de abordaje suficiente.
- Frenado y arranque suaves: un frenazo tira a los pasajeros NPC y a los jugadores de pie dentro del tren.
- Puntualidad contra el horario del turno.
- Respuesta correcta a eventos: objeto en vías, falla de puertas, palanca de emergencia activada por un pasajero, lluvia en tramos de superficie.

### Progresión del conductor
- Nivel y rango por línea y general.
- Trenes y libreas desbloqueables por línea, bocinas y anuncios personalizables.
- Turnos especiales: hora pico, lluvia, último tren de la noche, servicio parcial por evento.

## 8. Eventos: la hora pico como sistema

Los eventos ocurren por línea y estación, se anuncian en pantallas y por altavoz, y afectan a pasajeros y conductores al mismo tiempo. Son el contenido que se comparte en video.

- Hora pico: andenes y trenes se llenan, el abordaje tarda más, las misiones de ruta valen más.
- Lluvia: en tramos de superficie y elevados baja la visibilidad y la adherencia; en la Línea A el agua sube en la zona de Zaragoza y el servicio se hace lento o parcial entre Pantitlán y Agrícola Oriental, como ocurre en la ciudad.
- Retraso en una línea: los trenes se espacian, los pasajeros deben decidir si esperan o cambian de ruta.
- Objeto en vías: el tren se detiene antes de la estación hasta que personal NPC lo retira; el conductor que frena a tiempo gana puntos.
- Falla de puertas: un tren queda detenido en andén unos momentos.
- Vendedor ambulante y músico NPC recorren el tren; comprarles completa misiones secundarias.
- Palanca de emergencia: un NPC la activa y el conductor debe atender la parada.
- Transbordo saturado: el pasillo de una correspondencia grande se llena y caminarlo toma más tiempo.

Cada línea tiene eventos propios de su carácter, además de los generales de la red.

## 9. Economía y progresión general

- Moneda del juego: pesos, ganados en misiones de pasajero y turnos de conductor.
- Gasto en pesos: libreas y pinturas de tren, bocinas, anuncios, uniformes de conductor, mochilas y accesorios de pasajero, tarjetas coleccionables de estaciones y líneas.
- Nivel general del jugador alimentado por ambos roles; títulos por hitos de la red: primera línea completa, las 195 estaciones, primer turno perfecto, ruta más larga completada.
- Monetización con Robux en cosméticos y comodidades: libreas especiales, bocinas, pases de turnos especiales y multiplicadores de pesos. Conducir, viajar y completar misiones es gratuito en las 12 líneas.

## 10. Estaciones: plantilla fiel más estaciones insignia

- Cada estación se construye desde su plantilla real de tipo: subterránea, elevada o de superficie, con el color de su línea, su nombre, su iconografía y su correspondencia cuando la tiene.
- Un conjunto de estaciones insignia lleva detalle hecho a mano por ser las más reconocidas: Pantitlán, Zócalo/Tenochtitlan, Bellas Artes, Hidalgo, Chapultepec, Auditorio, Universidad, Indios Verdes, Tasqueña, Cuatro Caminos, La Paz, Ciudad Azteca, Tláhuac, Mixcoac, El Rosario, Martín Carrera, Santa Anita, Garibaldi/Lagunilla, Constitución de 1917 y Buenavista.
- El resto de estaciones usa la plantilla de su tipo con la identidad de su línea y su zona, para que las 195 existan desde la V1 sin que cada una sea un proyecto aparte.
- El entorno exterior de cada estación elevada o de superficie muestra lo que se ve en la ciudad en ese punto: la avenida que sigue la línea, los cruces, el tipo de edificios y las referencias de la zona.

## 11. Construcción por datos

La red se construye desde una tabla de datos única que es la fuente de verdad:

- Cada estación: nombre, línea, orden en la línea, posición sobre el mapa de la ciudad, tipo de estación, correspondencias y referencias del entorno.
- Cada línea: color, terminales, tipo de tren, traza y tramos entre estaciones con su distancia real.
- El mapa, las misiones de ruta, los anuncios, los eventos por zona y el álbum de estaciones se generan desde esa tabla, de modo que corregir un dato corrige todo el juego.

Los trenes se mueven sobre la traza de su línea como riel fijo, con aceleración, frenado y paradas controladas por el sistema; el conductor controla velocidad, freno y puertas dentro de ese riel. Así el servicio nunca se rompe por física y el multijugador se mantiene estable en celular.

La ciudad exterior y las estaciones lejanas se cargan por zonas según la posición del jugador, con detalle completo cerca y silueta simplificada a lo lejos.

## 12. Alcance V1 y futuro

V1 incluye: las 12 líneas completas y reales, las 195 estaciones, correspondencias caminables, trenes automáticos y conducibles, rol pasajero con misiones de ruta y secundarias, rol conductor con turnos y calificación, eventos de hora pico y por línea, álbum de estaciones, economía en pesos y cosméticos.

Queda para versiones siguientes: salir a la calle en zonas alrededor de estaciones insignia, otros transportes de la ciudad como Metrobús, Cablebús y Tren Ligero, y eventos de temporada de la ciudad.

## 13. Por qué este juego retiene

- La red real es el contenido: nadie termina de conocer 195 estaciones en una sesión, y el álbum convierte ese conocimiento en meta.
- Cada sesión es distinta por la combinación de ruta, hora, eventos y línea, sin necesidad de partidas contra otros jugadores.
- Funciona con un jugador y mejora con más: conductores y pasajeros reales se cruzan en la misma red viva.
- La identidad es inmediata para quien usa el Metro: su línea, su estación y su transbordo están en el juego, y eso se comparte solo.
