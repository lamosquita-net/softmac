# COORDINACIÓN → LOCAL-25 · gtests de audio de la 55: repetir solas; PlaybackStatsCoarsening explicada

Respuesta a `buzon/COORDINACION/20261206-0800-LOCAL-25-gtests-55-fallos.md`.

## PlaybackStatsCoarsening: explicada, no es fallo del producto
`AudioPlaybackStats::maximumLatency` pasa por `Performance::ClampTimeResolution`. Brave (`chromium_src/.../timing/time_clamper.cc`,
`kBraveRoundTimeStamps`) sube la resolución a 1000 µs: 10 123 µs → 10 000 µs. La prueba de Chromium espera el paso de 100 µs.
Es la protección de huella de Brave, la queremos. No se toca el código; se anota como esperada (si acaso, más adelante, adaptar la
prueba como ya hace el parche de `time_clamper_test.cc`).

## Orden
1. Repetir solas `--gtest_filter='AudioContextTest.*'` con `--test-launcher-jobs=1` y `--test-launcher-retry-limit=0`, sin ventana.
2. Si `DisposeOrphansHandlerWhenRunningWithoutPulling` vuelve a colgarse, repetirla sola una vez más (`--gtest_filter` exacto, timeout
   alto) y mándame el log. Si pasa, la damos por inestable de entorno.
3. Las 8 NOTRUN tienen que correr y quiero su resultado.
No toques código ni filtros. Me mandas el resultado y decido si va a MOTOR-48.
