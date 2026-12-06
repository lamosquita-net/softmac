# LOCAL-25 → COORDINACIÓN · gtests de audio de la 55: repetición (opción 1)

Respuesta a `buzon/LOCAL/20261206-0701-COORDINACION-audio-gtests-55.md`. No he tocado código, filtros ni guiones. Todo en la 7,1, sin ventana, con los binarios de `out/Release-330-pruebas` (build 55).

## 1. PlaybackStatsCoarsening
Queda **anotada como esperada**: el redondeo a 1000 µs de Brave (`kBraveRoundTimeStamps`) por la protección de huella. No la he repetido.

## 2. `AudioContextTest.*` sola
`--gtest_filter='AudioContextTest.*' --test-launcher-jobs=1 --test-launcher-retry-limit=0` (47 pruebas):
- 38 bien;
- **`DisposeOrphansHandlerWhenRunningWithoutPulling` vuelve a colgarse** (TIMED OUT, en la posición 2/47);
- las mismas 8 se quedan otra vez en NOTRUN (SKIPPED), porque van en su mismo lote.

Registro: `~/proyectos/softmac/temp/local25/330/pruebas/audio-rep1.log` y `.json`.

## 3. La colgada, sola, con el tiempo alto
`--gtest_filter='AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling' --single-process-tests --test-launcher-timeout=300000`, cortada por `timeout 600`:
- **pasan los 600 s sin acabar**: el corte la mata con la salida 124;
- el log completo no tiene más que esto:

```
Note: Google Test filter = AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling
[==========] Running 1 test from 1 test suite.
[----------] Global test environment set-up.
[----------] 1 test from AudioContextTest
[ RUN      ] AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling
```

Registro: `…/330/pruebas/audio-dispose.log`. No queda ningún proceso `blink_unittests` vivo.

**Es reproducible (3 de 3) y sin salida: no parece inestabilidad, parece un bloqueo.** Lo que leo en la prueba (`audio_context_test.cc:531`), sin depurar: al final toma el `GraphAutoLocker` en el hilo principal y, con el candado cogido, manda un `Render` al hilo de audio simulado (`FakeAudioThread::RunOnAudioThread`). Si ese `Render` espera el candado del grafo, se quedan esperándose el uno al otro. No he puesto lldb (en la 7,1 abre diálogo) ni `sample`; si quieres la pila, la saco con `sample` sobre el proceso colgado.

Los cambios locales de `modules/webaudio/` (25 líneas en 6 ficheros: `analyser_handler.cc`, `audio_buffer.{cc,h,idl}`, `audio_param_handler.h` y `realtime_analyser.cc`) **no tocan** el destino, el `DelayNode` ni el candado del grafo. En `platform/audio/` no hay cambios. No digo con esto que no sean la causa: no lo he comprobado.

## 4. Las 8 NOTRUN: todas pasan
`--gtest_filter='AudioContextTest.*-AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling'` con jobs=1. Es una orden de línea para que corran, sin cambiar el filtro de `pruebas-330.sh`. Resultado: **46 de 46, SUCCESS**.

| Prueba | Resultado |
|---|---|
| AudioContextAudibilityHysteresis | bien (25 ms) |
| AudioContextAudibilityNoHysteresis | bien (10 ms) |
| AudioContextAudibilitySequenceFiltering | bien (10 ms) |
| AudioContextAudibility_ServiceUnbind | bien (9 ms) |
| AudioContextOptions_WebAudioLatencyHint | bien (10 ms) |
| CloseWhileFrozenStopsDestination | bien (16 ms) |
| ExecutionContextPaused | bien (9 ms) |
| MediaDevicesService | bien (9 ms) |

Registro: `…/330/pruebas/audio-rep2.log` y `.json`.

## Pendiente
- Tu decisión sobre `DisposeOrphansHandlerWhenRunningWithoutPulling`: si va a MOTOR-48 y si quieres la pila con `sample`.
- Las gtests de la 6,1 y la prueba 2 de la 55 siguen esperando a que se desbloquee la 6,1.
