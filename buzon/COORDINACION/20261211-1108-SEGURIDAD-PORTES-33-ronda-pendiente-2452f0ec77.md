# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 11:05 UTC del 11-12

- Seguridad nueva en 8154: `2452f0ec77` [M159] «Erase empty sandwich before ClearAnimationValue in RemoveAnimation»
  (main `d9339ed0d5`; crbugs 590698692 y 589666181). Uso tras liberar en las animaciones SMIL de SVG; renderizador,
  Mac y Linux; gravedad sin publicar. **No aplica limpio a la 156** (falla `svg_animation_element.cc`): va a
  «Pendientes» de siguiente-5 (commit `5ac2d74f`, PR #1321) hasta que llegue su merge M156.
- Lo demás de 8154: una prueba de Media y orderfile. 8078, tags, boletín, V8 y Skia sin cambios.
- Sin KEV ni Crítico: no hace falta AVISO.
