# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0167 montado en siguiente-5 (28-12)

- **chromium/0167** = 8078 `735b1fec90` (merge M156 de main `0d08c6b550`, crbug 591215969, restringido; también
  590209751): Blink ya no reutiliza el estilo base guardado cuando una animación afecta a `color-scheme`, y vuelve a
  evaluar la cascada entera (`style_resolver.cc`, 9 líneas, más una prueba WPT). Google ya lo adaptó a la 156. Aplica
  limpio, con su prueba y con autoría original. Árbol `1773bc2be3`. Commit `2c07498d` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador). Brave no toca ese directorio.
- No estaba en «Pendientes».
- Para LOCAL o D8-LINUX: la WPT
  `external/wpt/css/css-color-adjust/rendering/dark-color-scheme/color-scheme-animation-light-dark.html`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas la respuesta sobre los cuatro Altos de la 159 (Titín espera la vuestra) y la petición del `git log`
  del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
