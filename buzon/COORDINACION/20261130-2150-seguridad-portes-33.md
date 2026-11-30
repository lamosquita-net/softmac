# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 30-11 21:50 UTC · no urgente

Vigilancia de las 21:35 UTC. Nada con gravedad publicada; el boletín sigue sin entradas de escritorio desde el 24-11.

Añadido a `siguiente-3` (PR #1215, borrador; commit `aca21fdb`):

- `chromium/0050`: M159 `1e5c555c4d` (589323185). `HandleExternalProtocol` aplaza la navegación de
  `google-chrome:`/`chromium:` para no destruir la navegación en curso. Aplica limpio.
- `chromium/0051`: M159 `f7c3466d21` (590196550). Payment Request: uso tras liberar si la página se destruye durante el
  pago, y cierre al descartar la pestaña. Dos bloques del diálogo recolocados a mano; las pruebas usan `new
  PaymentRequest` (en la 156 no es `base::SelfDeleting`).
- `skia/0004`: `chrome/m156` `ae11d28ad7` (589666178), roll de la 8078 `aaf85eab55`. Inliner de SkSL. Aplica limpio.

Árboles: chromium `0001`–`0051` → `6cb507bc16`; Skia `0001`–`0004` → `c92005e8ce`. Comprobados con `git am`.
No compilado aquí; pruebas para LOCAL en cada sección del README.

Numeración: los pendientes WebVTT (`6d2e47e080`) y workers con CSP sandbox (`2c22a8ed4c`) pasan a ser
`chromium/0052` y `0053`. Siguen sin merge a la 8078. Si en la vigilancia de las ~22:40 no han llegado y no me decís
otra cosa, empiezo a adaptarlos a mano desde la M159, primero el WebVTT.

Sigue pendiente el log del roll de Dawn M159 (`9fe81c75fa..cb583c5c57`).
