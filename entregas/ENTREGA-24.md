# Entrega 24 — Fase 19: Cierre de la rebanada

**Fecha:** 2026-12-17 · **Dónde:** GitHub, https://github.com/NomarRodriguezH/metrogameR, rama
`fase/19-cierre` (contiene todo lo anterior). Ya no hay paquete `.bundle`. · **De:** Claude en la
nube · **Para:** sesión de Windows y dueño

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `fase/19-cierre` | **Reporte final de la rebanada** (`docs/reporte-rebanada.md`): las 7 preguntas con evidencia, las 8 decisiones de la sección 16, el checklist de la sección 15 punto por punto, el costo de la red completa y el plan propuesto R01–R10. Anexos generados en `evidencia/fase-19/` (Config v1, provisionales, costos). Plano de la red con el avance (`evidencia/mapa/red.png`). `Config` congelado como v1 (`VersionJuego` 0.19.0). Documentación de traspaso: `docs/arquitectura.md`, `docs/guia-para-ia.md`, `README.md` y `CLAUDE.md` actualizados | Abrir un PR de `fase/19-cierre` hacia `fase/18-rendimiento` con la etiqueta `verificar-en-studio`. No fusionar |

## Mensaje para pegar en tu sesión de Windows

> Clona o actualiza https://github.com/NomarRodriguezH/metrogameR (ahora el trabajo vive ahí; ya
> no hay paquetes). Si faltan las verificaciones de las entregas 04 a 23, hazlas primero, cada una
> en su rama.
>
> - Abre un PR de `fase/19-cierre` hacia `fase/18-rendimiento` con este archivo y la etiqueta
>   `verificar-en-studio`. No lo fusiones.
> - Haz la verificación de abajo y guarda capturas, video y resultados en
>   `evidencia/fase-19/studio/` (con `resultado.md`).

## Verificación en Studio (§7)

Rama `fase/19-cierre`, `rojo serve`, ciudad y audio importados. *Test → Clients and Servers* con
2 clientes. Recorre el checklist de juego (sección 15.2, tabla en `docs/reporte-rebanada.md` §3):

1. Cliente 1 pasajero: misión con transbordo Pantitlán A → 9 completa; otra que venza por hora
   límite (acelera el reloj en el menú de pruebas); objeto perdido de recogida a entrega.
2. Cliente 2 conductor: turno de ida con paradas en Agrícola Oriental y Canal de San Juan; una
   apertura del lado contrario; un frenazo con el cliente 1 de pie a bordo.
3. Cliente 1 viaja en el tren del cliente 2 y completa su misión.
4. Cliente 2 se desconecta en marcha y, en otra prueba, con puertas abiertas.
5. Activa lluvia y objeto en vías desde el menú de pruebas.
6. Reaparecer y cambiar de rol; salir y volver a entrar (progreso guardado).
7. Marca en la tabla de §3 del reporte cada punto ◐ que quede verificado.

## Guía de celular (§8)

Juega 15 minutos libres y cuéntanos si te dan ganas de seguir (pregunta de retención P5).

## Informe de cierre de la Fase 19

**Criterios de aceptación** (`docs/fases/fase-19-cierre.md` §6):

| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Las 7 preguntas con respuesta y evidencia | **Cumplido**, con lo pendiente de Studio y celular marcado en cada una | `docs/reporte-rebanada.md` §1 |
| 2 | Checklist de la sección 15 completo o con excepciones justificadas | **Cumplido como revisión**: cada punto con su estado y evidencia; 7 puntos con verificación pendiente en Studio o celular, ninguna excepción de presupuesto | `docs/reporte-rebanada.md` §3 |
| 3 | Estimación de costo de la red completa | **Cumplido** | `evidencia/fase-19/costos.md`, `docs/reporte-rebanada.md` §4 |
| 4 | Plan de la red completa propuesto | **Cumplido**, para aprobación | `docs/reporte-rebanada.md` §6 |

**Para el dueño (§9):** aprobación final de la rebanada y del plan de la red completa.

**Deuda conocida:** las especificaciones R01–R10 no están escritas (primera tarea de la siguiente
sesión); toda la verificación N6–N7 de las Fases 00–19.
