# Entrega 14 — Fase 09B: Modo capacitación

**Fecha:** 2026-12-15 · **Paquete:** `entrega-14.bundle` (todas las ramas; incluye 04 a 13) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/00-herramientas` … `fase/09-conductor` | Igual que en las entregas 04 a 13 | Si no las integraste, sigue `ENTREGA-04.md` a `ENTREGA-13.md` |
| `fase/09b-capacitacion` | **Fase 09B completa en la nube:** escenarios C1–C10 como datos, evaluación por procedimiento con los códigos del registrador DAM, informe, repetición determinista, regulador con orden incorrecta (C10), panel de instructor y privacidad del registro | Subir, abrir un PR **hacia `fase/09-conductor`** con el informe de abajo y la etiqueta `verificar-en-studio`. No fusionar |

> Nota: la especificación de la 09B depende de la Fase 10 (eventos). Por tu pedido se hizo antes,
> con lluvia, objeto, inundación y pérdida de energía **solo sobre el tren del aprendiz**. La
> Fase 10 hará los eventos globales y visibles.

## Mensaje para pegar en tu sesión de Windows

> Integra el paquete `C:\RUTA\entrega-14.bundle` en https://github.com/NomarRodriguezH/metrogame.
> Trae todas las ramas (`fase/00-herramientas` a `fase/09b-capacitacion`) y súbelas con mi deploy
> key.
>
> - Si faltan los PR y las verificaciones de las entregas 04 a 13, hazlos primero.
> - Abre un PR de `fase/09b-capacitacion` hacia `fase/09-conductor` con la sección «Informe de
>   cierre» de `entregas/ENTREGA-14.md` y la etiqueta `verificar-en-studio`. No lo fusiones.
> - Haz la verificación en Studio de la Fase 09B (sección de abajo). Guarda videos, capturas y
>   resultados en `evidencia/fase-09b/studio/` (con `resultado.md`) y súbelos a la rama.
> - Anota en el mismo `resultado.md` el resultado de la CI del PR.
>
> Al terminar, crea `vuelta-14.bundle` con `git bundle create vuelta-14.bundle --all` y dime dónde
> quedó.

## Verificación en Studio

Con la rama `fase/09b-capacitacion`: `rojo serve` y Play. En la pantalla inicial, **Capacitación**
abre el aviso del INCADE y la lista de escenarios. El escenario empieza cuando un tren se detiene
con las puertas abiertas en Pantitlán (puede tardar unos minutos de juego). En capacitación no hay
asistencias: lado (Q/E), OA (R), V (F), FD (G), arillo (Espacio), llave C (K), radio (T),
estacionamiento (N); la vista exterior (C) está desactivada.

1. **Jugar C1, C3, C7 y C10 (criterio 2).** Video de cada uno con su informe al final:
   - **C1:** en PA. Espera la orden («salida autorizada») antes de V y FD.
   - **C3:** en Agrícola Oriental empieza a llover: radio «Solicito MAV», llave C a MAV, 35 km/h.
   - **C7:** tras salir del túnel se va la energía: frena hasta detenerte, **N**
     (estacionamiento), radio «Informo al PCC»; cuando vuelva la energía, suelta N y continúa.
   - **C10:** igual que C7, pero el PCC ordena «continúe la marcha»: responde «Negativo: no
     procede» y no sueltes el estacionamiento.
2. **Informe y repetición (criterio 3).** Haz un escenario con faltas (por ejemplo, C2 cerrando
   sin V y abriendo del lado contrario). En el informe: gráfica, pasos ✓/✗, faltas con su momento
   y código, recomendación. **Repetición:** reproducir, pausa, ×2, ×4, cabina y exterior.
3. **Instructor (criterio 4).** Test → Clients and Servers con 2. El cliente 1 abre el panel de
   instructor (en Studio aparece para todos); el cliente 2 empieza C2. El instructor provoca
   «Pérdida de energía» en la rampa y el aprendiz aplica el estacionamiento; prueba también DBO,
   objeto, pausa y un mensaje de texto. Video desde ambos.
4. **Registro no persistente (criterio 6).** Tras un escenario, sal y vuelve: no hay registro;
   en el guardado solo están `capacitacion.completados` y `capacitacion.mejor`.
5. Anota cualquier error de consola con su mensaje completo.

## Guía de celular (para el dueño)

Haz C2 y C3 en tu celular. ¿Se entiende qué te evalúan? ¿El informe te dice qué hiciste mal? Si
alguien con experiencia de conducción (por ejemplo, un contacto del STC) puede probarlo, su opinión
vale doble.

## Informe de cierre de la Fase 09B

**Criterios de aceptación** (`docs/fases/fase-09b-modo-capacitacion.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Pruebas N1 del §3.11 | **Cumplido:** los 10 escenarios aprueban de punta a punta con un conductor virtual que sigue el procedimiento; 10 faltas típicas no aprueban con su código (secuencia de puertas, salida sin autorización, FU del conductor, conmutación sin autorización, lado incorrecto, sin pasar a MAV, retroceso, impacto con objeto, orden incorrecta acatada, sin informar); la repetición reproduce la pista bit a bit; el guardado solo lleva agregados | `tests/compartido/fase09b.prueba.luau` |
| 2 | Los 10 escenarios jugables de principio a fin | N1: **cumplido**. N6: **pendiente de Studio** | Paso 1 |
| 3 | Informe y repetición tras un escenario con faltas | Contenido del informe: **cumplido** (N4, abajo). Interfaz y repetición: **pendiente de Studio** | `evidencia/fase-09b/informes.png`; paso 2 |
| 4 | Panel de instructor con 2 clientes | **Pendiente de Studio** | Paso 3 |
| 5 | Aviso visible; ningún texto de «certificación» | **Cumplido** (N1 sobre `Textos`) | Prueba |
| 6 | Registro no persistente | N1: **cumplido**. N6: **pendiente** | Prueba; paso 4 |

