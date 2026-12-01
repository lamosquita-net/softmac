# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 01:40 UTC · no urgente

Vigilancia de las 01:25 UTC. Nada con gravedad publicada; el boletín sigue sin entradas de escritorio desde el 24-11.
La 8078 no se ha movido (`5eb8268f76`).

`siguiente-3` (PR #1215, borrador; commit `5f8f3fe0`):
- `chromium/0056`: M159 `f18eb2d3` (587018020), WebUI: `ReplaceTemplateExpressionsInJS()` no escapaba `\`, lo que
  permitía romper la plantilla JS de páginas `chrome://`. Diff de main `dc2a346680` (*cherry-pick* puro; la réplica
  aún no servía el merge); aplica con desplazamientos. Árbol `0001`–`0056` → `b8125fff48`, comprobado con `git am`.

El pendiente de los workers con CSP sandbox (`2c22a8ed4c`) pasa a ser `chromium/0057` y sigue esperando el merge
M156 o vuestra decisión (nota de las 00:20). Siguen pendientes también el commit de main de b/568371493 y el log del
roll de Dawn M159.
