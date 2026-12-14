# Entrega 01 — Revisión de la documentación V1

**Fecha:** 2026-12-14 · **Paquete:** `entrega-01.bundle` · **De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `main` | Paquete original de Muse: documentos V1 y base de datos, sin cambios | Subir como `main` si el repositorio de GitHub está vacío |
| `revision/plan-v2` | Resolución de huecos, plan de 20 fases, flujo por paquetes, pruebas en la nube, `CLAUDE.md`, tablero, decisiones, atribuciones, plantilla de fase y erratas | Subir y abrir un pull request hacia `main` |

No trae código del juego. No hay verificación en Studio pendiente.

## Mensaje para pegar en tu sesión de Windows

Copia esto tal cual (cambia la ruta del paquete):

> Integra en el repositorio https://github.com/NomarRodriguezH/metrogame el paquete de git
> que está en `C:\RUTA\entrega-01.bundle`. Trae dos ramas: `main` (lo original de Muse) y
> `revision/plan-v2` (la revisión de Claude en la nube).
>
> 1. Verifica el paquete con `git bundle verify`.
> 2. Si no tengo una copia local del repositorio, clónalo. Si el repositorio de GitHub está
>    vacío, crea la copia desde el paquete y configura `origin` hacia GitHub.
> 3. Trae las dos ramas del paquete. Si en GitHub `main` ya tiene commits (por ejemplo, un
>    README creado con el repositorio), **no** sobrescribas `main`: rebasa
>    `revision/plan-v2` sobre el `main` de GitHub y avísame qué pasó.
> 4. Sube las ramas con mi deploy key.
> 5. Abre un pull request de `revision/plan-v2` hacia `main` con el título
>    «docs: resolución de huecos, plan de fases y flujo por paquetes». En la descripción va la
>    sección «Resumen» de `entregas/ENTREGA-01.md`. No lo fusiones: lo apruebo yo.
> 6. Lee `CLAUDE.md` y `docs/flujo-de-trabajo.md` §10: desde ahora tu papel es el de la sesión
>    de Windows (integrar entregas, verificar en Studio y crear vueltas).
> 7. Al terminar, crea `vuelta-01.bundle` con todas las ramas (`git bundle create
>    vuelta-01.bundle --all`) y dime dónde quedó, para subirlo a la nube.

## Resumen

Revisión técnica de la documentación generada por Muse antes de empezar a desarrollar:

- `docs/resolucion-huecos.md`: 38 huecos resueltos, en proceso, escala, tren, datos, `Config`
  y juego. Manda sobre los requerimientos.
- `docs/plan-de-fases.md`: 20 fases (00 a 19) que reemplazan la sección 14 de los
  requerimientos.
- `docs/flujo-de-trabajo.md`: flujo con sesión Studio en Windows y entregas por paquetes.
- `docs/pruebas-en-la-nube.md`: niveles de prueba N0 a N7.
- `CLAUDE.md`, `docs/estado.md`, `docs/decisiones.md`, `docs/atribuciones.md` y
  `docs/fases/_plantilla.md`.
- Erratas corregidas en `core-v1.md` (Líneas 9 y 12), en las referencias cruzadas de los
  requerimientos y en la nota del prompt inicial.

## Siguiente entrega

Especificaciones de las Fases 00, 01 y 02 para aprobar en bloque. Después, la Fase 00
(herramientas, arnés de pruebas y CI).
