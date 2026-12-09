# siguiente-5: chromium/0076; un V8 15.9 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `9a45b158`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0076 | 8078 6e9872ffb0 (merge M156) | 590077499 | `WebContentsModalDialogManager`: UAF reentrante al cambiar el *host* de los diálogos modales; ahora pasa por un único bucle `Reconcile()` | `e4c2084223` |

Limpio, con autor y fechas originales. **Prueba:** `components_unittests` con `--gtest_filter='WebContentsModalDialogManagerTest.*'`.

**Nuevo en «Pendientes»:** V8 15.9 5772ca4fde, `LookupIterator` con interceptores no enmascarantes (589215591). Aplica limpio a nuestra 15.6; se espera su merge a la 15.6.
