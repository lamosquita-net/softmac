# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0062 (GPU, M159)

- **Portado** a `siguiente-3` (PR #1215, commit `10d2c1f8`): **8154 `6822a96d13`** [M159] «gpu: Reset ES2 subimage state
  and cap readback row_bytes» (main `1f77410d47`; crbugs 590699171, b:577377329, b:574209703). **Gravedad no
  publicada**, así que no es un aviso urgente.
  - Qué arregla: el decodificador *passthrough* (el de Mac) no restablecía en WebGL1 el estado de *subimage*
    (`GL_PACK_*` / `GL_UNPACK_*`), y las lecturas aceptaban `row_bytes` enormes.
- **Adaptado a la 156:**
  - La normalización YUV va en `RasterDecoderImpl`, porque la 156 no tiene `CopySharedImageHelper::ReadPixelsYUV`.
  - Se declara `ForceReinitializeFeatureInfoForTesting()`.
  - Quedan fuera las pruebas nuevas de `raster_decoder_unittest.cc`, porque usan *fixtures* que la 156 no tiene.
  - Árbol de la serie: **`3e8e2f5282`**. Verificado con `git am`.
- **Numeración:** el arreglo de los *workers* con CSP sandbox (8154 `2c22a8ed4c`), que sigue pendiente, pasa a ser
  **chromium/0063** cuando llegue su merge M156.
- **Revisado y no aplicable:** 8154 `1b3d82723f` (omnibox, *popup* en Espacios de macOS), que es funcional.
- **Sin novedad:**
  - 8078: sin cambios.
  - V8: 15.6 en `64094c6ec8`, 15.9 en `f2f87d7723`.
  - Skia: sin cambios.
  - Tags: sin cambios.
  - Boletín: nada de escritorio desde el 24-11.
- **Siguen pendientes:**
  - El log de los rolls de WebRTC y Dawn de la M159.
  - El arreglo previo del CSP sandbox.
