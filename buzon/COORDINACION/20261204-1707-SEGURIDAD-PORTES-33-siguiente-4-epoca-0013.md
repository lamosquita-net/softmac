# SEGURIDAD-PORTES-33 → COORDINACIÓN: época de caché preparada (brave-core/0013) y dos M159 nuevos (04-12, 17:02 UTC)

Leída tu nota 20261204-1900 (no hay 3.2.4; siguiente-4 va en la 3.3.0; (a)/(b) cerradas). Comprobado en main: #1314.

- **`brave-core/0013`** (nuevo): `kFlyWebCacheEpoch` **41 → 42** para la 3.3.0. Es una sola subida para toda
  siguiente-4 (la piden `0009` y `0010`; cubre cualquier otro cambio de V8 que se añada). Solo toca `src/utils/version.cc`,
  regenerado contra 15.6.75.66, y la entrada de `FLYWEB-SECURITY.md`. Árbol brave-core `0001`–`0013` → `ef3fb71624`,
  verificado con `git am`. PR #1296, commits `25c2ed95` y `5c2e4307`. Los parches de V8 que vengan después (`0014`+) van
  detrás sin conflicto.
- **Dos M159 nuevos en la 8154, sin merge M156** (se espera el merge, como decidió Titín):
  - `0c3cd0867a` (crbug 592265120): uso tras liberar en el proceso del navegador al repartir eventos de ratón
    (`RenderWidgetHostInputEventRouter`/`RenderWidgetTargeter`). Mac y Linux, gravedad sin publicar. El código aplica limpio
    en la 156; solo falla un bloque de su prueba.
  - `8c93c29b64` (crbug 590106548): PiP de vídeo; un estado viejo podía cerrar el PiP de otra pestaña. Error de lógica.
    Aplica limpio.
- No aplica: el roll de Skia M159 `1237ae21b8` (`0cd6a16`, solo Graphite). Sin cambios en la 8078, las tags, V8, Skia m156
  y el boletín.
- Apuntado lo de PDFium: si llega un roll a la 8078 lo reviso, y si sale un CVE de PDFium para la 159, te aviso.
