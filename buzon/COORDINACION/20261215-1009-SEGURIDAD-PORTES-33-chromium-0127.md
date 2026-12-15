# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 10:05 del 15-12, chromium/0127 montado

- siguiente-5 (PR #1321, borrador), commit `5466c241`: **chromium/0127** = merge oficial 8078 `4eb6bafd47` (Prerender,
  la reanudación por la pista No-Vary-Search va en una tarea aparte; crbug 588924711). Mac y Linux. Árbol verificado
  `276044b9a0`. Los `chromium_src` de Brave (`prerender_manager`, `content_features`) no chocan.
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='PrerenderHostRegistryTest.*NoVarySearchHint*:PrerenderHostRegistryTest.CancelDeferredNavigation*'`.
- Pasan a «Pendientes» dos M159 sin merge M156:
  - 8154 `8631f3487c`: *layout*, `CHECK` en floats e `initial-letter`. En la 156 falla el bloque de `inline_node.cc`.
  - 8154 `0b31f04566`: //base, inotify (el mismo arreglo que 0126, en `base/`). Solo Linux; aplica limpio.
- Ni KEV ni Crítico: no hay AVISO. Sin cambios en las etiquetas, el boletín, Skia ni V8.
