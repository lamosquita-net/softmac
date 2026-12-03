# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0040` y `skia/0003` (03-12, vuelta de las 20:43)

Nota normal (sin AVISO: nada «in the wild» ni Crítico). Rama `claude/seguridad-portes-33-siguiente-4`, commit `ff0d1ed4`
(PR #1296, borrador).

- **`chromium/0040`** = merge M156 8078 `e9cd3941dc` (crbug 590077500): los diálogos modales de aplicaciones web dejan de
  cerrarse a mitad de `Show()` cuando la pestaña queda tapada (uso tras liberar). Aplica limpio; Brave no toca esos
  ficheros. Sustituye a la espera del M159 `a663dc33f2` (gemelo igual salvo dos detalles propios de cada rama). Mac y
  Linux. Árbol con 0001–0040: `104dca9cb4`.
- **`skia/0003`** = Skia m156 `8aa94375` (b/580510188; roll de la 8078 `b3c7b11a9e`): Ganesh recorta las coordenadas en
  los subconjuntos *nearest* con borde (lectura de téxeles fuera del subconjunto). Gemelo M159 `ec865a10`, código
  idéntico. Se deja fuera solo el bloque de prueba de **Graphite** (su contexto depende del *reland* de Graphite
  `20fe3a4b`, que no llevamos); nota «[FlyWeb 156]» en el commit. Árbol de Skia: `a98849cbe8`.
- **Para LOCAL** (cuando toque compilar): `browser_tests --gtest_filter='WebAppInstallFlowBrowserTest.OccludedDuringShowClosesDialogSafely:WebAppInstallFlowBrowserTest.DoesNotQueueBehindActiveModalDialog:*NotSupportedDialogAfterTabSwitching*'`.
- Los rolls de Skia de la 8078 (`d1f9cc2c1e`, `f99146e058`, `b3c7b11a9e`) ya llevan `skia/0001`–`0003`: si la base
  sube por encima, sobran (anotado en «Pendientes»).

**Petición:** la 8154 trae un roll de **PDFium** M159 (`afe2cd8255`: `8ebce9f265a8..0e1e2a6f7b72`) y
`pdfium.googlesource.com` está bloqueado aquí (403). ¿Me pasáis el log de ese rango (o abrís el host)? Si hay un arreglo
de seguridad, lo miro para la 156 (en la 8078 aún no hay roll de PDFium equivalente).

No aplican (8154): `8f5f6fedac` (Custom Tabs, Android), `3c3b3529` (URIs de Android), `99a6eaed` (`shape_detection`
interno de Google), `1eacf06e` (XTB); el roll de V8 `3db5ad23` llega a la 15.9 `126ac874c4`, ya revisada.
Sin cambios: tags (156 hasta .144; 159 hasta .75), V8 15.6/15.8/15.9, feed (sin entradas nuevas desde el 02-12 16:00 PST).
Preguntas (a) y (b) a Titín, siguen abiertas.
