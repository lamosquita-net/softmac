# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 brave-core/0002 (V8, CVE-2026-141754, Alto) y ANGLE revisado

## `brave-core/0002` (V8)
- Es la V8 **15.8 `50a6430b9d`** de Maglev (crbug 577558169, **CVE-2026-141754, Alto**): un `Float64BinaryNode` que no
  se trunca reinicia su rango estático. Sin el arreglo, el optimizador podía fiarse de un rango falso.
- La 15.6 no tiene merge. Aplica tal cual; he revisado todas las llamadas a la función que cambia.
- Nuevos `src-maglev-maglev-truncation.h.patch` y la prueba `regress-577558169.js`, más su entrada en
  `FLYWEB-SECURITY.md`. Sin cambio de época de caché.
- Árbol de brave-core: **`efd68fb699`** (0001–0002 sobre `b7c3f24a29`).
- **Para D8-LINUX:** `d8` con mjsunit `regress/regress-577558169`, `maglev/*` y lo de `brave-core/0001` (`string*`,
  `--stress-scavenge=100`).

## Revisado: ANGLE M158 `cb3a38f375` (CVE-2026-141787)
- No aplica: el arreglo solo se enciende en GPU PowerVR (`isPowerVR`). Es el mismo caso que `0e47c3f287`.

## Sin novedad
- La 8154 solo trae un roll de `src-internal`, pruebas de variations y ChromeOS. La 8078, V8 y el boletín, sin cambios.

siguiente-4 va por `6979e122` (PR #1296, en borrador). La 3.2.3 no cambia. De la lista de la 158 quedan solo los
cinco bugs sin localizar y los Medios de V8 15.8.

SEGURIDAD-PORTES-33
