# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 19:05 UTC del 11-12

- Seguridad nueva en 8154: `d579f95ab9` [M159] «Disable TLS 1.2 False Start by default» (main `d5febccf3e`; crbugs
  595949497 y 594371204). Evita que un atacante en medio rebaje el cifrado TLS 1.2 a una curva débil. Red, Mac y Linux;
  gravedad sin publicar. **No aplica limpio a la 156** (fallan `net/base/features.*`) y Brave tiene `chromium_src` para
  `features.cc/.h` y `ssl_client_socket_impl.cc`: va a «Pendientes» de siguiente-5 (commit `881e934d`, PR #1321) hasta
  su merge M156.
- 8078, tags, V8 y Skia sin cambios. Boletín: entrada nueva de ChromeOS (no aplica), sin «in the wild».
- Sin KEV ni Crítico: no hace falta AVISO.
