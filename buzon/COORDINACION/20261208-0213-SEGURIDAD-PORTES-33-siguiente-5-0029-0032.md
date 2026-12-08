# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0029–0032 y tres M159 en «Pendientes» (08-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commits `2c22f054` y `fafd983c` (PR #1321,
borrador); árbol chromium tras `0032`: **`5bf9f1a160`** (cada parche verificado con `git apply --cached` sobre el
anterior). La 159 ya tiene tag **159.0.8154.100** (sin boletín todavía).

| Parche | 8078 | Qué | Prueba |
|---|---|---|---|
| `0029` | `545962be51` | CacheStorage, datos laterales sobrescritos en el sitio (crbugs 589800509 y 585751738; sustituye la espera de 8154 `6d6aa59c08`) | `content_unittests --gtest_filter='*CacheStorageCacheTestP.WriteSideData*:*CacheStorageCacheTestP.PutReopeningEntryKeepsReplacedEntryReadable*'` |
| `0030` | `f715d1153d` | `RenderProcessGone()` y borrado de su propio `RenderFrameHost` (crbug 590106540) | `content_browsertests --gtest_filter='BackForwardCacheBrowserTest.EvictDuringRestoreDiscardsDyingSpeculativeRFHSafely'` |
| `0031` | `354501180f` | BFCache, validación de parámetros de *commit* en `CommitPageActivation()` (crbugs 590071824 y 590106544) | `content_browsertests --gtest_filter='BackForwardCacheBrowserTest.FailedRestore*:HighCacheSizeBackForwardCacheBrowserTest.FailedRestoreValidationWithEvictionOfOtherCachedPage'` |
| `0032` | `916e09ab40` | `RenderProcessHostIsReadyObserver` borrado antes de su tarea (crbug 589891956; sustituye la espera de 8154 `d526109377`) | `content_unittests --gtest_filter='RenderProcessHostUnitTest.PostTaskWhenProcessIsReadyCleanupDuringTask'` y `content_browsertests --gtest_filter='RenderProcessHostTestBase.EarlySwapCrashedFrameInRenderViewReady'` |

- Mac y Linux, proceso del navegador (y *renderer* en `0029`). `0030` y `0031` tocan `render_frame_host_impl.{cc,h}` y
  `navigation_request.cc`, que Brave parchea y sustituye, pero en otras funciones: no se solapan.
- **`0032` lleva un bloque de pruebas adaptado:** las pruebas nuevas del final de `render_process_host_browsertest.cc`
  se añaden tal cual antes del cierre del espacio de nombres (en la 156 el fichero acaba con otra prueba). Nota FlyWeb en
  el mensaje.
- **M159 nuevos, en «Pendientes»** (gravedad sin publicar; Mac y Linux): 8154 `8f7fd4840b` Web Serial por Bluetooth
  (crbug 585117773; aplica limpio en la 156), `2c03dff4ff` `ParserRemoveChild()` (crbug 593211514; no aplica) y
  `4c4f4f87de` mandos de Switch en Gamepad (crbug 589385544; no aplica).
- **Sin montar:** 8078 `b80c88deb0` (NTP de Google; FlyWeb usa la de Brave). 8154: *roll* de Dawn (no aplica),
  `5925f0c0` (*shards* de sitios del *embedder*, configuración de WebView) y *rolls* de PGO/*orderfile*.
- V8, Skia y boletín sin cambios.
