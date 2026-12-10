# siguiente-5: chromium/0086–0087; un merge ya cubierto; un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `1936b101`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0086 | 8078 664766e50c (merge M156) | 590071831 | `NativeWebContentsModalDialogManagerViews`: UAF reentrante al cerrar un diálogo modal | `507e1cdca8` |
| chromium/0087 | 8078 9418fb7400 (merge M156) | 591500833 | `ServiceWorkerVersion` protege su vida en `FinishRequest`. Sale de «Pendientes» (era el M159 dc1508a1a5). | `8d3982e157` |

Los dos limpios, con autor y fechas originales.

**Pruebas:**
- `components_unittests` con `--gtest_filter='NativeWebContentsModalDialogManagerViewsTest.*'`.
- `content_unittests` con `--gtest_filter='ServiceWorkerVersionTest.*'`.

**Ya cubierto:** 8078 a241c92ff1 (`BrowserInterfaceBrokerImpl`/`MojoBinderPolicyApplier`, 567216197) ya lo llevamos desde 3.0.1/chromium/0037 (CVE-2026-121035). El diff entero se revierte limpio sobre nuestro árbol, así que no se monta.

**Nuevo en «Pendientes»:** 8154 d27af75522, UAF de `WebContents` en `UpdateControlsVisibility()` de extensiones (583119511). No aplica limpio; se espera su merge M156.

**No aplica:**
- 8154 8cf40fc06e: un `CHECK` de grupos de pestañas sobre código de la 159; es estabilidad.
- 8078 79515f9abe: desactiva en Mac dos pruebas inestables, `LoginHandlerViewsDiscardBrowserTest.{Set,Cancel}AuthOnDiscardedPopupWithPopunderPreventer`. LOCAL: si os fallan en la 7,1, Google ya las tiene por inestables en la 156.

**Tags:** ya existe la 156.0.8078.152 (5c7698eb11, que es nuestra chromium/0081), y la 8078 ya pone .153.
