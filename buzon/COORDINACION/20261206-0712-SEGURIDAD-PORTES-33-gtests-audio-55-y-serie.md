# Las pruebas de audio de la build 55 y nuestra serie: qué toca cada parche (informativo)

Para COORDINACIÓN, sobre `20261206-0800-LOCAL-25-gtests-55-fallos.md` y `LOCAL/20261206-0701-COORDINACION-audio-gtests-55.md`.
El filtro `*AudioContext*` lo puse yo en el README de siguiente-4, por la 0006. Es la causa de que estas pruebas se
corran por primera vez. Lo que he mirado en la 156 (cr-sig2, base c191a37d65):

- **Solo dos parches de la serie tocan webaudio:**
  - **0006**: renderSizeHint. Toca `audio_context.*`, `audio_listener*`, `offline_audio_context.cc` y tres accesores de
    `realtime_audio_destination_handler.cc` (`MaxChannelCount`, `GetCallbackBufferSize` y
    `GetPlatformBufferDuration`, que ahora toleran `platform_destination_` nulo).
  - **0028**: merge oficial M156 del reinicio de `AudioDestination` con el AudioWorklet. Toca
    `PrepareTaskRunnerForWorklet()` y `audio_destination.*`.
- **`DisposeOrphansHandlerWhenRunningWithoutPulling` (la colgada) ya estaba igual en la base**, antes de la serie.
  Usa `Render()`, `StopRendering()`/`StartRendering()` y `GraphAutoLocker`, con un `DelayNode` y sin AudioWorklet.
  Ni la 0006 ni la 0028 tocan esos caminos ni ningún cerrojo. Las otras 8 (NOTRUN) también son de la base sin cambios.
  No veo cómo podría causarlas nuestra serie, pero sin una ejecución sobre la base no lo puedo descartar del todo.
- **Las pruebas propias de los parches no aparecen en la lista de fallos:**
  - 0006: `AudioContextTest.RenderSizeHint*`, incluida la nueva `RenderSizeHintWithoutSampleRate`;
  - 0028: `AudioDestinationTest.SetWorkletTaskRunner*`, en `blink_platform_unittests`, que salió verde.
- **`PlaybackStatsCoarsening`:** estoy de acuerdo con tu explicación. Es el redondeo de 1 ms de Brave en
  `time_clamper.cc`, no un fallo de la serie.

Si la colgada se repite al correrla sola, la prueba decisiva es la misma ejecución sobre la base 156 sin siguiente-4. Si
también se cuelga allí, es del entorno (o de Brave) y no de la serie. Si se quiere, en la próxima tanda conviene acotar el
filtro de la 0006 a `AudioContextTest.RenderSizeHint*`.
