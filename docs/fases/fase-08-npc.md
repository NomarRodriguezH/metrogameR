# Fase 08 — NPC pasajeros

**Rama:** `fase/08-npc` · **Depende de:** 07 · **Bloque:** juego

## 1. Objetivo

Que andenes y trenes se sientan habitados según la hora, a un costo que aguante un celular de
gama baja.

## 1.1 Experiencia de juego

- En hora pico, el andén de Pantitlán está lleno de gente esperando detrás de la línea amarilla.
- Al abrir las puertas, primero bajan los que llegan y luego suben los que esperan, repartidos
  por puertas.
- Dentro, unos van sentados y otros de pie tomados de los tubos. En un frenazo se caen y se
  levantan.
- En valle, Canal de San Juan está casi vacía.
- Si el tren viene lleno, los NPC dejan de subir en la puerta y el HUD dice «Tren lleno. Espera
  el siguiente o aborda si encuentras espacio.».
- En hora pico el pasillo de transbordo se llena y caminarlo toma más tiempo.

## 2. Alcance

**Dentro:**

- NPC en andén, vestíbulo, pasillo y tren.
- Flujo de abordaje.
- Ocupación.
- Tren lleno.
- Transbordo saturado.
- Caída por frenazo, con el gancho listo para la Fase 09.

**Fuera:**

- NPC con misión: encuentro y ayuda. Quedan para después de la rebanada.

## 3. Requisitos

**Modelo y simulación**

1. **Modelo.**
   - NPC **sin Humanoid**: modelo de pocas piezas o un `MeshPart` con huesos, con
     `AnimationController` y un `Animator`.
   - 6 variaciones de ropa por material y color.
   - Animaciones compartidas: caminar, esperar, sentarse, ir de pie con tubo, caer y levantarse.
   - Antes de elegir, se busca la forma vigente más barata en el DevForum y se anota.
2. **Simulación lógica en el servidor** (`NPC.luau`, puro más servicio):
   - cada NPC es `{id, estacion, destino, estado, posicionLogica}`;
   - estados: `entrando → esperando → abordando → aBordo → bajando → saliendo`;
   - densidad por estación y franja desde `DensidadNPCPorEstacion`, con `TopeGlobalNPC`;
   - destinos dentro de la rebanada.
3. **Dibujo en el cliente.**
   - Cada cliente dibuja los NPC cercanos (radio `RadioRenderNPCStuds`) desde un estado compacto
     replicado: id, estado, nodo de espera o puerta, coche y asiento.
   - Las posiciones finas (caminar al punto de espera, repartirse) se interpolan en el cliente
     con semilla determinista por id, para que todos los clientes vean lo mismo sin replicar
     cada paso.
   - LOD: a más de 60 studs, animación a menor frecuencia; a más de 120, impostor (cartel) o
     nada.

**Abordaje y ocupación**

4. **Abordaje.**
   - Al abrirse las puertas: primero bajan los que llegan, por la puerta más cercana a su
     posición; luego suben.
   - `TiempoAbordajePorNPCSegundos` por puerta, en paralelo entre puertas.
   - El NPC no bloquea una puerta más de `TiempoMaxBloqueoPuertaSegundos`: si no cabe, se
     queda en el andén.
5. **Ocupación.**
   - `ocupacion = NPC a bordo + jugadores a bordo`.
   - Con `ocupacion >= CapacidadTrenNPC`, el abordaje de NPC se detiene y los jugadores en el
     andén reciben el aviso de tren lleno.
   - El jugador puede abordar si encuentra espacio físico: los NPC dibujados no tienen colisión
     con el jugador, pero ocupan las posiciones de pie, y el cliente impide atravesar una zona
     llena con un empuje suave.
6. **Transbordo saturado.** En el pasillo, en hora pico, la velocidad del jugador se reduce por
   densidad local (`FactorVelocidadPasilloSaturado`), comunicada con una multitud visible.
7. **Caída por frenazo.** Al recibir `EventoJuego{tipo="frenazo"}`, los NPC de pie en ese tren
   reproducen caer y levantarse.

**Pruebas**

8. **Pruebas N1:**
   - con 2 horas simuladas, la ocupación cuadra (nadie se duplica ni se pierde);
   - ningún NPC bloquea una puerta más del máximo;
   - el tren lleno detiene el abordaje;
   - densidades por franja dentro de rango.

## 4. Contratos

- Estado compacto de NPC por `UnreliableRemoteEvent` `EstadoNPC` a 4 Hz, solo con cambios de
  estado.
- La ocupación por tren es un atributo del tren lógico, que lee la Fase 07.

## 5. Datos y Config

Ajusta las variables de la sección 6.5. Nuevas:

| Variable | Propuesta |
|---|---|
| `RadioRenderNPCStuds` | 150 |
| `TiempoMaxBloqueoPuertaSegundos` | 4 |
| `FactorVelocidadPasilloSaturado` | 0.6 |

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.8 | N1 | Salida |
| 2 | Hora pico en Pantitlán con el tope de NPC: cuadros por segundo en emulador de gama baja ≥ objetivo de la Fase 18 | N6 | Tabla |
| 3 | Bajan primero y luego suben, repartidos por puertas | N6 | Video |
| 4 | Tren lleno: aviso y abordaje detenido | N6 | Video |
| 5 | Dos clientes ven a los mismos NPC en los mismos lugares | N6 | Capturas simultáneas |
| 6 | Bytes por segundo de NPC por jugador ≤ 1 KB/s | N1, N6 | Medición |

## 7. Verificación en Studio

1. Menú de pruebas → «Forzar hora pico». Grabar la llegada en Pantitlán.
2. Emulador de gama baja: cuadros por segundo en el andén lleno.
3. Dos clientes: capturas simultáneas del mismo andén.
4. Caminar el pasillo saturado y medir el tiempo.

## 8. Guía de celular

En hora pico: ¿se siente lleno el andén? ¿Baja la fluidez?

## 9. Decisiones del dueño

Ninguna, salvo el estilo de los NPC, que se revisa con capturas.

## 10. Informe de cierre

Costos medidos por NPC (cliente y red) y el tope recomendado.
