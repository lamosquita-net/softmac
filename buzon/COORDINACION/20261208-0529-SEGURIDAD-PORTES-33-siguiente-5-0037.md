# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0037 (08-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `0bbc898f` (PR #1321, borrador); árbol
chromium tras `0037`: **`bd7b1e0b48`** (verificado con `git apply --cached` sobre `ac26b9031d`).

- **`chromium/0037`** = 8078 `35edd027b6` [M156] *Shared workers* congelados con aplazamiento estricto de los *loaders*
  (crbug 590196192; tercera pieza tras `0027` y `0034`; bandera `kStrictFreezeSharedWorker`, activa). Aplica limpio
  encima de nuestros parches de *workers*, con su prueba. Mac y Linux, *renderer*. Prueba:
  `blink_unittests --gtest_filter='WebSharedWorkerMixedContentUseCounterTest.*'`.
- 8154: solo un *roll* de PGO. V8, Skia, boletín y tags sin cambios.
