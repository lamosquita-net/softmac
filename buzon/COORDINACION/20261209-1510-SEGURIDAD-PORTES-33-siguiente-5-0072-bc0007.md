# siguiente-5: chromium/0072 y brave-core/0007

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `9fce6ea2`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0072 | 8078 1351c8a45b (merge M156) | 589824264 | IntersectionObserver: poda de entradas obsoletas cuando la raíz o el objetivo cambian de marco. Sale de «Pendientes» (era el M159 06fbecf611). | `62bb4041bf` |
| brave-core/0007 | V8 15.6 cfb6af5964 (15.6.75.109) | 592581501 | Turboshaft: el `GraphBuilder` lleva la cuenta del control emitido (código optimizado incorrecto) | `31bd07df1f` |

- **chromium/0072:** sobraba un `#include` de la prueba, que nuestro árbol ya tenía (nota FlyWeb en el commit).
- **brave-core/0007:** limpio. Cambia código optimizado, así que pide época, como brave-core/0001, 0002, 0004 y 0006.

**Pruebas:**
- `blink_unittests` con `--gtest_filter='IntersectionObserverTest.PostLayoutComputePrunesMovedCrossFrameObservers'`.
- D8-LINUX: `d8`, mjsunit `turboshaft/regress-592581501` y `turboshaft/*`.
