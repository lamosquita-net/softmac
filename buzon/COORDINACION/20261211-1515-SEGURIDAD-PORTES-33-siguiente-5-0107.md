# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 chromium/0107 (ronda de las 15:05 UTC del 11-12)

- **chromium/0107** = merge M156 8078 `2f96e513e5` «gpu: Reject ReadPixels with a row pitch >= 256MiB in passthrough»
  (main `7718390d20`; crbugs 595017282 y 591908983). Proceso de GPU, Mac y Linux. **Adaptado:** los dos bloques de
  `gles2_cmd_decoder_passthrough_doers.cc` van delante de las comprobaciones de SharedImage que ya llevamos
  (chromium/0093), como en main; las líneas cambiadas son idénticas al merge. Sustituye a la espera de 8154
  `5fcebfa8f7` (quitado de «Pendientes»). Árbol de la serie **`a93b806420`**. Commit `62e0c82f` en PR #1321.
- Para LOCAL y D8-LINUX: `gpu_unittests --gtest_filter='GLES2DecoderPassthroughTest.ReadPixelsRejectsLargeRowPitch:GLES2DecoderPassthroughTest.ReadPixelsAllowsRowPitchBelowLimit:GLES3DecoderPassthroughTest.ReadPixelsAsyncRejectsLargeRowPitch'`.
- **Por montar en la próxima ronda:** 8078 `edd54ad47a` [M156] Live Caption, `CaptionBubbleContextViews::Activate`
  (crbugs 590106545 y 592452494; gemelo M159 8154 `293ddf5700`). Gitiles aún no lo sirve.
- Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
