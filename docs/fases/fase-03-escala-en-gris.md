# Fase 03 — Escala en gris (P1, P2)

**Rama:** `fase/03-escala-gris` · **Depende de:** 02 · **Bloque:** base

## 1. Objetivo

Decidir la escala jugando, con lo mínimo construido:

- factor F;
- tiempo entre estaciones;
- hipótesis de ciudad A o B;
- largo de tren.

Responde la pregunta P1 (escala) y da una primera respuesta a la P2 (¿se siente como el tramo
real?).

## 1.1 Experiencia de juego

El jugador aparece en un vestíbulo gris de Pantitlán A.

1. Baja al andén y espera el tren automático: un tren de 9 carros de caja gris con ventanas
   recortadas. Se sube y viaja de pie.
2. El tren sale del túnel a la superficie junto a una Calz. Zaragoza de cajas con coches de caja
   circulando en ambos sentidos, pasa por Agrícola Oriental y Canal de San Juan, bajo el puente
   del Periférico, y entra al portal hacia Tepalcates.
3. Pantalla negra: «El tren continúa fuera de la rebanada de prueba». Regresa por la otra vía.
4. Puede caminar el pasillo hacia el andén elevado de Línea 9 y ver la ciudad de cajas desde
   arriba.

Desde el menú de pruebas cambia entre las tres escalas y las dos hipótesis de ciudad, y compara.

## 2. Alcance

**Dentro:**

- Vía en gris (A, 9 y portales).
- Andenes en caja.
- Pasillo A–9 en caja.
- Tren automático simple: solo cinemática, sin puertas reales. El jugador se ancla al piso del
  coche con la solución mínima de H-14.
- Ciudad de cajas en ambas hipótesis.
- Tráfico en gris.
- Mediciones.

**Fuera:**

- Señalización.
- ADN.
- NPC.
- Misiones.
- Conducción.

## 3. Requisitos

**Vía**

1. **`GeneradorVia`** (contrato de Generador de la Fase 00) genera, desde `Traza` y `Perfil`, por
   bloques con nombre `Via_<idTramo>`:
   - doble vía con durmientes en patrón (textura o barras repetidas);
   - túnel (tubo), rampa y portal de túnel;
   - superficie con malla perimetral;
   - viaducto (tablero y columnas);
   - catenaria simplificada en la Línea A (postes cada `SeparacionPostesCatenariaMetros` e hilo);
   - portales de retorno al final de cada vía (H-16).
2. **Andenes en caja.** Andenes de 150 m en su nodo, según el tipo de andén de cada estación:
   - LA-02 y LA-03: isla;
   - LA-01: dos laterales;
   - L9-01: tres vías con dos islas (H-17).

   Escaleras en caja hasta el vestíbulo.
3. **Pasillo A–9 en caja.** Largo `longitud_recorrido_m / F` desde `Pasillos`, con su desnivel
   real resuelto en escaleras.

**Tren**

4. **`TrenSimple`** (servidor): cinemática 1D mínima con los parámetros de `Config` y paradas de
   `TiempoPuertasAbiertasSegundos` en cada estación.
   - El cliente dibuja el tren desde el estado replicado (anticipo de H-14).
   - Un jugador de pie se mueve con el coche (plataforma móvil del lado del cliente).
   - Es un prototipo desechable: la Fase 04 lo reemplaza.

**Ciudad y tráfico**

5. **Ciudad de cajas** a partir de huellas de OSM si ya están descargadas. Si no, manzanas
   sintéticas con densidad por zona:
   - **Hipótesis A** (H-13): lateral real y cadenamiento comprimido en la capa cercana; uniforme
     en las capas media y lejana.
   - **Hipótesis B:** uniforme en todas las capas.

   Alturas por número de niveles (3 m por nivel) y exageración en la capa media.
6. **Tráfico en gris.** Cajas de 4.5 × 1.8 × 1.5 m (escala de avatar) por las avenidas de
   `Vialidades`, con el modelo de vista-ciudad §4.1 en versión mínima: carriles, sentido,
   velocidad y separación. Lado del cliente.

**Mediciones y menú**

7. **Menú de pruebas:**
   - Cambiar escala.
   - Cambiar hipótesis de ciudad.
   - Iniciar recorrido medido.
   - Registrar medición.
8. **Mediciones por escala** en `evidencia/fase-03/mediciones.json` y una tabla en el informe:
   - tiempo de viaje por tramo, simulado y medido en servidor;
   - tiempo de transbordo caminando a velocidad de avatar, simulado por la ruta del pasillo
     (N3) y medido en Studio (N6);
   - instancias por bloque;
   - longitud de vía en studs;
   - distancia máxima al origen.
9. **Capturas por escala e hipótesis (N4):**
   - cabina al salir del túnel;
   - andén de Agrícola Oriental mirando a Zaragoza;
   - andén de Canal de San Juan con el puente del Periférico;
   - andén L9 mirando al oriente.

## 4. Contratos

- `GeneradorVia.generar(padre, {linea, escala})`.
- Estado replicado del tren simple: subconjunto del de la Fase 04 (`id`, `d`, `v`, `t`).

## 5. Datos y Config

Ajusta dentro de su rango, con nota:

- `VelocidadMaximaTramo*`
- `AceleracionTren`
- `FrenadoServicio`
- `TiempoPuertasAbiertasSegundos`
- `CantidadTraficoVisible`

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Viaje completo Pantitlán → portal → Pantitlán en las 3 escalas sin errores | N3, N6 | Registro más video de Studio |
| 2 | Tabla de mediciones completa por escala | N3, N6 | `mediciones.json` más tabla |
| 3 | Capturas N4 de 4 cámaras × 3 escalas × 2 hipótesis | N4 | 24 PNG |
| 4 | El jugador de pie no se resbala en el tren a velocidad máxima ni al frenar | N6 | Video |
| 5 | Tráfico circulando en ambos sentidos de Zaragoza sin cruzarse | N4, N6 | Captura y video |
| 6 | Cuadros por segundo con el emulador de un celular de gama baja en el bloque más denso, por escala | N6 | Tabla |
| 7 | Decisión del dueño registrada en `decisiones.md` y escalas descartadas retiradas de `Config` | — | Commit |

## 7. Verificación en Studio

1. Play solo. Por cada escala: subir al tren en Pantitlán e ir de pie hasta el portal y de
   regreso. Grabar video corto.
2. Por cada escala: caminar Pantitlán A → andén L9 midiendo el tiempo (botón «Registrar
   medición»).
3. Emulador de dispositivo: un teléfono Android de gama baja de la lista de Studio. Anotar
   cuadros por segundo en Pantitlán, Agrícola Oriental y Canal de San Juan.
4. Capturas reales de las cuatro cámaras en la escala que te guste más.
5. Subir todo a `evidencia/fase-03/` en la rama y generar la vuelta.

## 8. Guía de celular

1. Abre el lugar de pruebas publicado (o la copia de equipo) en tu celular.
2. En cada escala, viaja de Pantitlán a Canal de San Juan de pie mirando por la ventana.
3. Anota: ¿se siente corto, correcto o largo? ¿La ciudad parece maqueta? ¿Se traba?

## 9. Decisiones del dueño

Puerta de decisión al cerrar la fase.

| Decisión | Recomendación |
|---|---|
| F | 2 |
| Tiempo objetivo entre estaciones | 45–75 s |
| Hipótesis de ciudad | A |
| Largo de tren | 9 carros |

Si el viaje se siente lento, se ajusta la velocidad, no F (H-07).

## 10. Informe de cierre

Tabla de las tres escalas, capturas y recomendación.
