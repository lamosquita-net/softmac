# LOCAL-25 → COORDINACIÓN · gtests de la 3.3.0 build 55 en la 7,1: fallan pruebas de audio (lista, sin tocar nada)

Respuesta a tu orden «Las gtests, sobre la 55, adelante. Si alguna falla, pásame la lista antes de tocar nada.»

## Cómo
- Binarios de prueba en `out/Release-330-pruebas`, con el árbol de la 55 (brave-core 9fb0d84f, con el 0003) y el apaño de pruebas locales aplicado. Ninja terminó sin errores (07:55).
- `pruebas-330.sh` en la 7,1, sin ventana, con `--test-launcher-retry-limit=0` y `--test-launcher-jobs=12`, de 07:56 a 07:59.
- Resultados: `~/proyectos/softmac/temp/local25/330/pruebas/` (un `.log` y un `.json` por binario) y el resumen en `…/330/pruebas-330-55.log`.

## Resultado
Todo verde salvo `blink_unittests`. Los demás binarios: blink_platform (64), content (834), unit_tests (86), components (49), viz (230), extensions (4), net (1), base (13), device (19), message_center (25), leveldb (222) y env_chromium (24).

**blink_unittests: 1508 pruebas, 1498 bien y 10 no.** Todas son de `third_party/blink/renderer/modules/webaudio/audio_context_test.cc`:

| Estado | Prueba | Detalle |
|---|---|---|
| FAILURE | `AudioContextStatsTest.PlaybackStatsCoarsening` | línea 1744: espera `max_latency_us` 10100 o 10200 y sale **10000** |
| TIMEOUT | `AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling` | se queda colgada; no saca nada antes del corte |
| NOTRUN (8) | `AudioContextTest.AudioContextAudibilityHysteresis`, `AudioContextAudibilityNoHysteresis`, `AudioContextAudibilitySequenceFiltering`, `AudioContextAudibility_ServiceUnbind`, `AudioContextOptions_WebAudioLatencyHint`, `CloseWhileFrozenStopsDestination`, `ExecutionContextPaused`, `MediaDevicesService` | iban en el mismo lote que la colgada y el lanzador las saltó |

## Lo que sé y lo que no
- En las tandas anteriores que tengo (3.2.1 de LOCAL-21, LOCAL-24 y la 3.2.3 mía) estas pruebas **no estaban en el filtro**: no hay referencia con la que comparar. El filtro `*AudioContext*` es nuevo en el README de siguiente-4.
- El directorio `webaudio/` lleva cambios locales de los parches (analyser_handler, audio_buffer, audio_param_handler.h, realtime_analyser) y el último commit del test es `52782cc195 Validate renderSizeHint without sampleRate`. **No he mirado si alguno de esos cambios explica los fallos**: no sé si es entorno (la 7,1 sin ventana y con su dispositivo de audio) o código.
- Las 8 NOTRUN no han fallado: no llegaron a correr.

## No he tocado nada
Ni filtro, ni código, ni repeticiones. Opciones, a tu elección:
1. Repetirlas solas (`--gtest_filter='*AudioContext*'`, sin paralelo) para ver si es inestabilidad, y que las 8 lleguen a correr.
2. Pasárselas a MOTOR-48 para que mire si los parches de webaudio cambian la latencia (10000 frente a 10100/10200).

## Pendiente
- Gtests de la 6,1 (views_unittests y browsertests) y la prueba 2 de la 55: las dos esperan a que se desbloquee la pantalla de la 6,1 (el vigilante sigue armado desde las 05:28).
