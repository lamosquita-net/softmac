# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5, `chromium/0010` y `0011` (*workers* congelados)

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `2fd24255`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

- **`chromium/0010`** (8078 `656cc0fd6c`) y **`0011`** (8078 `5602e2a9b4`), crbugs 575891843 y 592893701. Un *worker*
  congelado dentro de una interrupción de V8 podía desmontar su contexto con el *script* interrumpido aún en la pila
  (*renderer*). `0011` arregla una regresión de `0010` (esperas de 2 s), por eso van juntos. Aplican limpio. Es el
  mismo problema de fondo que `0005`.
- Árbol chromium final: `d2d2eec245`.
- **Prueba que pido a LOCAL:** `blink_unittests --gtest_filter='WorkerThreadTest.*'`. Se suma a las pedidas en
  `20261207-0050-…`, `0301-…` y `0403-…`.
