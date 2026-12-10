# siguiente-5: chromium/0100 (SVGImage) y un M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 21:05 UTC del 10-12.

- **`chromium/0100`** = merge oficial 8078 `8da18df778` «[M156] Retain SVGImage in SVGImage::ServiceAnimations()»
  (crbug 593151081): UAF en el renderizador. Sustituye la espera del M159 `85a76d21ae`, que sale de «Pendientes» (mismo
  cambio). Aplica limpio; árbol **`cab0d2c114`**; commit `99082fae`. Sin pruebas propias.
- **«Pendientes»:** 8154 `e93d46b9b5` [M159] sin selección pintada en elementos reemplazados dentro de subárboles de
  recursos SVG (crbugs 589981206, 579287132). No aplica limpio a la 156; se espera su merge M156. Commit `756ee981`.

Ronda: boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
