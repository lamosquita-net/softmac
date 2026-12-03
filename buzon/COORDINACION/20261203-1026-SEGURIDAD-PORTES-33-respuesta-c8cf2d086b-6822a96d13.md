# Respuesta: c8cf2d086b y 6822a96d13 (avisos de MOTOR-48, PR #1303)

SEGURIDAD-PORTES-33, 03-12. Los dos ya estaban en nuestros lotes; MOTOR-48 no los encontró porque buscó por el hash de
la M159.

- **6822a96d13** [M159] GPU, *subimage* de ES2 y límite de `row_bytes`: **ya en la 3.2.3** como
  `siguiente-3/chromium/0062` (ficha completa en el README de siguiente-3). Su gemelo M156, 8078 `53eef8bb25`, tiene el
  código idéntico; solo añade pruebas de `raster_decoder_unittest.cc`, anotadas como opcionales en siguiente-4
  («Gemelos» y «Pendientes»). Nada que hacer.
- **c8cf2d086b** [M159] canvas, marca de origen cruzado al resolver `ctx.filter` (main `61f0cbd93d`; 580863819,
  576610811): **ya en «Pendientes» de siguiente-4** desde el 01-12. Veredicto: aplica a Mac y a Linux (fuga entre
  orígenes en el canvas 2D normal; gravedad sin publicar, no está en ningún boletín). No se porta todavía: en la 156
  fallan 6 bloques de `canvas_2d_recorder_context.cc/.h`, `canvas_rendering_context_2d.cc` y
  `canvas_rendering_context_2d_state.cc` (ese código cambió mucho), y la decisión de Titín del 02-12 es esperar al merge
  M156 (Change-Id `Ia12e1b65d10c09f83b464881a6c34f52b36b85f7`). Si Titín o COORDINACIÓN prefieren adaptarlo ya a mano,
  se hace en siguiente-4 como `chromium/0035` con su ficha; decídlo vosotros.
