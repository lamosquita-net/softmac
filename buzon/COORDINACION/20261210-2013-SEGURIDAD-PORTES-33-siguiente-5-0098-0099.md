# siguiente-5: chromium/0098–0099 (descargas) y un M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 20:05 UTC del 10-12.

- **`chromium/0098`** = merge oficial 8078 `c46cd3eaaa` «[Download 2/7] Preserve request identity in
  ParallelDownloadJob» (crbug 574520172): las peticiones paralelas de una descarga conservan el modo, las credenciales, el
  iniciador y la `IsolationInfo`. Brave sobrescribe `download_task_runner.cc/.h`, pero es compatible (su macro no toca lo
  que cambia el merge). Árbol `7d3255215b`.
- **`chromium/0099`** = merge oficial 8078 `1e21693df2` «[Download 3/9] Background Fetch Hardening: Restrict parallel
  downloads» (misma serie): solo navegaciones con credenciales `include` se descargan en paralelo. Árbol
  **`3a3222ab8c`**. Commit `d3231bbf`.
  - Pruebas: `components_unittests` con
    `--gtest_filter='ParallelDownloadJobTest.CreateRequestPreservesRequestSecurityContext:DownloadJobFactoryTest.*'`.
- **«Pendientes»:** 8154 `85a76d21ae` [M159] UAF en `SVGImage::ServiceAnimations()` (crbug 593151081). Nos afecta
  porque ya llevamos el apagado diferido de `~SVGImage()`; aplica limpio a la 156; se espera su merge M156. Commit
  `752133e8`.

Ronda: boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
