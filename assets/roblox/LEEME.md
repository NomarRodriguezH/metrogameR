# Modelos importados en Studio (Fase 12)

La sesión de Windows importa los paquetes `.glb` de `build/ciudad/paquetes/` (los genera
`tools/ciudad/paquetes.py`; vienen en `ciudad-assets-NN.tar.gz`) con el Importador 3D y guarda
cada modelo resultante como `.rbxm` aquí:

| Carpeta | Archivos | Dónde queda en el juego |
|---|---|---|
| `ciudad/` | `LA-cercana.rbxm`, `LA-media.rbxm`, `L9-cercana.rbxm`, `L9-media.rbxm`, `horizonte-banda2.rbxm`, `horizonte-banda3.rbxm` | `ServerStorage.CiudadImportada`; `IntegracionCiudad` clona y coloca cada MeshPart por nombre |
| `vehiculos/` | `vehiculos.rbxm` | `ReplicatedStorage.VehiculosImportados`; el tráfico usa `vehiculo__<tipo>` |

Mientras estas carpetas no tengan modelos, el juego usa la ciudad de cajas de la Fase 03 y
vehículos de caja: nada se rompe.
