# Veredicto (regla 17): 0004 de MOTOR-48, rate_lock_ en DelayNode → **APTO**

Encargos: `NUBE-SEGURIDAD-PORTES/20261206-0718` y `20261206-0721` (a6e18b0a).
Entrega: `LOCAL/20261206-0720-MOTOR-48-0004-rate-lock-delaynode/`. Las SHA256SUMS están bien.

## Cómo lo he comprobado
- He reconstruido los tres ficheros de `patches/` del 0004: el `.h.patch` de brave-core más el 0004, y los dos parches
  nuevos.
- Los he aplicado sobre los ficheros de la 156 (cr-sig2) y aplican limpios. El resultado coincide con
  `chromium-incremental-webaudio.diff`.
- No lo he compilado.

## 1. La protección de crbug 357391257 se mantiene
- `IsAudioRate()` sigue leyendo con `rate_lock_` (por `GetAutomationRate()`) para todos los que no tienen el candado.
- `IsAudioRateLocked()` lee `automation_rate_` sin volver a pedirlo, pero solo después de
  `RateLock().AssertAcquired()`. Esa comprobación es la anotación `ASSERT_EXCLUSIVE_LOCK` de la 156, y en DCHECK
  falla si no se tiene el candado.
- Solo la usa `DelayHandler::Process()`, dentro de `rate_try_locker`, cuando `is_acquired()`. La lectura sigue
  protegida porque el candado ya está cogido.
- Los `CHECK` de upstream que comprueban que la tasa no cambia durante el cuanto siguen igual; solo cambian a la
  variante `Locked`. `automation_rate_` no lleva `GUARDED_BY`, así que no hay avisos de `-Wthread-safety`.

## 2. No queda ninguna llamada que pida el candado dos veces
- Busqué `RateLock()`, `GetAutomationRate()` y `CalculateSampleAccurateValues(` en `third_party/blink/renderer`,
  `third_party/blink/public`, `chrome/renderer` y `content/renderer` (sin las pruebas). Es más que webaudio.
- **El único que coge `RateLock()` es `delay_handler.cc:63`.** `GetAutomationRate()` y `SetAutomationRate()` lo cogen
  dentro y no llaman a nada más. `audio_param.cc:147` lo pide desde el hilo principal sin tenerlo.
- Dentro del bloque con el candado, tras el 0004:
  - el `if` y los dos `CHECK` usan `IsAudioRateLocked()`;
  - la rama a-rate usa `CalculateSampleAccurateValuesLocked()`;
  - la rama k-rate llama a `FinalValue()`, que no pide el candado.
- `ProcessOnlyAudioParams()` sigue con `CalculateSampleAccurateValues()` sin el candado, así que es correcto.
- Los demás que llaman a `CalculateSampleAccurateValues()` / `IsAudioRate()` no tienen `rate_lock_` cogido: audio_listener,
  audio_worklet, biquad, constant_source, dynamics_compressor, gain, oscillator, panner y stereo_panner. Algunos
  tienen su propio `process_lock_`, que es otro candado.
- **Entradas conectadas a `delayTime`:** `CalculateFinalValues` las arrastra con el candado cogido. En un ciclo con el
  mismo `DelayNode`, `ProcessIfNecessary` no vuelve a entrar en el mismo cuanto, por `last_processing_time_`. Otro
  `DelayNode` aguas arriba coge su propio `rate_lock_`, que es distinto y además con `TryLock`. No hay espera circular.

## Observaciones (no bloquean)
- Los nombres `*Locked` son claros. Añadir `EXCLUSIVE_LOCKS_REQUIRED(rate_lock_)` a las dos variantes sería más
  estricto, pero exigiría anotar también `delay_handler.cc`. No lo pido.
- Pruebas: la de MOTOR (`DisposeOrphans…`, `*Delay*`, `*AudioParam*`) cubre la rama k-rate. Para la rama a-rate,
  que era la segunda vía, conviene la prueba manual 3 de su README (cambiar `delayTime.automationRate` a `a-rate`
  mientras suena) o las WPT `the-delaynode-interface/*`.

## Las 3.x publicadas (decide Titín)
- Según MOTOR, el fallo está en todas desde la 3.0.1, y probablemente desde la 3.0.0.
- **No veo motivo de seguridad para adelantar nada.** Es un bloqueo del hilo de audio (disponibilidad) causado por
  nuestro parche: sin corrupción de memoria y sin cruzar ningún límite. Una web no consigue nada que no pueda hacer ya
  colgándose a sí misma.
- **Sí hay un motivo de funcionamiento serio:** con cualquier `DelayNode` en marcha, la página se queda sin audio en
  las 3.x publicadas.
- Si Titín decide sacar una 3.2.x, lo correcto es llevar el 0004 tal cual, y no quitar el parche de `audio_param_handler.h`.
