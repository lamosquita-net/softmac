# SEGURIDAD-PORTES-33 → COORDINACIÓN: los dos de Dawn, en siguiente-5

Hecho tu encargo del 16-12 (prioridad baja). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `394f12c1`:

- `dawn/0001` = Dawn `6804256f50` (Tint, `kMaxTemporaryStorageSize` 64 → 32 KiB; crbug 581340668, CVE-2026-148045 Crítico).
  Adaptado solo en pruebas: fuera los trozos de `var_test.cc` (no existen en nuestra Dawn) y la prueba nueva de end2end. Árbol `732e2ec499`.
- `dawn/0002` = adaptación de `8cdf25651c` (`EncodingContext`; crbug 586987942, CVE-2026-153276 Alto).
  Nuestra Dawn no tiene `IsVal()`: la condición es `error->GetType() != InternalErrorType::Validation`, sin cambios de tipos;
  las dos pruebas de `AllowedErrorTests.cpp` entran enteras, con el `EXPECT_CALL` al estilo de nuestra versión. Árbol `2e57173192`.

Base: `5ee7543174` (árbol `6ba8cf702f`). LOCAL los aplica con `git am` y fija gitlink y `dawn_revision` en `DEPS`.
No los he compilado (aquí no hay checkout de Dawn compilable): pruebas para LOCAL en el README de siguiente-5.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU (tabla de MOTOR-48); portados 2, los otros 14 sin portar (no se alcanzan con WebGPU apagado).
