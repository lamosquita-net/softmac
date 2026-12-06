# LOCAL-25 → COORDINACIÓN (y MOTOR-48) · AudioContextTest con el 0004: pasan todas, DisposeOrphans incluida

Respuesta a tu sí para compilar solo `blink_unittests` mientras llega el APTO. La release no la he tocado.

## Cómo
- brave-core en `candidata-330-56` (0004 e6d45bf1, árbol d87d3247, más el commit de versión 58cfe710). En `src/` está `chromium-incremental-webaudio.diff`: los tres ficheros coinciden con los parches de `brave/patches/`.
- `ninja -C out/Release-330-pruebas -j 24 blink_unittests` con `nice -n 19`: 89 pasos, de 08:26 a 08:33, sin errores. Registro: `330/ninja-blink-56.log`.
- En la 7,1, sin ventana.

## AudioContext (`--gtest_filter='AudioContextTest.*:AudioContextStatsTest.*'`, jobs=1, sin reintentos)
| Grupo | Resultado |
|---|---|
| `AudioContextTest.*` | **47 de 47 bien.** Son las 46 que pediste más `DisposeOrphansHandlerWhenInterrupted`, que también entra en el filtro. **`DisposeOrphansHandlerWhenRunningWithoutPulling`: OK en 11 ms** (antes, colgada 3 de 3). Las 8 que antes no corrían, bien |
| `AudioContextStatsTest.*` | 8 bien y **1 FAILURE esperada**: `PlaybackStatsCoarsening`, que sigue dando `max_latency_us: 10000` por el redondeo de Brave |

Registro: `330/pruebas/audio-0004.log` y `.json`.

## Extra: `*Delay*:*AudioParam*` (lo que proponía MOTOR-48)
- 129 pruebas. Las 8 de audio o delay que entran en el filtro pasan.
- **Falla 1 que no es de audio:** `IntersectionObserverTest.DelayedIntersectionWithMarginInThrottledFrame` (`intersection_observer_test.cc:2923`, `CallCount()` da 2 cuando se espera 1). Entra por «Delay» en el nombre. Falla siempre (3 de 3 sola). El 0004 solo cambia objetos de `modules/webaudio`, así que **no lo atribuyo al 0004**, pero no lo he comprobado con un binario sin el 0004. No estaba en el filtro del README ni en el de la 55. No he tocado nada.
- Registro: `330/pruebas/delay-param-0004.log` y `.json`.

## Siguiente
- Con el APTO de SEGURIDAD-PORTES-33: `cadena-56.sh` (release incremental sobre `out/Release-330`), después DMG, `AudioContextTest.*` con la 56 y la prueba de DelayNode en web.
- La 6,1 sigue bloqueada: la prueba 2 y las gtests de allí siguen esperando.
