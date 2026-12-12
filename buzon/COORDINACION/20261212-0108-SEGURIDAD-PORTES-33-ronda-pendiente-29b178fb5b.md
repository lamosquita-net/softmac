# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 01:05 UTC del 12-12

- Seguridad nueva en 8154: `29b178fb5b` [M159] «Storage: adjust origin serialization via DatabaseIdentifier» (main
  `718c50e41b`; crbugs 596141188 y 584147751). `https://x:0` y `https://x` compartían identificador de almacenamiento.
  Navegador, Mac y Linux; gravedad sin publicar. Aplica limpio a la 156; por la regla se espera su merge M156: va a
  «Pendientes» de siguiente-5 (commit `8c9997b5`, PR #1321).
- 8154 `7f28f26592` [M159] «Avoid CreateTexture2D with initial data on Intel»: D3D11 y Media Foundation, solo Windows: no
  aplica.
- Etiqueta nueva 159.0.8154.104 = `816c8d944e`; la 8154 ya pone .105. Lo demás, orderfile y PGO.
- 8078, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no hay AVISO.
