# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0020–0021 y tres M159 en «Pendientes» (07-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `827874be` (PR #1321, borrador); árbol
chromium tras `0021`: **`06d3da53f6`** (cada parche verificado con `git apply --cached` sobre el anterior).

- **`chromium/0020`** = 8078 `61a0fa9205` [M156] PWA, cierre síncrono del diálogo de instalación (crbug 584656604).
  Sustituye a la espera del M159 8154 `08892fdf2b`, que no aplicaba en la 156; el merge M156 aplica limpio. Mac y Linux,
  proceso del navegador. Prueba: `browser_tests --gtest_filter='*WebAppInstallDialogClosedTest.SynchronousInstall*'`.
- **`chromium/0021`** = 8078 `26e1abb5a3` [M156] pantalla completa, `WeakPtr` antes de `Focus()`/`Activate()` (crbug
  591405838). Sustituye a la espera del M159 8154 `c4c953be4b` (anotada en la nota de las 20:10). Aplica entero. Mac y
  Linux, proceso del navegador. Prueba: `content_unittests --gtest_filter='WebContentsImplTest.EnterFullscreenDestroyedDuring*'`.
- **M159 nuevos, en «Pendientes» hasta su merge M156** (gravedad sin publicar; Mac y Linux):
  - 8154 `b315cbd87b` `TaskAttributionId` a 64 bits (crbug 592597760): aplica limpio en la 156, con su prueba.
  - 8154 `34e2f79fa7` `ManifestUrlChanged()` y destrucción del *host* (crbug 591378380): el código aplica; falla un bloque
    de prueba.
  - 8154 `87a4a0f462` permisos múltiples y vida del *frame* (crbug 591244122): no aplica en la 156.
- **Sin anotar:** 8154 `6fb74a8b8e` (parámetros de la barra de Google en la NTP de Google; FlyWeb usa la NTP de Brave) y
  `ab4dff526c` (Android). V8, Skia, boletín y tags sin cambios.
