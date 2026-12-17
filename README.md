# Metro CDMX: Hora Pico

Juego de Roblox sobre el Metro de la Ciudad de México, con doble propósito: videojuego (pasajero y
conductor) y simulador de capacitación no oficial. Proyecto de fans no afiliado al Sistema de
Transporte Colectivo.

Este repositorio contiene la **rebanada de prueba**: Línea A (Pantitlán – Agrícola Oriental –
Canal de San Juan), Pantitlán Línea 9, arquetipos de Jamaica (L4), Auditorio (L7) y el corredor B
en Ecatepec, con ciudad generada desde datos abiertos, NPC, eventos, audio, HUD y guardado.

## Empezar

| Para… | Lee |
|---|---|
| saber en qué va el proyecto | [`docs/estado.md`](docs/estado.md) |
| entender el código | [`docs/arquitectura.md`](docs/arquitectura.md) |
| continuar el trabajo (personas o IA) | [`CLAUDE.md`](CLAUDE.md) y [`docs/guia-para-ia.md`](docs/guia-para-ia.md) |
| qué es el juego | [`docs/core-v1.md`](docs/core-v1.md) y [`docs/requerimientos-rebanada-prueba.md`](docs/requerimientos-rebanada-prueba.md) |
| el plan por fases | [`docs/plan-de-fases.md`](docs/plan-de-fases.md) y [`docs/fases/`](docs/fases) |
| por qué se hizo cada cosa | [`docs/decisiones.md`](docs/decisiones.md) |
| fuentes y licencias | [`docs/atribuciones.md`](docs/atribuciones.md) |

## Construir y probar

```bash
bash tools/nube/instalar.sh                  # Lune, Rojo, Selene, StyLua
lune run tests/correr                        # pruebas de lógica y escenas
python3 -m pytest -q tests/datos             # pruebas de datos
rojo build default.project.json -o build/metrogame.rbxl
```

En Roblox Studio: `rojo serve` y conectar el plugin de Rojo.

## Licencias de datos

Mapa y ciudad con datos de © Colaboradores de OpenStreetMap (ODbL), © Overture Maps Foundation
(ODbL), Microsoft Building Footprints y Google Open Buildings; relieve con datos de Copernicus DEM;
red del Metro con datos abiertos del Gobierno de la Ciudad de México (SGIRPC). Detalle en
[`docs/atribuciones.md`](docs/atribuciones.md).
