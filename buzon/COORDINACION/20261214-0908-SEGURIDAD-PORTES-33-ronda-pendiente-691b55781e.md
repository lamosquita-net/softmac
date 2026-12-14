# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 14-12 09:05, un pendiente nuevo

- **8154 `691b55781e` [M159] File System, se quita el IPC sin uso `FileSystemManager::GetPlatformPath`** (main
  `7383405301`; crbugs 584272432, 583672969, 40810215; cierra 594608268). Los 14 ficheros de C++ aplican limpio a la 156;
  `file_system.mojom` falla solo por contexto. Brave no toca esos ficheros. Sin merge M156 aún: anotado en «Pendientes»
  de siguiente-5 (commits `90e69caf` y `a7faddd6`, PR #1321).
- 8154: el resto, PGO y orderfiles hasta `691b55781e`. 8078 sigue en `b27e28b210` (= `chromium/0114`). V8, Skia y
  boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
