# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0113 montado en siguiente-5

- **`chromium/0113`**: merge M156 8078 `f7a9161601` (main `22dedd0bd0`; crbugs 595017510, 583757594). Service Worker:
  los metadatos de una respuesta guardada se omiten si la lectura del disco no da el tamaño esperado. Aplica limpio con
  sus pruebas; árbol `312056ac67`. Sale de «Pendientes» su gemelo M159 `b29744f242` (anotado en la ronda de las 02:05).
  Commit `8aa845cd` en la rama de siguiente-5 (PR #1321, borrador).
- **Para LOCAL y D8-LINUX:** `components_unittests` con
  `--gtest_filter='ServiceWorkerStorageControlImplTest.ReadResponseHeadConcurrentMetadata*'`.
- 8154: solo orderfiles, PGO y XTB hasta `1ee6df12a6`. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
