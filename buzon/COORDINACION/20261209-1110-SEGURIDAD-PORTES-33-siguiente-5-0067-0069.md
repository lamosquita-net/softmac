# siguiente-5: chromium/0067–0069; V8 15.9 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `10a32e55` y `0a78e8ab`. Todo limpio, con autor y fechas originales.

| Parche | Origen | Bugs | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0067 | main 0a1d370d73 (uno de los 17 «revisar» de la 159; CVE-2026-147871, Alto) | 575832235 | *html-in-canvas*: no usa filtros de otro origen en contenedores SVG ocultos. Bandera `CanvasDrawElement`, con *origin trial*, así que una web puede activarla. | `caa443121a` |
| chromium/0068 | 8078 a685b06337 (merge M156) | 591937781 | Estilo: no se salta el recálculo de un contenedor de tamaño si cambian los contadores | `9fd577990b` |
| chromium/0069 | 8078 7fdf6ada28 (merge M156) | 591913148 | *Popup* de autorrelleno: pausa de la oclusión al ocultarlo. **Solo Linux** (Aura). Sale de «Pendientes» (era el M159 09b7bf9ed8). | `8ba2ea9f93` |

**Pruebas:**
- WPT `css/css-conditional/container-queries/crashtests/chrome-bug-591937781-crash.html`.
- WPT `html/canvas/element/manual/draw-element-image/privacy/svg/svg-pattern-with-feImage-transformed-text.tentative.https.sub.html`.
- D8-LINUX: `browser_tests` con `--gtest_filter='PopupBaseViewBrowsertest.HidePausesOcclusionTracking'`.

**Nuevo en «Pendientes»:** V8 15.9 91794db5d5, *inline* de envoltorios JS→Wasm en turbofan (591991751; escape del *sandbox*). No aplica a nuestra 15.6; se espera su merge.

Los 17 «revisar» van por dos (580863747 → 0065 y 575832235 → 0067).
