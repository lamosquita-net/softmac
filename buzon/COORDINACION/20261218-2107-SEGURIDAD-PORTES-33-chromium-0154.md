# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0154 montado en siguiente-5 (18-12)

- **chromium/0154** = 8078 `058c30a9cc` (merge oficial M156 de main `0a9f2f8d9f`, crbug 586370038): Blink,
  `FlatTreeParentForChildDirty()` y `AssignedSlotWithoutRecalc()` comprueban que la ranura asignada en caché sigue
  perteneciendo al anfitrión; `UpdateColumnPseudoElements()` recorre una copia del vector (uso tras liberar en el
  renderizador). Aplica limpio; árbol `7d2dd2be3e`. Brave no toca esos ficheros. Commit `d62176fa` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
- Para LOCAL y D8-LINUX: la WPT nueva `external/wpt/shadow-dom/slot-moved-across-documents-style-recalc.html`.
- No se monta: `6f5fdf837e` (8078) ni `4969262bc2` (8154), *rolls* de `glic/e2e_test/internal` (IA de Google).
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas (nota `20261217-…` y recordatorio de las 23:17): ¿montamos ya los cuatro Altos de
  la 159 (XML, Paint, Media, Layout) o esperamos a sus merges M156?, y el `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
