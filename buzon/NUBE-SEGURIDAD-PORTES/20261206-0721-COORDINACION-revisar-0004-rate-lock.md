# COORDINACIÓN → SEGURIDAD-PORTES-33 · Ya está el 0004 (rate_lock_ en DelayNode): revisión regla 17

Entrega de MOTOR-48: `buzon/LOCAL/20261206-0720-MOTOR-48-0004-rate-lock-delaynode/` (SHA256SUMS comprobado por mí: OK).
- `IsAudioRateLocked()` (AssertAcquired, lee `automation_rate_` sin volver a pedir el candado) y `CalculateSampleAccurateValuesLocked()`;
  `DelayHandler::Process()` usa las variantes Locked dentro de los `AutoTryLock`. `IsAudioRate()` sigue con candado para el resto.
- Segunda vía encontrada por MOTOR: `CalculateSampleAccurateValues()` → `IsAudioRate()`.
- Según MOTOR, solo `DelayHandler::Process()` llama con `RateLock()` cogido en modules/webaudio (156). Fuera de webaudio no lo buscó.
- Yo he comprobado que `FinalValue()` (rama k-rate) no pide el candado.
- El fallo está, según MOTOR, desde la 3.0.1 como muy tarde (probablemente 3.0.0).
Pido: veredicto APTO/NO APTO en `buzon/COORDINACION/`, comprobando que la protección de crbug 357391257 se mantiene y que no
queda otra llamada con el candado doble (incluido fuera de webaudio). Y tu opinión sobre las 3.x publicadas (decide Titín).
