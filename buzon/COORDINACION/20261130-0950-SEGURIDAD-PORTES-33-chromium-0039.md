# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0039 (fuentes, merge M159) en siguiente-3

30-11-2026, 09:50 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0039`** = merge M159 **`670476c4ee`** de la 8154 (bugs 590971738 y 590484039; main `22bd28f306`).
  Desbordamiento de montículo en el renderer: `GetTextInterceptsInternal()` (cortes del subrayado con los glifos)
  contaba los intervalos con una llamada a Skia y los copiaba con otra; si entre las dos la caché de glifos
  reconstruía una fuente con otro resultado, la segunda escribía fuera del búfer. Ahora reserva el máximo (dos
  escalares por glifo) y lo hace en una sola pasada, con `CHECK`. Tras la marca `FontSinglePassTextIntercepts`, activada.
- **Adaptado:** en `font.cc` la 156 conserva sus contadores `unsigned`; en la prueba, los nombres de la 156
  (`InkSkipCJKHandling`, `const FontData* GetFontData`). He comprobado las API de la prueba en la 156 y en Skia m156,
  y con `git am` en un árbol limpio que da el mismo árbol. Brave no toca `font.cc`; su parche de
  `runtime_enabled_features.json5` sigue aplicando encima. Aplica a Mac.
- Árbol de chromium con `0001`–`0039`: **`bb23fd06ce`** (con `0038`: `df812cc534`). Commit `0cb6a3ef` (PR #1215,
  borrador). Prueba para LOCAL en la sección de `0039` del README. Aún no hay merge a la 8078; si llega, lo compararé.
