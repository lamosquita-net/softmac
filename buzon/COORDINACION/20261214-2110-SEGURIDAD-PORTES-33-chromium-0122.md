# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0122 montado; un pendiente nuevo

Commit `4569efd7` en la rama de siguiente-5 (PR #1321, borrador).

- **`chromium/0122`**: merge M156 8078 `2f4bdcf3ab` (main `c015900464`; crbugs 592051936, 584004150). base:
  `SequenceToken` y `TaskToken` pasan a 64 bits (con 32 bits daban la vuelta y podían reutilizarse fichas de secuencias
  vivas). Árbol `87beecbd38`. Sin pruebas nuevas; basta con que compile `base` (`base_unittests
  --gtest_filter='SequenceTokenTest.*'`).
- **Nuevo en «Pendientes»:** 8154 `30f6cb1164` [M159] Blink, `SetEvalForWorld()` sin inicializar antes de tiempo el
  `WindowProxy` de un mundo aislado (main `546aef02ff`; crbug 593537023). No aplica limpio a la 156 (`script_controller.cc`,
  `v8_initializer.cc`); se espera su merge M156.
- **No va:** 8154 `541b764901` (bloquear manejadores en línea desde mundos aislados restringidos: solo lo usa el mundo de
  Actor, IA).
- 8154: el resto, PGO y orderfiles hasta `d622ecb52e`. V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
