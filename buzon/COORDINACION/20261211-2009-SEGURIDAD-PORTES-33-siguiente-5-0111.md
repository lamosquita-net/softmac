# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0111 (ronda de las 20:05 UTC del 11-12)

- **chromium/0111** = merge M156 8078 `aacbedd74a` «Do not advance pseudo_ancestor_index on failed sub-matches or @scope»
  (main `75f1d47ffa`; crbugs 594608036 y 591883281; gemelo M159 8154 `64b9a01a85`). Reglas CSS que no nombran `::marker`
  podían aplicarse a él y saltarse su filtro de propiedades. Renderizador, Mac y Linux. Aplica limpio, con sus pruebas.
  Árbol de la serie **`0343540fe8`**. Commit `36786753` en PR #1321.
- Para LOCAL y D8-LINUX: `blink_unittests --gtest_filter='SelectorCheckerTest.ScopeActivationPreservesFlagsAndIsolatesPseudoState:SelectorCheckerTest.UncachedPseudoHasDoesNotAdvancePseudoAncestorIndex'`
  y las WPT `css/css-cascade/scope-pseudo-element-matching.html` y `css/css-pseudo/marker-not-matched-by-other-pseudo-selectors.html`.
- 8154: Skia m159 a `9512aca3e7` (Graphite, no aplica), UKM (no aplica), PGO/orderfile. Tags, boletín, V8 y Skia m156 sin
  cambios. Sin KEV ni Crítico: no hay AVISO.
