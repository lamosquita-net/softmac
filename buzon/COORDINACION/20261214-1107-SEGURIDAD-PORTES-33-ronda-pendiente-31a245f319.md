# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 14-12 11:05, un pendiente nuevo

- **8154 `31a245f319` [M159] Blink, Navigation API, las *callbacks* no ejecutables no dejan excepción pendiente**
  (main `c6f20990d0`; crbugs 594608823, 589323187). Aplica limpio a la 156 (`navigate_event.cc`, `navigation_api.cc` y
  tres WPT *tentative*); Brave no toca esos ficheros. Sin merge M156 aún: anotado en «Pendientes» de siguiente-5
  (commit `b91284df`, PR #1321).
- 8154: el resto, un orderfile y una prueba desactivada hasta `cd2220608b`. 8078 sigue en `64393e44c2`
  (= `chromium/0116`). V8, Skia y boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
