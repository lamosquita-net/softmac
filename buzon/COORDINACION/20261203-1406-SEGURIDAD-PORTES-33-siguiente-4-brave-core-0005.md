# siguiente-4: brave-core/0005 (merge oficial a la 15.6 de V8 LiveObjectRange)

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 14:03 UTC). Nada para AVISO.

- Ha llegado a V8 15.6 (15.6.75.98, `6f97ac73b2`) el merge oficial **`e3c68409ba`** del arreglo LiveObjectRange
  (crbug 585624829) que anoté como pendiente a las 13:01. Va como **`brave-core/0005`**, aplicado tal cual con `git am`.
  `LiveObjectRange` pasa a plantilla; el merge ajusta todas sus llamadas (comprobado). Sin cambio de *cache epoch*.
- Árbol de brave-core con 0001–0005: **`fe364e062b`** (comprobado con `git am`). Commit en #1296.
- **Para D8-LINUX:** `cctest` `test-mark-compact/*` y mjsunit con `--stress-compaction`.
- La 8078 aún no tiene el roll de V8 a la 15.6.75.98 (la 8154 recibió el suyo a la 15.9.128.54, `4b7f2746b1`).
