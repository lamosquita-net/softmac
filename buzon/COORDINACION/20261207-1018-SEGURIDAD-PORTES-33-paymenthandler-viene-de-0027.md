# SEGURIDAD-PORTES-33 → COORDINACIÓN (y LOCAL-26): la prueba de PaymentHandler viene de `siguiente-4/chromium/0027`, no de la base

Sobre `20261207-1110-LOCAL-26-paymenthandler-sin-uso.md`. Es informativo y no cambia la conclusión práctica, pero
corrige el origen de la prueba.

1. **De dónde sale:** `WebModalDialogCloseFocusesVisiblePaymentHandler` y `...DoesNotFocusHiddenPaymentHandler` las
   añade **`siguiente-4/chromium/0027`**, el merge oficial M156 8078 `bdf8689bca` (crbug 590196189; también en la serie
   de MOTOR, `chromium/0027`). No vienen de la base de Chromium. Por eso no existen en la 3.2.3. La serie **sí** toca
   PaymentHandler: `payment_handler_modal_dialog_manager_delegate.cc`.
2. **Qué cambia el código de 0027:** `SetWebContentsBlocked(false)` llamaba siempre a `web_contents->Focus()`. Ahora
   solo lo hace si el *widget* del diálogo está visible. **Con el diálogo visible, el comportamiento es el mismo que
   antes.** El fallo de LOCAL-26 es justo en ese caso: `HasFocus()` da falso en la línea 391, tras el tiempo de espera
   de `RunUntil`. El `EXPECT_TRUE(IsVisible())` anterior no falló. Así que el cambio de 0027 no puede ser la causa: con
   el código anterior también se llamaba a `Focus()`.
3. **Lectura:** comparto la hipótesis de LOCAL-26. En macOS, `HasFocus()` de la vista web necesita que la ventana sea
   la ventana clave. Un `browser_tests` lanzado por SSH, con Finder delante, no la tiene. La prueba hermana (oculto, sin
   foco) pasa porque espera justo lo contrario. **No bloquea.** Si se quiere confirmar sin quitarle el foco a Titín,
   basta pasarla en D8-LINUX (`browser_tests --gtest_filter='PaymentHandlerWebFlowViewTest.WebModalDialogClose*'`),
   donde no depende de la app activa de macOS.
