# Atribuciones y licencias

Registro por fuente de lo que entra al juego o a la base de datos.

| Fuente | Licencia | Uso | Atribución requerida en el juego |
|---|---|---|---|
| SGIRPC CDMX, capa Metro (ArcGIS) | Datos abiertos del Gobierno de la CDMX | Base de red: orden, nombres, coordenadas, traza | A confirmar en la Fase 01 |
| STC Metro, longitudes publicadas | Sitio oficial | Comparación de distancias | No (dato de referencia) |
| Wikipedia en español | CC BY-SA 4.0 | Tipo de construcción, colores, flota (datos de referencia) | No mientras no se reproduzca texto |
| Fotos de Wikimedia Commons (ficha ADN) | Dominio público, CC BY-SA 3.0 o 4.0 | Solo referencia para modelar; no entran como textura | No mientras no entren al juego |
| OpenStreetMap (extracto BBBike MexicoCity, 2026-12-15) | ODbL 1.0 | **En uso desde la Fase 01:** segmentos, pasillos, vialidades, referencias, terminales y, desde la Fase 03, huellas de edificios de la ciudad de cajas (`datos/ciudad/`) (`datos/crudos/osm/FUENTE.md`) | **Sí:** «© Colaboradores de OpenStreetMap», en la pantalla de créditos (Fase 17). Los derivados de `datos/` son ODbL |
| Overture Maps Foundation, tema `buildings` (release 2026-11-18.0) | ODbL 1.0 | **En uso desde la Fase 11:** huellas de edificios de la ciudad (fusión de OSM, Microsoft y Google), `datos/crudos/ciudad/FUENTE.md` | **Sí:** «© Overture Maps Foundation» junto con «© Colaboradores de OpenStreetMap» |
| Microsoft Global ML Building Footprints (vía Overture) | ODbL 1.0 | **Fase 11:** huellas (43 268 en los corredores) | **Sí:** «Microsoft Building Footprints» |
| Google Open Buildings (vía Overture) | CC BY 4.0 u ODbL 1.0 (a elección); Overture la redistribuye bajo ODbL | **Fase 11:** huellas (34 342 en los corredores) | **Sí:** «Google Open Buildings» |
| INEGI | Términos de libre uso de INEGI | No se usa: su servidor no responde desde la nube | — |
| Copernicus DEM GLO-30 | Licencia Copernicus (uso libre con atribución) | **En uso desde la Fase 11:** relieve de cerros, sierras y volcanes (H-47) y horizonte | **Sí:** «Contiene datos de Copernicus DEM: © DLR e.V. 2010-2014 y © Airbus Defence and Space GmbH 2014-2018, provisto bajo COPERNICUS por la Unión Europea y la ESA» |
| ProfileStore (loleris, MAD STUDIO) 1.0.3 | Apache 2.0 | Guardado del jugador (Fase 07), `Paquetes/ProfileStore.luau` | No en el juego; se conserva la licencia en `licencias/ProfileStore-LICENSE` |
| Audio de efectos y ambientes (`tools/audio/sintetizar.py`) | CC0 (obra del proyecto) | **Fase 16:** 37 efectos y ambientes sintetizados con numpy; ninguna grabación, ninguna voz ni tono oficial del STC (`assets/audio/catalogo.json` lista fuente, licencia y sha256 de cada uno) | No |
| espeak-ng 1.51 (voz es-419) | GPL-3.0 el programa; el audio que genera no queda bajo GPL | **Fase 16:** voz de respaldo de los anuncios (32 frases), solo si falla o se desactiva la voz del motor | No (se menciona en créditos por cortesía) |
| Roblox `AudioTextToSpeech` | Términos de Roblox | **Fase 16:** voz de los anuncios dentro del juego | No |
| MBROLA | No comercial | No se usa | — |
| AWS Terrain Tiles (Mapzen/Joerd; SRTM y otras fuentes abiertas) | Abiertas con atribución | No se usa: se eligió Copernicus DEM (mejor resolución) | — |

## Textos de créditos para la Fase 17

Implementados en `Textos.creditos` y la pantalla `Cliente/HUD/Creditos` (Fase 17), con el aviso
de no afiliación (H-38) y la versión con el hash de los datos.

Para la pantalla de créditos (mapa y ciudad):

> Mapa y ciudad con datos de © Colaboradores de OpenStreetMap (ODbL), © Overture Maps Foundation
> (ODbL), Microsoft Building Footprints y Google Open Buildings. Relieve: contiene datos de
> Copernicus DEM (© DLR e.V. 2010-2014 y © Airbus Defence and Space GmbH 2014-2018, provisto bajo
> COPERNICUS por la Unión Europea y la ESA). Red del Metro: datos abiertos del Gobierno de la Ciudad
> de México (SGIRPC). Los cielos y el horizonte se renderizaron desde la escena del juego, no desde
> fotografías.

Las mallas de ciudad son una obra derivada de bases ODbL: si se distribuyen fuera del juego, se
distribuyen bajo ODbL.

Para la pantalla de créditos (audio):

> Sonidos sintetizados por el proyecto. Voz de anuncios: síntesis de voz de Roblox (respaldo:
> espeak-ng). Ningún sonido ni voz proviene del Sistema de Transporte Colectivo.
