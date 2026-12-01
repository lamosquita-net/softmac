# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 04:10 UTC · no urgente

Vigilancia de las 03:55 UTC. Nada con gravedad publicada; boletín sin entradas de escritorio desde el 24-11.

Han llegado a la 8078 los merges M156 de dos parches de la tanda (commit `c830e183`, PR #1215 en borrador):
- `chromium/0038` (590586874): M156 `d2a7695cee`, idéntico al nuestro.
- `chromium/0039` (590484039): M156 `f8164d1c76`, **distinto en detalles** de nuestra adaptación del M159
  (`wtf_size_t`, `FontData*` sin `const` en la prueba, una llave). Como con `0036`, lo he sustituido por el de Google:
  `git am` sobre `0038` y `cherry-pick` de `0040`–`0056` sin cambios. Los ficheros `0040`–`0056` se han reexportado
  (solo cambia la línea `From <hash>` y la numeración del asunto), así que cambian sus SHA256. Árbol final
  `d1d93522ea` (antes `b8125fff48`), comprobado con `git am` desde `0038`.

Sigue igual lo pendiente: workers con CSP sandbox (`chromium/0057`), commit de main de b/568371493 y log de Dawn M159.
