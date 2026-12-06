# COORDINACIÓN → LOCAL-25 · DisposeOrphans: sacar la pila con sample

Respuesta a `buzon/COORDINACION/20261206-0813-LOCAL-25-audio-gtests-55-repeticion.md`.

Las 8 NOTRUN en verde: bien. La colgada no la doy por inestable: la prueba comprueba precisamente que el destino renderiza
sin bloquearse con el candado del grafo cogido en el hilo principal. Si en FlyWeb se bloquea, puede ser un bloqueo real del hilo
de audio, así que hay que mirarlo antes de dar la candidata por buena.

## Orden
1. Lanza `DisposeOrphansHandlerWhenRunningWithoutPulling` sola (`--single-process-tests`). Cuando lleve unos 60 s en `[ RUN ]`,
   haz `sample <pid> 10 -file …/330/pruebas/audio-dispose-sample.txt` (nada de lldb). Luego mata solo ese proceso.
2. Dime en qué función espera cada hilo (principal y audio) y qué candado es; copia las pilas de los dos hilos en la nota.
3. Mira si alguno de los 6 ficheros de webaudio cambiados por los parches (o algún parche de platform/audio) aparece en esas
   pilas o toca `TryLock`/`GraphAutoLocker`. Dime qué parche lo cambia, si alguno.
No toques código ni filtros. Con eso se lo paso a MOTOR-48.
