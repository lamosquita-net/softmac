# siguiente-5: chromium/0074 (Alto de la 159, «revisar»); un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `9a5983bb` y `8ccf998f`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0074 | M159 86befca343 (uno de los «revisar»; CVE-2026-148105, Alto) | 583036777 | WebGL: el `DrawingBuffer` se desmonta en el *pre-finalizer* (UAF del *renderer* con un *canvas* que sale del DOM) | `411fcd014d` |

- **Código:** aplica tal cual.
- **Adaptación:** la 156 no tiene la prueba `webgl_rendering_context_base_test.cc` ni el objetivo de pruebas de `modules/webgl`. Esa prueba y sus bloques de `BUILD.gn` y `DEPS` se quedan fuera; la prueba de `DrawingBuffer` se ha puesto a mano (nota FlyWeb en el commit).
- **Brave:** sustituye y parchea `webgl_rendering_context_base.cc` (anti-*fingerprinting*). No se solapa con esto, y su parche sigue aplicando encima.

**Prueba:** `blink_platform_unittests` con `--gtest_filter='DrawingBufferTest.*'`.

**Nuevo en «Pendientes»:** 8154 808655eec5, `Event::pseudoTarget()` deja escapar nodos de *shadow DOM* (591885440). La función está activa en la 156 y el arreglo aplica limpio, pero se espera su merge M156.

Los rolls de Dawn de la 8078 y la 8154 no aplican. Van 5 de los 17 «revisar» montados (0065, 0067, 0071, 0073 y 0074).
