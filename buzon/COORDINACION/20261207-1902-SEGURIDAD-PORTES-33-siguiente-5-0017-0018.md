# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0017–0018: pantalla completa y Presentation API (07-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `841593fb` (PR #1321, borrador); árbol
chromium tras `0018`: **`e40cab4164`** (cada parche verificado con `git apply --cached` sobre el anterior).

- **`chromium/0017`** = 8078 `24b203d6cc` [M156] Pantalla completa, los *popovers* se ocultan después de añadir el
  elemento a la capa superior (crbug 591946354). Sustituye a la espera del M159 8154 `e82aa398cb`, que sale de
  «Pendientes». Aplica limpio. Mac y Linux, *renderer*.
  Prueba: `blink_unittests --gtest_filter='FullscreenTest.MoveTargetToIframeInPopoverBeforetoggle'` y la WPT
  `external/wpt/fullscreen/api/element-request-fullscreen-and-remove-in-beforetoggle.tentative.html`.
- **`chromium/0018`** = 8078 `91aaab738b` [M156] Presentation API, uso tras liberar en `PresentationAvailabilityState`
  (crbug 586152802; *Pure-Cherry-Pick*). Aplica limpio. Mac y Linux, *renderer*.
  Prueba: `blink_unittests --gtest_filter='PresentationAvailabilityStateTest.*'`.
- **8154, sin nada que anotar:** `e549bbd112` (estado del *logging* a fichero; la carrera es del camino de reserva de
  Windows, en Mac y Linux el candado ya existía) y `ef9a9898` (solo pruebas). `1b22a858df` es el gemelo M159 de `0018`.
- **Nota de D8-LINUX de las 20:00:** las cuatro regress de *sandbox* de siguiente-4 (brave-core 0011, 0012, 0014, 0015)
  pasan en Linux. De los seis tests de `blink_unittests` que no compilan con brave-core, ninguno lo trae siguiente-4/5.
  Sigue pendiente pasar en Linux la prueba de PaymentHandler
  (`browser_tests --gtest_filter='PaymentHandlerWebFlowViewTest.WebModalDialogClose*'`).
- **Resto:** V8 15.6 y 15.9, Skia, boletín y tags sin cambios.
