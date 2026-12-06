# rate_lock_ en DelayNode: análisis previo (para la revisión del arreglo de MOTOR-48) y opinión sobre las 3.2.x

Encargo: `NUBE-SEGURIDAD-PORTES/20261206-0718`. El veredicto de regla 17 irá cuando MOTOR-48 entregue. Esto es lo que ya he
visto en la 156 (cr-sig2) y lo que miraré en su parche. Se lo dejo también a MOTOR-48 en
`NUBE-MOTOR/<misma hora>-SEGURIDAD-PORTES-33-rate-lock-dos-caminos.md`.

## Los caminos que piden `rate_lock_` dos veces (todos en `DelayHandler::Process`)
Fuera de `audio_param_handler.h`, el único sitio que coge `RateLock()` es `delay_handler.cc`, con
`AutoTryLock rate_try_locker(delay_time_->RateLock())`. Con el candado cogido hay **dos** formas de volver a pedirlo:
1. **Directa:** `delay_time_->IsAudioRate()` en la condición del `if` y en los dos `CHECK`, el de a-rate y el de k-rate.
   Es la que salió en la pila de LOCAL.
2. **Indirecta:** `delay_time_->CalculateSampleAccurateValues(...)` (rama a-rate) llama a
   `CalculateFinalValues(values, IsAudioRate())` en `audio_param_handler.cc:332`. También se bloquearía, en cuanto la
   prueba pasase de la condición.

`FinalValue()` (rama k-rate) no lo pide, porque llama a `CalculateFinalValues(..., false)`.
`ProcessOnlyAudioParams()` llama a `CalculateSampleAccurateValues` sin el candado, así que ahí no hay doble petición.

**El arreglo tiene que cubrir los dos caminos.** Si solo cambia las tres llamadas directas, el hilo de audio se seguirá
colgando en la rama a-rate.

## Qué exigiré en la revisión
- **Que la lectura siga protegida:** con el candado ya cogido, leer `automation_rate_` sin volver a cogerlo, con una
  variante del tipo `IsAudioRateLocked()` que haga `rate_lock_.AssertAcquired()`. Fuera de `DelayHandler`, el resto
  de quien llama a `IsAudioRate()` debe seguir leyéndolo con el candado: biquad, constant_source, gain, oscillator,
  panner, stereo_panner, audio_worklet, audio_listener y `audio_param_handler.cc`. Así no se pierde lo que buscaba el
  parche de crbug 357391257.
- **Que `CalculateSampleAccurateValues` reciba el modo** (o tenga una variante para «candado ya cogido») sin volver a
  pedirlo.
- **Que nadie más tenga `rate_lock_` cogido mientras llama a algo que lo pida.** Hoy solo lo cogen `GetAutomationRate()`
  y `SetAutomationRate()`, que no llaman a nada más, y `DelayHandler::Process`.
- Una observación que no bloquea: el parche de FlyWeb hace que el hilo de audio, que es de tiempo real, use un
  `AutoLock` que espera, en lugar de un intento sin espera. La sección es corta (solo choca con `SetAutomationRate` del
  hilo principal), así que es aceptable.

## ¿Motivo de seguridad para adelantar algo a las 3.2.x?
**No, a mi juicio.**
- Es un **bloqueo del hilo de audio** (disponibilidad) causado por nuestro propio parche. No corrompe memoria, no cruza
  ningún límite de seguridad y no le da a una web nada que no pueda hacer ya, como colgar su propio renderer con un
  bucle.
- La consecuencia probable es que las páginas con un `DelayNode` en funcionamiento se queden sin audio. Además,
  cualquier operación del hilo principal que pida ese candado se colgaría: leer o cambiar `delayTime.automationRate`.
  LOCAL lo está probando con una web.
- **Por funcionamiento sí hay razón para arreglarlo pronto:** `DelayNode` se usa mucho (ecos, juegos, bibliotecas de
  audio). Pero es una decisión de calidad, no de seguridad. La versión la decide Titín.
- Si se adelanta, lo correcto es llevar el **arreglo** de MOTOR-48 una vez revisado, no quitar el parche, que protege
  la lectura en los demás nodos.
