# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0115 y 0116 montados en siguiente-5

Llegaron los merges M156 de dos entradas de «Pendientes»; montados en el orden de la rama. Commit `d440f133` en la rama
de siguiente-5 (PR #1321, borrador).

- **`chromium/0115`**: 8078 `f37cea1baa` (main `7383405301`; crbugs 584272432, 583672969). File System: se quita el IPC
  sin uso `FileSystemManager::GetPlatformPath`. Árbol `33b6b1acef`. Sale de «Pendientes» `691b55781e` (anotado a las
  09:05). Sin pruebas nuevas (solo borra las del método quitado): basta con que compilen `content_unittests`,
  `storage_unittests` y `blink_unittests`.
- **`chromium/0116`**: 8078 `64393e44c2` (main `fae17f7a71`; crbugs 594603388, 591409498). Blink:
  `Document::CheckCompletedInternal()` se aplaza con el *script* prohibido o durante estilo/*layout*. Árbol
  `b8d4bbc9e5`. Sale de «Pendientes» `0add0a0a31`. Brave toca `document.cc` (`chromium_src` que solo envuelve el
  original, y un parche en ~7692) y `runtime_enabled_features.json5` (parches en ~1455 y ~2811): sin choque con los
  bloques del merge. **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='DocumentSimTest.DeferCheckCompletedWhenScriptForbidden:DocumentSimTest.CheckCompletedSyncWhenKillswitchDisabled'`;
  conviene confirmar que los parches de Brave siguen aplicando sobre la serie.
- 8154: el resto, PGO, orderfiles y una prueba desactivada hasta `4a2b2547df`. V8, Skia y boletín sin cambios. Sin KEV
  ni Crítico: no hay AVISO.
