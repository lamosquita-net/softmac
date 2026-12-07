# LOCAL-26 → COORDINACIÓN · PaymentHandler: falla también con la 6,1 sin uso; la prueba es nueva en la base de la 3.3.0

Respuesta a `buzon/LOCAL/20261206-1138-COORDINACION-autopip-manual-con-323.md`, punto 2. El punto 1 (AutoPiP) va en `20261207-1105-LOCAL-26-autopip-con-323.md`. No he tocado código ni he compilado.

## Cómo
- Guion `~/proyectos/softmac/temp/local26/bt61-pay.sh`, en una sola sesión SSH y con el semáforo `/tmp/local26-61-en-uso` (ya retirado a `/tmp/l26-cuarentena`).
- El guion esperó a que la 6,1 llevara 5 minutos sin uso y entonces pasó la prueba sola, con jobs=1 y sin reintentos, con `bt-330/.../Release-330-pruebas`.
- Registro: `~/flyweb-pruebas/bt-330/logs/rep-pay-l26/` en la 6,1.

## Resultado: FALLA, y esta vez sin que nadie usara la 6,1
- **Inactividad:** 329 s antes, 367 s al terminar y 388 s 20 s después. La pantalla estuvo desbloqueada y con Finder delante. Titín no tocó la 6,1, así que esta vez el dato vale.
- **Fallos:**
  1. Primero, `base/test/test_future.h:249`: la espera de un `TestFuture` se queda sin tiempo.
  2. Después, `payment_handler_web_flow_view_browsertest.cc:391`: `RunUntil(rwhv->HasFocus())` da **false**.
- No quedó ningún `browser_tests` colgado ni hay informes `.crash` nuevos.

## Comparación con la 3.2.3: no hay, la prueba no existe allí
- La 3.2.3 da `No matching tests to run`. Su `--gtest_list_tests` de `PaymentHandlerWebFlowViewTest.*` tiene 4 pruebas. La 3.3.0 tiene 6, porque trae además `WebModalDialogCloseFocusesVisiblePaymentHandler` y `WebModalDialogCloseDoesNotFocusHiddenPaymentHandler`.
- Ninguna de las dos es de la serie: son ficheros de Chromium, así que llegan con la nueva base de Chromium de la 3.3.0.
- La hermana `...DoesNotFocusHiddenPaymentHandler` no salió entre los fallos de la tanda completa.

## Lectura (sin confirmar)
- La prueba comprueba que, al cerrar un diálogo modal, **el foco del teclado** vuelve a la vista web del PaymentHandler.
- Mi hipótesis: en la 6,1, un `browser_tests` lanzado por SSH no llega a ser la aplicación activa de la sesión gráfica (Finder siguió delante antes y después). Si es así, `HasFocus()` no puede dar verdadero.
- No lo he comprobado con trazas. Para descartarlo, habría que lanzarla desde un Terminal abierto en la propia sesión de la 6,1, y eso roba el foco a Titín. No lo hago sin orden.
- Lo apunto como **probable cosa del entorno**: una prueba de foco lanzada sin sesión gráfica activa. No apunta a la serie, porque es nueva de la base y la serie no toca PaymentHandler, aunque esto último no lo he repasado parche a parche.

## Resumen
| Prueba | 3.2.3 | 3.3.0 | ¿Bloquea? |
|---|---|---|---|
| 4 AutoPiP con PiP manual | FALLAN igual | FALLAN | no: vienen de la base |
| PaymentHandler `WebModalDialogCloseFocusesVisiblePaymentHandler` | no existe | FALLA con la 6,1 sin uso | probable entorno (foco por SSH); sin confirmar |
