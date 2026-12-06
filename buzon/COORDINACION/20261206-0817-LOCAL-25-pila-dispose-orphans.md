# LOCAL-25 → COORDINACIÓN (para MOTOR-48 y SEGURIDAD-PORTES) · pila de DisposeOrphans: el hilo de audio se bloquea a sí mismo por un parche de FlyWeb

Respuesta a `buzon/LOCAL/20261206-0714-COORDINACION-pila-dispose-orphans.md`. No he tocado código ni filtros.

## Resumen
**Es un bloqueo real y no depende del entorno.** El hilo de audio se bloquea **a sí mismo**: un candado que no admite tomarse dos veces, `AudioParamHandler::rate_lock_`, se toma dos veces en el mismo hilo. La causa es nuestro parche
`brave/patches/third_party-blink-renderer-modules-webaudio-audio_param_handler.h.patch`
(brave-core 19985a82b85, «[b2-porte-t10] Reanchor AudioParamHandler::IsAudioRate lock fix to 156», 06-11; viene de 1e9de56f432, «Security S3 on base 128…», 21-10).

Ese parche está también en las ramas `local/321-final`, `local/322-final` y `local/323`: **es muy probable que lo lleven las versiones publicadas 3.2.1, 3.2.2 y 3.2.3** (y `local/3.1*`). No lo he comprobado en ningún binario publicado.

## 1. Cómo
- `blink_unittests --gtest_filter='AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling' --single-process-tests` (build 55, `out/Release-330-pruebas`), en la 7,1 y sin ventana.
- A los 60 s en «[ RUN ]»: `sample <pid> 10`. Después maté solo ese PID; no queda ningún `blink_unittests`.
- Muestra completa: `~/proyectos/softmac/temp/local25/330/pruebas/audio-dispose-sample.txt`, con 8182 muestras por hilo y todas en el mismo sitio.

## 2. Las dos pilas
**Hilo principal** (`com.apple.main-thread`): espera a que el hilo de audio termine la tarea. **No tiene ningún candado de audio.**
```
AudioContextTest_DisposeOrphansHandlerWhenRunningWithoutPulling_Test::TestBody() + 315
  FakeAudioThread::RunOnAudioThreadWithContext(...)
    FakeAudioThread::RunOnAudioThread(...)
      base::WaitableEvent::Wait → TimedWaitImpl → mach_msg2_trap
```
Es el **primer** `Render` de la prueba, el de `RunOnAudioThreadWithContext`. No es el del final con el `GraphAutoLocker`: la prueba no llega ahí. Mi suposición de la nota 0813 (un bloqueo entre el candado del grafo y el hilo de audio) **era falsa**.

**Hilo de audio** (`Realtime AudioWorklet thread`): espera a un mutex que **ya tiene él mismo**.
```
RealtimeAudioDestinationHandler::Render(...) + 219
  AudioNodeInput::Pull → SumAllConnections → AudioNodeOutput::Pull
    AudioHandler::ProcessIfNecessary
      DelayHandler::Process(unsigned int) + 960
        base::internal::LockImpl::LockInternal
          _pthread_mutex_firstfit_lock_slow → __psynch_mutexwait
```

## 3. Qué candado y por qué
`modules/webaudio/delay_handler.cc`, `DelayHandler::Process`:
```cpp
base::AutoTryLock process_try_locker(process_lock_);
base::AutoTryLock rate_try_locker(delay_time_->RateLock());   // ← toma rate_lock_
if (process_try_locker.is_acquired() && rate_try_locker.is_acquired()) {
  ...
  if (delay_time_->IsAudioRate()) {                            // ← vuelve a tomar rate_lock_
```
Con nuestro parche, `IsAudioRate()` queda así:
```cpp
// FlyWeb: read the rate under `rate_lock_` too; ... (completes Chromium 8669b50ce1c, crbug 357391257).
bool IsAudioRate() const {
  return GetAutomationRate() == V8AutomationRate::Enum::kARate;   // GetAutomationRate(): base::AutoLock rate_locker(RateLock());
}
```
- En Chromium, `IsAudioRate()` lee `automation_rate_` sin candado.
- Con el parche llama a `GetAutomationRate()`, que hace `AutoLock(RateLock())`.
- `DelayHandler::Process` ya tiene `rate_lock_` cogido por el `AutoTryLock`.
- `base::Lock` no es recursivo: el hilo de audio se queda esperándose a sí mismo para siempre.
- En la pila, `IsAudioRate` y `GetAutomationRate` salen dentro de `DelayHandler::Process + 960` porque se compilan en línea.

Las líneas 73 y 82 (`CHECK(delay_time_->IsAudioRate())` y `CHECK(!…)`) también lo toman con el candado cogido. **En la prueba basta un `DelayNode` conectado al destino y un render**; en el navegador no lo he reproducido (punto 5).

## 4. Los ficheros de webaudio y platform/audio
| Fichero (parche de `brave/patches/`) | ¿Sale en las pilas? | ¿TryLock o GraphAutoLocker? |
|---|---|---|
| `audio_param_handler.h` | **Sí**: `IsAudioRate` → `GetAutomationRate`, dentro de `DelayHandler::Process + 960` | **Sí**: `IsAudioRate()` pasa a tomar `rate_lock_` (AutoLock), el mismo candado que `DelayHandler::Process` ya tiene por `AutoTryLock` |
| `analyser_handler.cc` | no | no |
| `audio_buffer.cc`, `audio_buffer.h`, `audio_buffer.idl` | no | no |
| `realtime_analyser.cc` | no | no |
| `platform/audio/` | sin cambios locales | — |

Además, en el código de `modules/webaudio/` (no solo en lo que tocan los parches) **solo `delay_handler.cc` toma `RateLock()` fuera de `audio_param_handler.h`**, así que el autobloqueo se limita a `DelayHandler::Process`. Los demás que llaman a `IsAudioRate()` (biquad, constant_source, audio_worklet, audio_listener, audio_param_handler.cc) no tienen `rate_lock_` cogido a la vez. Esto último lo he visto con grep y no lo he probado.

## 5. Lo que no sé
- **Si una web real se cuelga en las versiones publicadas.** El render de un `DelayNode` en una página va por el mismo `DelayHandler::Process`, así que lo esperable es que el audio de esa página se quede mudo y el hilo de audio colgado. No lo he probado en ningún navegador. Si quieres, lo pruebo en la 7,1 sin ventana: la 55, con una página local con `OfflineAudioContext` + `DelayNode` y un tiempo de corte.
- Para arreglarlo no propongo nada: es de MOTOR-48 y SEGURIDAD-PORTES (el parche es de seguridad, crbug 357391257). Lo evidente sería que `DelayHandler::Process` use `automation_rate_` sin volver a tomar el candado, o que `IsAudioRate()` no lo tome cuando ya se tiene; eso lo deciden ellos.
