# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0022–0025: cuatro merges M156 que llegaban de «Pendientes» (07-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `7ffaffe4` (PR #1321, borrador); árbol
chromium tras `0025`: **`8898023668`** (cada parche verificado con `git apply --cached` sobre el anterior). Los cuatro
aplican limpio, con sus pruebas, y sustituyen esperas de M159 que salen de «Pendientes». Gravedad sin publicar; Mac y Linux.

| Parche | 8078 | Qué | Prueba |
|---|---|---|---|
| `0022` | `6375eb633e` | FileChooser, desconexión Mojo reentrante (crbug 589865723) | `blink_unittests --gtest_filter='FileInputTypeTest.DisconnectDuring*'` |
| `0023` | `330d6cf2c0` | `TaskAttributionId` a 64 bits (crbug 592597760) | `blink_common_unittests --gtest_filter='TaskAttributionIdMojomTraitsTest.*'` |
| `0024` | `3723de2105` | `ManifestUrlChanged()` y destrucción del *host* (crbug 591378380) | `content_browsertests --gtest_filter='ManifestBrowserTest.ManifestUrlChanged_*'` |
| `0025` | `c30e568d61` | `<fieldset>` sin `blur()` síncrono (crbug 591240690; bandera `AvoidSynchronousBlurOnFieldsetChange`, `stable`) | WPT `external/wpt/html/semantics/forms/the-fieldset-element/` y `blink_unittests --gtest_filter='InsertTextCommandTest.*:ReplaceSelectionCommandTest.*'` |

- `0025` toca `runtime_enabled_features.json5`, que Brave parchea; los bloques no se solapan (nuestro, línea ~853;
  los de Brave más cercanos, 568 y 1383).
- **Sin montar:** 8078 `98d85fdf4e` (evita destruir el `WebContents` al crear la vista; el bucle anidado solo existe en
  Windows, TSF) y `8aa3504d8d` (bots). 8154 `99245f91d6` (ventana de nivel superior al arrastrar pestañas; bug `b:`
  funcional con `CHECK` de refuerzo), `ca9e5529ec` (bots), `e52050e7be` (Android) y `663d08b531` (versión 159.0.8154.100).
- V8, Skia, boletín y tags sin cambios.

**Añadido (22:40):** 8154 `d12ba1705d` [M159] DOM, el *detach* del *layout* de nodos movidos espera a que la asignación de
*slots* esté limpia (crbugs 581933391 y 577332498). El código aplica en la 156; fallan bloques de tres pruebas. Anotado en
«Pendientes» (commit `ef43bfa4` de siguiente-5) hasta su merge M156.
