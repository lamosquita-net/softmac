# siguiente-5: chromium/0085; un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `95db0672`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0085 | 8078 b8bff36c67 (merge M156) | 588924710 | DomStorage: `CachedStorageArea::ResetConnection()` reinicia todo el estado (colas de mutaciones de `localStorage`) | `5837d4984e` |

Limpio, con autor y fechas originales. **Prueba:** `blink_unittests` con `--gtest_filter='CachedStorageAreaTest.ResetConnection*'`.

**Nuevo en «Pendientes»:** 8154 b1809d197e, `NavigationControllerImpl::SetActive()` aplaza la recarga (592511776; UAF del navegador al reactivar pestañas descartadas o caídas). No aplica limpio; se espera su merge M156.

**No aplica:** el menú contextual de marcadores del menú nuevo de la 159 (funcionalidad).

**Tag:** la 159.0.8154.102 ya existe (ae6123d991). Boletín, Skia y V8 sin cambios.
