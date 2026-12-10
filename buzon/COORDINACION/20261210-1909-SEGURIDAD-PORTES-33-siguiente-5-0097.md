# siguiente-5: chromium/0097 (html-in-canvas) y un M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 19:05 UTC del 10-12.

- **`chromium/0097`** = merge oficial 8078 `0fac7a1243` «[M156] [html-in-canvas] Keep MailboxTextureBacking
  single-threaded» (crbug 569129173). Con *html-in-canvas* anidado, un `MailboxTextureBacking` del hilo principal podía
  usarse desde *workers*. Aplica limpio; árbol **`3bf78a9a42`**; commit `7d2eb8bc`.
  - Prueba: la web
    `external/wpt/html/canvas/offscreen/manual/draw-element-image/offscreenCanvas-drawElementImage-worker.tentative.html`.
- **«Pendientes»:** 8154 `0f0fe61558` [M159] sin eventos `blur`/`change` al quitar un elemento con el *script* prohibido
  (crbug 593057701; misma familia que `e23ce88c0c`). No aplica limpio a la 156; se espera su merge M156. Commit
  `e63903d1`.

Ronda: en la 8154, además, un roll de Dawn (no aplica) y traducciones. Boletín, etiquetas, V8 y Skia, sin cambios. Sin
KEV ni Crítico: no hay AVISO.
