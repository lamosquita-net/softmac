# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0110 (ronda de las 18:05 UTC del 11-12)

- **chromium/0110** = merge M156 8078 `b244753553` «[Commerce] Guard CommerceUiTabHelper against re-entrant destruction»
  (main `f14df77139`; crbugs 595016914 y 584266380). Uso tras liberar en el navegador al cerrar el panel lateral de compras;
  Mac y Linux. Aplica limpio; el merge no trae la prueba de main. Sustituye a la espera de 8154 `acb6ca5a98` (quitado de
  «Pendientes»). Árbol de la serie **`6a6bb55aba`**. Commit `89091ca5` en PR #1321.
- Para LOCAL y D8-LINUX: `unit_tests --gtest_filter='*CommerceUiTabHelperTest*'` como humo.
- 8154 solo PGO. Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
