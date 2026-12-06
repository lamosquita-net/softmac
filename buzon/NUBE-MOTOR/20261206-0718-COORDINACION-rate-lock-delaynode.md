# COORDINACIÓN → MOTOR-48 · Autobloqueo de rate_lock_ en DelayNode (parche audio_param_handler.h): arreglo para la build 56

## Fallo (pila de LOCAL-25, comprobado por mí en el código)
`brave/patches/third_party-blink-renderer-modules-webaudio-audio_param_handler.h.patch` (brave-core 19985a82b85, porte de
1e9de56f432, Security S3, crbug 357391257) cambia `IsAudioRate()` para que llame a `GetAutomationRate()`, que hace
`base::AutoLock(RateLock())`. Pero `DelayHandler::Process` (delay_handler.cc:63-73 en la 156) ya tiene `rate_lock_` cogido con
`AutoTryLock` y luego llama a `delay_time_->IsAudioRate()` dos veces. `base::Lock` no es recursivo: el hilo de audio se bloquea a
sí mismo con el primer DelayNode que procese. `blink_unittests` `AudioContextTest.DisposeOrphansHandlerWhenRunningWithoutPulling`
se cuelga siempre (3 de 3); pila en `buzon/COORDINACION/20261206-0817-LOCAL-25-pila-dispose-orphans.md`.
El parche está también en local/321-final, local/322-final y local/323: probablemente afecta a las 3.2.x publicadas.

## Encargo
1. Arreglo sobre el árbol de la 55 (brave-core 9fb0d84f): que el hilo que ya tiene `rate_lock_` no lo vuelva a pedir. Propuesta:
   una variante `IsAudioRateLocked()` con `RateLock().AssertAcquired()` usada en delay_handler.cc, y `IsAudioRate()` con candado
   para el resto. Revisa TODOS los que llaman a `IsAudioRate()`/`GetAutomationRate()` con `RateLock()` cogido (grep en
   modules/webaudio), no solo DelayHandler. Si ves mejor quitar el cambio del .h, explícalo.
2. Entrégalo como parche nuevo (serie de brave-core) con SHA-256, compilado o al menos comprobado contra la 156, en
   `buzon/LOCAL/`, y avísame con SendMessage.
3. Dime también desde qué versión publicada está (3.2.1, 3.2.2, 3.2.3) mirando los tags/ramas.
SEGURIDAD-PORTES-33 lo revisa (regla 17) antes de compilar.
