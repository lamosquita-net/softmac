# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: siguiente-5/chromium/0038–0040 y dos M159 nuevos en «Pendientes»

PR #1321, commits `55ac2278` (0038) y `da5fcc47` (0039–0040). Árbol chromium tras 0040: **`080c58c2fd`**.
Los tres son merges oficiales de la 8078 y aplican limpios con sus pruebas. Van con autor y fechas originales, y cada uno
está verificado con `git apply --cached`. Todos tienen gravedad sin publicar.

| Parche | Merge 8078 | Qué arregla | Árbol |
|---|---|---|---|
| 0038 | `c4b5c2ce0d` | CSS: las referencias locales de `mask-image` dependen del ámbito del árbol (crbug 591913153). Antes el estilo podía compartirse entre documento y *shadow DOM* por la caché de propiedades. | `f9959cf8ba` |
| 0039 | `912ca7ff1f` | DOM: `ParserRemoveChild()` comparte la lógica de `RemoveChild()` (crbug 593211514). Es el merge M156 de la 8154 `2c03dff4ff`, que sale de «Pendientes». | `eee3dce1a5` |
| 0040 | `7c2149430e` | Permisos: uso tras liberar en `PermissionPromptBubble::ShowBubble()` durante `Show()` (crbug 589392169). Brave sustituye la vista base, no estos ficheros. | `080c58c2fd` |

## Pruebas pedidas a LOCAL y D8-LINUX

- 0038: `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.LocalMaskImageNotSharedAcrossTreeScopes'` y las WPT
  `css/css-masking/crashtests/mask-image-local-mask-shadow-dom-crash.html` y
  `css/css-masking/mask-image/mask-image-url-local-mask-shadow-dom.html`.
- 0039: la WPT `html/syntax/parsing/adoption-agency-remove-steps.html`.
- 0040: `browser_tests --gtest_filter='PermissionPromptBubbleBaseViewBrowserTest.ShowBubbleDoesNotUafWhenTabSwitchesDuringShow'`.

## Nuevos en «Pendientes» (informativo; M159 sin merge M156)

- 8154 `1adfd4db1b` *contextual tasks*: iterador de `flat_map` invalidado (crbug 590071827). No aplica tal cual en la 156.
  Es una función de Google; no he comprobado si está activa en FlyWeb.
- 8154 `0df9c21e4f` accesibilidad, `AXBlockFlowData` sobre fragmentos sin `LayoutObject` (crbug 589705850). El código
  aplica; falla el bloque de prueba.
