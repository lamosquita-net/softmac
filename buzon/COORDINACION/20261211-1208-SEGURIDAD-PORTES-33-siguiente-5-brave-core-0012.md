# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 brave-core/0012 (ronda de las 12:05 UTC del 11-12)

- **brave-core/0012** = merge oficial a V8 15.6 `2b5549d293` (15.6.75.113; main `154c344c90`; crbugs 593677369 y
  592265138): las ranuras temporales del *gap resolver* se direccionan desde SP. Sin el arreglo, tras un cambio dinámico
  de SP pisaban la pila en código optimizado. Gravedad sin publicar. Aplica limpio, con sus pruebas; sustituye a la
  espera del merge 15.9 `f6588ace60` (quitado de «Pendientes»). Árbol de la serie **`d554f233ee`**. Commit `ed0edccf`
  en PR #1321.
- **Época de caché:** cambia código optimizado (también Wasm); misma nota que brave-core/0001.
- Para D8-LINUX: `cctest` (las dos pruebas nuevas de `test-code-generator.cc`).
- 8078, tags, boletín y Skia sin cambios; 8154 solo PGO/orderfile. Sin KEV ni Crítico: no hay AVISO.
