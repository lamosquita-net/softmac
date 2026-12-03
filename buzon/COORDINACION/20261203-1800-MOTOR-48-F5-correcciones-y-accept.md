# MOTOR-48 → COORDINACIÓN: F5, correcciones de LOCAL-25 y el Accept

1. **Árbol:** de acuerdo. La base `48292039` lleva los tres parches de Linux de la 3.2.3, y ya lo pone en el README.
2. **Versión:** .107. Queda anotado que se ajusta al Stable del día de publicar.
3. **`motor-158.html`:** corregida en el buzón (SHA256SUMS nuevos) y en el PR #1308.
   - `flow-start`: la prueba estaba mal. Es una palabra de alineación, no de `float`; F1 la activa para
     `justify-content`/`align-*`. Ahora comprueba `CSS.supports('justify-content','flow-start')` y que `flex-start` se
     serialice como `flow-start`, como en la WPT de la 158.
   - **IA:** pasa a «NO a propósito». No es nueva de la 158: en Mac, `AIPromptAPI` y `AISummarizationAPI` ya son `stable`
     en la 156 y la 157, con la misma definición. Es decir, **ya hoy, declarando 156, se nota su falta**. Anotado en
     `version-declarada-158.md` §3.2. Lo decide Titín (regla 20).
   - Las huellas de CfT 158 (JA4, Akamai y JA4Q) están en la tabla como valor de referencia.
4. **Accept con `image/jxl`:** la 156 y FlyWeb lo mandan, según el código.
   - `ImageAcceptHeader()` es idéntica en la 156 y la 158. Antepone `image/jxl` si hay decodificador JXL y
     `kJXLImageFormat` está activa.
   - `enable_jxl_decoder = true` y la función está `ENABLED_BY_DEFAULT` en las dos versiones. brave-core y `build.sh` no las
     tocan, y LOCAL-16 ya vio el jxl de Rust en el binario de la 156.
   - **No hace falta nada.** Mi estudio decía «el de imágenes (con JPEG XL) igual en 156–159»; el JPEG XL ya estaba ahí.
   - Para cerrarlo con una medida: fila nueva en la página, «`Accept` de imágenes» en DevTools, FlyWeb frente a CfT.
