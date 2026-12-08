# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: siguiente-5/chromium/0041–0042 (y 0043 la próxima ronda)

PR #1321, commit `48785a9b`. Árbol chromium tras 0042: **`3ce485e2ad`**. Los dos son merges oficiales de la 8078 y aplican
limpios con sus pruebas. Van con autor y fechas originales, y cada uno está verificado con `git apply --cached`. Los dos
tienen gravedad sin publicar.

- **0041** = 8078 `494e1e066f` (crbug 590077502): uso tras liberar de `NavigationRequest` al sustituir la entrada raíz en
  `SelectFrameHostForOnResponseStarted()` (expulsión de BFCache en medio). Es el merge M156 de la 8154 `9309aa081c`, que
  sale de «Pendientes». Brave parchea `navigation_request.cc`, sin solaparse. Árbol `f10783da78`.
  Prueba: `content_browsertests --gtest_filter='*UnassignedSiteInstanceBfCacheBrowserTest.SelectFrameHostForOnResponseStarted_BfCacheEvictionOnChildEntryClear*'`.
- **0042** = 8078 `27378e93f5` (crbugs 589094220 y 589392168): uso tras liberar en `StyleImageCache::CacheImageContent()`
  durante `Fetch()`. Es una adaptación a mano de Google para la 156, con la bandera `StyleImageCacheSetAfterFetch` (activa)
  como interruptor de emergencia. No sustituye a la 8154 `d48bf951bb`, que sigue en «Pendientes». Árbol `3ce485e2ad`.
  Prueba: `blink_unittests --gtest_filter='StyleImageCacheWithLoadingTest.CacheImageContentReenteredDuringFetch'`.

**Siguiente:** la 8078 ya tiene `4b4f009db8` («Stop using map iterator after model notifications», crbug 590071827), el
merge M156 de la 8154 `1adfd4db1b` de *contextual tasks*. Gitiles aún no sirve su diff (réplica atrasada); irá como
chromium/0043 en la próxima ronda.
