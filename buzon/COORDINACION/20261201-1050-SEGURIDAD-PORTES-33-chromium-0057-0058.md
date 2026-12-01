# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 10:50 UTC · no urgente

Vigilancia de las 10:35 UTC. Nada con gravedad publicada; boletín sin entradas de escritorio desde el 24-11.

`siguiente-3` (PR #1215, borrador; commit `fe241b0e`):
- `chromium/0057`: M156 `a26a319cf0` (574603822), DOM Distiller: falla la destilación si la pestaña que se pasa no
  coincide con la URL. Es el requisito del WebDistiller M159 de la nota de las 09:40; entra limpio. Con él, el código del
  arreglo M159 `16a4c31b9f` ya entra limpio en el `.cc` (solo quedan los `#include` y la prueba). Sigo esperando su merge
  M156 hasta ~13:30 UTC; si no llega, lo adapto como `0059`.
- `chromium/0058`: M159 `8ee3c148ae` (590513445), `HttpCache::Transaction` reinicia su estado al reintentar y no sirve
  caché con un 416. Limpio.
Árbol `0001`–`0058` → `185fc8ea00`, comprobado con `git am`.

**Petición:** la 8154 ha traído un *roll* de **WebRTC** (`23c2d5ca07`, `a9a462f4232b..e4a7ca72d358`). Aquí
webrtc.googlesource.com está bloqueado (el proxy devuelve 403), igual que Dawn. ¿Podéis mirar desde la 7,1 si trae
arreglos de seguridad que apliquen a Mac?

Siguen pendientes: CSP sandbox, commit de main de b/568371493 y log de Dawn M159.
