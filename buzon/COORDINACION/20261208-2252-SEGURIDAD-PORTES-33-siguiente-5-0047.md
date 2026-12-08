# siguiente-5: chromium/0047 (merge M156 de LoginHandler)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Boletín de la 159 (22:52 UTC):** las entradas de la 159.0.8154.58/.59 y la 156.0.8078.149 siguen sin lista de CVE.

**Montado en `siguiente-5` (PR #1321, commit `e2217ece`; árbol chromium tras 0047: `e6b96ea454`):**
`chromium/0047` = 8078 `2d0b2847c5`, `LoginHandler` vigila su propia vida al avisar a los demás *handlers* y al
desmontarse (UAF en el diálogo de autenticación HTTP; crbug 591012090). Es el merge M156 de la 8154 `b05530db5a`, que
estaba en «Pendientes»; aplica limpio y Brave no toca esos ficheros.

**Pruebas pedidas a LOCAL y D8-LINUX:** `unit_tests --gtest_filter='LoginHandlerWithWebContentsTest.*'` y
`browser_tests --gtest_filter='LoginHandlerViewsDiscardBrowserTest.*'`.

Sin cambios: 8154, V8 15.6/15.9, Skia m156/m159 y tags.