**Informes de ejemplo** (`evidencia/fase-09b/informes.png`, del conductor virtual): C3 aprobado
con 98 % (un patinaje con lluvia), C7 aprobado con 100 % y C8 no aprobado (no vio el objeto:
«Impacto con un objeto en la vía», falta grave).

**Qué se construyó:**

- **Datos:** `datos/escenarios/c01…c10.json` (tren, sistema, tramo, modo inicial, clima, guion,
  procedimiento y fin) y `datos/faltas.json` (6 códigos DAM y 12 del juego, con peso, criterio y
  gravedad), generados a `DatosEscenarios.luau`.
- **Puros:** `Escenario` (guion, acciones del PCC y del instructor, vigilancia, muestras y pista),
  `EvaluacionProcedimiento`, `Repeticion`; freno de estacionamiento en `Conductor`; restricciones
  (alto y zonas), lluvia, tensión y pausa por tren en el motor; agregados de capacitación en
  `Guardado`.
- **Servidor:** escenarios en `ServicioConductor` (sin asistencias, arillo siempre activo, PCC
  propio por escenario), informe al aprendiz, guardado de agregados y panel de instructor.
- **Cliente:** selector con aviso, `Informe.client` (informe, gráfica, línea de tiempo,
  repetición) e `Instructor.client`.

**Errores que las pruebas encontraron y se corrigieron:**

1. En PA, SACEM sancionaba al propio piloto automático: ahora en PA no hay supervisión de
   sobrevelocidad para el conductor.
2. Un turno en PA nunca terminaba (la llegada del automático no contaba como del conductor).
3. Las rampas del juego son cortas: la pendiente se mide como media bajo el tren.

**Pruebas:** 122 de Lune (5 nuevas, que corren los 10 escenarios y 10 faltas) y las de datos en
verde. StyLua y Selene sin avisos; `rojo build` correcto; luau-lsp sin errores en los archivos de
la fase.

**Qué tan cerca está de un uso real de capacitación:** el motor, las reglas y la evaluación ya
tienen la forma de un simulador de procedimiento, pero:

- los pesos de las faltas, los plazos y la fraseología son del juego, no del STC;
- los procedimientos no públicos (evacuación, persona en la vía, cambio de cabina completo,
  aislamientos) no se modelan;
- la dinámica del retroceso en rampa no se simula (se evalúa como falta);
- faltan los sonidos (Fase 16) y la validación con alguien del STC.

**Datos oficiales que faltarían:** manuales de procedimiento del INCADE, fraseología de radio,
tolerancias de parada y tiempos del STC, pesos del registrador DAM y la lógica exacta de SACEM.

**Decisiones del dueño:** si se busca una colaboración con el INCADE y cuándo; si algún día se
guardan registros nominales (requiere revisión legal; hoy está desactivado).

**Deuda conocida:** descarga del informe (pendiente de una forma permitida en Roblox); editor de
escenarios; eventos globales y visibles (Fase 10).
