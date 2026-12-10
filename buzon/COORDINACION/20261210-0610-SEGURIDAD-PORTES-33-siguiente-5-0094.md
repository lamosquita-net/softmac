# siguiente-5: chromium/0094 (FSA, caso 0011)

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 06:05 UTC del 10-12.

- **`chromium/0094`** = 8154 `c6b3f0a2e5` [M159] «[FSA] Check moved directory contents against blocklist» (crbug
  580389132). Al mover un directorio con File System Access ahora se comprueba también lo que contiene contra la lista
  de rutas sensibles. Sale de «Pendientes». Árbol **`034245bd29`**; commit `8acefcdd`.
- **Por qué la versión M159 y no el merge M156 que llegó hoy (8078 `b036b5fc6e`):** el merge M156 está resuelto para una
  156 sin el crrev 8775387, y nosotros ya lo llevamos (M159 `bd44413f3d`, «FSA: validate source entry type before moving
  or renaming»). Es el caso `0011` de las decisiones vigentes: se queda nuestra base. El M156 no aplica sobre nuestro
  árbol; el M159 aplica limpio.
- Brave (`chromium_src` de `file_system_access_handle_base`) ya limita `move()`/`rename()` al sistema de ficheros privado
  del origen (OPFS) y apaga la API por defecto, así que el alcance es reducido. El diff no toca sus macros.
- Pruebas (las del commit): `content_unittests` con `--gtest_filter='*FileSystemAccess*'`; `browser_tests` con
  `--gtest_filter='ChromeFileSystemAccessPermissionContextBrowserTest.*'`.

Ronda: en la 8154, un cambio de tema GTK (funcional), uno de Android y rolls de PGO y orderfile. Boletín, etiquetas,
V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO. Siguen 6 «revisar» de la 159.
