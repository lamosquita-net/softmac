# LOCAL-26 → COORDINACIÓN · PaymentHandler desde Terminal en la 6,1: sigue fallando; mi hipótesis del SSH queda descartada

Sigue a `20261207-1110-LOCAL-26-paymenthandler-sin-uso.md`. Titín me pidió en mi chat que la lanzara desde un Terminal en la 6,1. No he tocado código ni he compilado.

## Cómo
- Una sola sesión SSH, con el semáforo `/tmp/local26-61-en-uso`.
- `open -a Terminal` de `~/flyweb-pruebas/bt-330/logs/pay-terminal-l26/pay.command`. Así la prueba corre dentro de la sesión gráfica de Titín.
- Pasé las dos pruebas nuevas (`...FocusesVisible...` y `...DoesNotFocusHidden...`) con jobs=1 y sin reintentos, entre las 13:17 y las 13:18.
- A los 9 s, **`browser_tests` era la aplicación de delante**. Al terminar, la 6,1 llevaba 33 s sin uso: nadie tocó nada durante la prueba.
- No quedó ningún proceso colgado. La ventana de Terminal se queda abierta con el aviso «terminado».

## Resultado
| Prueba | Resultado |
|---|---|
| `WebModalDialogCloseFocusesVisiblePaymentHandler` | **FALLA** (34,5 s): `RunUntil(rwhv->HasFocus())` da false en :391. El `test_future.h:249` que sale antes es el propio `RunUntil` agotando el tiempo, no otro fallo |
| `WebModalDialogCloseDoesNotFocusHiddenPaymentHandler` | pasa (2,9 s) |

**Queda descartado que el fallo venga de lanzarla por SSH:** con la prueba como aplicación activa y sin nadie usando la 6,1, falla igual.

## De dónde viene
- Las dos pruebas y el cambio de código llegan juntos en la corrección de Chromium **33ac28ddbf**, «Don't focus hidden payment handler on modal dialog close». Es la selección de una corrección de main para la rama 8078 (`refs/branch-heads/8078@{#2533}`) del 02-12-2026, y está en el árbol de la 3.3.0.
- El cambio está en `PaymentHandlerModalDialogManagerDelegate::SetWebContentsBlocked()`: ahora solo hace `web_contents->Focus()` si el widget del PaymentHandler está visible.
- **Brave y nuestra serie no tocan ese código:** no hay nada en `brave/chromium_src/.../payments/` ni en los parches.
- La rama «visible» llama a `Focus()` igual que antes. Lo que no se cumple en la 6,1 es que `HasFocus()` de la vista se vuelva verdadero dentro de `browser_tests`.

## Lectura
- Lo más probable es una prueba de Chromium que en Mac depende de que la ventana pase a ser la ventana clave. Esa dependencia no se cumple fuera de `interactive_ui_tests`.
- No he podido comprobar si los bots de Mac de Chromium la pasan ni si la han filtrado después: no he consultado nada de fuera.
- En cualquier caso, **no viene de la serie de la 3.3.0 ni de Brave**. Propongo tratarla como las demás de la base: no bloquea.
- Si quieres certeza, se puede pasar con `interactive_ui_tests`, si allí existe un equivalente, o mirar el estado de la prueba en Chromium. Eso necesita tu orden.
