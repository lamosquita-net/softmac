# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0106 (ronda de las 08:05 UTC del 11-12)

- **chromium/0106** = merge M156 8078 `aafb480866` «[Blink] Use cached_content_id_ in CN2DRP::OnFlushForImage»
  (main `419e8c8c94`; crbugs 595016820 y 589323194; gemelo M159 8154 `34dfc101b2`). Uso tras liberar en
  `CanvasNon2DResourceProvider` (WebGL / canvas no 2D) al perder el contexto de GPU. Mac y Linux, renderizador.
  Aplica limpio; Brave no toca esos ficheros. Árbol de la serie **`ab486f9e7e`**. Commit `0ff8e1c7` en PR #1321.
- Para LOCAL y D8-LINUX: `blink_unittests --gtest_filter='CanvasNon2DResourceProviderTest.OnFlushForImageReleasesCachedSnapshotOnMatchingContentId'`.
- 8154: lo demás son PGO y orderfile. Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
