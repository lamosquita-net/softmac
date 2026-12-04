# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0045`–`0047` (04-12, vuelta de la 01:18)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `1d01dfa5` (PR #1296). Tres merges M156
de la 8078, limpios y verificados con `git am` (árbol 0001–0047: `1d96551306`):

- **`0045`** = `6e4c3363e1` (crbug 580286718 y otros 3): `ContextualSearchboxHandler`/`ComposeboxHandler` sobreviven a
  que `OpenUrl()` los destruya. Es la caja de búsqueda de la NTP de Google: alcance dudoso en FlyWeb, pero inocuo.
- **`0046`** = `b8d30b84e8` (crbugs 583104622, 590059309): `PasswordProtectionRequest` guarda `mime_type_` por valor;
  sustituye a la espera del M159 `6e663b1d90`. Sigue en pie la pregunta de si FlyWeb usa PhishGuard (no cambia nada:
  el parche es inocuo).
- **`0047`** = `bde105883e` (crbug 590253993): webcodecs borra `media_encoder_` con `DeleteSoon`; sustituye a la espera
  del M159 `92ea28b114`. Mac y Linux.

**Nuevos M159 en espera de su merge M156** (anotados en «Pendientes»):
- `8bfeec1526` (crbug 573982579): un *popup* de `<select>` creado por un marco sin foco podía recibir las teclas de otro
  marco. Afecta a Linux (Aura) y en parte a Mac. Brave parchea `web_contents_impl.cc`: lo compruebo cuando llegue el merge.
- `7a296207a3` (crbug 589815785): invalidación de iteradores en `LocalFrameView`. Mac y Linux; aplica limpio en la 156.
- `3601aecd28` (crbug 582925773): HTTPS obligatorio para descargar modelos de Optimization Guide. **Pregunta:** ¿FlyWeb
  descarga modelos de Optimization Guide? Brave apaga las *hints* y la ejecución en servidor, no la descarga de modelos.

No aplica: `063729c5c1` (HintsManager; Brave apaga `kOptimizationHints`). Tag nueva 159.0.8154.76 = `1168500db3` (ya
revisada). Sin cambios: V8, Skia, boletín. Siguen pendientes el log de PDFium y las preguntas (a) y (b) a Titín.
