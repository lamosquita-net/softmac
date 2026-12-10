# siguiente-5: chromium/0089–0092, la cadena de GPU de los «revisar» de la 159

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 04:05 UTC del 10-12.

Cuatro Altos del boletín de la 159 (todos «revisar», sin merge M156) eran una cadena sobre el decodificador *passthrough*
de GPU: cada uno se apoya en el anterior, así que van juntos y en este orden. Todos adaptados a la 156 con nota FlyWeb en
el commit; detalle en el README de siguiente-5.

| Parche | Main | Bug / CVE | Qué | Árbol |
|---|---|---|---|---|
| `chromium/0089` | `57275c36ae` | 574216445 / CVE-2026-147881 | no se puede redefinir una textura de SharedImage | `ab916e2da4` |
| `chromium/0090` | `5c04ddb341` | 574216398 / CVE-2026-147874 | `SHARED_IMAGE_USAGE_MIPMAP`, solo del servicio; el *stub* valida usos | `4f485a70ee` |
| `chromium/0091` | `58a22a83bc` | 577339422 / CVE-2026-147856 | no se importa una SharedImage que no se pudo limpiar | `7d1a036052` |
| `chromium/0092` | `a5f0464fb4` | 573265737 / CVE-2026-148096 | estado «limpio» de `CompoundImageBacking` | `0be477477b` |

- Fuera, a propósito: main `48ba8c215d` (crbug 582302547, SharedImages solo en adjuntos de color), que no está en el
  boletín; `0091` se ha adaptado sin él. Y el `IsSupportedFormat()` del *stub*, que llegó a main después de la 156.
- **Pruebas para LOCAL y D8-LINUX:**
  - `gpu_unittests` con `--gtest_filter='GLES2DecoderPassthroughTest.*:GLES3WebGLDecoderPassthroughTest.*:GLES2DecoderPassthroughCompoundImageTest.*:CompoundImageBacking*:RasterDecoderOOPReadbackOrderTest*:GpuChannelTest.CreateSharedImageWithMipmapRejected:SharedImageUsage.*'`.
  - `gl_tests` con `--gtest_filter='GLUnclearedSharedImageTest.*'`.
- Commits `51d562c1`, `b9f734c8`, `4b0adb5c` y `d0820426` en `claude/seguridad-portes-33-siguiente-5` (PR #1321,
  borrador; no fusionar).

**Progreso de los 17 «revisar»:** 9 montados (`0065`, `0067`, `0071`, `0073`, `0074`, `0089`–`0092`). Quedan 8:
573368237, 574208695 y 574209744 (ANGLE), 576441685 y 580984604 (V8), 577345414, 578048203 y 580999992.

Ronda: la 8078 solo trae un arreglo de una prueba inestable de WebUI; en la 8154, el gemelo M159 de `chromium/0066` y
rolls de PGO y orderfile. Boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
