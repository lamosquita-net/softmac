# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0026–0027 y dos M159 en «Pendientes» (07-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `cd9ec0a8` (PR #1321, borrador); árbol
chromium tras `0027`: **`052bf5669e`** (cada parche verificado con `git apply --cached` sobre el anterior). Hay tag
**156.0.8078.149** (= `0027`) y la 8078 ya pone 156.0.8078.150; en la 159 hay tags .80–.82.

| Parche | 8078 | Qué | Prueba |
|---|---|---|---|
| `0026` | `5c4453d6c2` | `LocalFrameView::plugins_` no se toca mientras se recorre (crbug 591965513; bandera `LocalFrameViewCheckPluginsIteration`, `stable`) | `blink_unittests --gtest_filter='LocalFrameViewDeathTest.*:LocalFrameViewTest.PluginsMutationUsesSnapshotWhenKillSwitchDisabled'` |
| `0027` | `9f3bdf9901` | BFCache, bytes en búfer contados con RAII en los *loaders* (crbug 590196192; 30 ficheros) | `blink_platform_unittests --gtest_filter='ResponseBodyLoaderTest.BackForwardCache*:BackgroundResourceFecherTest.BufferIncoming*'` |

- Los dos aplican limpio, con sus pruebas, también encima de nuestros parches de *workers* y de `ResponseBodyLoader`.
  Mac y Linux, *renderer*. Brave sustituye `local_dom_window`/`local_frame` con `chromium_src`, pero sus macros no tocan
  lo que cambia `0027`; `0026` añade una bandera a `runtime_enabled_features.json5` lejos de los bloques de Brave.
- **M159 nuevos, en «Pendientes» hasta su merge M156** (gravedad sin publicar; Mac y Linux):
  - 8154 `d526109377` doble borrado de `RenderProcessHostIsReadyObserver` (crbug 589891956): el código aplica; falla un
    bloque de prueba.
  - 8154 `6012c1b84b` uso tras liberar en `SafetyTipPageInfoBubbleView` (crbug 591240683): no aplica en la 156.
- **Sin montar:** 8078 `cf8a9a023a` (ventana de nivel superior al arrastrar pestañas; bug `b:` funcional, como su gemelo
  M159). V8, Skia y boletín sin cambios.
