# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 01:05 UTC del 11-12

- 8154 ya pone **159.0.8154.104** (bdf1da99aa); etiqueta nueva **159.0.8154.103** = `50a180f9d1`. Sin entrada nueva del boletín.
- Seguridad nueva en 8154: `0add0a0a31` [M159] «Defer Document::CheckCompletedInternal() when script is forbidden»
  (main `fae17f7a71`; crbugs 594603239 y 591409498; renderizador, Mac y Linux; gravedad sin publicar).
  **No aplica limpio a la 156** (falla `document.cc`): va a «Pendientes» de siguiente-5 (commit `bbc481ec`, PR #1321)
  hasta que llegue su merge M156.
- Lo demás de 8154: desactivar pruebas inestables, perfiles PGO y orderfile: no aplica.
- 8078 y 8078_108 sin cambios (96841650d6 y c91d80a5ae). V8 15.6 y 15.9, Skia m156: sin cambios.
- No hay KEV ni nada Crítico: no hace falta AVISO.
