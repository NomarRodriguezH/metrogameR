# Fase 02 — Núcleo compartido

**Rama:** `fase/02-nucleo` · **Depende de:** 01 · **Bloque:** base

## 1. Objetivo

Los módulos de los que depende todo el juego:

- datos de la red importados;
- configuración;
- escala;
- traza en tres dimensiones;
- textos;
- tipos;
- canales de red.

Responde la revisión de la «Fase 0» original de los requerimientos: distancias y proporciones
contra la sección 3.

## 1.1 Experiencia de juego

Al cerrar, en Studio se puede:

- recorrer con cámara libre la traza de la Línea A desde Pantitlán hasta el portal de Tepalcates,
  la de la Línea 9 hasta el portal de Puebla y el corredor B, a la escala candidata activa;
- ver marcadores en cada estación (nombre, tipo, nivel y distancia al anterior) y la línea de la
  vía subiendo y bajando según el perfil;
- en el menú de pruebas (versión mínima), cambiar la escala y ver la traza regenerarse.

## 2. Alcance

**Dentro:**

- Importador y `DatosRed`.
- `Config`, `Escala`, `Traza`, `Perfil`, `Textos`, `Tipos` y `Red`.
- Escena de marcadores.
- Menú de pruebas mínimo.

**Fuera:**

- Vía con geometría (Fase 03).
- Tren (Fase 03 simple, Fase 04 completo).

## 3. Requisitos

**Importador**

1. **`tools/datos/importar.py`** lee `datos/` (CSV, `segmentos.csv`, `pasillos.csv`, trazas,
   `adn/`, `vialidades/` y `terminales.json`) y genera `src/shared/DatosRed.luau`:
   - Encabezado `-- GENERADO: no editar`, con fecha, hash SHA-256 de las entradas y versión del
     esquema.
   - Contenido: `Lineas`, `Estaciones` (las 195), `Tramos`, `Correspondencias`, `Segmentos`,
     `Pasillos`, `Trazas`, `Terminales` y `Vialidades`.
   - Las trazas van solo para las líneas de la rebanada, más las 12 simplificadas para el mapa.
   - Coordenadas en metros reales del plano local. **Nunca en studs**: la conversión es de
     `Escala`.
2. **Validaciones** que detienen la generación con `registro: campo: motivo`:
   - ids presentes;
   - órdenes consecutivos;
   - distancias positivas;
   - coordenadas dentro del área metropolitana;
   - correspondencias simétricas;
   - cada estación de la rebanada a menos de 30 m de su traza;
   - suma de segmentos igual a la longitud de la traza (±1 m);
   - factibilidad de escala (H-07) para las candidatas.
3. **Valores ausentes.** Los `null` llegan como `nil` con su clave en
   `Estaciones[id].ausentes: {string}`, para el registro de provisionales.

**Config**

4. **`src/shared/Config.luau`** con todas las variables de la sección 6 de los requerimientos más
   H-29. Cada definición:

   ```
   { nombre, grupo, valor, unidad, rango = {min, max}, proposito, nota, estado = "propuesto" | "candidato" | "fijo" }
   ```

   - Acceso de solo lectura: `Config.v.Nombre`. Un nombre desconocido lanza error.
   - `Config.validar()` revisa tipos y rangos; corre al arrancar el servidor y en N1.
5. **Escala.** `EscalasCandidatas = {1.5, 2, 2.5}` y `EscalaCandidataActiva = 2`, con estado
   `candidato`.

**Escala**

6. **`Escala.luau`:**

   ```
   metrosAStuds(m): number                    -- distancias comprimibles: m / F / MetrosPorStud
   moduloAStuds(m): number                    -- objetos: m / MetrosPorStud, sin F
   planoAMundo(x_m, y_m, h_m?): Vector3       -- +X al oriente, −Z al norte; altura sin F
   mundoAPlano(Vector3): (x_m, y_m, h_m)
   kmhDesdeStudsPorSegundo(v): number         -- H-10
   ```

   - Origen del mundo: Zócalo (H-12).
   - Al cambiar de candidata se dispara la señal `Escala.cambio`.

**Traza 3D**

7. **`Traza.luau`** construye por línea y vía (sentido 1 y sentido 2) una curva 3D:
   - Planta: suavizado Catmull-Rom centrípeto y remuestreo cada `PasoRemuestreoTrazaMetros`.
   - Alzado: `Perfil.luau` (requisito 8).
   - Desplazamiento lateral de ±`EntreejeViasMetros`/2 a escala de avatar, en el plano
     horizontal.
   - API:

     ```
     posicion(d): Vector3
     marco(d): CFrame        -- rumbo y cabeceo
     longitud(): number
     estacion(id): {d_centro, lado_anden}
     tramo(idA, idB): {d0, d1}
     ```

   - Unidad de `d`: studs a lo largo de la vía.
   - **Ajuste por tramo (H-08):** tras suavizar, cada tramo se reescala sobre su propio intervalo
     para que `d(B) − d(A) = metrosAStuds(distancia_traza_m)` con tolerancia de 0.5 studs.
   - Prueba del radio mínimo de curva (`RadioMinimoCurvaMetros`, a escala de avatar).
   - **Lado del andén (H-18):** se calcula de la geometría de familia (isla o laterales) y del
     sentido.
