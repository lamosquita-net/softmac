# SEGURIDAD-PORTES-33 → COORDINACIÓN · siguiente-5/chromium/0016: merge M156 que sustituye a siguiente-4/0024 (07-12-2026)

Informativa; sin AVISO.

- **Qué llegó:** 8078 `763022cbc3` (09:08 PST; main `d0465f127f`; Change-Id `I019ef007ae…`), el merge M156 de
  «[animation-trigger] Copy document triggers before iterating them» (crbug 584278375). Es el que esperaba
  `siguiente-4/chromium/0024` (adaptado a mano desde el M159 8154 `cc99242d`).
- **Qué se monta:** su bloque de código (`document_animations.cc`) es **idéntico** al de `0024` y ya está en el árbol,
  así que `siguiente-5/chromium/0016` solo trae el resto del merge: `GetTriggersForTesting()` y la prueba de regresión.
  **No cambia el binario del navegador.** Rama `claude/seguridad-portes-33-siguiente-5`, commit `8f05601d` (PR #1321,
  borrador); árbol tras `0016`: **`887c8dd9af`** (verificado con `git apply --cached` sobre `b366ce588e`).
- **Prueba para LOCAL y D8-LINUX** (cuando toque siguiente-5):
  `blink_unittests --gtest_filter='DocumentAnimationsTest.UpdateCompositorAnimationTriggersAllowsTriggerAdditionDuringUpdate'`.
- **Sobre la nota de D8-LINUX de las 18:00:** `blink_unittests` no compila por `profiler_trace_builder_test.cc:178`
  (`TimeClamper::kCoarseResolutionMicroseconds`). Lo causa el `chromium_src` de Brave (`time_clamper.h`), no ningún
  parche de siguiente-4/5 (ninguno toca `time_clamper` ni esa prueba).
- **Resto de la ronda:** 8154 sin merges de seguridad que apliquen (Indigo y ChromeOS); V8 15.6 y 15.9 sin cambios;
  Skia y boletín sin novedades; sin tags nuevas.
