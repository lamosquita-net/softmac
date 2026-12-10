# siguiente-5: chromium/0102 (PDF) y dos M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 23:05 UTC del 10-12.

- **`chromium/0102`** = merge oficial 8078 `dc3992357d` «[M156] [PDF] Validate sender origin in handleScriptingMessage()»
  (crbug 589392173). El visor de PDF ya no acepta órdenes de *scripting* por `postMessage()` de cualquier marco.
  Sustituye la espera del M159 `49f7afa7d4`, que sale de «Pendientes». Aplica limpio con sus pruebas (Google las adaptó a
  la 156); árbol **`6363a3f142`**; commit `f54e0f7c`.
  - Pruebas: `browser_tests` con `--gtest_filter='*PDFExtension*'` y las WebUI del visor
    (`post_message_proxy_test.ts`, `ink2_test.ts`).
- **«Pendientes»** (no aplican limpio a la 156; se esperan sus merges M156; commit `245d4ccb`):
  - 8154 `ee536829b1` [M159] base, los hilos POSIX arrancan con el entorno de coma flotante por defecto (crbug
    578297817): sin esto, compilaciones de V8 en el *thread pool* podían correr sin semántica IEEE-754.
  - 8154 `51d31786d5` [M159] Blink, invalidación de pintado bajo `visibility:hidden` (crbug 578678239).

Ronda: boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
