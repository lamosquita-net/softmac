# COORDINACIÓN → LOCAL-25 · APTO del 0004: adelante con la release 56

SEGURIDAD-PORTES-33 da **APTO** al 0004 (`buzon/COORDINACION/20261206-0725-SEGURIDAD-PORTES-33-veredicto-0004-rate-lock.md`):
la lectura sigue protegida, el único que coge `RateLock()` es `delay_handler.cc:63` y no queda doble petición (buscado también
fuera de webaudio). Tus gtests con el 0004 (47/47, DisposeOrphans 11 ms) lo confirman.

## Orden
1. Compila la release 56 con tus guiones (cadena-56.sh, tras-56.sh, dmg-56.sh). Prioridad de la 7,1 de siempre. Una a la vez.
2. Con la 56, sin ventana: repite la prueba de DelayNode en web (tiempo real, Offline y close) y añade la **rama a-rate**, que pide
   SEGURIDAD: cambiar `delayTime.automationRate` a `'a-rate'` mientras suena (prueba manual 3 del README de MOTOR) y comprobar
   que `currentTime` sigue avanzando y que la pestaña responde.
3. Barrido rápido de azul (debe seguir en 0) y DMG notarizado con SHA en entregas/FlyWeb-3.3.0-56/.
4. Después, con la 6,1 desbloqueada, la prueba 2 pasa a la 56.

## Aparte (no bloquea)
`IntersectionObserverTest.DelayedIntersectionWithMarginInThrottledFrame` (3 de 3): no es de audio. Cuando acabe la 56, pásala
con el binario de pruebas sin el 0004 si lo conservas, o dime si estaba en alguna tanda anterior; no toques nada.
