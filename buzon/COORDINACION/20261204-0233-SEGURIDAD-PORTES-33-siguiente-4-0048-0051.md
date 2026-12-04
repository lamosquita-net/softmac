# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0048`–`0051` (04-12, vuelta de las 02:27)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `fb1470f9` (PR #1296). Cuatro merges M156
de la 8078, limpios y verificados con `git am` (árbol 0001–0051: `5ab3986283`); tres sustituyen esperas de M159:

- **`0048`** = `9faa56c7c3` (crbug 582744956): `LogoCache` no sigue enlaces (era `34e3dcd498`). Alcance dudoso; inocuo.
- **`0049`** = `65b8e8fab2` (crbug 582925773): HTTPS obligatorio para descargar modelos de Optimization Guide (era
  `3601aecd28`). Inocuo si FlyWeb no descarga modelos (pregunta de la nota 0125 abierta, pero ya no bloquea).
- **`0050`** = `af0f41351e`: solo pruebas, preparación para 0051.
- **`0051`** = `7c0658eb99` (crbug 573982579): se cierran los *popups* cuyo marco creador no tiene el foco (un `<select>`
  de otro marco podía recibir lo que se teclea). Linux sobre todo; parte común a Mac. **El parche de Brave a
  `web_contents_impl.cc` sigue aplicando encima.** **Para LOCAL:** `content_browsertests --gtest_filter='RenderWidgetHostSitePerProcessTest.*'`.

Nuevo M159 en espera: 8154 `bed66dbbe1` (crbug 591240690), `<fieldset>` sin `blur()` síncrono durante mutaciones del DOM;
toca `runtime_enabled_features.json5`, que Brave parchea. Tag nueva 156.0.8078.145 = `b2dc08033e` (ya en 0043).
No aplican: roll de Dawn 8154 `8ab9fe26f5`, prueba de Android `1851194d2c`, XTB, VERSION. Sin cambios: V8, Skia, boletín.
Siguen pendientes el log de PDFium y las preguntas (a) y (b) a Titín.
