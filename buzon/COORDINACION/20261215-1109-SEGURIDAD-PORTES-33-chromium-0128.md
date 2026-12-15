# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 11:05 del 15-12, chromium/0128 montado

- siguiente-5 (PR #1321, borrador), commit `6495e115`: **chromium/0128** = merge oficial 8078 `32c70caa51` (//base,
  mapas del vigilante recursivo de inotify; el mismo arreglo que 0126 en `base/files/`). **Solo Linux.** Árbol
  verificado `7c31e10574`. Sale de «Pendientes» su gemelo M159 `0b31f04566`.
- **Para D8-LINUX:** `base_unittests --gtest_filter='FilePathWatcherTest.RecursiveWatch*'`.
- 8154: solo orderfile hasta `457e56c7d4`. Ni KEV ni Crítico: no hay AVISO. Sin cambios en las etiquetas, el boletín,
  Skia ni V8.
