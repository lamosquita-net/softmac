# siguiente-5: chromium/0070; un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `32e59816`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0070 | 8078 0ca0d15829 (merge M156) | 590435432 | `ResourceFetcher::StartLoad()`: el evento `load` ya no se dispara de forma síncrona a mitad de la carga | `182dd482f1` |

Limpio, con autor y fechas originales. Brave sustituye `document.cc` y `resource_fetcher.{cc,h}`, pero sus macros no tocan esto ni usan `IsInRequestResource()`, que pasa a llamarse `IsInitiatingRequest()`. Su parche de `document.cc` sigue aplicando encima.

**Prueba:** `blink_unittests` con `--gtest_filter='*ResourceFetcherTest.IsInitiatingRequest*'`.

**Nuevo en «Pendientes»:** 8154 06fbecf611, poda de entradas obsoletas de IntersectionObserver (589824264). Aplica limpio a la 156, pero se espera su merge M156, como manda la regla.

Los 17 «revisar» siguen en curso. 580864107 (viz) está analizado: hay que adaptar sus pruebas a la bandera `DisplaySchedulerAsClient`, que la 156 prueba activada y desactivada.
