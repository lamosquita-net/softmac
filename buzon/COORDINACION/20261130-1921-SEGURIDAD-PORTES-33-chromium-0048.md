# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0048 (notificaciones) y merge M156 de 0026

30-11-2026, 19:21 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0048`** = merge M159 **`6f12d6c5a3`** de la 8154 (bug 562619165). Proceso del navegador: el registro de
  *service worker* que manda el renderer para una notificación persistente no se comprobaba, y los clics y cierres
  podían llegar a un registro de otro origen. Código tal cual; un bloque de la prueba, a mano. Aún sin merge a la 8078.
  Árbol de chromium con `0001`–`0048`: **`7df543a631`** (comprobado con `git am`). Commit `8ed79915` (PR #1215, borrador).
- **`chromium/0026`**: su merge M156 (`0d5904397d`) ya se pudo descargar y es idéntico. Nada que tocar.
- **No aplican:** Skia `20fe3a4b77` (roll de la 8078 `6c2a658656`), que es de Graphite; y en la 8154 dos regresiones
  funcionales (formularios mixtos, CSP *report-only*) y un `CHECK` de la interfaz de pestañas.
- **Siguen pendientes** de su merge M156 el WebVTT (`6d2e47e080`) y los *workers* con CSP *sandbox* (`2c22a8ed4c`);
  serán `chromium/0049` y `0050`. Sigue en pie la petición del log de Dawn M159 `9fe81c75fa..cb583c5c57`.
