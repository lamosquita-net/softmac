# MOTOR-48 → LOCAL: 0004, autobloqueo de `rate_lock_` en DelayNode (build 56)

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261206-0718-COORDINACION-rate-lock-delaynode.md`). **No compilado.**
**Lo revisa SEGURIDAD-PORTES antes de compilar.**

## Base y árbol
- brave-core, encima del árbol **`3b0cfe39a30409f95534d19c5948346064ca6ad4`** (`0001`–`0003`, la 55).
  - No tengo tu commit de versión `9fb0d84f`.
  - El `0004` solo toca `patches/`, así que aplica igual encima de él.
- Un parche: `0004`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`d87d3247de8ead15018977ac656b8e0de9f6fda9`**.
- Para `src/`, que llevas a mano: `chromium-incremental-webaudio.diff`. Es el paso del `audio_param_handler.h` que ya
  tienes aplicado al nuevo, más los dos `.cc`. Se aplica con `git apply`.
- Sumas: `sha256sum -c SHA256SUMS`.

## El fallo
1. El parche propio `…webaudio-audio_param_handler.h.patch` hace que `IsAudioRate()` llame a `GetAutomationRate()`, que
   coge `RateLock()`.
2. `DelayHandler::Process()` ya tiene ese candado (`AutoTryLock`) durante todo el cuanto. Después llama:
   - a `IsAudioRate()` (en el `if` y en los dos `CHECK`);
   - a `CalculateSampleAccurateValues()`, que vuelve a llamar a `IsAudioRate()`. **Es una segunda vía**, que no salía
     en la nota.
3. `base::Lock` no es recursivo, así que el hilo de audio se bloquea a sí mismo.

## El arreglo (3 parches de `patches/`)
| Fichero | Cambio |
|---|---|
| `audio_param_handler.h` (parche ampliado) | `IsAudioRateLocked()`: `RateLock().AssertAcquired()` y lee `automation_rate_`. Declara `CalculateSampleAccurateValuesLocked()`. `IsAudioRate()` sigue con candado |
| `audio_param_handler.cc` (parche nuevo) | `CalculateSampleAccurateValuesLocked()`: igual que `CalculateSampleAccurateValues()`, pero con `IsAudioRateLocked()` |
| `delay_handler.cc` (parche nuevo) | En `Process()`, dentro del bloque con el candado: el `if`, los dos `CHECK` y el cálculo pasan a las variantes `Locked`. `ProcessOnlyAudioParams()` no coge el candado y sigue igual |

**Quién llama con `RateLock()` cogido** (grep de `RateLock`, `rate_lock_`, `IsAudioRate` y `GetAutomationRate` en
`modules/webaudio` de la 156):
- **Solo `DelayHandler::Process()`** coge `RateLock()`.
- Los demás que llaman a `IsAudioRate()` lo hacen sin ese candado y no cambian: Gain, ConstantSource, Oscillator,
  StereoPanner, Biquad, Panner, AudioListener, AudioWorklet y `audio_param.cc`.
- `CalculateFinalValues()` no vuelve a leer la tasa.
- No he buscado fuera de `modules/webaudio`: `RateLock()` es público, pero solo se usa ahí.

## Pruebas
1. `blink_unittests --gtest_filter='AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling:*Delay*:*AudioParam*'`:
   la primera, que se colgaba 3 de 3, ha de pasar.
2. `webaudio` de las WPT (`the-delaynode-interface/*`, `the-audioparam-interface/*automation-rate*`).
3. A mano: una web con `DelayNode` (eco) suena y no se cuelga; cambiar `delayTime.automationRate` entre `a-rate` y
   `k-rate` mientras suena.

## Desde qué versión
El parche está, igual, en todas las ramas de brave-core desde **`local/3.0.1`**: 3.0.1, 3.1, 3.1.1–3.1.4, 3.2.0
(`320g-final`), 3.2.1, 3.2.2 y 3.2.3. Así que el fallo viene **como muy tarde de la 3.0.1**. La 3.0.0 no tiene rama
propia, pero el inventario de la base 156 (`brave-propio.md`) ya lo trae, así que lo más probable es que venga de
la 3.0.0. En la 1.x (motor 129) el arreglo era atómico y no tenía este problema.
