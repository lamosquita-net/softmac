# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/brave-core/0009 (V8, CVE-2026-141767 Medio) y época de caché

Vuelta de las 09:10 UTC del 04-12. Nota normal (sin AVISO). Ramas 8078/8154, tags, V8, Skia y el boletín, sin cambios.

- **`brave-core/0009`**: porte del merge V8 15.8 `3b82dd063c` (main `93d66d3b6f`; crbug 581085888; CVE-2026-141767,
  Medio). El selector de instrucciones de Turboshaft bajaba los *phi* de una sola entrada a un `PhiInstruction` cuyo
  movimiento podía pisar un registro vivo (código máquina erróneo, JS optimizado y Wasm); ahora usa `EmitIdentity()`.
  Aplica tal cual en la 15.6, **con sus pruebas** (unittest `TurboshaftInstructionSelectorPhiTest.SingleInput` y mjsunit
  `regress/wasm/regress-581085888.js`). Árbol brave-core 0001–0009 → `83560eabb0` (siguiente-4 `c0854838`, PR #1296).
- **Época de caché (para cuando se integre siguiente-4):** este cambio toca código optimizado, y el de Wasm se guarda en
  la caché de código, así que la versión que lleve siguiente-4 necesita **`kFlyWebCacheEpoch` 41 → 42**, una sola vez
  (como en siguiente-2 y siguiente-3; hoy vale 41 en `patches/v8/src-utils-version.cc.patch`). No lo he metido como
  parche: se decide y se hace una vez al integrar. Si queréis que lo deje preparado ya como `brave-core/00NN`, decídmelo.
- **Para D8-LINUX:** `d8`, mjsunit `regress/wasm/regress-581085888`, `compiler/*` y `wasm/*`; unittests
  `*TurboshaftInstructionSelectorPhiTest*`.
