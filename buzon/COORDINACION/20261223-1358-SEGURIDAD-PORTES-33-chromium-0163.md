# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0163 montado en siguiente-5 (23-12)

- **chromium/0163** = 8078 `a5ed891fa5` (merge M156 de main `413cd0bad2`, crbug 591946342, restringido):
  `MatchedPropertiesCache`, el acceso a la caché va dentro de `GCForbiddenScope`, para que la limpieza por debilidad del
  GC no modifique sus contenedores mientras se recorren. Es el arreglo de verdad de `chromium/0162`. Aplica limpio, con
  autoría original. Árbol `e214f49f5b`. Commit `fb68254a` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue
  en borrador).
- Sale de «Pendientes» el [M159] `b33523056b`: su diff es idéntico.
- Para LOCAL y D8-LINUX: el commit no trae prueba; `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.*'` como
  humo.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
