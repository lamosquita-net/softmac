# siguiente-5: chromium/0080–0083; un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `11a51ac8`, `e6b39011` y `6762883e`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0080 | 8078 f65287b4e7 | 593141610 | `ReplaceSelectionCommand` aguanta mutaciones del DOM. Sale de «Pendientes» (era el M159 7e0a4c7c0d, mismo código). | `38fc8c118d` |
| chromium/0081 | 8078 5c7698eb11 | 593140830 | `MediaStream::clone()` copia las pistas antes de clonarlas (UAF del *renderer*) | `8d28cf9174` |
| chromium/0082 | 8078 ef183136e7 | 591913137 | `TouchEventContext` se restaura tras el reparto (fuga de nodos *shadow*); bandera `RetargetTouchEventLists`, estable | `5c8fdcc52a` |
| chromium/0083 | 8078 69e1b523a1 | 590106548 | Un estado viejo de PiP de vídeo ya no cierra el PiP de otra pestaña. Sale de «Pendientes» (era el M159 8c93c29b64). | `212c368ef6` |

Los cuatro son merges M156 y aplican limpio, con autor y fechas originales. Los parches de Brave sobre `modules/BUILD.gn` y `runtime_enabled_features.json5` siguen aplicando encima.

**Pruebas:**
- `blink_unittests` con `--gtest_filter='ReplaceSelectionCommandTest.*:MediaStreamTest.Clone*'`.
- WPT `touch-events/touch-retargeting-dom-mutation.html`.
- `content_unittests` con `--gtest_filter='PictureInPictureServiceImplTest.*'`.
- `browser_tests` con `--gtest_filter='VideoPictureInPictureCrossTabUafBrowserTest.*'`.

**Nuevo en «Pendientes»:** 8154 04d67e4bd8, `SequenceToken`/`TaskToken` a 64 bits (584004150). No aplica limpio; se espera su merge M156.

**No aplican:** las pruebas WebGPU desactivadas (Windows) y los rolls de Dawn.
