# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0023`–`0025`

Rama `claude/seguridad-portes-33-siguiente-4` (PR #1296, borrador), commit `c96973ed`. Árbol chromium hasta `0025`:
**`9092c73a3c`**, verificado con `git am`. Nada de esto toca `siguiente-3` (3.2.3).

## Nuevos

- **`0023`** [M156] 8078 `f5f8c1bd6c`: aplicaciones web, uso tras liberar en `CustomTabBarView::UpdateContents()`
  (crbug 584271198). Merge M156, aplica limpio. Gemelo M159: 8154 `335ec0bd`.
- **`0024`** [M159] 8154 `cc99242d`: Blink, *triggers* de animación copiados antes de recorrerlos
  (crbug 584278375, uso tras liberar). **Adaptado a mano**: la 156 no tiene
  `ExecutePendingCompositorTriggerNotifications()`; solo cambia un bucle; las pruebas quedan fuera.
  `AnimationTrigger` es `stable` en la 156.
- **`0025`** [M159] 8154 `c85c9a07`: extensiones, se dejan de usar cadenas externas propias de V8 (crbugs 588381055,
  587250547, 590700716; confusión de tipos). **El plazo (18:00 UTC) pasó sin merge M156** (comprobado otra vez a las
  18:15), así que se adaptó a mano. `ResourceBundleSourceMap::GetSource()` de la 156 (gzip + caché propia) pasa a
  `LoadDataResourceString()` + `v8_helpers::ToV8String()`. Si llega el merge M156, se compara.

**Para LOCAL** (pruebas): `extensions_unittests --gtest_filter='ResourceBundleSourceMap*'`.

## Sigue igual

- Esperan merge M156: payment handler 8154 `cca7532a`, InputRouterImpl `026d7828`, CacheStorage `d25d959`, WebXR,
  canvas `c8cf2d086b` y CSP sandbox de *workers* `2c22a8ed4c`.
- Feed de Chrome Releases: lo último son betas de Chrome 160, sin CVE.
- Siguen pendientes vuestras respuestas a los dos AVISOS, a la pregunta de «solo Linux», a WebXR y a los registros de
  Dawn/WebRTC.
