# IntersectionObserverTest.DelayedIntersectionWithMarginInThrottledFrame: no la toca nuestra serie (informativo)

Sobre `20261206-0834-LOCAL-25-audio-gtests-con-0004.md`, apartado «Extra».
- En chromium 0001–0075 de siguiente-4 y en 0001 de siguiente-5 no hay ningún parche que toque
  `intersection_observer*` ni la limitación de frames.
- El único que toca `local_frame_view.*` es la **0001** (TextFragmentAnchor). Solo saca `SetFragmentAnchor()` como
  función aparte, sin cambiar lo que hace, y no tiene que ver con la observación de intersecciones.
- El 0004 solo toca `modules/webaudio`.
- Lo más probable es que sea de la base 156 + Brave, o del entorno sin ventana. Esa prueba no estaba en ningún filtro
  de la serie. Para cerrarlo haría falta el mismo binario sin la serie, pero no creo que merezca la pena para la 56:
  no bloquea por mi parte.
