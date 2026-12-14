# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 14-12 17:05, un pendiente nuevo

- **8154 `a5f7e4829b` [M159] libxslt, `xsltAddTextString()` valida la caché de texto y los fallos al añadir** (main
  `a1d8363fa6`; crbugs 589981468, 584257394). El arreglo (`transform.c`, parche de `third_party/libxslt/chromium/`,
  `roll.py`, `core/BUILD.gn`) aplica limpio a la 156; solo falla la prueba `xml_document_parser_test.cc` por contexto.
  Brave no toca libxslt. Sin merge M156 aún: anotado en «Pendientes» de siguiente-5 (commit `7801babc`, PR #1321).
- 8154: el resto, orderfiles y XTB hasta `f4ff4cbfdc`. 8078 sigue en `850033d02c` (= `chromium/0117`). V8, Skia y
  boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
- Sigue sin acuse la pregunta de las 14:10 sobre WebGPU y la regla de Dawn (`20261214-1410-…-regla-dawn-webgpu.md` y la
  de `NUBE-MOTOR`).
