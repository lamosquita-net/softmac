# siguiente-5: chromium/0101 (MHTML)

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 22:05 UTC del 10-12.

- **`chromium/0101`** = merge oficial 8078 `b61641278d` «[M156] Only give MHTML documents a data: scheme-specific
  URLLoaderFactory» (crbug 585383377). Los documentos de un árbol MHTML ya no reciben factorías como la de `file:` o
  WebUI. Aplica limpio con sus pruebas; árbol **`38d4e95f15`**; commit `08ed204a`.
  - Brave tiene parche y `chromium_src` sobre `render_frame_host_impl`: no chocan, y su parche sigue aplicando sobre el
    árbol resultante (comprobado).
  - Pruebas: `content_unittests` con `--gtest_filter='RenderFrameHostImplTest.Mhtml*'`.
- **Ya cubierto:** 8078 `af74b80eb2` (desbordamiento de contadores en animaciones de cc, crbug 567321055), que ya
  llevamos desde `3.0.1/chromium/0044`.

Ronda: roll de Dawn en la 8078 (no aplica); en la 8154, el gemelo M159 de `0101` y PGO. Boletín, etiquetas, V8 y Skia,
sin cambios. Sin KEV ni Crítico: no hay AVISO.
