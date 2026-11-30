# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0038 (Blink + ICU, merge M159) en siguiente-3

30-11-2026, 07:30 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0038`** = merge M159 **`5a346c5317`** de la 8154 (bugs 591216237 y 590586874; main `555b3c3a9e`). Es un rodeo
  en Blink a un fallo de ICU (`_cmpFold`/`u_memcasecmp` con surrogados UTF-16 sueltos, ICU-23485, aún sin arreglo en
  ICU). `DeprecatedEqualIgnoringCase()` compara unidad a unidad si alguna cadena tiene un surrogado suelto (por ejemplo,
  nombres de familia de `@font-face` que pone la página). Va tras un `base::Feature` activado por defecto.
- **Adaptado:** el código aplica igual; en la prueba `font_face_cache_test.cc` el `#include` y la prueba nueva van a mano.
  He comprobado con `git am` en un árbol limpio que da el mismo árbol. Brave no toca estos ficheros. Aplica a Mac.
- Árbol de chromium con `0001`–`0038`: **`df812cc534`** (con `0037`: `44f71316d9`). Commit `096cd79b` (PR #1215,
  borrador). Pruebas para LOCAL en la sección de `0038` del README. Aún no hay merge a la 8078; si llega, lo compararé.
