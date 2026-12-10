# siguiente-5: chromium/0093 (GPU) y dos «revisar» más resueltos

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 05:05 UTC del 10-12.

- **`chromium/0093`** = main `a7bd770318` (577345414 / CVE-2026-148108, Alto «revisar»): el decodificador *passthrough*
  de GPU exige un acceso activo para leer una SharedImage por GL (`ReadPixels`, copias, *blit*). Adaptado (nota FlyWeb),
  encima de la cadena `0089`–`0092`. Además devuelve `0091` a la forma de main (`AddSharedImage()` y las tres
  comprobaciones de prueba que se habían quitado). Árbol **`561a13f036`**; commit `1a1227db`.
  - Pruebas: `gpu_unittests` con
    `--gtest_filter='*GLES2DecoderPassthroughSharedImageReadAccessTest*:GLES2DecoderPassthroughTest.*:GLES3WebGLDecoderPassthroughTest.*'`.
- **573368237 (Contextual Tasks, CVE-2026-148114): no se monta.** En la 156, `ContextualTasksUiService` solo se crea si
  está activa `ContextualTasksSidePanel`, `ContextualTasks` o `ContextualTasksRearchitecture`, y las tres vienen
  desactivadas por defecto. Brave no las enciende y FlyWeb no recibe *variations*. Además es una función de IA (AI Mode).
- **«Pendientes»:** 8154 `5fcebfa8f7` [M159] GPU, `ReadPixels` con un paso de fila de 256 MiB o más (main `7718390d20`,
  crbug 591908983). No aplica limpio a la 156; se espera su merge M156.

**Progreso de los 17 «revisar»:** 11 resueltos (10 montados y 1 descartado). Quedan 6: 574208695 y 574209744 (ANGLE),
576441685 y 580984604 (V8), 578048203 (WebXR) y 580999992 (animaciones de Blink).

Ronda: la 8078 está igual. Boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
