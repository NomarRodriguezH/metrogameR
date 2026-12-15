# Entrega 12 — Fase 08: NPC pasajeros

**Fecha:** 2026-12-15 · **Paquete:** `entrega-12.bundle` (todas las ramas; incluye 04 a 11) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/07-pasajero` | Igual que en las entregas 04 a 11 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-11.md` |
| `fase/08-npc` | **Fase 08 completa en la nube:** simulación de NPC en el servidor, réplica compacta, dibujo en el cliente con LOD, abordaje (bajan y luego suben, por puertas), tren lleno, pasillo saturado y caída por frenazo; además el relieve (H-47) agregado al plan | Subir, abrir un PR **hacia `fase/07-pasajero`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-12.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/08-npc`) y súbelas con mi deploy key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 11, hazlos primero.
> - Abre un PR de `fase/08-npc` hacia `fase/07-pasajero` con la sección «Informe de cierre» de
>   `entregas/ENTREGA-12.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 08 (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-08/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-12.bundle` con `git bundle create vuelta-12.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/08-npc`: `rojo serve` y Play.

1. **Hora pico (criterios 2 y 3).** Menú de pruebas → «Forzar hora pico». En Pantitlán, graba la
   llegada de un tren: primero bajan los que llegan y luego suben los que esperan, repartidos por
   las puertas. Dentro, unos sentados y otros de pie junto a los tubos.
2. **Celular (criterio 2).** Emulador de un Android de gama baja en el andén lleno de Pantitlán:
   cuadros por segundo. Anota también el tiempo por cuadro de `NPCCliente` en el MicroProfiler.
3. **Tren lleno (criterio 4).** Si en Studio no se llena solo, baja `CapacidadTrenNPC` en
   `Config` a 20 de forma temporal (no lo subas): los NPC dejan de subir y en el andén sale
   «Tren lleno. Espera el siguiente o aborda si encuentras espacio.». Video.
4. **Dos clientes (criterio 5).** Test → Clients and Servers con 2: capturas simultáneas del mismo
   andén; los NPC deben estar en los mismos lugares.
5. **Pasillo saturado.** En hora pico camina el pasillo A–9 y mide el tiempo contra el de valle.
6. **Bytes (criterio 6).** Anota los bytes por segundo de `EstadoNPC` (pestaña Network del
   Developer Console, o la Stats).
7. Anota en `resultado.md` cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

En hora pico: ¿se siente lleno el andén? ¿Baja la fluidez?

## Informe de cierre de la Fase 08

**Criterios de aceptación** (`docs/fases/fase-08-npc.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.8 | **Cumplido:** en 2 horas la ocupación cuadra; ningún NPC bloquea una puerta más del máximo; el tren lleno detiene el abordaje; densidades pico > valle > noche; paquete | `tests/compartido/fase08.prueba.luau` (6 pruebas) |
| 2 | Cuadros por segundo con el tope en celular | **Pendiente de Studio** | Paso 2 |
| 3 | Bajan y luego suben, por puertas | N1: **cumplido** (orden del abordaje). N6: **pendiente** | Paso 1 |
| 4 | Tren lleno: aviso y abordaje detenido | N1: **cumplido**. N6: **pendiente** | Paso 3 |
| 5 | Dos clientes ven a los mismos NPC en los mismos lugares | Por construcción (posiciones con semilla por id). **Pendiente de Studio** | Paso 4 |
| 6 | Bytes por segundo de NPC ≤ 1 KB/s | N1: **cumplido** (331 B/s con 300 NPC). N6: **pendiente** | Prueba, paso 6 |

**Costos medidos (una hora simulada desde las 7:00):**

| Medición | Valor |
|---|---|
| NPC simultáneos (tope) | 300 |
| Red por jugador | 331 B/s (cambios más corrección periódica) |
| Ocupación máxima de un tren | 99 NPC (capacidad 120) |
| Piezas por NPC en el cliente | 6 (impostor de 1 pieza a más de 120 studs; nada a más de 150) |
| Simulación en el servidor | ≈ 0.3 ms por paso con motor y NPC (Lune) |

**Tope recomendado:** 300 NPC en la rebanada, a confirmar con los cuadros por segundo del paso 2;
si el celular de gama baja no llega al objetivo, la palanca es `RadioRenderNPCStuds`, no el tope.

**Qué se construyó:**

- **`NPC`** (puro): estados, densidad por franja y topes, abordaje por puertas en paralelo (bajan y
  luego suben), tren lleno con bloqueo máximo, gente que entra y sale por el portal, transbordo por
  el pasillo y paquete de 8 bytes por NPC.
- **`PoseNPC`** (compartido): punto de espera detrás de la línea amarilla, lugares a bordo y muñeco
  de 6 piezas con 6 variaciones de ropa y tres tonos de piel.
- **Servidor:** `ServicioNPC` (4 Hz, réplica, estado completo al entrar, aviso de tren lleno,
  densidad del pasillo y ocupación por tren) y «Forzar hora pico» en el menú de pruebas.
- **Cliente:** `NPCCliente` (dibujo con LOD, animación por código, caída por frenazo, empuje
  suave y pasillo saturado).
- **Relieve (H-47):** a pedido tuyo, cerros cercanos y lejanos agregados a la vista de ciudad y a
  las Fases 11 y 12, con distancias medidas y fuente de datos de elevación comprobada.

**Errores que las pruebas encontraron y se corrigieron:**

1. La ocupación del tren se calculaba antes del abordaje del paso y no cuadraba con los NPC a
   bordo; ahora se actualiza al cerrar el paso.
2. Con la densidad de §6.5 el andén no se veía lleno en pico (capturas); se subieron densidad y
   topes.

**Pruebas:** 102 de Lune (6 nuevas) y 31 de datos, todas en verde. StyLua y Selene sin avisos;
`rojo build` correcto.

**No verificado en la nube:** Studio (pasos de arriba), la CI y el análisis de tipos estricto con
luau-lsp.

**Decisión del dueño:** el estilo de los NPC, con las capturas de `evidencia/fase-08/`.

**Deuda conocida:**

- Animación por código hasta tener animaciones (AnimationController + Animator) en la fase de arte.
- El frenazo lo emitirá la conducción (Fase 09); el cliente ya responde a `EventoJuego{tipo="frenazo"}`.
