# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0036 (08-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `1eb35e66` (PR #1321, borrador); árbol
chromium tras `0036`: **`ac26b9031d`** (verificado con `git apply --cached` sobre `73c3918065`).

- **`chromium/0036`** = 8078 `89c848e642` [M156] `ResourceFetcher` copia los conjuntos de imágenes antes de recorrerlos
  (crbug 576850257). Aplica limpio, con su prueba. Mac y Linux, *renderer*. Brave sustituye `resource_fetcher.{cc,h}`,
  pero sus macros no tocan estas funciones. Prueba:
  `blink_platform_unittests --gtest_filter='*ResourceFetcherTest.UpdateImagePrioritiesWithAdditionalRequests*'`.
- 8154: solo *rolls* de PGO, XTB y una prueba de Android. V8, Skia, boletín y tags sin cambios.
