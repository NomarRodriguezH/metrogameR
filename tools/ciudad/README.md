# Pipeline de ciudad (Fase 11)

Genera fuera de Studio, con Python y Blender (`bpy`) sin interfaz, las mallas de la ciudad de cada
corredor, el horizonte de toda la red, los cielos de respaldo y la evidencia. Es determinista: dos
corridas dan los mismos archivos (mismos sha256 del manifiesto).

## Preparar

- Python 3.11 con `bpy` 5.0.1, `numpy<2`, `pillow`, `shapely`, `osmium` (venv «bl» de la nube).
  Para `descargar.py`: `pyarrow`, `tifffile`, `numpy`.
- `build/osm/MexicoCity.osm.pbf`: `tools/datos/descargar_osm.sh build/osm` (no se versiona).
- `datos/crudos/ciudad/`: ya versionado (Overture y DEM); para rehacerlo,
  `python tools/ciudad/descargar.py` (Overture en S3 anónimo y Copernicus DEM; teselas en `build/dem/`).
- En Linux sin pantalla, Blender necesita `libegl1`.

## Regenerar

```
python tools/ciudad/generar.py --corredor LA      # y L9, JAM, LB → build/ciudad/<corredor>/
python tools/ciudad/horizonte.py [--alfombra]     # → build/ciudad/horizonte/ y assets/ciudad/atlas/
python tools/ciudad/vehiculos.py                  # → assets/ciudad/vehiculos/ y assets/ciudad/<corredor>/carriles.json
python tools/ciudad/comparar.py                   # → evidencia/fase-11/comparacion.md y láminas
python tools/ciudad/prueba_ciudad.py              # N2: reproducible y límites; copia los manifiestos a assets/
python tools/ciudad/render.py --todas             # renders de corredor y referencias
python tools/ciudad/render_horizonte.py --vistas --cielos   # relieve, horizonte y cielos (build/ciudad/cielos/)
python tools/ciudad/render_vehiculos.py
# Fase 12
python tools/ciudad/paquetes.py                   # → build/ciudad/paquetes/*.glb para el Importador 3D
python3 tools/ciudad/datos_luau.py                # → src/shared/DatosCiudadMallas, DatosCarriles, DatosCielos
python3 tools/ciudad/presupuestos.py              # → evidencia/fase-12/presupuestos.md
python tools/ciudad/render_compuesto.py           # → evidencia/fase-12/ (bandas 0 a 3, día y noche)
python tools/ciudad/render_horizonte.py --cielos --solo-variantes --lado 1024   # cielos para subir
```

Tras regenerar mallas: `prueba_ciudad.py` (copia los manifiestos a `assets/`), luego
`datos_luau.py` y `paquetes.py`, en ese orden.

Las pruebas que no necesitan Blender están en `tests/datos/test_ciudad_pipeline.py` (pytest) y
revisan los manifiestos versionados y que las constantes sean las de `Config.luau`.
`tools/evidencia/todo.py` no corre este pipeline (requiere `bpy`).

## Módulos

| Archivo | Qué hace |
|---|---|
| `corredores.py` | Corredores de la rebanada, radios y límites (iguales a `Config`), dueño de cada punto |
| `fuentes.py` | Huellas de OSM y de la fusión de Overture |
| `alturas.py` | Altura por etiqueta, niveles o regla por zona; paletas; azar determinista |
| `mapeo.py` | Hipótesis A: del plano local al mundo del juego (studs) |
| `geometria.py` | Mallas, extrusiones, cintas y el acumulador por bloque y material (≤ 20 000 triángulos) |
| `generar.py` | Capas cercana y media, calles, props; exportación OBJ y manifiesto |
| `referencias.py` | Puentes, CETRAM, Palacio de los Deportes, arboleda, Mercado de Jamaica |
| `horizonte.py` | Bandas 2 y 3: edificios altos, íconos, alfombra urbana, relieve del DEM |
| `vehiculos.py` | Vehículos y personas low poly, carriles y rutas peatonales |
| `comparar.py` | Comparación de fuentes por bloques de 500 m |
| `paquetes.py` | Paquetes glTF por corredor y capa para Studio (Fase 12) |
| `datos_luau.py` | Módulos Luau generados de mallas, carriles y cielos (Fase 12) |
| `presupuestos.py` | Presupuestos por bloque contra Config (Fase 12) |
| `render*.py` | Renders de evidencia y cielos |
