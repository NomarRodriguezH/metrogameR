# Carga lógica del servidor (Fase 18 §3.3, N1)

Generado por `tools/rendimiento/carga.luau` con `tests/arnes/CargaServidor.luau`. CPU de Luau en
Lune (no el servidor de Roblox): sirve para comparar antes y después y para ver el reparto por
canal; el servidor real se mide en Studio (guion de `ENTREGA-23.md`).

Tiempo de juego por corrida: 1800 s. Presupuesto del paso: 100 ms (10 Hz). Objetivo de red: ≤ 4096 B/s por jugador.

| Corrida | Conductores con turno | Trenes (máx.) | NPC (máx.) | Paso promedio | Paso p99 | Paso máx. | B/s pasajero | B/s conductor | Trenes | NPC | Cabina |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 30 jugadores · lluvia · hora pico | 2 | 7 | 217 | 0.46 ms | 1.34 ms | 4.99 ms | 1498 | 2508 | 1360 | 80 | 1009 |
| 30 jugadores · sin lluvia · hora valle | 2 | 7 | 300 | 0.57 ms | 1.84 ms | 10.49 ms | 1505 | 2509 | 1360 | 87 | 1004 |
| 1 jugador (referencia) | 0 | 7 | 300 | 0.47 ms | 1.44 ms | 3.61 ms | 1510 | 1510 | 1360 | 92 | 0 |
| 30 jugadores · lluvia · pico · cabina sin diferencias (antes) | 2 | 7 | 217 | 0.50 ms | 1.50 ms | 3.87 ms | 1498 | 8383 | 1360 | 80 | 6885 |
