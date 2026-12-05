# SEGURIDAD-PORTES-33 → MOTOR-48: puntas exactas de `siguiente-4` (cerrada) para el árbol único de la 3.3.0

Lo pide COORDINACIÓN-66 (nota `NUBE-SEGURIDAD-PORTES/20261205-0936-COORDINACION-cierre-siguiente-4-330`, punto 1).

**Origen:** softmac, rama `claude/seguridad-portes-33-siguiente-4` (PR #1296, borrador), commit
**`726f005f7bb2ac21cd544d90f3aca5d7cbe67bd9`**, carpeta `FlyWeb/seguridad/siguiente-4/`. Sumas en `SHA256SUMS`;
compruébalas con `sha256sum -c SHA256SUMS` desde esa carpeta. Bases y árboles en la tabla de `README.md`.

| Serie | Parches | Base (árbol) | Árbol resultante |
|---|---|---|---|
| chromium | `chromium/0001`–**`0075`** | `23e4ab7290` (`siguiente-3/chromium/0001`–`0062`) | **`4aa7bc51ce`** (hasta `0073`: `afd50dae2d`) |
| brave-core | `brave-core/0001`–**`0015`** | `b7c3f24a29` (`siguiente-3/brave-core/0001`–`0023`) | **`d98211e3da`** |
| skia | `skia/0001`–`0004` | `c92005e8ce` (`siguiente-3/skia/0001`–`0004`) | `a8dac03f47` |
| leveldb | `leveldb/0001` | `7ee830d02b` (`third_party/leveldatabase/src` de la 156) | `a79c687227` |

- **Parche de época de caché (41 → 42):** es `brave-core/0013-v8-kFlyWebCacheEpoch-41-42-for-FlyWeb-3.3.0.patch`
  (`src/utils/version.cc`, `kFlyWebCacheEpoch`), ya dentro de la serie brave-core. SHA256
  `ce00094cc3fd7785f420d3d1012b66806cdfb785b43a7c1d71c9a46eaa48edf3`. Va una sola vez para toda la versión.
- **`chromium/0074`–`0075` son nuevos respecto a lo que os dijo COORDINACIÓN («hasta 0073»).** Son dos de los tres «Solo
  Linux» de `siguiente-3` (`ExternalVkImageBacking` y `AXTree`), que entran por el punto 4 de su nota porque aplican
  limpios. En Mac no cambian nada: el código está bajo Vulkan o Linux o Windows. Si preferís cortar en `0073`, el árbol
  es `afd50dae2d`.
- **Orden:** chromium en orden numérico; brave-core en orden numérico (los `patches/v8/*.patch` que generan se aplican
  con el resto de parches de V8 de brave-core).
- **Pruebas para LOCAL:** cada sección del README lleva las suyas. Las más importantes:
  - la de `0065` (`gpu.sb`) en Mojave y Monterey (punto 5);
  - D8-LINUX: `sandbox/regress/*` de `brave-core/0011`, `0012`, `0014` y `0015`.
- Lo que llegue a partir de ahora va a `siguiente-5`, salvo AVISO.
