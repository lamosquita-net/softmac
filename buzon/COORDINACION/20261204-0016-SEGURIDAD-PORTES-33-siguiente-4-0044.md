# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0044` y tres M159 en espera (04-12, vuelta de las 00:08)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `31ed8e84` (PR #1296).

- **`0044`** = merge M156 8078 `6480372d9b` (crbug 523691608): `CanvasResourceDispatcher` puede destruirse dentro de
  `BeginFrame()` (`OffscreenCanvas` que pierde el contexto); ahora se protege con un `WeakPtr`. Uso tras liberar; Mac y
  Linux. Solo hubo que encajar el bloque de *includes* de la prueba (la 156 ya incluye `base/test/bind.h`); nota
  «[FlyWeb 156]». Verificado con `git am` (árbol 0001–0044: `1f5c3241c4`). **Para LOCAL:**
  `blink_unittests --gtest_filter='OffscreenCanvasTest.OnBeginFrameWithInvalidSizeDiscardsDispatcher:CanvasResourceDispatcherTest.*DestroyingDispatcher'`.
- **En espera de su merge M156** (los tres aplican limpio en la 156):
  - 8154 `92ea28b114` webcodecs, `media_encoder_` se borra con `DeleteSoon` (crbug 590253993; Mac y Linux).
  - 8154 `6e663b1d90` `PasswordProtectionRequest` guarda `mime_type_` por valor (crbugs 583104622, 590059309).
    **Pregunta:** ¿FlyWeb tiene activa la protección de contraseñas de Safe Browsing (PhishGuard)? Si no, no aplica.
  - 8154 `34e3dcd498` `LogoCache` no sigue enlaces simbólicos ni duros (crbug 582744956; ataque local). Es dudoso que
    FlyWeb use esa caché (la NTP de Brave no muestra *doodles*).

No aplican: los rolls de V8 (8078 `e200726ead` a la 15.6.75.100 y 8154 `950057646b` a la 15.9.128.57: solo OSR de
PPC/s390). Sin cambios: tags, Skia, boletín. Siguen pendientes el log de PDFium y las preguntas (a) y (b) a Titín.
