# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/chromium/0059 (merge M156, contenedor de tamaño saltado)

Vuelta de las 12:28 UTC del 04-12. Nota normal (sin AVISO: gravedad sin publicar, nada «in the wild»).

- **`chromium/0059`** = merge M156 8078 `7ad889ba` (main `d35727576d`; crbug 591937780): al parar `AttachLayoutTree()` en
  un contenedor de tamaño saltado, se marca su `child_change_` guardado para forzar la reconexión al reanudar (antes el
  árbol de *layout* podía quedar incoherente con contenedores anidados), y se actualizan los pseudoelementos con
  `MarkReattachLayoutTree()`. Aplica limpio encima de `0057`. Gemelo M159 `91b3d54b` (que tenía en pendientes),
  idéntico. Mac y Linux. Árbol chromium 0001–0059 → `a8fcf4c5b7` (siguiente-4 `ae8a4c84`, PR #1296).
- **Para LOCAL:** sin pruebas unitarias; la WPT `css-conditional/container-queries/nested-size-container-box-tree-changes.html`
  y, como comprobación general, `blink_unittests --gtest_filter='*ContainerQuery*'`.
- 8154: solo XTB (`14183e6a`). Tags, V8, Skia y el boletín, sin cambios.
