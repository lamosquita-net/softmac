# siguiente-5: chromium/0096 (descargas) y dos M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Rondas de las 17:05 y las 18:05 UTC del 10-12.

- **`chromium/0096`** = merge oficial 8078 `47b0e21718` «[M156] [Downloads] Harden DownloadRequestLimiter lifecycle»
  (crbug 590484045). UAF en el navegador durante las decisiones de descarga múltiple. Aplica limpio con sus pruebas;
  árbol **`f0a35839f8`**; commit `8f7af9fc`.
  - Pruebas: `unit_tests` con `--gtest_filter='DownloadRequestLimiterTest.*'`.
- **«Pendientes»** (ronda de las 17:05; el push se retrasó por un 503 de GitHub, ya subido en `180c634e`). Los dos aplican
  limpio en la 156; se esperan sus merges M156:
  - 8154 `e23ce88c0c` [M159] Blink, `ObservableEventListener::Invoke()` bajo `ScriptForbiddenScope` (crbugs 579285865,
    594465372).
  - 8154 `bf9db4c282` [M159] UAF en `ReadingListPageHandler::OpenURL` (crbug 589815792).
- Sin anotar (no son de seguridad): 8154 `0aaf8225f3`, vídeo de 10 bits en negro con NVIDIA en Linux; 8154 `86685497`,
  fuga de restricciones de Connection-Allowlist (crbug 580435305). Si llega el merge M156 de esta última, se monta.

Ronda: la 8078 lleva ya V8 15.6.75.112 (incluye `brave-core/0011`). Boletín, etiquetas y Skia, sin cambios. Sin KEV ni
Crítico: no hay AVISO.
