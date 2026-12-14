# Fase 06 — Estaciones de Línea A y Línea 9 con ADN (P3)

**Rama:** `fase/06-estaciones` · **Depende de:** 03 (geometría) y 05 (pantallas) · **Bloque:** estaciones

## 1. Objetivo

Que las estaciones del tramo se reconozcan como las reales usando familia constructiva más ADN,
sin modelar cada una a mano. Responde la pregunta P3.

## 1.1 Experiencia de juego

1. El jugador entra al vestíbulo de Pantitlán A:
   - nave subterránea con luz cenital por el lucernario;
   - andenes porticados;
   - mapa de la rebanada en la pared.
2. Pasa torniquetes y sigue la franja café de Línea 9 por el pasillo. Sube escaleras y escaleras
   eléctricas unos 15 m.
3. Sale al andén elevado de Línea 9, abierto, con vista al CETRAM y las colonias del oriente.
4. En Agrícola Oriental baja del tren bajo la bóveda metálica, entre triadas de tubos rojos,
   muros de cerámica azul y el puente amarillo del mezzanine.
5. Por los costados abiertos ve la Calz. Zaragoza (estación **híbrida**, vista-ciudad §2).
6. Canal de San Juan es hermana de Agrícola Oriental, pero se distingue por su ícono de canoa y
   por el puente del Periférico al fondo.
7. Las salidas a la calle están cerradas con «Salida a la calle cerrada en esta prueba». Los
   accesos a Líneas 1 y 5 dicen «Acceso fuera de la rebanada de prueba».

## 2. Alcance

**Dentro:**

- Familias A superficie, A subterránea terminal y 9 elevada terminal.
- Las cuatro estaciones jugables.
- Pasillo A–9.
- Señalización.
- Mapa de la rebanada.
- Barreras.
- Lista de pendientes visuales.

**Fuera:**

- Ciudad exterior real (Fase 12): mientras tanto, la ciudad de cajas de la Fase 03.
- Audio (Fase 16).

## 3. Requisitos

**Familias y ADN**

1. **Arquitectura de familia.** `Servidor/Generacion/Familias/<Familia>.luau` con módulos
   reutilizables:
   - andén (borde, línea amarilla, guía táctil);
   - cubierta o bóveda;
   - columnas;
   - muros y aberturas;
   - mezzanine;
   - escaleras y escaleras eléctricas;
   - torniquetes;
   - taquilla;
   - bancas;
   - botes;
   - anuncios genéricos;
   - panel de arte;
   - luminarias;
   - acceso cerrado.

   Cada módulo recibe parámetros del ADN.
2. **Parámetros de ADN** desde `DatosRed.Estaciones[id].adn`: paleta (hex a `Color3`),
   materiales (mapeo a `Enum.Material` y `MaterialVariant`), tipo de cubierta, columnas, tipo de
   andén y `vista_desde_anden`.
   - Los ausentes y provisionales usan el valor de la familia con rótulo interno «PROVISIONAL»
     (H-03).
   - El rótulo es visible solo con la capa de depuración del menú de pruebas.
3. **Estaciones híbridas.** La familia define las aberturas: alto del muro bajo, costados
   abiertos de la bóveda y ventanales. Se exporta el **cono de vista** de cada andén para que la
   Fase 12 genere ciudad solo donde se ve.

**Estaciones**

4. **Pantitlán A:**
   - cajón subterráneo a −6 m;
   - dos andenes laterales y dos vías;
   - puente central y lucernario;
   - columnas porticadas;
   - escaleras piramidales;
   - torniquetes en el vestíbulo de correspondencia.
5. **Agrícola Oriental y Canal de San Juan:** prototipo intermedio de la Línea A según su ficha,
   con los rasgos distintivos (ícono, puentes amarillos y puente del Periférico como silueta
   provisional hasta la Fase 12).
6. **Pantitlán L9:**
   - viaducto a +9 m;
   - tres vías y dos andenes isla (H-17);
   - plafón perforado oscuro;
   - piso de mármol en damero;
   - señalización de correspondencia con franjas A, 5 y 1;
   - placas conmemorativas como paneles simplificados.

**Pasillo y señalización**

7. **Pasillo A–9:**
   - largo y desnivel de `Pasillos` comprimidos (H-07, H-24);
   - escaleras y escaleras eléctricas que funcionan (la escalera eléctrica mueve al jugador);
   - señalización intermedia;
   - accesos cerrados a Líneas 1 y 5.
8. **Señalización:**
   - letreros de nombre en ambos andenes, legibles desde el tren a 40 km/h;
   - dirección por terminal (H-17);
   - franja de color continua;
   - pictogramas propios simplificados desde la descripción del ADN (H-33).

   Tipografía: una fuente de Roblox legible y neutra, elegida y anotada. No se usa la tipografía
   del STC.
9. **Mapa de la rebanada en el vestíbulo.** Generado desde `DatosRed`: estaciones construidas
   resaltadas y resto de la red atenuado. Se reutiliza el generador del plano, exportado a
   textura (`EditableImage` o imagen subida; se busca qué es viable y se anota).

**Barreras y pendientes**

10. **Barreras invisibles** en las salidas y los bordes con aviso «Permanece dentro de la
    estación». Caer a la vía fuera de un evento regresa al andén.
11. **Pendientes visuales.** `evidencia/fase-06/pendientes-visuales.md`, generada desde el
    registro de provisionales, con estación, campo, valor usado y la foto que lo confirmaría.

**Presupuestos**

12. **Presupuestos** por estación (`PresupuestoInstanciasPorBloque` y triángulos), verificados al
    generar.

## 4. Contratos

- `Familia.generar(padre, estacion, adn, traza): {modelo, conosVista, puntosInteres}`.
- `puntosInteres` lleva spawn, entrega de objeto, pantallas y zonas de NPC. Lo usan las Fases 07
  y 08.

## 5. Datos y Config

Ajusta `LongitudAndenStuds`, `AnchoAndenStuds` y `AlturaCubiertaStuds` por familia.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Las 4 estaciones generadas desde ADN sin edición manual | N3 | `.rbxl` |
| 2 | Capturas N4 lado a lado con la foto de referencia de la ficha, por estación | N4 | PNG |
| 3 | Lista de pendientes visuales completa y consistente con H-03 | N1 | Prueba más archivo |
| 4 | Recorrido caminable vestíbulo → andén A → pasillo → andén 9, sin huecos ni atascos | N6 | Video |
| 5 | Letrero de nombre legible desde el tren entrando a la estación | N6 | Captura |
| 6 | Barreras funcionan y no se puede salir del sistema | N6 | Video |
| 7 | Presupuesto por estación dentro de límite o con excepción justificada | N3 | Reporte |

## 7. Verificación en Studio

1. Recorrido completo caminando con capturas en vestíbulo, andén A, pasillo (subida) y andén 9.
2. Desde el tren entrando a Agrícola Oriental: captura del letrero.
3. Intentar salir por cada acceso cerrado y saltar a la vía.
4. Capturas finales de las 4 estaciones con la luz de las 12:00 y de las 20:00.

## 8. Guía de celular

Recorre Pantitlán A → Línea 9 sin ver el mapa. ¿Encontraste el camino solo con la señalización?

## 9. Decisiones del dueño

- **Reconocimiento visual:** ¿se ve como Agrícola Oriental? ¿Como Pantitlán?
- **Vía de servicio de L9 (H-17).** Recomendación: la central.

## 10. Informe de cierre

Capturas comparativas y pendientes visuales.
