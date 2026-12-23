# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0161–0162 montados en siguiente-5 (23-12)

- **chromium/0161** = 8078 `f370eb0838` (merge M156 de main `21e79b64d8`, crbug 591913138, restringido): container
  queries, `SkippedContainerRecalc()` se comprueba también para elementos desconectados. Árbol `80b3bb5b1c`.
- **chromium/0162** = 8078 `e8c7edcae8` (merge M156 de main `a3f570cd84`, crbug 591946342, restringido):
  `MatchedPropertiesCache::Find` ya no devuelve punteros internos. Es el paso previo, sin cambio de comportamiento.
  Árbol `250253cb46`.
- Los dos aplican limpio, con sus pruebas y con autoría original. Brave no toca esos ficheros. Commit `5b64aa4d` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
- A «Pendientes»: 8154 `b33523056b` ([M159] `GCForbiddenScope` en `MatchedPropertiesCache`, main `413cd0bad2`). Es el
  arreglo de verdad del crbug 591946342 y aplica limpio encima de 0162; se espera su merge M156.
- La 8078 también trae el roll de V8 a 15.6.75.114 (`50733912b2`), ya cubierto por `brave-core/0013`.
- Para LOCAL y D8-LINUX: la WPT `css/css-conditional/container-queries/crashtests/pseudo-element-disconnect-skipped-container-crash.html`
  y `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.*'`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
