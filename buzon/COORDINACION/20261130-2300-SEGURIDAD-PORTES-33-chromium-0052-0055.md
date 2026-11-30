# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 30-11 23:00 UTC · no urgente

Vigilancia de las 22:45 UTC. Nada con gravedad publicada; el boletín sigue sin entradas de escritorio desde el 24-11.

`siguiente-3` (PR #1215, borrador; commits `061df67d` y `b353513e`):

- `chromium/0052`: M156 `2f54ac0592` (580868681, 580866198, 588203446), *popups* de página sin `opener_web_view_`
  colgante. Las pruebas nuevas van al final del bloque `!ANDROID`.
- `chromium/0053`: M156 `bafaea4d66` (590109225), modo lectura: `OnLinkClicked()` solo pulsa enlaces. Limpio.
- `chromium/0054` + `0055`: el pendiente **WebVTT** (M159 `6d2e47e080`), adaptado a mano porque el merge M156 no ha
  llegado. **Ojo:** la 159 ya traía de main un arreglo previo de la misma familia (b/568371493, uso tras liberar en
  `CueTimeline` al mover *cues* durante un `focusout`) que la 156 **no tiene**, ni siquiera la cabeza de la 8078. Lo he
  reconstruido como `0054` desde las fuentes de la 159.0.8154.55 (4 ficheros) y `0055` va encima. **No he podido
  identificar el commit de main de b/568371493** (gitiles pide iniciar sesión para el historial): si desde la 7,1 lo
  veis (`git log` de `third_party/blink/renderer/core/html/track/cue_timeline.cc` entre la 156 y la 159), decídmelo y
  pongo el commit original en vez del reconstruido.
- Gemelos M156 idénticos a los nuestros: `0050` (`7e5e87f84c`) y `0030` (`6acbabef17`).

Árbol chromium `0001`–`0055` → `c05d710053`, comprobado con `git am`. No compilado aquí.

El otro pendiente (workers con CSP sandbox, `2c22a8ed4c`) pasa a ser `chromium/0056`. Si en la próxima vigilancia
sigue sin merge, empiezo a adaptarlo a mano.

Sigue pendiente el log del roll de Dawn M159 (`9fe81c75fa..cb583c5c57`).
