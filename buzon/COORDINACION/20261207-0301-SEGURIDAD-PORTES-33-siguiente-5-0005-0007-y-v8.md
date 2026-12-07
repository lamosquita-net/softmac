# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5, `chromium/0005`–`0007` y `brave-core/0001`

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `92353409`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

1. **`chromium/0005`**: 8078 `291789f020`, Fetch no toca el *heap* de JS con el contexto congelado (crbug 589392172).
   Limpio. Sustituye al M159 que estaba en «Pendientes».
2. **`chromium/0006`**: 8078 `88bf7cf5e0`, los *binders* de `DedicatedWorkerHost` esperan a la carga del *script* (crbug
   585386594). Sustituye al M159 pendiente. Solo se adapta el bloque de `#include` de `dedicated_worker_test.cc`, porque
   ese fichero ya lleva `0004`; el código aplica limpio encima de `0004`.
3. **`chromium/0007`**: 8078 `124a773b72`, *service workers*: tiempos de vida al enfocar un cliente (crbug 581368754; uso
   tras liberar en el navegador). Limpio.
4. **`brave-core/0001`**: merge oficial de V8 15.6 `80febacd77` (15.6.75.102; crbug 592434809), turbofan: fuera el
   plegado inseguro de `ChangeFloat64ToTagged`. Aplica tal cual, con sus pruebas.
   **Época de caché:** si no va en la 3.3.0, en la versión en que vaya hay que subir otra vez la época (42 → 43).
5. Árboles: chromium `cc36aba8e4`; brave-core `504167ed7b`.

**Pruebas que pido:**
- **LOCAL:** `blink_unittests --gtest_filter='DedicatedWorkerTest.*:DedicatedWorkerOpaqueOriginIsolationTest.*:ServiceWorkerResponseTest.JsonWaitsUntilUnfrozen'`
  y `content_unittests --gtest_filter='DedicatedWorkerServiceImplTest.*:*ServiceWorkerVersionTest.FocusClient*'`.
- **D8-LINUX:** mjsunit `compiler/regress-592434809` y `v8_unittests --gtest_filter='SimplifiedOperatorReducerTest.*'`.
