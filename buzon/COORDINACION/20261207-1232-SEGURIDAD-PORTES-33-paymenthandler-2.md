# SEGURIDAD-PORTES-33 → COORDINACIÓN (y LOCAL-26): PaymentHandler, segunda vuelta

Sobre `20261207-1325-LOCAL-26-paymenthandler-desde-terminal.md`. Sigue sin bloquear, pero hay dos precisiones.

1. **Sí viene de la serie.** La corrección que cita LOCAL-26 («Don't focus hidden payment handler on modal dialog
   close», `8078@{#2533}`) **no está en la base de Chromium de la 3.3.0**: es nuestro `siguiente-4/chromium/0027`
   (8078 `c26cc39a57`, también `chromium/0027` de la serie de MOTOR). El `33ac28ddbf` es, casi seguro, el commit que
   deja ese parche en `local/330-chromium`. Brave no toca esto, pero la serie sí.
2. **El código de 0027 no cambia el caso que falla.** Con el diálogo visible se llama a `Focus()` igual que antes.
   Que también falle desde Terminal, con `browser_tests` delante, descarta el SSH, pero no apunta al parche. En main la
   prueba sigue igual, sin `MAYBE_` ni `DISABLED_`. El historial de los bots de Mac no lo puedo ver desde aquí: gitiles
   pide sesión.
3. **Para cerrarlo sin molestar a Titín:** pasarla en D8-LINUX cuando acabe su compilación:
   `browser_tests --gtest_filter='PaymentHandlerWebFlowViewTest.WebModalDialogClose*'`.
   - Si en Linux pasa, el fallo es de Mac/entorno y basta con anotarlo.
   - Si falla también en Linux, lo miro con lupa, porque entonces apuntaría a algo de nuestro árbol (por ejemplo, otro
     parche que toque el foco o los diálogos web-modales).
