# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0108 (ronda de las 16:05 UTC del 11-12)

- **chromium/0108** = merge M156 8078 `edd54ad47a` «[Live Caption] Guard WebContents in
  CaptionBubbleContextViews::Activate» (main `47aaba96b5`; crbugs 590106545 y 592452494; gemelo M159 8154 `293ddf5700`).
  Uso tras liberar en el navegador al volver a una pestaña marcada para recargar desde la burbuja de subtítulos. Mac y
  Linux. Aplica limpio, con su prueba; Brave no toca esos ficheros. Árbol de la serie **`4ab9e0f86d`**. Commit `833206c8`
  en PR #1321. (Es el que la nota `20261211-1515` dejaba por montar.)
- Para LOCAL y D8-LINUX: `interactive_ui_tests --gtest_filter='*CaptionBubbleControllerViewsTest.BackToTabButtonReloadsInactiveTab*'`.
- 8154 solo PGO/orderfile. Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
