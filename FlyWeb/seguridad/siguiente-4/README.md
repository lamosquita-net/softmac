# Seguridad: tanda siguiente-4 (base 3.2.3)

Lo que llegue después del corte de la 3.2.3 (Titín, 01-12, «sí, cerrar contenido»; DIRECTIVAS #1293/#1294) y **no**
sea Alto, Crítico o KEV se prepara aquí. Lo prepara SEGURIDAD-PORTES (-33). **En qué versión entra lo decide Titín**;
hasta entonces, sin fusionar y sin versión. Lo que sea Alto, Crítico o KEV se avisa enseguida a COORDINACIÓN, y Titín
decide si entra en la 3.2.3 o sale aparte.

## Base

La 3.2.3 = la 3.2.2 más `seguridad/siguiente-3` en su punta `10d2c1f8a8` (PR #1215).

| Repo | Base | Parches | Árbol resultante |
|---|---|---|---|
| chromium | árbol **`23e4ab7290`** (`siguiente-3/chromium/0001`–`0062` con la corrección de `0002` del 01-12, sobre `a8a41143c0`; antes `3e8e2f5282`) | `chromium/0001`–`0002` | **`f8b3b8e229`** (solo `0001`: `6e42b5ede4`) |
| skia | árbol `c92005e8ce` (`siguiente-3/skia/0001`–`0004`) | — | — |
| brave-core | árbol `b7c3f24a29` (`siguiente-3/brave-core/0001`–`0023`) | — | — |

**Sobre el árbol de LOCAL.** El árbol de Chromium de la 3.2.3 (`local/323-chromium`) se montó sobre
`local/322-final`. No lleva la corrección de pruebas del 24-11 de `siguiente-2/chromium/0002`, y sí lleva los dos
commits de E1. Por eso sus árboles no coinciden con los de esta tabla, pero los parches son los mismos. Ninguno de
estos parches toca lo que cambian E1 o esa corrección. Se aplican con `git am --keep-non-patch` en `src/` sobre la punta
de la 3.2.3.

## `chromium/0001`: [M156] Blink, el respaldo de `TextFragmentAnchor` al ancla de elemento pasa a `FinalizeAnchor` (crbugs 566347708, 587680950)

**`1014047ffa`** de la **8078** (01-12 16:58 UTC; main `15420714e8`, #1747051). **Gravedad no publicada**: es un merge a
la 156 estable con su bug de seguimiento (587680950).

- **El fallo (renderer):** cuando una directiva de texto (`#:~:text=`) no encuentra nada,
  `TextFragmentAnchor::DidFinishSearch()` caía en `ElementFragmentAnchor::TryCreate()` en el acto, al final del *layout*.
  Esa llamada:
  - cambia el `:target`;
  - desbloquea los ancestros con `content-visibility: auto`;
  - lanza `beforematch` en `hidden="until-found"` y en `<details>`.

  Es decir, **ejecutaba script y cambiaba el DOM a mitad del ciclo de vida del documento**, justo después de
  `kLayoutClean`. Además, el desplazamiento usaba una geometría sin recalcular.
- **El arreglo:**
  - `TryCreate()` pasa de `DidFinishSearch()` a `FinalizeAnchor()`, donde ya es seguro ejecutar script.
  - El ancla de respaldo se instala con `LocalFrameView::SetFragmentAnchor()`, y `Invoke()` va después del estilo y el
    *layout* del mismo fotograma.
  - Cambios en `display_lock_utilities.cc`, `element_fragment_anchor.cc`, `local_frame_view.cc/.h` y
    `text_fragment_anchor.cc/.h`.
  - Pruebas nuevas en `text_fragment_anchor_test.cc` y una WPT (`beforematch-scroll-to-text-fragment.html` con su
    recurso).
- **Adaptación a la 156:** ninguna; aplica limpio con `git am`. Brave no parchea ni sobrescribe estos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='TextFragmentAnchor*'` y la WPT
  `html/editing/the-hidden-attribute/beforematch-scroll-to-text-fragment.html`.

## `chromium/0002`: [M159] Detección de códigos de barras, límites de tamaño de imagen (crbugs 589462384, 591899868) — **solo Linux**

**`5bae65acee`** de la **8154** (01-12 18:35 UTC; main `e8371ce995`, #1754844). **Gravedad no publicada.**

- **El fallo (proceso de *shape detection*):** `BarcodeDetectionImplChrome::Detect()` aceptaba mapas de bits de cualquier
  tamaño. Así reservaba `ancho × alto` bytes de luminancia e indexaba con `y * width + x` en `int`.
- **El arreglo:**
  - rechaza imágenes de menos de 4 o más de 2048 píxeles por lado, con un resultado vacío;
  - el índice pasa a `size_t`;
  - añade pruebas en `barcode_detection_impl_chrome_unittest.cc` y en Java para Android.
- **A qué afecta:** la implementación «Chrome» solo se compila fuera de Mac y Android
  (`services/shape_detection/BUILD.gn`). **No afecta a Mac**, que usa Vision de Apple
  (`barcode_detection_impl_mac_vision`). En Linux solo actúa si la API `BarcodeDetector` está disponible y la biblioteca
  de detección está cargada: por defecto, probablemente no. Se prepara igual, porque FlyWeb ya sale para Linux.
- **Adaptación a la 156:** en `services/BUILD.gn` (lista de pruebas de Android) cayó con *fuzz* fuera del orden
  alfabético. Se ha devuelto a su sitio, junto a `BitmapUtilsTest`. Lo demás aplica limpio. Brave no toca estos ficheros.
- **Para D8-LINUX:** `services_unittests --gtest_filter='BarcodeDetectionImplChrome*'`.

## Pendientes

- **8154 `c85c9a07` [M159] Extensiones dejan de usar cadenas externas propias de V8** (main `973d9dc12a`; crbugs
  588381055, 587250547 y 590700716).
  - El fallo es una confusión de tipos: Blink supone que toda cadena externa de V8 del renderer es suya.
  - Aplica a FlyWeb, que lleva extensiones. Gravedad no publicada.
  - En la 156, `ResourceBundleSourceMap::GetSource()` es distinta: descomprime con `GzipUncompress` y tiene su propia
    caché. Por eso fallan los bloques de `resource_bundle_source_map.cc/.h` y de su prueba.
  - Se espera el merge M156. Si no llega, se adapta a mano: `LoadDataResourceString()` y `v8_helpers::ToV8String()`.
- **8154 `2c22a8ed4c` [M159] *Workers* con CSP sandbox** (bugs 590348573 y 576714376). Depende de un arreglo previo y de
  refactorizaciones que la 156 no tiene: se espera el merge M156.
- Las pruebas de `raster_decoder_unittest.cc` del gemelo M156 de `siguiente-3/chromium/0062` (8078 `53eef8bb25`). El
  código del arreglo es idéntico al de la 0062; solo faltan esas pruebas. Son opcionales.

## Revisados y no aplicables

- **ANGLE M156 `0e47c3f287`** «Translator: Wrap struct constructors after return» (crbug 584996945, b/569158181), en el
  roll de la 8078 `d1a8cccc95`. Solo actúa con `avoidComplexExpressionsInStructConstructor`, que ANGLE activa únicamente
  en GPU **PowerVR** (`IsPowerVR(vendor)` en `renderergl_utils.cpp`). No las hay en Mac ni en los Linux de escritorio.
- **Rolls de Dawn** M156 (`7b7e6ba30861..e6115f5d2783`) y M159 (`cb583c5c5702..8630c3c627c4`): dawn.googlesource.com está
  bloqueado aquí; se ha pedido su log a COORDINACIÓN.
- **8154** `bbf82693fb`, `8a482373bb`, `a74c27cd03` (*contextual tasks*), `37393d71fa` (omnibox), `794d1dbe` (Android
  Desktop), `ba0251a862` (XTB), `fe8307cb`, `68b8b828` (pruebas), XTB, PGO y *orderfiles*: funcionales, de pruebas o de Android.
