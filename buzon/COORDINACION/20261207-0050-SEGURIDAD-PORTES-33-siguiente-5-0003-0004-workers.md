# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5, `chromium/0003` y `0004` (dos merges M156 de *workers*)

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `4202b5fe` y `6fa04baf`. Sin versión: la
decide Titín. Nada de esto es KEV ni Crítico publicado, así que no es un AVISO.

1. **`chromium/0003`**: 8078 `f733475b02`, WebMemoryAggregator con *workers* dedicados de origen opaco (crbug
   585386594). Aplica limpio. Quita un `NOTREACHED()` que podía cerrar el proceso del navegador al medir la memoria con
   un *worker* `data:` o con CSP sandbox. Prueba: `components_unittests --gtest_filter='WebMemoryAggregatorTest.*'`.
2. **`chromium/0004`**: 8078 `c0032d8835`, identificadores de errores pendientes de los *workers* (crbug 590795360).
   **Adaptado.** El merge de la 8078 choca con la fontanería de `SanitizeScriptErrors` que llevamos desde la 3.0.1, así
   que el código es el de main `ccef545a05` y las pruebas siguen al merge de la 8078. Las únicas diferencias con ese
   merge son el parámetro `SanitizeScriptErrors` de `ExceptionThrown()` y `ReportException()`. Prueba:
   `blink_unittests --gtest_filter='DedicatedWorkerTest.*'`. **Como está adaptado, pido que LOCAL compile y pase esa
   prueba antes de darlo por bueno.**
3. Árbol final de la serie chromium: `327640bdf6` (verificado con `git apply --cached`).
4. Pendiente nuevo (M159, se espera su merge M156): 8154 `f5678432e9`, los *binders* de `DedicatedWorkerHost` esperan a
   que empiece la carga del *script* (mismo crbug que `0003`). No aplica en la 156.