8. **`Perfil.luau`:** altura del riel por `d`.
   - Andenes planos.
   - Rampas desde `Segmentos`, o centradas según vista-ciudad §3.
   - Las alturas no se comprimen.
   - Valida que cada rampa quepa con pendiente ≤ `PendienteMaximaJuego` y, si no, nombra el
     tramo.
   - Transición suave por curva vertical de radio `RadioVerticalMinimoMetros`.

**Textos, tipos y red**

9. **`Textos.luau`:** todas las cadenas de la sección 11 de los requerimientos más H-38, con
   claves (`Textos.hud.siguienteEstacion`) y formato `Textos.f(clave, {estacion = ...})`. Prueba
   N1: cada cadena coincide carácter por carácter con la tabla de los requerimientos, que el
   importador extrae a `tests/datos/textos_esperados.json`.
10. **`Tipos.luau`:** tipos exportados compartidos (`IdEstacion`, `Sentido`, `EstadoTren`,
    `IntencionCliente` y otros).
11. **`Red.luau`:** crea o encuentra los canales en `ReplicatedStorage.Red`:
    - `Intencion` (RemoteEvent, cliente → servidor)
    - `EventoJuego` (RemoteEvent, servidor → cliente)
    - `EstadoTrenes` (UnreliableRemoteEvent, servidor → cliente)
    - `ABordo` (UnreliableRemoteEvent, cliente → servidor)

    Más la carpeta `EstadoServicio` con atributos `Reloj`, `EventoActivo` y `EscalaActiva`. Cada
    intención tiene un esquema y su validador en el servidor; una intención inválida se descarta
    y se cuenta.

**Escena de marcadores**

12. **`Servidor/Generacion/Marcadores.luau`** dibuja con partes delgadas sin colisión:
    - traza;
    - estaciones (caja de 150 m con `BillboardGui`);
    - segmentos coloreados por tipo;
    - portales.

    Se regenera con `Escala.cambio`.
13. **Menú de pruebas mínimo** (solo en Studio o para administradores; lista en `Config`):
    - Cambiar escala candidata.
    - Ir a la estación…
    - Registrar medición (escribe al Output y a `evidencia/` en N3).

## 4. Contratos

Las firmas de §3 son el contrato que usan las Fases 03 a 18. Cambiarlas exige actualizar esta
especificación.

## 5. Datos y Config

`Config` completo, con estado `propuesto`. Las fases siguientes ajustan valores dentro de su
rango y registran el cambio.

## 6. Criterios de aceptación

| # | Criterio | Nivel | Evidencia |
|---|---|---|---|
| 1 | `DatosRed` generado con encabezado; un dato inválido detiene la generación nombrando registro y campo | N2 | Prueba más salida |
| 2 | Proporción 1556.4 : 1247.2 en las tres escalas, ±0.5 studs por tramo | N1 | Prueba |
| 3 | `Traza.posicion` continua, rumbo sin saltos mayores a 2° por muestra, radio mínimo respetado | N1 | Prueba |
| 4 | Perfil de L9 sube y baja en los segmentos reales; ninguna rampa excede la pendiente de juego | N1 | Prueba más perfil PNG |
| 5 | Lado de andén calculado: LA-02 y LA-03 a la izquierda en ambos sentidos; LA-01 a la derecha | N1 | Prueba |
| 6 | `Config.validar()` pasa; nombre desconocido lanza error | N1 | Prueba |
| 7 | Textos idénticos a la sección 11 más H-38 | N1 | Prueba |
| 8 | Escena de marcadores construida en N3 y fotografiada (cenital y lateral de la rampa de L9) | N3, N4 | PNG |
| 9 | Cambiar de escala regenera los marcadores sin errores | N6 | Captura de Studio |

## 7. Verificación en Studio

1. Play en solitario. En la consola: `Config.validar OK` y `DatosRed <hash>`.
2. Cámara libre por la Línea A: capturar Pantitlán, el punto de salida a superficie y Canal de
   San Juan.
3. Menú de pruebas → Cambiar escala candidata (las tres). Captura de la vista cenital en cada
   una.
4. Ir a Pantitlán L9: capturar la rampa de bajada de la Línea 9 vista de lado.

## 8. Guía de celular

No aplica.

## 9. Decisiones del dueño

Ninguna nueva.

## 10. Informe de cierre

Tabla de distancias de juego contra reales por tramo y escala.
