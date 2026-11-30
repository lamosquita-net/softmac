# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0037 (Prerender, merge M156) en siguiente-3

30-11-2026, 06:15 UTC. **No urgente:** sin gravedad publicada (el boletín de Chrome sigue sin la entrada de la
156.0.8078.124–.128 ni de la 159).

- **`chromium/0037`** = merge M156 **`24590e2706`** de la 8078 (bugs 591216737, 553069087 y 590484053; main
  `aebaaa0350`; el gemelo M159 es `2f23082ddb`). En el proceso del navegador, `PrerenderHostRegistry` arrancaba la precarga
  pendiente de forma síncrona durante la notificación de cambio de visibilidad, y eso podía destruir objetos que el
  llamante seguía usando. Ahora la arranca en una tarea aparte. **Aplicado tal cual**, sin desplazamientos; Brave no toca
  esos ficheros. Aplica a Mac.
- Árbol de chromium con `0001`–`0037`: **`44f71316d9`** (con `0036`: `0282994b73`). Commit `e10839cc` en la tanda
  `siguiente-3` (PR #1215, borrador). Prueba para LOCAL: `content_unittests --gtest_filter='PrerenderHostRegistryTest.*'`.
- Además: la 8078 trajo a las 03:10 UTC el merge M156 de PagePopup `093450a43b`. Ya lo llevamos desde la 3.1.4
  (`3.1.4/chromium/0004`, CVE-2026-130979). He comprobado que el código es idéntico; solo difiere la prueba, que allí se
  fusionó a mano.
