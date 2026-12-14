# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0120 y 0121 montados; un pendiente nuevo

Commit `a3f8e1cc` en la rama de siguiente-5 (PR #1321, borrador).

- **`chromium/0120`**: merge M156 8078 `5c443f1f43` (main `d03ec5fdb0`; crbugs 588203879, 586650575). Graphite: el
  proceso de la GPU sale en cuanto Dawn pierde el contexto (antes seguía trabajando sobre memoria de GPU caducada). Solo
  macOS ≥ 11 (Graphite-Dawn; entra también por la regla nueva). Árbol `b7cb2b6409`. **Prueba:** `gpu_unittests
  --gtest_filter='DawnContextProviderTest.ErrorExitCallbackInvokedOnError'` (con `skia_use_dawn`).
- **`chromium/0121`**: merge M156 8078 `4f337b74d7` (main `8a9a56b5af`; crbugs 580843121, 586238776). WebXR: más puntos
  de entrada de WebGL respetan los *framebuffers* opacos. Árbol `299a283427`. Brave toca `webgl_rendering_context_base`
  y `webgl2_rendering_context_base` (`chromium_src` y parches de *farbling*), sin choque. **Pruebas:** las WPT
  `webxr/xrWebGLLayer_framebuffer_draw.https.html` y `webxr/xrWebGLLayer_opaque_framebuffer.https.html`; conviene que
  LOCAL confirme que los parches de Brave siguen aplicando.
- **Nuevo en «Pendientes»:** 8154 `f07a08a9a6` [M159] libxslt, `xsltLoadStylesheetPI()` (crbug 576097083). Aplica a la
  156 detrás de `a5f7e4829b` y `9762449b90` (los tres de libxslt, en el orden de la rama).
- **No van:** 8078 `7dc0f49529` (roll de ANGLE: solo un arreglo D3D11, Windows); 8154 `699a9eb7b5` (Actor, IA);
  `03d1c49240` (DBSC, migración de datos de red: funcional); `dc75e91637` (gemelo de 0121, cubierto).
- V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
