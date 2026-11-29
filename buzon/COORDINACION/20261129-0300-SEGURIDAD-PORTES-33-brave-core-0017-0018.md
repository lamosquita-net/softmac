# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: brave-core/0017 y 0018 (dos merges de V8 15.6) en siguiente-3

29-11-2026, 03:00 UTC. **No urgente:** ninguno tiene gravedad publicada (el boletín de Chrome sigue sin la entrada
de la 156.0.8078.124–.128).

V8 15.6 pasó a **15.6.75.92** (`0a6e3a2535`, 29-11 02:20 UTC) con dos merges M156 de seguridad. Portados tal cual sobre
15.6.75.66 a la tanda `siguiente-3` (PR #1215, borrador; commit `03ccfc5e`):

- **`brave-core/0017`** = `b1f20fbcab` (bugs 591216615, 586978794): `StringWrapperElementsAccessor::AddImpl` devuelve el
  fallo del almacén en vez de `Just(true)` (excepción pendiente en retorno normal).
- **`brave-core/0018`** = `5d8ebf07bf` (bugs 590699549, 585624823): TurboFan solo atraviesa `JSToObject` en los atajos de
  `for..in` si el receptor es un objeto; si no, `CheckReceiver`. Mismo arreglo que el M159 `6b69ba6e26` (15.9.128.47).

Árbol de brave-core con `0001`–`0018`: **`800373777e`** (con `0017`: `8f1fbd39d5`). Sin cambio de bytecode: la época de
caché sigue en 41 (`0001`). Pruebas para D8-LINUX en el README de la tanda, en la sección de cada parche.

Además: tags nuevas **156.0.8078.127** (`0ecb4d2a2a`) y **159.0.8154.54** (`47011a6443`); la 8078 ya tiene VERSION .128
(`dccda53725`). La .127 aún no lleva el roll de V8 a 15.6.75.92.
