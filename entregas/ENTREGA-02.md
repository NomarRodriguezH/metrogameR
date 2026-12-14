# Entrega 02 — Especificaciones de fase, vista de ciudad y planos de la red

**Fecha:** 2026-12-14 · **Paquete:** `entrega-02.bundle` (reemplaza a la 01: trae todas las ramas) ·
**De:** Claude en la nube · **Para:** sesión de Windows

## Qué trae

| Rama | Contenido | Qué hacer |
|---|---|---|
| `main` | Original de Muse, sin cambios | Subir como `main` si el repositorio de GitHub está vacío |
| `revision/plan-v2` | Todo lo de la entrega 01, más las 20 especificaciones de fase, la investigación de vista de ciudad, los planos y sus herramientas | Subir. Si el PR de la entrega 01 ya existe, se actualiza solo; si no, abrirlo hacia `main` |

No trae código del juego. No hay verificación en Studio pendiente.

## Mensaje para pegar en tu sesión de Windows

> Integra en https://github.com/NomarRodriguezH/metrogame el paquete `C:\RUTA\entrega-02.bundle`.
> Reemplaza a `entrega-01.bundle`: si ya integraste la 01, solo trae y sube de nuevo la rama
> `revision/plan-v2` (avanza en línea recta, sin conflictos). Si no la integraste, sigue los pasos
> de `entregas/ENTREGA-01.md` con este paquete.
>
> 1. `git bundle verify` sobre el paquete.
> 2. Trae `main` y `revision/plan-v2` del paquete. No sobrescribas un `main` de GitHub que ya
>    tenga commits; en ese caso rebasa `revision/plan-v2` sobre él y avísame.
> 3. Sube con mi deploy key.
> 4. PR de `revision/plan-v2` hacia `main` (o actualiza el existente) con el título
>    «docs: plan de fases, especificaciones 00–19 y vista de ciudad». En la descripción va la
>    sección «Resumen» de este archivo. No lo fusiones.
> 5. Crea `vuelta-02.bundle` con `git bundle create vuelta-02.bundle --all` y dime dónde quedó.

## Resumen

- **Plan de fases aprobado** por el dueño (2026-12-14).
- **20 especificaciones** en `docs/fases/fase-00` a `fase-19`, técnicas y orientadas al juego.
  Cada una trae:
  - experiencia de juego;
  - requisitos;
  - contratos;
  - `Config`;
  - criterios con su nivel de prueba (N0–N7);
  - verificación en Studio;
  - guía de celular;
  - decisiones del dueño.
- **`docs/vista-ciudad-por-linea.md`**: dónde se ve la ciudad (43 % de la red); estaciones
  abiertas, híbridas y cerradas; perfil vertical; tráfico *low poly*; lugares reconocibles por
  tramo; estrategia del horizonte lejano.
- **Planos** en `evidencia/mapa/`: red completa, recorte de la rebanada, vista de ciudad y perfiles
  verticales, generados desde datos por `tools/evidencia/`.
- `estado.md`, `decisiones.md`, `flujo-de-trabajo.md` y `CLAUDE.md` actualizados.

## Siguiente entrega

Con la aprobación de las especificaciones 00 a 02: la Fase 00 (herramientas, arnés de pruebas y
CI), con su verificación en Studio.
