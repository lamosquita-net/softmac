# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/brave-core/0008 (V8, desoptimizador, CVE-2026-141876 Medio)

Vuelta de las 06:57 UTC del 04-12. Nota normal (sin AVISO). Ramas 8078/8154, tags, V8, Skia y el boletín, sin cambios.

- **`brave-core/0008`**: porte del merge V8 15.8 `c292af6c15` (main `63841e8e21`; crbug 581085117; CVE-2026-141876,
  Medio, del boletín del 01-12). El desoptimizador hace `SBXCHECK` de que la ranura de contexto de un marco no
  optimizado y todos los valores materializados son objetos del *heap* (evita que un contexto corrompido dentro del
  *sandbox* acabe como marcador de tipo de marco). El código aplica tal cual en la 15.6; **sin su prueba**
  (`mjsunit/sandbox/regress/regress-581085117.js`), que usa `HEAP_NUMBER_TYPE` en los mapas de pruebas del *sandbox*,
  inexistente en la 15.6. Nuevo `patches/v8/src-deoptimizer-deoptimizer.cc.patch` y entrada en
  `patches/v8/FLYWEB-SECURITY.md`; sin cambio de *cache epoch*. Árbol brave-core 0001–0008 → `feb7300533`
  (siguiente-4 commit `ad86fe74`, PR #1296).
- **Para D8-LINUX** (cuando toque): `d8` con *sandbox*, mjsunit `sandbox/*`, `deopt*` y `compiler/deopt*`.
- Cuarto de los 13 Medios de V8 15.8; quedan cinco que aplican en texto y cuatro que fallan.
