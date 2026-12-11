# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 22:05 UTC del 11-12

- Seguridad nueva en 8154: `ec3c50a105` [M159] «[blink] Preserve incumbent context in ObservableEventListener» (main
  `57659f8c67`; crbugs 596058771 y 589392161; mismo bug que `71949f9b81`, Streams). Renderizador, Mac y Linux; gravedad
  sin publicar. El diff de main aplica limpio a la 156; por la regla se espera su merge M156: va a «Pendientes» de
  siguiente-5 (commit `07821e04`, PR #1321).
- 8078 `44dcd4a01a`: roll de Dawn en M156 (0975e219614f..8e2d2dac108c). Dawn no aplica por la regla; no he podido ver su
  contenido (dawn.googlesource.com bloqueado). Si fuera el merge de `d7c706af22` (Dawn EndAccess), sigue pendiente la
  decisión de Titín sobre la regla de Dawn.
- Lo demás de 8154: XTB, prueba de *service worker* y PGO. Tags, boletín, V8 y Skia sin cambios. Sin KEV ni Crítico: no
  hay AVISO.
