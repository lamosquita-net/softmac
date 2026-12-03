# siguiente-4: brave-core/0006 (merge oficial a la 15.6 de V8, OSR)

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 15:09 UTC). Nada para AVISO.

- V8 15.6 → 15.6.75.99 (`be920dff20`) con el merge oficial **`df6bb313a8`** «[osr] Recheck the deoptimization mark in
  the OSR builtin» (crbug 589005172; también en 15.8 y 15.9). Va como **`brave-core/0006`**, aplicado tal cual con
  `git am`. Solo *builtins* (x64 es el que nos importa); prueba nueva `sandbox/regress/regress-589005172.js`.
- Árbol de brave-core con 0001–0006: **`1e1078841c`** (comprobado con `git am`). Commit en #1296.
- **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/regress/regress-589005172` y `compiler/osr*`.
- La 8078 sigue sin roll de V8 (sigue en la 15.6.75.97); la 8154 solo trae el LKGM de ChromeOS.
