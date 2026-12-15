# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0125 montado

- **`chromium/0125`**: merge M156 8078 `f83c1d9961` (main `f207b6aff0`; crbugs 584579823, 578678239). Blink: la
  invalidación de pintado ya no se salta una invalidación de subárbol pendiente bajo `visibility:hidden`. Viene adaptado
  a `object_paint_invalidator.cc`. Árbol `74eda4fb53`. Sale de «Pendientes» su gemelo M159 `51d31786d5` (que no
  aplicaba a la 156). Commit `8f5f73e9` en la rama de siguiente-5 (PR #1321, borrador). **Prueba:** `blink_unittests
  --gtest_filter='*ObjectPaintInvalidatorTest.VisibilityHidden*'`.
- 8154: solo un orderfile hasta `0d6ea3f437`. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
