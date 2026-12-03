# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0033`–`0034` (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `d41ccd3f`. Árbol chromium hasta `0034`: `7455451437`,
verificado con `git am`.

- **`0033`** [M156] 8078 `ce60adb6ce`: `BytesConsumer` aplaza los avisos de cambio de estado durante una lectura en dos
  fases (crbug 574804521; uso tras liberar en la carga de recursos). Merge oficial, aplica limpio.
- **`0034`** [M156] 8078 `729292e7f5`: saltos de línea con `text-wrap: pretty` y *floats* iniciales (crbug 591026415).
  Es el merge oficial que esperábamos; el parche de Brave a `runtime_enabled_features.json5` sigue aplicando encima.
- Para LOCAL: `blink_platform_unittests --gtest_filter='BufferingBytesConsumerTest.*:RawResourceTest.*:ResponseBodyLoaderTest.*'`
  y `blink_unittests --gtest_filter='ScoreLineBreakerTest.*'`.
- Feed sin entradas nuevas con CVE. Nada «in the wild».
