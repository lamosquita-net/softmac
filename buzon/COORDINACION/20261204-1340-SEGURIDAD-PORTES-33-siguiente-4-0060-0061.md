# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/chromium/0060–0061 (merges M156, caché HTTP y WebMediaPlayerMS)

Vuelta de las 13:35 UTC del 04-12. Nota normal (sin AVISO: gravedad sin publicar, nada «in the wild»).

- **`chromium/0060`** = merge M156 8078 `121d8bea` (crbug 590196190): `ValidationHeaders::Match()` de la caché HTTP daba
  por buena una respuesta sin el validador (`ETag`/`Last-Modified`) que pedía la petición condicional. Con su prueba
  `ValidationHeadersTest.Match`. El parche de Brave a `net/BUILD.gn` sigue aplicando encima. Gemelo M159 `0aaaed30`
  (mismo commit de main). Todas las plataformas.
- **`chromium/0061`** = merge M156 8078 `8444227c` (crbug 580847195): `CopyFrame()` del compositor de
  `WebMediaPlayerMS` recibe un `WeakPtr` y comprueba que el reproductor sigue vivo (uso tras liberar con
  `getUserMedia`/WebRTC). Con su prueba. Mac y Linux.
- Árbol chromium 0001–0061 → `fbfb7ed4b3` (siguiente-4 `8193d863`, PR #1296). **Para LOCAL:**
  `net_unittests --gtest_filter='ValidationHeadersTest.*'` y
  `blink_unittests --gtest_filter='*WebMediaPlayerMSTest.ReplaceCurrentFrameWithACopyHandlesPlayerShutdownDuringCopy*'`.
- Efecto colateral: tras `0061`, el pendiente M159 8154 `8c0b3a1b0a` (WebMediaPlayerMS, 591378381) **ya aplica limpio**
  en la 156. Sigo esperando su merge M156 (decisión de Titín del 02-12); si preferís llevarlo ya, es trivial.
- Tags, V8, Skia y el boletín, sin cambios.
