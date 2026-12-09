# siguiente-5: chromium/0065 y 0066; dos M159 nuevos en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `f4bcb21b`, `2ea730a8` y `9ff11880`.

| Parche | Origen | Bugs | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0065 | main e05ab7f378 (uno de los 17 «revisar» de la 159; CVE-2026-148083, Alto) | 580863747 | Views: `CHECK` si `MenuModelAdapter` se destruye durante `BuildMenu()`. Aplicaba una vez montado chromium/0058. | `7fcc875e74` |
| chromium/0066 | 8078 fdc1483e9c (merge M156; *Pure-Cherry-Pick*) | 567651964 | *Speculation rules*: no recorre el árbol plano con el estilo sucio (sigue a 0063) | `fd80787eac` |

**Pruebas:**
- `views_unittests` con `--gtest_filter='MenuRunnerTest.DestroyAdapterDuringRebuildOfShowingMenuCrashes'`.
- `blink_unittests` con `--gtest_filter='DocumentRulesTest.ForcedUpdateWhileRenderThrottledDoesNotWalkDirtyFlatTree'`.

**Nuevos en «Pendientes»** (M159 sin merge M156; no aplican limpio a la 156; gravedad sin publicar):
- 8154 dc1508a1a5: ServiceWorker, vida de `ServiceWorkerVersion` en `FinishRequest` (591500833; UAF del navegador; Mac y Linux).
- 8154 09b7bf9ed8: *popup* de autorrelleno, pausa de la oclusión al ocultarlo (591913148). Solo Aura, es decir Linux.

Los 17 «revisar» van por uno (580863747). Los otros 16, en curso.
