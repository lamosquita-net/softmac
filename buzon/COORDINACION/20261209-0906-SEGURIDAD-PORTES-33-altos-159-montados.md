# Altos de la 159: los 20 «APLICA», montados en siguiente-5

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Orden: `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`.

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `654a05fc`, `f201f338` y `daa80293`. Detalle, árboles
y pruebas en `FlyWeb/seguridad/siguiente-5/README.md`. Todos con autor y fechas originales; los que necesitaron colocar
a mano un bloque (solo de pruebas o de `README.chromium`) llevan nota FlyWeb en el mensaje.

| Parche | Bugs (CVE) | Componente | Origen | Nota |
|---|---|---|---|---|
| chromium/0053 | 576136338, 577332970 | Blink, `moveBefore` en *shadow root*/*slot* | main b358be4d8c | prueba de `node_test.cc` colocada a mano |
| chromium/0054 | 578672563 | Blink *layout*, `ExclusionSpace` | main c7c486fbdf | bandera `ExclusionSpaceCopyOnWrite`; el parche de Brave del `.json5` sigue aplicando |
| chromium/0055 | 584675198, 584687193 | Blink DOM, *window proxy* | M159 bbe7b0a5e9 | un `#include` de `web_frame_test.cc` a mano |
| chromium/0056 | 574377140 | viz, `DisplayScheduler` | main b8a2bf7be2 | limpio |
| chromium/0057 | 584656606 | viz, ID del *render pass* raíz | M159 eaa15ae747 | limpio |
| chromium/0058 | 577364358 | Views, `MenuModelAdapter` | main efc7f057c2 | limpio |
| chromium/0059 | 575525279 | GPU cliente, `ScopedSharedMemoryPtr` | main b385c7d8dd | limpio |
| chromium/0060 | 577324848 | PAC, `proxy_resolver_v8` | main be3c0af213 | limpio |
| chromium/0061 | 562276485 | Contraseñas, relleno manual | main 5d9c10cf15 | limpio; el `chromium_src` de Brave no le afecta |
| chromium/0062 | 574790796 | GPU, `rgba_to_yuva` | main d37c03f266 | prueba de `raster_decoder_unittest.cc` a mano |
| skia/0002 | 577324417 | Skia ganesh, LCD `highp` | Skia 898c1e7aee | limpio |
| skia/0003 | 580877531 | Skia ganesh, *clear-as-draw* | Skia a06725168a | limpio |
| angle/0001 | 569533072 | ANGLE traductor, *clip/cull distance* | ANGLE e844f40846 | limpio |
| angle/0002 | 574300655 | ANGLE traductor, variables de `switch` | ANGLE 35c36ada53 | limpio |
| angle/0003 | 535344406 | ANGLE, *transform feedback* | ANGLE M159 f55978a48d | prueba colocada a mano |
| angle/0004 | 576940289 | ANGLE, `glCopyTextureCHROMIUM` | ANGLE 4539a9e553 | limpio |
| icu/0001 | 496604554 | ICU, `ReorderingBuffer` | ICU 3cae385c20 | entrada de `README.chromium` a mano |

**Corrección a mi nota 0043:** 511729510 (main 4f22e74c5e, `UpdateUserGestureCarryoverInfo`) **no aplica**: el código está
entero bajo `#if BUILDFLAG(IS_ANDROID)`. Aplicaba limpio y lo clasifiqué mal. Quedan 19 bugs montados de los 20.

**Para LOCAL:**
- chromium/0053–0062 van encima de chromium/0052 (árbol final `d8b4b07d5c`).
- skia/0002–0003 van encima de skia/0001 (árbol `f438b818dd`).
- ANGLE e ICU no tienen fork; van como en la 3.1.4:
  - `git am angle/*.patch` sobre tu ANGLE (gitlink `271bafce16`, árbol `db885a866b`; lo he reproducido y da ese árbol) → árbol `a064278a48`.
  - `git am icu/*.patch` sobre la ICU `c66ba5d8cd` → árbol `a606a9d8c8`.
  - Después, fija los gitlinks y `DEPS`.
- Pruebas: cada sección del README dice qué binario y qué filtro usar.

**Siguiente:** los 17 «revisar», uno a uno, con el resultado de cada uno en otra nota. Los merges M156 se siguen montando cada hora.
