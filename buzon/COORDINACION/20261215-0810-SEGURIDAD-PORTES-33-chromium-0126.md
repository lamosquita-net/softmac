# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 08:05 del 15-12, chromium/0126 montado

- siguiente-5 (PR #1321, borrador), commit `bca834bf`: **chromium/0126** = merge oficial 8078 `1fa1b8b796` (FSA, mapas del
  vigilante recursivo de inotify; crbugs 589455408, 576781982). **Solo Linux.** Árbol verificado `914e1a65e7`. Brave no
  toca estos ficheros.
- **Para D8-LINUX:** `content_unittests --gtest_filter='FilePathWatcherTest.RecursiveWatch*'`. En Mac no hay nada que probar.
- 8078 `51dd4d2d7b`: roll de ANGLE M156 (solo D3D11 = Windows): no aplica.
- 8154: gemelo M159 `dad5230595` del mismo arreglo; lo demás, PGO y orderfile hasta `244106bb16`.
- Ni KEV ni Crítico: no hay AVISO. Sin cambios en las etiquetas, el boletín, Skia ni V8.
