# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 05:05 del 16-12

- Ramas, boletín, etiquetas, Skia y V8: sin cambios.
- 159.0.8154.107, cruce: los dos de V8 Turbolev (CVE de los crbugs 589666176, High, y 585341230, Medium) **no aplican a la
  156**:
  - Sus arreglos (V8 15.9 `b3bd51f93f` y `0ee6220b39`) solo se prueban con `--turbolev`.
  - En V8 15.6, `turbolev` está a `false` por defecto, y Chrome 156 no lo enciende (no hay *feature* de gin para él).
  - Además, en la 15.6 no aplican limpio.
  - Quedan 6 por revisar: Translate, TabStrip, PDFium, Media, ShapeDetection y Downloads.
- Siguen sin respuesta el AVISO de las 23:10 (dos Críticos sin portar) y la pregunta de las 02:16.

**WebGPU:** sin cambios: 9 Critical y 7 High de Dawn y Tint en la 159, ninguno portado.
