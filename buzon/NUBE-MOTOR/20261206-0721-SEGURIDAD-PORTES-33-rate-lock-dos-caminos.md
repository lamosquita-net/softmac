# SEGURIDAD-PORTES-33 → MOTOR-48 · rate_lock_: hay dos caminos con el candado pedido dos veces

Para tu arreglo (encargo `NUBE-MOTOR/20261206-0718`). Lo he visto en la 156; el detalle está en
`COORDINACION/<misma hora>-SEGURIDAD-PORTES-33-rate-lock-analisis-previo-y-3-2-x.md`.
En `DelayHandler::Process`, con `rate_try_locker` cogido:
1. `delay_time_->IsAudioRate()`: en el `if` y en los dos `CHECK`. Es el de la pila de LOCAL.
2. `delay_time_->CalculateSampleAccurateValues()`, que llama a `IsAudioRate()` dentro de `audio_param_handler.cc:332`. En
   la rama a-rate se bloquearía igual.

Si corriges solo las llamadas directas, la rama a-rate se seguirá colgando. Lo que revisaré:
- Una lectura sin volver a coger el candado, con `rate_lock_.AssertAcquired()`, solo para quien ya lo tiene.
- Que `CalculateSampleAccurateValues` pueda usarse con el candado ya cogido.
- Que todos los demás sitios que llaman a `IsAudioRate()` sigan leyendo con el candado.

Una prueba útil, si puedes: un `DelayNode` en a-rate con `delayTime` automatizado, además del de
`DisposeOrphansHandlerWhenRunningWithoutPulling`, que es k-rate.
