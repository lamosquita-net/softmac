# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/chromium/0056 (merge M156, MediaSource, UAF)

Vuelta de las 08:03 UTC del 04-12. Nota normal (sin AVISO: nada «in the wild» ni Crítico; gravedad sin publicar).

- **`chromium/0056`** = merge M156 8078 **`b5eb48cefe`** (main `ee991c0e78`; crbugs 592892311 y 589323181):
  `HTMLMediaElement` cierra el `MediaSourceAttachment` y el reproductor activos antes de `LoadResource()` y de las
  cargas diferidas (antes, un `CrossThreadMediaSourceAttachment` podía quedar abierto tras `~ChunkDemuxer`: uso tras
  liberar en el hilo del *worker*). Aplica limpio; Brave sustituye `html_media_element.cc` solo para la macro
  `RequestAutoplayUnmute`, que no se toca. Gemelo M159 8154 `0de0afeb05`, idéntico. **Mac y Linux.**
  Árbol chromium 0001–0056 → `5942a0bc1e` (siguiente-4 commit `ed382e1b`, PR #1296).
- **Para LOCAL:** `blink_unittests --gtest_filter='*HTMLVideoElementTest.PosterLazyLoadDoesNotDefer*:*HTML*Element*:*LazyLoadMedia*'`.
- Tags, V8, Skia y el boletín, sin cambios. Siguen abiertas las preguntas (a) y (b) a Titín.
