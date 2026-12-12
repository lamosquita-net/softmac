# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0112 (ronda de las 00:05 UTC del 12-12)

- **chromium/0112** = merge M156 8078 `3141021fba` «[views] Defer occlusion and update SublevelManager children first»
  (main `f1c76613ec`; crbugs 593676891 y 590077497). Uso tras liberar en el navegador al reordenar *widgets* hijos; Linux
  (Aura) y Mac. Aplica limpio, con sus pruebas. Árbol de la serie **`3f2d778381`**. Commit `8a2afc25` en PR #1321.
- Para LOCAL y D8-LINUX: `views_unittests --gtest_filter='*SublevelManagerTest.Reentrant*:*SublevelManagerTest.OcclusionDeferredAcrossTwoStepNextWidgetStacking*'`.
- **Ya cubierto, no se monta:** 8078 `ea9a01ccab` [M156] moveBefore en *shadow root*/slot = nuestro `chromium/0053` (Alto
  de la 159, main `b358be4d8c`); las líneas cambiadas son idénticas.
- **A «Pendientes»:** 8154 `a1da94b6a3` [M159] `Observable.from()` *incumbent* (main `904a9032dd`; crbug 589392161; tercer
  arreglo del mismo bug que `71949f9b81` y `ec3c50a105`). Aplica limpio; se espera el merge M156.
- Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
