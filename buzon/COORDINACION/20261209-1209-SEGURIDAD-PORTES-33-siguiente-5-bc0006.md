# siguiente-5: brave-core/0006 (V8 15.6.75.108); un V8 15.9 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `316495cd`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| brave-core/0006 | V8 15.6 a994ede6e1 (15.6.75.108) | 591991751 | TurboFan: fija `implicit_arg` y `call_target` al hacer *inline* de envoltorios JS→Wasm (escape del *sandbox*). Sale de «Pendientes» (era el 15.9 `91794db5d5` de la ronda anterior). | `ab420f1295` |

- **Adaptación:** el código aplica tal cual. Solo la línea `SKIP` de `mjsunit.status` se ha puesto a mano, con nota FlyWeb.
- **Época de caché:** cambia código optimizado, así que pide época, como brave-core/0001, 0002 y 0004. Si no va en la 3.3.0, hay que subirla con la versión en que salga.
- **Pruebas (D8-LINUX):** `d8`, mjsunit `sandbox/regress/regress-591991751` (con las banderas de pruebas del *sandbox*) y `wasm/*`.

**Nuevo en «Pendientes»:** V8 15.9 `f6588ace60`, ranuras temporales del *gap resolver* (592265138). El código aplica a la 15.6, pero su prueba no existe ahí; se espera su merge a la 15.6.

El puerto loong64 `87cf1eea3c` (590922486) no aplica; su original x64 ya lo llevamos (roll de la 3.1.3 y siguiente-2/brave-core/0004).
