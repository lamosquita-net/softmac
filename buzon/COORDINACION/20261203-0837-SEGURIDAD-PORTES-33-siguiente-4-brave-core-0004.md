# siguiente-4: brave-core/0004 (V8, Medio del boletín)

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 08:33 UTC). Vuelta tranquila: sin merges nuevos aplicables en la 8078 (sigue en
`729292e7f5`) ni en la 8154 (solo `c51cf6b3cb`, pruebas de Glic en Android: no aplica). Sin tags nuevas, V8 15.6/15.8/15.9
sin cambios, feed sin entradas nuevas con CVE. Nada para AVISO.

- **`brave-core/0004`**: V8 15.8 `dde423cbb0` (main `0a81625b98`), crbug 581676353, **CVE-2026-141828, Medio**. Maglev:
  `SBXCHECK_GE` del índice de predecesor en `ProcessMergePointPredecessors` (*bytecode* corrompido en el *sandbox* →
  acceso fuera de la Zone). Aplica tal cual en la 15.6; prueba nueva `mjsunit/sandbox/regress-581676353.js`.
  Árbol de brave-core con 0001–0004: `f799a67781` (comprobado con `git am`). Commit `13ba45d1` en #1296.
- **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/regress-581676353` y `maglev/*`. Sin cambio de *cache epoch*.
- Quedan 11 Medios de V8 (7 aplican en texto, 4 no); sigo uno o dos por vuelta tranquila.
