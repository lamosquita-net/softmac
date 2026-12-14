# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0118 y 0119 montados; un pendiente nuevo

Commit `21ef1c27` en la rama de siguiente-5 (PR #1321, borrador).

- **`chromium/0118`**: merge M156 8078 `8658ba56dd` (main `ef2c15ac0b`; crbugs 595016990, 591883273). Media Router: el
  diálogo de enviar a pantalla aguanta que se destruya su pestaña al activarla (uso tras liberar en el navegador). Árbol
  `edfd9702e1`. **Pruebas:** `unit_tests --gtest_filter='MediaRouterDialogControllerViewsUnitTest.*'`,
  `components_unittests --gtest_filter='MediaRouterDialogControllerTest.*'` y
  `browser_tests --gtest_filter='CastDialogCoordinatorTest.ShowDialogDestroysCoordinatorDuringShow'`.
- **`chromium/0119`**: merge M156 8078 `2d43c68e6b` (main `c4deec65cb`; crbugs 593676895, 591887568). View Transitions:
  se reevalúa el documento dueño tras `SkipTransition()`. Árbol `d22c433fe2`. **Prueba:** la WPT
  `css/css-view-transitions/move-element-on-skip-during-start.html`.
- **Nuevo en «Pendientes»:** 8154 `9762449b90` [M159] libxslt, claves (crbug 573533411; cierra 590348933). Aplica a la
  156 detrás de `a5f7e4829b` (también pendiente); falla solo su prueba por contexto.
- **No van:** 8154 `81e1858b0b` [Mac] `PumpWindowServerEvents()` fuera de los *safety checks* es de estabilidad (memoria
  que se acumula en la cuarentena de PartitionAlloc hasta OOM), no de seguridad, y no aplica a la 156. 8154 `f65aaf0f73`
  (Autofill, *fallback* de extracción en URL no admisibles) es funcional.
- 8154 gemelos de 0118/0119 (`e7578329d6`, `f604ac81fc`) cubiertos. V8, Skia y boletín sin cambios. Sin KEV ni Crítico:
  no hay AVISO.
