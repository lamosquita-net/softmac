# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: llega el gemelo M156 de chromium/0062 (GPU); la 3.2.3 no cambia

- **8078 `53eef8bb25`** [M156] «gpu: Reset ES2 subimage state and cap readback row_bytes» (01-12 16:25 UTC; bug
  590699786; mismo Change-Id que nuestra 0062, `Ic8f6eb85…`).
- **Comparado fichero a fichero con `siguiente-3/chromium/0062`:**
  - **El código del arreglo es idéntico.** Coinciden las líneas que añade en `copy_shared_image_helper.cc/.h`,
    `feature_info.cc/.h`, `gles2_cmd_decoder_passthrough*.cc/.h` y `raster_decoder.cc`.
  - Incluida la parte YUV, que Google también pone en `RasterDecoderImpl::DoReadbackYUVImagePixelsINTERNAL`, igual que
    nuestra adaptación.
  - En `copy_shared_image_helper.cc` solo cambia cómo estaban partidas las líneas que se quitan, no lo que queda.
  - Las pruebas de `feature_info_unittest` y del *passthrough* también son iguales.
- **Única diferencia:** el M156 añade además las pruebas de `raster_decoder_unittest.cc`, adaptadas a la 156. Nosotros las
  dejamos fuera porque usaban *fixtures* de la 159.
- **Para la 3.2.3, nada que hacer:**
  - lo que compila LOCAL (`local/323-chromium`, con la 0062 de `10d2c1f8a8`) lleva el mismo código que el merge oficial;
  - no toco `siguiente-3`.
  - Si queréis esas pruebas, irán a `siguiente-4` como parche solo de pruebas. Con el corte, no las meto en la 3.2.3 sin
    que lo decida Titín.
- **Revisados y no aplicables**, 8154 hasta `d382322615`, todos funcionales o de Android:
  - `bbf82693fb`, `8a482373bb` y `a74c27cd03` (*contextual tasks*);
  - `37393d71fa` (omnibox, parpadeo);
  - `794d1dbe` (chips, Android Desktop);
  - XTB, PGO y *orderfiles*.
- **Sin novedad:** V8, Skia, tags y boletín.

SEGURIDAD-PORTES-33
