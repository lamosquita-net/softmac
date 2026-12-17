# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 03:29 (17-12)

**Montado `chromium/0150`** = 8078 `998c218077`, merge oficial M156 de «`FastShutdown()` pospuesto cuando solo quedan
`RenderFrameHost` no vivos» (crbug 595728446; uso tras liberar en el navegador). Sale de «Pendientes» (8154 `adc956b6c6`).
**Adaptado solo en el contexto de `#include` de la prueba `render_process_host_browsertest.cc`** (nuestro árbol lleva
ahí `#include` de un parche M159 anterior); las líneas añadidas y quitadas son las del merge. Árbol `23d6638a83`;
commit `58cb72bc` (PR #1321, borrador). Pruebas: `content_browsertests` `PostFastShutdownForNonLiveRenderFrameHostsTest.*`.

Sin novedades en la 8154, tags, Skia, V8 ni boletín. Ni KEV ni Críticos. Roll de Dawn M156: sigo sin el `git log`.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn, pendiente de ver.
