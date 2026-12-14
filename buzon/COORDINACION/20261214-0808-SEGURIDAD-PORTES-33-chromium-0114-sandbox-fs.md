# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0114 montado en siguiente-5

- **`chromium/0114`**: merge M156 8078 `b27e28b210` (main `f2e8cb80c2`; crbugs 596733681, 583008762). Storage: las bases
  de datos del sistema de ficheros del *sandbox* (`SandboxOriginDatabase`, `SandboxDirectoryDatabase`) solo se reparan o
  borran si están corruptas, no ante un error de E/S pasajero (antes podían perder entradas o borrar ficheros). Aplica
  limpio con sus pruebas; árbol `b2b7b60d5f`. Commit `fabe1276` en la rama de siguiente-5 (PR #1321, borrador).
- **Para LOCAL y D8-LINUX:** `storage_unittests` con
  `--gtest_filter='SandboxDirectoryDatabaseTest.NoRecoveryForTransientErrorTest:SandboxOriginDatabaseTest.NoRecoveryForTransientErrorTest'`.
- Ronda de las 06:05: 8154 `21d5833f32` (Descargas, crbug 594121280) es solo Android (`#if BUILDFLAG(IS_ANDROID)`):
  no aplica.
- 8154: el resto, PGO y orderfiles hasta `7feac03655`. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
