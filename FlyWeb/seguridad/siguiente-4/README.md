# Seguridad: tanda siguiente-4 (base 3.2.3)

Lo que llegue después del corte de la 3.2.3 (Titín, 01-12, «sí, cerrar contenido»; DIRECTIVAS #1293/#1294) y **no**
sea Alto, Crítico o KEV se prepara aquí. Lo prepara SEGURIDAD-PORTES (-33). **En qué versión entra lo decide Titín**;
hasta entonces, sin fusionar y sin versión. Lo que sea Alto, Crítico o KEV se avisa enseguida a COORDINACIÓN, y Titín
decide si entra en la 3.2.3 o sale aparte.

**Cerrada para la 3.3.0** (Titín, 05-12; COORDINACIÓN-66, nota `20261205-0936-COORDINACION-cierre-siguiente-4-330`): entra tal como está, con `chromium/0001`–`0075`, `brave-core/0001`–`0015`, `skia/0001`–`0004` y `leveldb/0001`. Las puntas exactas están en la tabla de abajo. `0074`–`0075` son los dos «Solo Linux» de `siguiente-3` que aplican limpios (punto 4 de esa nota). Lo que llegue después va a `siguiente-5`, salvo AVISO.

## Base

La 3.2.3 = la 3.2.2 más `seguridad/siguiente-3` en su punta `10d2c1f8a8` (PR #1215).

| Repo | Base | Parches | Árbol resultante |
|---|---|---|---|
| chromium | árbol **`23e4ab7290`** (`siguiente-3/chromium/0001`–`0062` con la corrección de `0002` del 01-12, sobre `a8a41143c0`; antes `3e8e2f5282`) | `chromium/0001`–`0075` | **`a2dc5a42eb`** (hasta `0074`: `ec7a258e53`; hasta `0073`: `3f57346f57`; hasta `0072`: `64d98a22b0`; hasta `0071`: `86396a3408`; hasta `0070`: `2a961b20db`; hasta `0069`: `76950e1e7a`; hasta `0068`: `085835e6da`; hasta `0067`: `3885444d4f`; hasta `0066`: `67eaa64a7d`; hasta `0065`: `ef3de185e1`; hasta `0064`: `88d9da055b`; hasta `0063`: `33e7fb68af`; hasta `0062`: `d4e7cbd5d4`; hasta `0061`: `da7c1f506c`; hasta `0060`: `9ff65a324f`; hasta `0059`: `a35b49cf3d`; hasta `0058`: `2a460dd3ba`; hasta `0057`: `360405f99e`; hasta `0056`: `41b86a865a`; hasta `0055`: `ae620b0c8a`; hasta `0054`: `a2078b2d6f`; hasta `0053`: `3620fe96ce`; hasta `0052`: `5912b7f355`; hasta `0051`: `bfe222244c`; hasta `0050`: `618dfb8a86`; hasta `0049`: `c8484d8f44`; hasta `0048`: `380852f0d3`; hasta `0047`: `361a2c4f0b`; hasta `0046`: `f5203fff81`; hasta `0045`: `0d245c8646`; hasta `0044`: `83831b92b3`; hasta `0043`: `dfedae6070`; hasta `0042`: `1ac4e0c755`; hasta `0041`: `899ed54368`; hasta `0040`: `fdfb00af04`; hasta `0039`: `1a361cecbf`; hasta `0038`: `e5c4d3fbdb`; hasta `0037`: `81efd8d4e3`; hasta `0036`: `a85e5ea8b2`; hasta `0035`: `f1b38d03cf`; hasta `0034`: `756dd5eb9a`; hasta `0033`: `ac4ce0989e`; hasta `0032`: `6cbf6ed51d`; hasta `0031`: `732a1decd9`; hasta `0030`: `7bb78a083d`; hasta `0029`: `cacebc3910`; hasta `0028`: `28c5b5821f`; hasta `0027`: `7b634acd2e`; hasta `0026`: `0034e1d31a`; hasta `0025`: `1f0f04ced5`; hasta `0024`: `384d50fbb8`; hasta `0023`: `0c4b6e0ac8`; hasta `0022`: `cc7d01d5ea`; hasta `0021`: `e22d288656`; hasta `0020`: `4d27478792`; hasta `0019`: `3812fc5222`; hasta `0018`: `878ab88cd8`; hasta `0017`: `a249f684dd`; hasta `0016`: `e045abce14`; hasta `0015`: `2579fc18a2`; hasta `0014`: `3efcaf05de`; hasta `0013`: `5a55efc40d`; hasta `0012`: `021340b68a`; hasta `0011`: `15207a3718`; hasta `0010`: `ab127d69be`; hasta `0009`: `f712b8ac2e`; hasta `0008`: `87361b50e1`; hasta `0007`: `5d1baa44f2`; hasta `0006`: `e2ab042596`; hasta `0005`: `ac8fff6975`; hasta `0004`: `dedd636256`; hasta `0003`: `8f2834371f`; hasta `0002`: `f8b3b8e229`; solo `0001`: `6e42b5ede4`; antes de la corrección de `0006` y `0009` del 05-12: `4aa7bc51ce`) |
| skia | árbol `c92005e8ce` (`siguiente-3/skia/0001`–`0004`) | `skia/0001`–`0004` | **`a8dac03f47`** (hasta `0003`: `a98849cbe8`; hasta `0002`: `8c40027f12`; solo `0001`: `046f107200`) |
| brave-core | árbol `b7c3f24a29` (`siguiente-3/brave-core/0001`–`0023`) | `brave-core/0001`–`0015` | **`d98211e3da`** (hasta `0014`: `9d108c01c9`; hasta `0013`: `ef3fb71624`; hasta `0012`: `e26773f469`; hasta `0011`: `ce2c0282fb`; hasta `0010`: `f189901e5b`; hasta `0009`: `83560eabb0`; hasta `0008`: `feb7300533`; hasta `0007`: `55d910e9c7`; hasta `0006`: `1e1078841c`; hasta `0005`: `fe364e062b`; hasta `0004`: `0adf91dc23`; hasta `0003`: `d19e1ee67e`; hasta `0002`: `de8449b1ff`; solo `0001`: `cee4abea58`; antes de cambiar `0001` por el merge M156, el 03-12: `f799a67781`) |
| leveldb (`third_party/leveldatabase/src`) | `7ee830d02b` (el de la 156, sin parches de FlyWeb ni de Brave) | `leveldb/0001` | `a79c687227` |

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

## `chromium/0003`: [M156] Blink, el elemento que sale de la *top layer* fuerza que se rehaga su árbol de *layout* (crbug 589433700)

**`ca4b7a95d5`** de la **8078** (01-12 19:37 UTC; main `eddc432f78`, #1758157; bug de seguimiento 592051468).
**Gravedad no publicada; es un uso tras liberar.**

- **El fallo (renderer):** `Element::SetIsInTopLayer()` solo forzaba rehacer el árbol de *layout* al **entrar** en la
  *top layer*. Al salir, contaba con que `overlay` pasara de `auto` a `none`. Con una regla de autor `overlay: auto`
  sobre un elemento que ya no es *popover* ni diálogo, el valor se quedaba en `auto` y no se rehacía. Su `LayoutObject`
  se volvía a colgar del padre del DOM sin comprobar si ese padre admite ese hijo; por ejemplo, un *float* HTML bajo un
  `<tspan>` de SVG. Eso llevaba a un *layout* reentrante y a un uso tras liberar.
- **El arreglo:** `SetIsInTopLayer()` fuerza también la recolocación al salir. Trae una WPT de *crash*
  (`css/css-position/overlay/author-overlay-top-layer-removal-in-svg-crash.html`).
- **Adaptación a la 156:** ninguna; aplica limpio con `git am`. Brave no toca `element.cc`.
- **Gemelo M159:** 8154 `d12e4b3bea` (01-12 22:19 UTC; bug 592050872). Comparado: las líneas que cambia son idénticas a las de este parche.
- **Aplica a Mac y Linux.** **Para LOCAL:** esa WPT y `blink_unittests --gtest_filter='*TopLayer*'`.

## `chromium/0004`: [M159] Contenido, solo el *widget* de la página principal cuenta como enfocado en `TextInputManager` (crbugs 574410501, 591215886)

**`b71a571cdb`** de la **8154** (01-12 19:35 UTC; *reland* en main #1752833). **Gravedad no publicada.**

- **El fallo (navegador):** `TextInputManager::IsViewFocused()` daba por enfocado el *widget* de una página que no es
  la principal: una en la caché de ida y vuelta, una prerrenderizada o una pendiente de borrar. Esa página podía
  quedarse con la vista activa de entrada de texto. Así, una página que ya no se ve podía recibir el estado del IME,
  incluido el tipo «contraseña».
- **El arreglo:**
  - `IsViewFocused()` exige que el *widget* raíz sea el del marco principal primario
    (`RenderWidgetHostDelegate::IsWidgetForPrimaryMainFrame`, que ya existe en la 156).
  - En Aura, `RenderWidgetHostViewAura` sincroniza el tipo de texto al engancharse al IME y al soltarse de él. No
    afecta a Mac.
  - Pruebas nuevas en `text_input_manager_unittest.cc`, `render_widget_host_view_aura_unittest.cc`,
    `render_widget_host_unittest.cc` y `back_forward_cache_browsertest.cc`, con el *delegate* simulado ampliado.
- **Adaptación a la 156:** aplica con desplazamientos. La prueba nueva de `text_input_manager_unittest.cc` cayó con
  *fuzz* dentro del comentario de la prueba siguiente y se ha devuelto a su sitio. Ningún cambio de código. Las API que
  usa la prueba (`RenderWidgetHostFactory::Create`, `TestRenderWidgetHostView`) existen en la 156. Brave no toca estos
  ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `content_unittests
  --gtest_filter='TextInputManagerTest.*:RenderWidgetHost*'` y `content_browsertests --gtest_filter='*CachedPageCannotBecomeActive*'`.

## `chromium/0005`–`0009`: cinco arreglos de la **158** con CVE Alto publicado y sin merge a la 156 (boletín del 01-12)

El 01-12 se publicaron los CVE de la 158.0.8127.107. Estos cinco son **Altos**, no tienen aún merge a la 156 (8078) y
su diff de la 158 (rama **8127**) aplica limpio a la 156 con `git am`: el código vulnerable está en la 156. Se portan
tal cual. Si llega su merge M156, se compara y, si difiere, se sustituye. Brave no toca ninguno de estos ficheros.
Árboles en la tabla de arriba.

| Parche | Commit 8127 (main) | Bug | CVE | Qué arregla | Plataformas |
|---|---|---|---|---|---|
| `0005` | `b214f16` (`a13b6f8209`) | 574609481, 584580680 | **CVE-2026-141715** (Alto) | `V8HTMLConstructor`: comprueba que el elemento subyacente es del tipo esperado al actualizar un *customized built-in element*. Era una confusión de tipos | Mac y Linux |
| `0006` | `ec6a71e` (`353c02f839`) | 576427407, 586067669 | **CVE-2026-141855** (Alto) | WebAudio: `renderSizeHint` se valida también sin `sampleRate` (con la tasa máxima), y el contexto rechazado se desinicializa. `AudioListenerHandler::HasAllocationFailed()` | Mac y Linux |
| `0007` | `d20892b` (`f1831b8a53`) | 577342247, 588197457 | **CVE-2026-141815** (Alto) | GPU: `OzoneImageBacking` hace actual el contexto antes de copiar | **Solo Linux** (Ozone; en Mac no se compila) |
| `0008` | `bc764e4` (`9523f6f828`) | 580510975, 586067251 | **CVE-2026-141797** (Alto) | Edición: `FormatBlockCommand` copia el atributo `style` en vez de guardar una referencia que un evento de mutación podía liberar | Mac y Linux |
| `0009` | `55d418f` (`b710e405d0`) | 584070501, 588203116 | **CVE-2026-141837** (Alto) | auto-PiP: aplaza la salida del PiP automático cuando cambia la oclusión de la ventana. Era el candidato «auto-PiP» del 30-11 | Mac y Linux |

**Para LOCAL y D8-LINUX:**
- `blink_unittests --gtest_filter='*AudioContext*:*HTMLConstructor*'`;
- las WPT de `webaudio/` con `renderSizeHint`;
- `inspector-protocol/debugger/domdebugger-attribute-modified-mutation-during-pause.js`;
- `browser_tests --gtest_filter='AutoPictureInPicture*'`;
- en Linux, `gpu_unittests --gtest_filter='OzoneImageBacking*'`.

**Corrección del 05-12 (`0006` y `0009` no compilaban en la 156).** LOCAL lo vio al compilar la candidata de la 3.3.0.
MOTOR-48 los corrigió (`buzon/LOCAL/20261205-2030-MOTOR-48-candidata-330-chromium-0006-0009/`), SEGURIDAD-PORTES-33
revisó la `0009` (regla 17; veredicto en `buzon/COORDINACION/`), y aquí van **los mismos parches**, para que las dos
series no se separen. Los demás no cambian; sí cambian los árboles intermedios desde `0006` (tabla de arriba).
- **`0006`:** `*allocated_values = {};` no compila en la 156, porque `AudioArray` no se puede mover. Pasa a
  `allocated_values->TryAllocate(0);`. En la 156, `TryAllocate(0)` hace `allocation_ = {}` y devuelve `true`, así que
  el comportamiento es el mismo.
- **`0009`:** la salida diferida llama a `MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible()` mediante
  `weak_factory_`. Los dos llegaron con otro cambio de la 158 que la 156 no tiene. Se traen tal cual están en la
  158.0.8127.107 (27 líneas en `auto_picture_in_picture_tab_helper.{h,cc}`):
  - ese método;
  - `IsTabActiveAndVisible()`;
  - un `weak_factory_` aparte de `async_tasks_weak_factory_`, que `StopAndResetAsyncTasks()` invalida.
  - `weak_factory_` es el último miembro, así que se destruye el primero. Al cerrar la pestaña se destruye el
    *helper* y la tarea pendiente no llega a ejecutarse.

## `chromium/0010`–`0012`: tres arreglos más de la 158 con CVE Alto publicado (adaptación mínima)

Mismo criterio que `0005`–`0009`: son Altos de la 158.0.8127.107 sin merge a la 156. Brave no toca ninguno de estos
ficheros.

| Parche | Commit 8127 (main) | Bug | CVE | Qué arregla | Adaptación |
|---|---|---|---|---|---|
| `0010` | `4dc8de6` | 584014868, 585120295 | **CVE-2026-141689** (Alto) | IndexedDB: el navegador hace cumplir el ámbito de la transacción. `ObjectStoreMustExist()` valida contra el ámbito y quita dos ayudantes de `Database` | Ninguna. Un bloque del *fixture* de `transaction_unittest.cc` cae con *fuzz* 1 en su sitio. Los dos ayudantes que quita no tienen otros usuarios en la 156 (`git grep` del árbol entero, de los parches de FlyWeb y de Brave) |
| `0011` | `83e22a4` | 580509784 | **CVE-2026-141724** (Alto) | Blink: `AppendAttributeInternal` y `SVGElement::SynchronizeAttributeInShadowInstances` reciben `QualifiedName`/`AtomicString` por valor y no por referencia al almacén de atributos, que un *script* reentrante (p. ej. un punto de ruptura de DevTools) podía reubicar | Ninguna. Las inclusiones y la prueba nueva de `element_test.cc` caen con *fuzz* en su sitio; `IdTargetObserver` existe en la 156 |
| `0012` | `022cc2f` | 584944291, 585394341 | **CVE-2026-141757** y **-141758** (Altos) | `DisplayLockContext`: resuelve las asignaciones de *slot* pendientes antes de recorrer `TopLayerElements()` (o lo aplaza), y se salta los elementos que ya salieron de la *top layer* al desprenderlos | **A mano:** en la 156, `DetachDescendantTopLayerElements()` recorre una **copia** del vector y no tiene el caso especial de `::backdrop`. La guarda `IsInTopLayer()` cayó con *fuzz* 3 dentro del `while` interior y se ha llevado al principio del `for`, como upstream. Nota «[FlyWeb 156]» en el commit |

**Para LOCAL:**
- `content_unittests --gtest_filter='*Transaction*:*IndexedDB*'`;
- `blink_unittests --gtest_filter='ElementTest.*:V8ElementTest.*:*DisplayLock*'`;
- la WPT `css/css-contain/content-visibility/content-visibility-top-layer-pending-slot-assignment-crash.html`;
- `inspector-protocol/debugger/domdebugger-append-attribute-mutation-during-pause.js`.

- **Merge M156 de `0011` (8078 `fe2586efd2`, 04-12): no sustituye a `0011`.** Llegó el merge oficial a la 156 del arreglo
  de `AtomicString` (crbug 580509784). El código de `AppendAttributeInternal()` es igual, pero la rama 8078 **no lleva**
  el arreglo anterior `4b95848e77` (copia de `new_value` y nueva búsqueda del índice en `SetAttributeInternal()`), que
  FlyWeb sí lleva desde la 3.1.4 (`3.1.4/chromium/0001`). Por eso el merge M156 no aplica sobre nuestra base (su bloque
  de comentario en `SetAttributeInternal()` choca con el de `4b95848e77`) y su salida esperada de
  `domdebugger-append-attribute-mutation-during-pause` (`new-attr-reentrant: inner-val`) es la de un árbol sin ese
  arreglo; con él, la correcta es la de la 158 (`outer-val`), que es la que lleva `0011`. Se queda `0011`.

## `chromium/0013`: [FlyWeb 156] la prueba `CueTimelineTest` de `siguiente-3/chromium/0054` compila en la 156 (solo pruebas)

LOCAL-25 lo avisó al probar la 3.2.3 (`buzon/COORDINACION/20261202-0510-LOCAL-25-entrega-3.2.3.md`, aviso 1). El
`TestLocalFrameClient` de `cue_timeline_test.cc`, que trae `siguiente-3/chromium/0054`, guarda el `MediaPlayerClient`
del elemento en un `Member<>`. **En la 156, `MediaPlayerClient` no es *garbage collected*:** es una base privada de
`HTMLMediaElement` (`platform/media/media_player_client.h`). Así que la prueba no compila. La aplicación no cambia.

- **El arreglo:** puntero normal y fuera de `Trace()`. El elemento multimedia vive más que cualquier uso del puntero en
  esas pruebas.
- **Sustituye al arreglo local de LOCAL.** No se toca `siguiente-3`: la 3.2.3 ya entregada sigue igual.
- **Para LOCAL:** `blink_unittests --gtest_filter='CueTimelineTest.*'`.

## `chromium/0014`: [M158] Edición, `EditorCommand` queda ligado a su `Document` (crbug 584675195, **CVE-2026-141845**, Alto)

**`67053e9`** de la **8127** (main `d1fb473aef`). No tiene merge a la 156.

- **El fallo:** `EditorCommand` solo guardaba el `LocalFrame` y volvía a pedir `frame_->GetDocument()` después de
  actualizar el *layout* o de lanzar eventos síncronos. Si entre tanto una navegación cargaba un documento nuevo en el
  mismo marco, la orden o la consulta (`execCommand`, `queryCommand*`) actuaba sobre el documento nuevo.
- **El arreglo:**
  - guarda el `Document` de origen;
  - aborta si ya no es el actual del marco (`IsCurrentDocument()`);
  - los `Enabled*()` actualizan el *layout* con `UpdateStyleAndLayoutForCommand()`, que devuelve `false` si cambia el
    documento.
- **Adaptación a la 156:** la 156 no tiene `EnabledInTextControlOrEditableText()`, así que ese bloque se cae. Los otros
  ocho `Enabled*()` llevan la comprobación nueva. Varios bloques cayeron con *fuzz*, y lo he comprobado función a función
  contra el fichero de la 158. `EditorCommand` solo se construye dentro de `editor_command.cc` y
  `document_exec_command.cc`. Brave no toca estos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='EditingCommandTest.*'`.

## `chromium/0015`: [M156] Blink, los *floats* dentro de ruby se difieren a la línea exterior (crbugs 591986729, 591253706)

**`b9a6d337ec`** de la **8078** (main `a995aae067`). Es el merge oficial a la 156 y aplica limpio con `git am`, sin *fuzz*.

- **El fallo:** los `LineBreaker` auxiliares de la base y la anotación de ruby usan un `ExclusionSpace` y un `LineInfo`
  temporales. Un *float* que se fragmentaba dentro de ellos no se reanudaba en el siguiente fragmentador y su *layout*
  quedaba a medias. Además, los *floats* sin colocar de las líneas de anotación no se colocaban.
- **El arreglo:**
  - marca esos *floats* como sin colocar y los deja para `InlineLayoutAlgorithm::CreateLine()`;
  - coloca los de las líneas de anotación con `PlaceFloatingObjects()`;
  - emite los elementos de las líneas de anotación que solo tienen *floats*.
- Va tras la marca `RubyDeferFloats` (estable, solo sirve para apagarlo). Brave parchea
  `runtime_enabled_features.json5`, pero su parche sigue aplicando (`git apply --check`).
- Trae dos *crashtests* de WPT (`css/css-ruby/crashtests/`).
- **Aplica a Mac y Linux.** **Para LOCAL:** las dos *crashtests* nuevas con `run_web_tests`, si se pasan.
- Gemelo M159: 8154 `2c30ed1f8f`. El código es el mismo, salvo el nombre `IsHiddenDueToLayout()`/`is_hidden_due_to_layout`,
  que en la 156 sigue siendo `IsHiddenForPaint()`/`is_hidden_for_paint`. No hay nada que cambiar.

## `leveldb/0001`: leveldb, desbordamiento al validar la longitud de las entradas de un bloque (crbug 581371635, **CVE-2026-141788**)

Es la 158 `617f202` (roll de leveldb `bb74ef739..29465588d`). El roll trae un solo commit de leveldb, `29465588d3`; la
156 usa leveldb `7ee830d02b`, que es antecesor, y no lo lleva.

- **El fallo:** `DecodeEntry()` (`table/block.cc`) sumaba `non_shared + value_length` en `uint32_t`. Con un fichero
  corrupto la suma se desbordaba, pasaba la comprobación de límites y se leía fuera del bloque.
- **El arreglo:** comprueba el espacio que queda en dos pasos, sin sumar. Trae una prueba en `table/table_test.cc`.
- Aplica limpio sobre `7ee830d02b` con `git am` (árbol `a79c687227`). Se aplica en `src/third_party/leveldatabase/src`.
  No se sube el DEPS: los otros dos commits del rango (`b9ebf97`, `bb74ef7`) no son de seguridad.
- leveldb lo usan IndexedDB, DOM Storage, Cache Storage y otros almacenes del perfil. **Aplica a Mac y Linux.**
- **Para LOCAL:** `leveldb_unittests` (o `env_chromium_unittests`), si se pasan.

## `chromium/0016`: [M159] Blink, `SetTextWithOffset()` no deja el bloque sin `InlineNodeData` cuando se retira (crbugs 592050891, 591244133)

**`b74a9315`** de la **8154** (main `63e54c8c08`; *cherry-pick* puro). Aún no tiene merge M156. Aplica limpio, solo
con desplazamientos de línea.

- **El fallo:** `InlineNodeDataEditor::Prepare()` sacaba `InlineNodeData` del `LayoutBlockFlow` antes de comprobar si
  podía seguir. Con un `text-transform` de longitud variable se retiraba y dejaba el bloque sin datos. En el siguiente
  *layout* se reutilizaban líneas viejas con índices de `InlineBreakToken` ya inválidos, y podían saltarse
  descendientes fuera de flujo.
- **El arreglo:** usa `GetInlineNodeData()` en lugar de `TakeInlineNodeData()` y llama a `ResetInlineNodeData()` solo
  cuando ya no queda ninguna salida temprana. Va tras la marca `InlineNodeSetTextKeepData` (estable, solo sirve para
  apagarlo). El parche de Brave a `runtime_enabled_features.json5` sigue aplicando.
- Amplía la prueba `InlineNodeTest` existente y trae una prueba WPT.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='InlineNodeTest.*'`.
- **Gemelo M156:** 8078 `cfeefacbd1` (llegó el 02-12). El código es idéntico (las líneas `+`/`-` coinciden). No hay
  nada que cambiar.

## `chromium/0017`: [M156] Blink, `IsInInlinifyingDisplay` se recalcula en cada pasada de ajuste de estilo (crbugs 591012099, 591709658)

**`de0c29745b`** de la **8078** (main `a9f8642de5`). Es el merge oficial a la 156 y aplica limpio con `git am`. El
gemelo M159 es la 8154 `385b64ebd5`.

- **El fallo:** `StyleAdjuster::AdjustComputedStyle()` puede volver a ejecutarse sobre un estilo ya ajustado.
  `IsInInlinifyingDisplay` era una marca que solo podía activarse, así que se quedaba a `true` aunque el elemento dejara
  de estar «inlinificado». El caso de la prueba es una posición animada a `absolute` dentro de ruby.
- **El arreglo:** la marca pasa a ser un `bool` normal (`computed_style_extra_fields.json5`). Se pone a `false` en las
  ramas que no inlinifican, y un `DCHECK` comprueba que no convive con `position` fuera de flujo ni con `float`.
- `SetIsInInlinifyingDisplay()` pasa a recibir un argumento. Solo se llama desde `style_adjuster.cc`; ni Brave ni los
  parches de FlyWeb la usan.
- Trae una prueba WPT (`css/css-ruby/animated-position-in-ruby.html`). **Aplica a Mac y Linux.**

## `brave-core/0001`: V8, ThinStrings en `EvacuateShortcutCandidate` del recolector (crbug 585624822)

**Merge oficial a la 15.6 `ddfc97705d`** (15.6.75.97, main `ac54686f25`; bugs 590971902 y 585624822), que la 8078
recibe con el roll `f4dff354d2`. Gravedad sin publicar. **Desde el 03-12 sustituye a nuestro porte** del merge 15.9
`00015afca0` (antiguo `0001-…-0.patch`): el código de `scavenger.cc` es idéntico línea a línea; el merge añade además
la prueba `HeapTest.ScavengerShortcutFlatConsToThinString` de `heap-unittest.cc`, que aplica limpia en la 15.6 y usa
API que existen en ella. `0002`–`0004` no cambian de contenido (solo se reexportan encima).

- **El fallo:** al recoger la generación joven, el atajo de las `ConsString` planas movía el primer *string* sin pasar
  por el trato especial de las `ThinString`. Dos referencias al mismo objeto podían acabar apuntando a objetos
  distintos.
- **El arreglo:** ese primer *string* pasa por `ScavengeObject` sin atajo, y `EvacuateThinString` deja puntero de
  reenvío como el resto.
- **Porte:** `patches/v8/src-heap-scavenger.cc.patch` (igual que antes), nuevo
  `patches/v8/test-unittests-heap-heap-unittest.cc.patch` y su entrada en `patches/v8/FLYWEB-SECURITY.md`.
  **Época de caché:** sin cambios (solo toca el recolector).
- **Para D8-LINUX:** `d8` con mjsunit `string*` y una pasada con `--stress-scavenge=100`; `v8_unittests
  --gtest_filter='HeapTest.ScavengerShortcutFlatConsToThinString'`.
- **Gemelos:** V8 15.8 `8256c23897` y 15.9 `00015afca0`, iguales en `scavenger.cc`.

## `chromium/0018`: [M158] viz, no reutilizar el *backing* de un *render pass* si su zona dibujada no es `output_rect` (crbug 574788416, **CVE-2026-141827**)

**`1ec158f`** de la **8127** (main `578ca7cb5a`; *cherry-pick* puro). No tiene merge a la 156. Aplica limpio, solo
con desplazamiento de línea.

- **El fallo:** un renderizador malicioso podía mandar un `RenderPass` con `output_rect` mayor que la zona ya dibujada
  del *backing*. `CanSkipRenderPass()` se saltaba el `DrawRenderPass` solo porque el *backing* tenía el mismo tamaño,
  y se componía contenido sin inicializar. Se sale del renderizador hacia el proceso de GPU/viz.
- **El arreglo:** solo reutiliza el *backing* si `GetRenderPassBackingDrawnRect()` coincide con `output_rect`, igual
  que `ComputeScissorRectForRenderPass()`.
  - En la 156, `GetRenderPassBackingDrawnRect()` existe en los tres renderizadores (Skia, software y nulo).
  - Si no hay *backing*, devuelve un rectángulo vacío, así que cubre la comprobación anterior
    (`IsRenderPassResourceAllocated`).
- **Aplica a Mac y Linux.** **Para LOCAL:** `viz_unittests --gtest_filter='*Renderer*'`.

## `chromium/0019`: [M158] GTK, referencia colgante a un `Asset` en `WindowFrameProviderGtk` (crbug 585809454, **CVE-2026-141700**) — **solo Linux**

**`ecd14fc`** de la **8127** (main, Change-Id `Iffb4b2c310d7beb5f1731acec5fd21e950472d2a`). No tiene merge a la 156.

- **El fallo:** `PaintWindowFrame()` guardaba una referencia a una entrada de la caché `assets_` (un `base::flat_map`) y
  después llamaba a `GetFrameThicknessDip()`, que puede insertar otra entrada y mover el vector: uso tras liberar.
- **El arreglo:** calcula el grosor del marco antes de tomar la referencia y guarda los `Asset` en un `std::map`, cuyas
  referencias no se invalidan al insertar.
- **Adaptación a la 156 («[FlyWeb 156]» en el mensaje):** solo se porta el arreglo (`.cc` y el `std::map` del `.h`).
  - Se quedan fuera los cambios de `BUILD.gn` (caían con *fuzz* 3), `COMPONENT_EXPORT`, `FRIEND_TEST` y la prueba
    nueva `window_frame_provider_gtk_unittest.cc`. Todo eso solo sirve para la prueba.
  - `assets_` solo se usa con `find`, `[]` y `clear`, que `std::map` tiene igual. Brave no toca `ui/gtk`.
- **Solo Linux** (`ui/gtk` no se compila en Mac).

## `chromium/0020`: [M156] Contenido, `SharedWorkerConnectorImpl` vive lo que su documento (crbug 571966729)

**`dd5cab2ad1`** de la **8078** (main `bba4565175`). Es el merge oficial a la 156 y aplica limpio con `git am`.

- **El fallo:** `SharedWorkerConnectorImpl` vivía lo que su tubería Mojo y guardaba un `GlobalRenderFrameHostId`. Un
  `Connect()` enviado mientras se desmontaba un documento podía procesarse después de que el mismo `RenderFrameHost`
  confirmara otra navegación, y se resolvía contra el documento nuevo (otro origen).
- **El arreglo:** el conector pasa a ser un `DocumentService` y se destruye al navegar. En Blink,
  `SharedWorkerClientHolder` recuerda el `Document` al que se ató para reconectar cuando se reutiliza el
  `LocalDOMWindow`.
- **Por qué se esperó al merge:** el gemelo M159 `23aa415c` usa `base::MakeSelfDeleting` y `SelfDeletingPassKey`, que
  el `DocumentService` de la 156 no tiene. El merge M156 ya viene adaptado.
- `SharedWorkerConnectorImpl::Create()` cambia de firma, y el merge actualiza todas sus llamadas
  (`browser_interface_binders.cc`, `storage_access_handle.cc` y la prueba). Brave no usa estas clases.
- **Aplica a Mac y Linux.** **Para LOCAL:** `content_unittests --gtest_filter='SharedWorkerServiceImplTest.*'`.

## `brave-core/0015`: V8 (sandbox), el recolector mira las banderas de página de confianza (crbug 581678461, **CVE-2026-141846**, Medio)

V8 15.8 **`4b4dc90e50`** (main `b6ed6a18ab`; bugs 584997644, 581678461 y 429538831). Sin merge a la 15.6. **Adaptado
a mano:** todo aplica sobre la 15.6 con `0001`–`0014` salvo una línea de contexto de `src/heap/sweeper.cc`
(`ParallelIteratePromotedPage`), distinta tras `0005` (`LiveObjectRange<ConcurrencyMode::kConcurrent>`). Ese bloque
solo cambia un `DCHECK` y entra con *fuzz* 1. Va **con su prueba**. Verificado con `git am` (árbol `d98211e3da`).

- **El fallo (salida del sandbox):** varios caminos del recolector en `src/heap/` leían banderas de la cabecera
  `MemoryChunk`, que está dentro del sandbox, aunque tenían a mano los metadatos de página de confianza. Con
  corrupción concurrente desde dentro del sandbox se podía borrar la marca de «candidata a evacuación» después de
  elegirla, y la página acababa también en el barrido.
- **El arreglo:** esas comprobaciones pasan a las banderas de confianza de `BasePage`/`MutablePage`
  (`is_evacuation_candidate()`, `owner_identity()`, `is_writable_shared()`, `is_large()`, `IsReadOnlyPage()`) en
  `mark-compact.cc`, `mark-compact-inl.h`, `heap.cc`, `sweeper.cc`, `scavenger.cc`, `marking-barrier.cc`,
  `memory-allocator.cc`, `memory-pool.cc` y `evacuation-verifier.cc`.
- **Comprobado en la 15.6:**
  - Existen todas esas funciones (`src/heap/base-page.h`), `BasePage::FromHeapObject(const Isolate*, …)` y
    `ReportAbortedEvacuationCandidateDueToRunningCode(NormalPage*)`.
  - La prueba `sandbox/regress/regress-581678461.js` usa valores que cuadran con la 15.6: `EVACUATION_CANDIDATE` =
    0x100; `FROM_PAGE | TO_PAGE | LARGE_PAGE` = 0x98; páginas de 256 KiB (`kPageSizeBits` = 18).
  - También existen el punto de sincronización `ConcurrentMarkerMajorBgThread`, `%BlockAt`/`%WaitUntilBlocked` y el
    campo `length` de `FIXED_DOUBLE_ARRAY_TYPE` en el mapa del sandbox.
  - Se rehacen enteros `src-heap-mark-compact.cc`, `src-heap-scavenger.cc` y `src-heap-sweeper.cc` (ya los tocaban
    parches anteriores); los otros siete `.patch` son nuevos.
- **Época de caché:** sin cambio (solo C++ del recolector).
- **Para D8-LINUX:**
  - `d8` y mjsunit `sandbox/regress/regress-581678461` (necesita `v8_enable_sandbox` y `--sandbox-testing`).
  - Una compilación con `DCHECK` activos, porque varias de las comprobaciones cambiadas son `DCHECK`.
- Noveno de los 13 Medios de V8 del boletín del 01-12. Quedan `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y
  `f1b3ff97d9`, que fallan más y no se adaptan sin decisión de COORDINACIÓN.

## `brave-core/0014`: V8 (Wasm y sandbox), no se vacían tablas de despacho no anulables (crbug 582143775, **CVE-2026-141812**, Medio)

V8 15.8 **`84ebd31a24`** (main `9d6d33c4c4`; bugs 585407718 y 582143775). Sin merge a la 15.6. Aplica tal cual
sobre la 15.6 con `0001`–`0013`, **con su prueba**. Va detrás de la época (`0013`), con la que no choca.

- **El fallo (salida del sandbox):** `WasmTableObject` decidía cómo guardar, leer y vaciar entradas mirando su tipo
  `unsafe_type()`, que está dentro del sandbox. Corrompiéndolo, `WasmDispatchTable::Clear()` podía vaciar una entrada
  de una tabla no anulable, o `Set`/`Get` podían tratar una tabla de funciones como una normal y al revés.
- **El arreglo:**
  - `WasmTableObject::Set()` decide por la tabla de despacho de confianza en vez de por `unsafe_type()`.
  - `Get()` mira `IsTuple2` directamente.
  - `WasmDispatchTable::Clear()` exige `table_type().is_nullable()` al vaciar entradas existentes.
  - En `Grow()`, `SetFunctionTableEntry()`, `Runtime_WasmFunctionTableGet/Set` e
    `InstanceBuilder::ProcessImportedTable()` varios `DCHECK` pasan a `SBXCHECK` o `CheckedCast`.
- **Comprobado en la 15.6:** existen todas las API (`WasmDispatchTable::table_type()`, `kExistingEntry`,
  `empty_wasm_dispatch_table`), y el mapa del sandbox ya conoce el campo `raw_type` de `WASM_TABLE_OBJECT_TYPE` que
  usa la prueba `sandbox/regress/regress-582143775.js`. Los cinco `.patch` son nuevos.
- **Época de caché:** sin cambio (solo C++ del *runtime*).
- **Para D8-LINUX:** `d8`, mjsunit `sandbox/regress/regress-582143775` (necesita `v8_enable_sandbox` y `--sandbox-testing`)
  y `wasm/*`.
- Octavo de los 13 Medios de V8 del boletín del 01-12. Ya no queda ninguno que aplique en texto. `4b4dc90e50` se puede
  adaptar a mano (le falla un bloque de `sweeper.cc` tras `0005`); `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y
  `f1b3ff97d9` fallan más.

## `brave-core/0013`: V8, época de la caché de código `kFlyWebCacheEpoch` 41 → 42 para la 3.3.0

Pedido por COORDINACIÓN-66 (buzón, nota 20261204-1900). Titín decidió el 04-12 (`docs/DIRECTIVAS.md`, #1314) que **no
hay 3.2.4** y que `siguiente-4` entra en la **3.3.0**. Sus cambios de V8 incluyen `0009` (3b82dd063c) y `0010`
(4b54bf8e19), que cambian código optimizado (también el de Wasm, que se guarda en la caché de código). Por eso se sube
la época una sola vez para toda la versión: el código que dejó en caché la 3.2.3 no se reutiliza. Cualquier otro cambio
de V8 que se añada a `siguiente-4` queda cubierto por esta misma subida.

- Solo toca `src/utils/version.cc` (`kFlyWebCacheEpoch = 42` y su comentario), regenerado contra 15.6.75.66 (`917584bd`),
  y la entrada de `FLYWEB-SECURITY.md`.
- Si después se añaden parches de V8 (`0014`+), van detrás de este sin conflicto: no tocan `version.cc`.
- **Para LOCAL:** instalar la 3.3.0 encima de un perfil de la 3.2.3 con páginas ya visitadas y comprobar que arranca y
  carga esas páginas sin cuelgues (la caché de código vieja se descarta en vez de reutilizarse).

## `brave-core/0012`: V8 (sandbox), la edad de las extensiones de `ArrayBuffer` se mira fuera del sandbox (crbug 580248117, **CVE-2026-141703**, Medio)

V8 15.8 **`8f8da5c31b`** (main `1fe7d7f83d`; bugs 584998373, 429538831 y 580248117). Sin merge a la 15.6. Aplica tal cual
sobre la 15.6 con `0001`–`0011`, **con su prueba**.

- **El fallo (salida del sandbox):** `JSArrayBuffer::CreateExtension()` y
  `IsolateForPointerCompression::GetExternalPointerTableSpaceFor()` decidían si un objeto es joven mirando las marcas del
  `MemoryChunk`, que están dentro del sandbox. Corrompiéndolas, una `ArrayBufferExtension` podía quedar con una
  generación del barrido distinta de su espacio en la `ExternalPointerTable`, y el barrido joven podía liberar una
  extensión aún en uso (uso tras liberar fuera del sandbox).
- **El arreglo:** `TrustedHeapLayout::InYoungGeneration()` nuevo, que mira el espacio dueño en el `BasePage` (fuera del
  sandbox; con *sticky mark bits*, las marcas de confianza de la página y el mapa de marcado), y se usa en esos dos
  sitios. Añade puntos de sincronización solo de pruebas en `ArrayBufferSweeper` y `CreateExtension()`, y la prueba
  `sandbox/regress/regress-580248117.js` (se salta en compilaciones sin puntos de sincronización de pruebas, en
  `mjsunit.status`). Todas las API que usa existen en la 15.6 (`BasePage::owner_identity()`,
  `MutablePage::trusted_main_thread_flags_`, `MarkBitFromAddress(isolate, bitmap, address)`,
  `SYNCHRONIZATION_POINT_TEST_ONLY`, `%BlockAt`, el campo `extension` de `JS_ARRAY_BUFFER_TYPE` en el mapa del sandbox).
- `mjsunit.status` ya lleva un parche de FlyWeb: su `.patch` se regenera contra 15.6.75.66 (`917584bd`); los otros ocho
  `.patch` son nuevos.
- **Época de caché:** sin cambio (solo C++ del *heap* y del sandbox).
- **Para D8-LINUX:** `d8`, mjsunit `sandbox/regress/regress-580248117` (necesita `v8_enable_sandbox`,
  `--sandbox-testing` y puntos de sincronización de pruebas) y `mjsunit/*` con `--stress-scavenge`.
- Séptimo de los 13 Medios de V8 del boletín del 01-12. Queda en texto `84ebd31a24`. **`4b4dc90e50` ya no aplica en
  texto:** le falla un bloque de `src/heap/sweeper.cc` encima de `0005` (LiveObjectRange). Fallan también `aea5d8e485`,
  `bac26ebbe7`, `1db26676c2` y `f1b3ff97d9`.

## `brave-core/0011`: V8 (sandbox), los *accessors* se leen una sola vez del `LookupIterator` (crbug 581436208, **CVE-2026-141821**, Medio)

V8 15.8 **`a12049bc97`** (main `ba30a68744`; bugs 585407261 y 581436208). Sin merge a la 15.6. Aplica tal cual sobre la
15.6 con `0001`–`0010`, **con su prueba**.

- **El fallo (salida del sandbox):** `LookupIterator::GetAccessors()` lee el objeto *accessor* del `DescriptorArray` o
  del diccionario de propiedades, que están dentro del sandbox, cada vez que se llama. Los llamadores comprobaban una vez
  si era `AccessorInfo` o `AccessorPair` y luego lo volvían a leer (por ejemplo dentro de
  `Object::GetPropertyWithAccessor()` y `Object::SetPropertyWithAccessor()`): una escritura concurrente dentro del
  sandbox podía cambiar un `AccessorInfo` por un `AccessorPair` entre la comprobación y el uso (confusión de tipos fuera
  del sandbox).
- **El arreglo:** se lee una vez y se pasa hacia abajo, con sobrecargas nuevas de `GetPropertyWithAccessor()` y
  `SetPropertyWithAccessor()` que reciben el `AccessorInfo`; la firma antigua del *setter* desaparece y el propio parche
  cambia sus tres llamadas de la 15.6 (`js-objects.cc` y dos en `objects.cc`). Toca `JSReceiver::GetDataProperty()`,
  `TryGetDataProperty()`, `GetOwnPropertyDescriptor()`, `JSObject::DefineOwnPropertyIgnoreAttributes()`,
  `Object::SetPropertyInternal()`, `SetSuperProperty()` y `LookupIterator::TransitionToAccessorProperty()`. Todas las
  API (`TryCast` con `DirectHandle`, etc.) existen en la 15.6. Prueba nueva `sandbox/regress/regress-581436208.js`, que
  usa desplazamientos fijos (`bit_field3` del `Map`, bit 21, y entradas del `NameDictionary` desde +32): coinciden con la
  15.6.
- `js-objects.cc` y `lookup.cc` ya llevan parches de FlyWeb: el arreglo aplica encima sin conflicto y los dos `.patch` se
  regeneran contra 15.6.75.66 (`917584bd`); `objects.cc`, `objects.h` y la prueba son `.patch` nuevos.
- **Época de caché:** sin cambio (solo C++ del *runtime*, ni código generado ni *builtins*).
- **Para D8-LINUX:** `d8`, mjsunit `sandbox/regress/regress-581436208` (necesita `v8_enable_sandbox` y
  `--sandbox-testing`), y `es6/*` y `regress/*` por el comportamiento de los *accessors*.
- Sexto de los 13 Medios de V8 del boletín del 01-12. Quedan en texto `8f8da5c31b`, `4b4dc90e50` y `84ebd31a24`; fallan
  `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y `f1b3ff97d9`.

## `brave-core/0010`: V8, las divisiones y módulos especulativos muertos pasan a `DeadValue` (crbug 588793692)

**Merge oficial a la 15.6 `4b54bf8e19`** (15.6.75.101, main `685f4b057f`; bugs 593323108 y 588793692; 04-12). Gravedad
sin publicar. Aplica tal cual con `git am` encima de `0001`–`0009`. Mismo arreglo que los merges 15.8 `66777daecc` y 15.9
`5a6df0df0d`.

- **El fallo:** si una división o módulo especulativo SignedSmall recibe `Type::None()` al retipar (una entrada falla
  su comprobación), sus usos puros pasan a `DeadValue(node)`; pero su bajada truncada a `Int32Div`/`Int32Mod` llamaba
  directamente a `DeferReplacement` y cortaba la dependencia del `DeadValue` con la comprobación que desoptimiza: el
  planificador podía mover el cálculo más allá de esas ramas (código optimizado con un valor que debía desoptimizar).
- **El arreglo:** `ReplaceWithValueNode()` (sacado de `ReplaceWithPureNode()`) en esas dos bajadas, y
  `SimplifiedLoweringVerifier` comprueba las entradas de `DeadValue`. Prueba nueva `compiler/regress-588793692.js`.
- `simplified-lowering.cc` y `simplified-lowering-verifier.cc` ya llevan parches de FlyWeb (2a154b5db9 y otros): el
  merge aplica encima sin conflicto y los dos `.patch` se regeneran contra 15.6.75.66 (`917584bd`).
- **Época de caché:** cambia código optimizado; lo cubre la misma subida 41 → 42 (`brave-core/0013`).
- Cuando la 8078 tenga el roll de V8 a la 15.6.75.101, este parche sobra (como `0001`, `0005` y `0006`).
- **Para D8-LINUX:** `d8`, mjsunit `compiler/regress-588793692` y `compiler/*`.

## `brave-core/0009`: V8, el selector de instrucciones baja los *phi* de una entrada con `EmitIdentity` (crbug 581085888, **CVE-2026-141767**, Medio)

V8 15.8 **`3b82dd063c`** (main `93d66d3b6f`; bugs 584998105 y 581085888). Sin merge a la 15.6. Aplica tal cual sobre la
15.6 con `0001`–`0008`, **con sus pruebas**.

- **El fallo:** tras `Graph::TurnLoopIntoMerge` en la última fase de copia, llegan a `InstructionSelector::VisitPhi`
  *phi* de una sola entrada; el movimiento del *phi* se colocaba al final del bloque predecesor y los de
  `LiveRangeConnector`/`SpillPlacer` al principio del bloque, así que podía pisar un registro vivo: **código máquina
  erróneo** en Turboshaft (JS optimizado y Wasm).
- **El arreglo:** los `PhiOp` de una entrada se bajan con `EmitIdentity()` (existe en la 15.6). Pruebas:
  `TurboshaftInstructionSelectorPhiTest.SingleInput` y `mjsunit/regress/wasm/regress-581085888.js`.
- **Época de caché:** cambia código optimizado y el de Wasm se guarda en la caché de código, así que la versión que
  lleve siguiente-4 necesita **`kFlyWebCacheEpoch` 41 → 42**, una vez (como siguiente-2 y siguiente-3). No va en este
  parche: va aparte en **`brave-core/0013`** (04-12), que cubre todos los cambios de V8 de la versión.
- Quinto de los 13 Medios de V8 del boletín del 01-12. Quedan en texto `8f8da5c31b`, `a12049bc97`, `4b4dc90e50` y
  `84ebd31a24`; fallan `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y `f1b3ff97d9`.
- **Para D8-LINUX:** `d8`, mjsunit `regress/wasm/regress-581085888`, `compiler/*` y `wasm/*`; unittests
  `*TurboshaftInstructionSelectorPhiTest*`.

## `brave-core/0008`: V8, el desoptimizador exige objetos del *heap* en las ranuras materializadas (crbug 581085117, **CVE-2026-141876**, Medio)

V8 15.8 **`c292af6c15`** (main `63841e8e21`; bugs 584998312 y 581085117). Sin merge a la 15.6. El código aplica tal cual
sobre la 15.6 con `0001`–`0007`.

- **El fallo:** los marcos estándar y los tipados comparten la ranura `kContextOrFrameTypeOffset` y distinguen el
  contexto del marcador de tipo de marco por ser objeto del *heap* o Smi. Un contexto ya materializado y corrompido
  dentro del *sandbox* en un HeapNumber con valor de Smi se desempaqueta en la desoptimización perezosa a un Smi, que
  puede escribir un marcador de tipo de marco en la ranura de contexto de un marco no optimizado.
- **El arreglo:** `PushTranslatedContext()` hace `SBXCHECK` de que el contexto del marco no optimizado es objeto del
  *heap*, y `Deoptimizer::MaterializeHeapObjects()` lo comprueba en cada valor materializado. Los otros dos
  `"context"` (marcos de continuación de *builtin* y de constructor) no cambian, igual que en el original.
- **Sin la prueba** `mjsunit/sandbox/regress/regress-581085117.js`: usa `Sandbox.getInstanceTypeIdFor('HEAP_NUMBER_TYPE')`
  y el campo `value` del HeapNumber, que los mapas de pruebas del *sandbox* de la 15.6 (`src/sandbox/testing.cc`) no
  tienen. Nota en el mensaje del commit y en `patches/v8/FLYWEB-SECURITY.md`.
- Cuarto de los 13 Medios de V8 del boletín del 01-12. Quedan en texto `8f8da5c31b`, `3b82dd063c`, `a12049bc97`,
  `4b4dc90e50` y `84ebd31a24`; fallan `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y `f1b3ff97d9`.
- **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/*`, `deopt*` y `compiler/deopt*`. Sin cambio de *cache epoch*.

## `brave-core/0007`: V8, `Number.prototype.toString` desempaqueta la base como Smi (crbug 581561962, **CVE-2026-141730**, Medio)

V8 15.8 **`a48ee922c8`** (main `d9eaf4ce29`). Sin merge a la 15.6. Aplica tal cual sobre la 15.6 con `0001`–`0006`.

- **El fallo:** `Number.prototype.toString(radix)` guardaba la base como `Number` empaquetado; una base fuera del rango
  de Smi se convierte en HeapNumber y, con memoria corrompida dentro del *sandbox*, su valor podía cambiar entre la
  comprobación de rango y su uso en `IntToString` / `DoubleToStringWithRadix`.
- **El arreglo:** la base se desempaqueta una vez a `int32` (`Cast<Smi>` o `RangeError`), se comprueba y solo se usa
  ese valor; `IntToString` gana un `dcheck` de `[2, 36]`. `SmiToInt32`, `SmiFromInt32` y el *runtime*
  `DoubleToStringWithRadix(Number, Number)` existen en la 15.6. Prueba nueva `mjsunit/sandbox/regress-581561962.js`.
- Tercero de los 13 Medios de V8 del boletín del 01-12. Quedan en texto `8f8da5c31b`, `c292af6c15`, `3b82dd063c`,
  `a12049bc97`, `4b4dc90e50` y `84ebd31a24`; fallan `aea5d8e485`, `bac26ebbe7`, `1db26676c2` y `f1b3ff97d9`.
- **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/regress-581561962` y `number-tostring*`. Sin cambio de *cache
  epoch*.

## `brave-core/0006`: V8, el *builtin* de OSR vuelve a mirar la marca de desoptimización (crbug 589005172)

**Merge oficial a la 15.6 `df6bb313a8`** (15.6.75.99, main `0276fdb4f3`; bugs 592451690 y 589005172; 03-12). Aplica
tal cual con `git am` encima de `0001`–`0005`. Gravedad sin publicar. Mismo arreglo que los merges 15.8 `5ce7f7f1e0` y
15.9 `526e9e909b`.

- **El fallo:** en cada `JumpLoop`, Ignition y Sparkplug cargan el código OSR en caché, comprueban que no está marcado
  para desoptimizar, llaman a la interrupción de presupuesto y entran en el código. Esa interrupción puede marcarlo (por
  ejemplo, con un GC) y se entraba en código ya marcado.
- **El arreglo:** el *builtin* `OnStackReplacement` vuelve a mirar la marca tras su última llamada al *runtime* y, si
  está puesta, vuelve al llamante; el siguiente `JumpLoop` limpia la caché. Va en x64, arm64, arm e ia32 (FlyWeb solo
  usa x64). Prueba nueva `mjsunit/sandbox/regress/regress-589005172.js`. Sin cambio de *cache epoch*.
- **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/regress/regress-589005172` y `compiler/osr*`.

## `brave-core/0005`: V8, el barrido concurrente lee el tamaño de los objetos sincronizado con el *slack tracking* (crbug 585624829)

**Merge oficial a la 15.6 `e3c68409ba`** (15.6.75.98, main `19e0ce82c7`; bugs 590972228 y 585624829; 03-12). Aplica
tal cual con `git am` encima de `0001`–`0004`. Gravedad sin publicar. El código es el mismo que el de los merges 15.8
`3655547eed` y 15.9 `c84452baaa` (el de la 15.8 no aplicaba en la 15.6 por el contexto de `sweeper.cc`; el merge 15.6
sí).

- **El fallo:** el barrido concurrente leía el mapa de un objeto y luego el `instance_size` de ese mapa sin comprobar
  que el objeto lo seguía teniendo. Si entretanto el objeto migraba de mapa y el *slack tracking* encogía el mapa
  antiguo, el barrido tomaba un tamaño menor que el real del objeto.
- **El arreglo:** `CompleteInobjectSlackTracking` publica el tamaño encogido con un *release store*; el recorrido
  concurrente lo lee con *acquire* y vuelve a leer el mapa para confirmar que no ha cambiado. `LiveObjectRange` pasa a
  ser plantilla sobre `ConcurrencyMode` y el merge ajusta todas sus llamadas en la 15.6 (comprobado con `git grep`).
  Sin prueba nueva (solo se ajusta `test/cctest/heap/test-mark-compact.cc`). Sin cambio de *cache epoch*.
- **Para D8-LINUX:** compilar `d8` y `cctest`; cctest `test-mark-compact/*` y mjsunit con `--stress-compaction`.

## `brave-core/0004`: V8, Maglev comprueba el índice de predecesor en los puntos de unión (crbug 581676353, **CVE-2026-141828**, Medio)

V8 15.8 **`dde423cbb0`** (main `0a81625b98`). Sin merge a la 15.6. Aplica tal cual sobre la 15.6 con `0001`–`0003`.

- **El fallo:** en `ProcessMergePointPredecessors` de Maglev, el bucle que parte aristas recorre los destinos de salto e
  indexa los predecesores con un contador que baja desde `predecessor_count() - 1`. Con *bytecode* corrompido dentro del
  *sandbox* puede haber más `BasicBlockRef` huérfanos que predecesores: el índice se hace negativo y `predecessor_at()`
  lee y escribe fuera de la Zone.
- **El arreglo:** `SBXCHECK_GE(predecessor_index, 0)` en cada vuelta. `SBXCHECK_GE`, `%GetBytecode`, `%InstallBytecode`
  y `--verify-bytecode-full` (los usa la prueba) existen en la 15.6.
- Segundo de los 13 Medios de V8 del boletín del 01-12. Quedan por mirar en texto `8f8da5c31b`, `c292af6c15`,
  `3b82dd063c`, `a12049bc97`, `a48ee922c8`, `4b4dc90e50` y `84ebd31a24`; fallan `aea5d8e485`, `bac26ebbe7`,
  `1db26676c2` y `f1b3ff97d9`.
- **Para D8-LINUX:** compilar `d8` (con *sandbox*) y pasar mjsunit `sandbox/regress-581676353` y `maglev/*`. Sin cambio
  de *cache epoch*.

## `brave-core/0003`: V8, `HeapObjectShortPrint` limita la recursión (crbug 582140839, **CVE-2026-141865**, Medio)

V8 15.8 **`28eb1a3806`** (main `37455befd5`). Sin merge a la 15.6. Aplica tal cual sobre la 15.6 con `0001`–`0002`.

- **El fallo:** al imprimir ciertos objetos (`JSPrimitiveWrapper`, `Tuple2`, `Cell`…), V8 imprime recursivamente sus
  campos. Con memoria corrompida dentro del *sandbox*, una cadena o un ciclo de objetos agota la pila nativa.
- **El arreglo:** con `V8_ENABLE_SANDBOX`, una profundidad `thread_local` corta a los 4 niveles (imprime `<...>`).
  `ScopedModification` existe en la 15.6.
- Es el primero de los 13 Medios de V8 del boletín del 01-12 (ninguno ha llegado a la 15.6). Criba del resto: aplican en
  texto `8f8da5c31b`, `c292af6c15`, `3b82dd063c`, `a12049bc97`, `a48ee922c8`, `dde423cbb0`, `4b4dc90e50`, `84ebd31a24`
  (falta mirar sus API); fallan `aea5d8e485`, `bac26ebbe7`, `1db26676c2`, `f1b3ff97d9`. Se irán portando sin prisa.
- **Para D8-LINUX:** compilar `d8` y pasar mjsunit `regress/*`. Sin prueba nueva. Sin cambio de *cache epoch*.

## `brave-core/0002`: V8, Maglev reinicia el rango de un `Float64BinaryNode` que no se trunca (crbug 577558169, **CVE-2026-141754**, Alto)

V8 **15.8 `50a6430b9d`** (main `cf5e6ef69e`). La 15.6 no tiene merge. Aplica tal cual sobre la 15.6.

- **El fallo:** en el paso de truncado de Maglev, un `Float64BinaryNode` marcado para truncar a Int32 que al final no
  se truncaba conservaba el rango estático calculado al construir el grafo. Sin embargo, alguna de sus entradas podía
  haberse truncado módulo 2^32. Optimizaciones posteriores podían fiarse de un rango falso.
- **El arreglo:** en ese caso el rango del nodo pasa a `Range::All()`.
  - `ProcessFloat64BinaryOp` recibe el tipo concreto del nodo para poder llamar a `set_range()`.
  - En la 15.6, todas sus llamadas pasan subclases de `Float64BinaryNode`, que tienen `set_range()`.
- Nuevos `patches/v8/src-maglev-maglev-truncation.h.patch` y `test-mjsunit-regress-regress-577558169.js.patch`, más su
  entrada en `FLYWEB-SECURITY.md`. **Época de caché:** sin cambios.
- **Para D8-LINUX:** mjsunit `regress/regress-577558169` y `maglev/*`.

## `chromium/0021`: [M159] Views, copia la lista de vistas a notificar antes de recorrerla (crbug 591976578)

**`aa5d5920`** de la **8154** (main `f42bfab1bb`; *cherry-pick* puro). Aún no tiene merge M156. Aplica limpio.

- **El fallo:** `View` recorría `descendants_to_notify_` (un `unique_ptr` a un vector) mientras llamaba a los
  *callbacks*, que pueden cambiar o liberar el vector: uso tras liberar.
- **El arreglo:** recorre una copia local en un `absl::InlinedVector<View*, 32>`. En la 156, `inlined_vector.h` llega a
  `view.cc` por `fill_layout.h` → `layout_manager_base.h` → `proposed_layout.h`, igual que en la 159.
- **Aplica a Mac y Linux** (toda la interfaz es Views).
- **Gemelo M156:** 8078 `649cc483a1` (02-12). Es idéntico (las líneas `+`/`-` coinciden).

## `chromium/0022`: [M159] Seguridad de procesos, `GrantCommitURL()` termina tras desenvolver la URL interna (crbug 574795023)

**`73801968`** de la **8154** (main `cb681a3728`). Aún no tiene merge M156.

- **El fallo:** con una URL `blob:` o `filesystem:`, `GrantCommitURL()` concedía la URL interna y luego seguía hasta
  `GrantCommitOrigin()` con el origen compartido. Si la llamada interna no daba permiso a todo el origen (por ejemplo,
  en esquemas locales con permiso por URL), un renderizador acababa con permiso de *commit* sobre todo el origen.
- **El arreglo:** tras desenvolver, solo concede la URL interna (si el origen no es opaco) y vuelve.
- **Adaptación («[FlyWeb 156]» en el mensaje):** se portan `child_process_security_policy_impl.cc` y el comentario del
  `.h`. La prueba nueva queda fuera: usa `ChildProcessSecurityPolicyImpl::IsMalformedBlobUrl()` y
  `GetDeprecatedID()`, que la 156 no expone.
- **Aplica a Mac y Linux.** **Para LOCAL:** `content_unittests --gtest_filter='ChildProcessSecurityPolicyTest.*'`
  (las existentes).

## `chromium/0023`: [M156] Aplicaciones web, la visibilidad del botón de cerrar de `CustomTabBarView` se calcula antes de tocar las vistas hijas (crbug 584271198)

**`f5f8c1bd6c`** de la **8078** (main `5c2f97ce18`). Aplica limpio.

- **El fallo:** al cambiar las etiquetas, `CustomTabBarView::UpdateContents()` lanza eventos de accesibilidad
  síncronos. Si una ayuda técnica cierra la pestaña durante ese evento, el `WebContents` se destruye y la función lo
  sigue leyendo (`GetLastCommittedURL()`): uso tras liberar.
- **El arreglo:** calcula esa visibilidad al principio, antes de modificar las vistas hijas. El `.h` solo añade
  `title_label_for_testing()` para la prueba nueva, que entra entera.
- **Aplica a Mac y Linux** (ventanas de aplicaciones web instaladas).
- **Gemelo M159:** 8154 `335ec0bd`.

## `chromium/0024`: [M159] Blink, los *triggers* de animación del documento se copian antes de recorrerlos (crbug 584278375)

**`cc99242d`** de la **8154**. Aún no tiene merge M156. **Adaptado a mano.**

- **El fallo:** al crear el *trigger* en el compositor se pueden resolver desplazamientos que dependen del estilo, y eso
  puede recalcular el estilo y crear *triggers* nuevos dentro del conjunto que se está recorriendo: uso tras liberar.
- **El arreglo:** se recorre una copia (`HeapVector`) del conjunto.
- **Adaptación («[FlyWeb 156]» en el mensaje):** la 156 no tiene `ExecutePendingCompositorTriggerNotifications()`.
  Solo cambia el bucle de `DocumentAnimations::UpdateCompositorAnimationTriggers()`. Las pruebas y
  `GetTriggersForTesting()` quedan fuera.
- **Aplica a Mac y Linux:** `AnimationTrigger` es `stable` en la 156.

## `chromium/0025`: [M159] Extensiones, se dejan de usar cadenas externas propias de V8 (crbugs 588381055, 587250547, 590700716)

**`c85c9a07`** de la **8154** (main `973d9dc12a`). No llegó el merge M156 antes del plazo (02-12 18:00 UTC; comprobado
otra vez a las 18:15). **Adaptado a mano.**

- **El fallo:** confusión de tipos. Blink supone que toda cadena externa de V8 del renderer es de su propia jerarquía,
  y las extensiones creaban otra (`StaticV8ExternalOneByteStringResource`).
- **El arreglo:** las llamadas pasan a cadenas UTF-8 normales de V8 y se borra la clase. Los ficheros
  `BUILD.gn`, `dispatcher.cc` y `v8_schema_registry.cc` aplican limpio.
- **Adaptación («[FlyWeb 156]» en el mensaje):** en la 156, `ResourceBundleSourceMap::GetSource()` descomprimía con
  `IsGzipped()`/`GzipUncompress()` y guardaba el resultado en `cached_sources_`. Se sustituye todo por
  `LoadDataResourceString()` (que ya descomprime) + `v8_helpers::ToV8String()`, como arriba. La prueba gzip de la 156
  pasa a `LoadsGzippedSource` y comprueba que la cadena no es externa. La dependencia de zlib se queda porque
  `string_source_map.cc` la usa.
- Con `git grep` sobre todo el árbol: la clase borrada solo se usaba en esos ficheros. Brave no la usa.
- **Aplica a Mac y Linux** (FlyWeb lleva extensiones). **Para LOCAL:**
  `extensions_unittests --gtest_filter='ResourceBundleSourceMap*'`.
- Si llega el merge M156, se compara con este.

## `chromium/0026`: [M156] Blink, ciclo de vida de `WebPagePopupImpl` al crearse el *popup* (crbugs 586391223, 588203446)

**`b0dfd87201`** de la **8078** (main `344a27419e`). Merge M156, aplica limpio.

- **El fallo:** mientras se crea un *popup* de página (`<select>`, selectores de fecha y de color), un script o un
  bucle anidado puede cerrar el *popup* o desconectar su elemento dueño, y quedaba una referencia colgante.
- **El arreglo:** separa la construcción de la inicialización, sigue un estado explícito (`kOpen`, `kClosing`,
  `kPendingClose`, `kClosed`), añade `PagePopupClient::HasOwnerElement()` (virtual con valor por defecto, no puro) y
  `WebViewImpl` vuelve a comprobar el marco y el documento tras el estilo y el *layout*.
- Es otro arreglo distinto del de `siguiente-3/chromium/0052` (que comparte el bug 588203446) y va encima de él.
  `WebPagePopupImpl::Create()` cambia de firma: su única llamada (`web_view_impl.cc`) va en el mismo parche. Brave no
  toca estos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='InternalPopupMenu*:*PagePopup*'`.

## `chromium/0027`: [M156] Pagos, un *payment handler* oculto no se queda con el foco al cerrar un diálogo (crbug 590196189)

**`c26cc39a57`** de la **8078** (main `763a82f4cc`; Change-Id `I12cb3f8947…`). Merge M156, aplica limpio. Sustituye a la
espera de la M159 8154 `cca7532a`, que caía con *fuzz* 3.

- **El fallo:** al cerrarse el último diálogo modal (WebAuthn, autenticación HTTP) de un *payment handler*, éste tomaba
  el foco del teclado aunque su diálogo estuviera oculto (pestaña en segundo plano): robo de foco a la pestaña activa.
- **El arreglo:** `SetWebContentsBlocked()` solo devuelve el foco si el *widget* de `host_view_` es visible. En la 156
  existen `host_view_` y el include de `ui/views/widget/widget.h`.
- **Aplica a Mac y Linux.** **Para LOCAL:** `browser_tests --gtest_filter='PaymentHandlerWebFlowViewTest.*'`.

## `chromium/0028`: [M156] WebAudio, `AudioDestination` se reinicia al quedar listo el `AudioWorklet` (crbug 591372433)

**`827decb6c9`** de la **8078** (main `7d90c85f15`; Change-Id `Ib85d1b472c…`). Merge M156, aplica limpio.

- **El fallo:** `AudioDestination` pasaba a usar el hilo del `AudioWorklet` aunque el dispositivo siguiera en marcha,
  y el *render* podía correr a la vez en dos hilos.
- **El arreglo:** solo cambia de hilo con el dispositivo parado. Si está en marcha, lo reinicia; si está en pausa,
  aplaza el cambio hasta `Resume()`. Acepta también el estado `kInterrupted`.
- Solo añade funciones y un miembro (`ApplyWorkletTaskRunner()`, `pending_worklet_task_runner_`): ninguna firma cambia.
  Brave no toca estos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_platform_unittests --gtest_filter='AudioDestinationTest.*'`.

## `chromium/0029`: [M156] Pruebas, `InternalPopupMenuTest` tras el cambio de `WebPagePopupImpl` (crbug 586391223) — solo pruebas

**`8efd98db9a`** de la **8078** (main `183bb4aeae`; Change-Id `I84df8b0ea5…`). Merge M156, aplica limpio.

- Ajusta `internal_popup_menu_test.cc` a la inicialización en dos pasos de `chromium/0026`. No cambia código del
  navegador. **Para LOCAL:** `blink_unittests --gtest_filter='InternalPopupMenu*'`.

## `chromium/0030`: [M156] Entrada, los ACK de `InputRouterImpl` se protegen contra su destrucción (crbug 591253712)

**`c5a5ec9058`** de la **8078** (main `4e655cdb4c`; Change-Id `I5d42dd903f…`). Merge M156, aplica limpio. Es el merge
oficial que esperábamos de 8154 `026d7828` (distinto del gemelo de `siguiente-3/0049`).

- **El fallo:** al procesar el ACK de un evento, los avisos a `client_` y a los observadores podían destruir
  `InputRouterImpl`, `RenderWidgetHostImpl` o el `WebContentsImpl` a mitad de la función: uso tras liberar.
- **El arreglo:** `DecrementInFlightEventCountIfNeeded()` devuelve si `this` sigue vivo; `WebContentsImpl` comprueba
  sus `WeakPtr` tras avisar a los observadores de `OnRendererUnresponsive`/`OnRendererResponsive`.
- Brave parchea `web_contents_impl.cc` cerca de la línea 4737 (`CreateNewWindow`); este cambio está hacia la 11500:
  no chocan. En la 156 existen `weak_factory_` y `RenderWidgetHostImpl::GetWeakPtr()`.
- **Aplica a Mac y Linux.** **Para LOCAL:** `content_unittests --gtest_filter='InputRouterImplTest.*:RenderWidgetHostTest.*'`.

## `chromium/0031`: [M156] Media, se quita `HTMLVideoElement::SourceURL()` (crbug 590196194)

**`d9476e9ad6`** de la **8078** (main `e42e98f332`; Change-Id `I829f985960…`). Merge M156, aplica limpio. Sustituye a la
espera de la M159 8154 `5dd04582a1`.

- **El fallo:** `SourceURL()` del vídeo devolvía `currentSrc()`; si era una URL `data:`, `WouldTaintCanvasOrigin()` daba
  el *canvas* por limpio sin preguntar a `HTMLVideoElement::WouldTaintOrigin()`: fuga entre orígenes al pintar un vídeo
  en *canvas* 2D o WebGL.
- **El arreglo:** el vídeo hereda `CanvasImageSource::SourceURL()` (vacía) y la otra llamada
  (`ai_page_content_agent.cc`) pasa a `currentSrc()`. Era la única llamada en todo el árbol; Brave no la usa.
- El merge M156 no trae la prueba de *canvas* de la M159.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='*HTMLVideoElementTest*'`.

## `chromium/0032`: [M156] *Layout*, uso tras liberar con `TableConstraintSpaceData` (crbug 591012095 y otros 7)

**`c4215675ac`** de la **8078** (main `d287e5bdd0`; Change-Id `I59426a2f3a…`). Merge M156. **Adaptado mínimamente.**

- **El fallo:** en el *layout* simplificado de una fila de tabla, un *layout* reentrante (p. ej. por consultas de
  contenedor o posicionamiento por ancla) podía sustituir los `TableConstraintSpaceData` mientras el algoritmo los
  seguía usando: uso tras liberar.
- **El arreglo:** `TableConstraintSpaceData::ActiveLayoutScope` retiene los datos mientras dura el *layout* de la fila
  o la sección, y `ReplaceTableRowData()` hace `CHECK` si se intenta sustituirlos en pleno uso (cierre determinista en
  vez de memoria colgante). La firma no cambia; la otra llamada (`layout_box_hot.cc`) sigue igual. Brave no toca
  estos ficheros.
- **Adaptación («[FlyWeb 156]» en el mensaje):** el bloque de `TestExpectations` no aplica (el final del fichero es
  otro); se añade la misma línea al final del de la 156. El código aplica tal cual.
- **Gemelo M159:** 8154 `5007ea092d`, idéntico en los 7 ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='ConstraintSpaceBuilderTest.*'`.

## `chromium/0033`: [M156] Carga, `BytesConsumer` aplaza los avisos de cambio de estado durante una lectura en dos fases (crbug 574804521)

**`ce60adb6ce`** de la **8078** (main `20e69aa449`; Change-Id `Iac655bc60d…`). Merge M156, aplica limpio.

- **El fallo:** `BufferingBytesConsumer`, `ResponseBodyLoader::DelegatingBytesConsumer` y
  `RawResource::PreloadBytesConsumerClient` podían recibir un `OnStateChange()` reentrante en plena lectura en dos fases
  (`BeginRead`/`EndRead`) y usar un búfer ya liberado.
- **El arreglo:** se lleva la cuenta de la lectura activa y los avisos se aplazan hasta `EndRead()`; tras
  `kDeferBytesConsumerStateChangeInTwoPhaseRead` (encendida por defecto). Brave no toca estos ficheros.
- **Gemelo M159:** 8154 `b8d049e367`; igual salvo `response_body_loader.cc` y su prueba, que en la 156 tienen otro
  código alrededor. Vale el merge M156.
- **Aplica a Mac y Linux.** **Para LOCAL:**
  `blink_platform_unittests --gtest_filter='BufferingBytesConsumerTest.*:RawResourceTest.*:ResponseBodyLoaderTest.*'`.

## `chromium/0034`: [M156] Saltos de línea, se limpian las líneas en caché con *floats* iniciales sin consumir (crbug 591026415)

**`729292e7f5`** de la **8078** (main `79d47f1fa9`; Change-Id `Idcf19bed46…`). Merge M156, aplica limpio. Sustituye a la
espera de la M159 8154 `9ebddc0604`.

- **El fallo:** con `text-wrap: pretty`, si la primera línea retrocedía antes de consumir todos los *floats* iniciales,
  una línea en caché podía quedarse con un *break token* de un `LayoutObject` destruido.
- **El arreglo:** en ese caso se para el ajuste por puntuación y se limpian las líneas en caché; tras la *feature*
  `ScoreLineBreakerUnconsumedLeadingFloats` (`stable`). Brave parchea `runtime_enabled_features.json5`, pero en otras
  líneas: su parche sigue aplicando encima (comprobado).
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='ScoreLineBreakerTest.*'`.

## `chromium/0035`: [M156] Blink, el analizador ya no usa `ParserSetAttributes` tras el constructor de un elemento personalizado (crbug 590071829)

**`96a6acb4`** de la **8078** (main `e38d0b7aec`; Change-Id `I35d98355e8…`). Merge M156, aplica limpio. Gemelo M159
8154 `49473e69`, idéntico.

- **El fallo:** al crear `<html>` o `<script>` con `is=` (elemento personalizado integrado), el analizador ejecutaba el
  constructor síncrono y luego llamaba a `ParserSetAttributes()`, que da por hecho un elemento recién creado y vacío. Si
  el constructor ya había puesto atributos, hijos o lo había conectado, se sobrescribía `element_data_` sin avisar de
  los cambios ni de la asignación de *slots*.
- **El arreglo:** `HTMLConstructionSite::CreateSynchronousCustomElement()`; si corrió un constructor síncrono, los
  atributos se ponen uno a uno con `setAttribute()`. También comprueba que `attachment_root_` no se quede nulo si el
  constructor desconecta el analizador. Prueba WPT nueva.
- **Aplica a Mac y Linux.** **Para LOCAL:** WPT
  `external/wpt/custom-elements/parser/parser-sets-attributes-after-built-in-html-script-constructor.html`.

## `chromium/0036`: [M156] WebData, los *callbacks* de `WebDataRequest` se destruyen en la secuencia de origen (crbug 590253997)

**`597687da`** de la **8078** (main `8cf0084f6c`; Change-Id `I444c2d8c87…`). Merge M156, aplica limpio. Gemelo M159
8154 `c1c692ce`, idéntico.

- **El fallo:** si una `WebDataRequest` se cancelaba antes de ejecutarse, su *callback* se destruía en la secuencia de la
  base de datos y no en la que la creó (a diferencia de `PostTaskAndReply`). Ya había causado otros fallos
  (547818980, 575395237): objetos ligados al hilo de la interfaz destruidos en otro hilo.
- **El arreglo:** el destructor de la petición envía el *callback* con `DeleteSoon()` a su secuencia de origen. No cambia
  ninguna firma. Prueba nueva `WebDatabaseServiceCrossSequenceTest`.
- **Aplica a Mac y Linux** (autocompletado, contraseñas y demás datos web). **Para LOCAL:**
  `components_unittests --gtest_filter='WebDatabaseService*'`.

## `chromium/0037`: [M156] RouteMatching, se invalida la `:navigation-source` anterior al sustituir el estado (crbug 590209766)

**`2056ed6a`** de la **8078** (main `61d353f209`; Change-Id `Ib99b9bffa0…`). Merge M156, aplica limpio. Gemelo M159
8154 `0a4f40a9`, idéntico.

- **El fallo:** si empezaba una navegación anidada con un `NavigationState` aún puesto en el documento (por ejemplo,
  durante el reinicio del foco), `NavigationState::Create` lo sustituía e invalidaba solo el elemento de origen nuevo; el
  anterior se quedaba con el estilo de `:navigation-source` sin recalcular.
- **El arreglo:** guarda el elemento de origen saliente antes de sustituir el estado y lo invalida si es distinto.
- **Alcance:** `RouteMatching` está en `experimental` en la 156, pero este código va tras
  `NavigationSourcePseudoClass`, que está en `stable` (`navigation_api.cc`): se alcanza sin bandera. **Aplica a Mac y
  Linux.** **Para LOCAL:** WPT `external/wpt/css/css-navigation/tentative/navigation-source-nested-navigation.html`.

## `skia/0001`: [M156] Skia (Ganesh), identificadores de generación de 64 bits en `ClipStack` (b/591012098)

**`847f5ef6`** de Skia `chrome/m156` (03-12; *cherry-pick* de `885334dc95`; bugs 592896696 y b/591012098). Viene ya
para la 156; gemelo M159 `368b9a80` idéntico. **Gravedad no publicada.**
- **El fallo:** el contador global de generaciones de `ClipStack` era de 32 bits y podía dar la vuelta con un recorte
  aún activo. Entonces dos máscaras por software podían recibir la misma `UniqueKey`: el *proxy* antiguo borraba al
  destruirse la entrada del nuevo (texturas envueltas dos veces y punteros colgantes en `OpsTask::fSampledProxies`), y
  también podía confundirse el recorte por *stencil*.
- **El arreglo:** los identificadores de generación de `ClipStack` y de todo el camino del *stencil* (`StencilMaskHelper`,
  `StencilClip`, `GrAppliedHardClip`, `SurfaceDrawContext`, `OpsTask`) pasan de `uint32_t` a `uint64_t`, y la clave
  de la máscara lleva las dos mitades. Todo es interno de Ganesh: Chromium no usa esas clases.
- **Aplica a Mac y Linux** (Ganesh es el *backend* de FlyWeb). **Cómo entra:** sobre el árbol de siguiente-3
  (`c92005e8ce`), aplica limpio con `git am` y da `046f107200`. Diff del espejo `github.com/google/skia`.
- **Para LOCAL:** `dm --src tests --config gl --match ClipStack` y una pasada de `dm --src gm --config gl`.

## `chromium/0038`: [M156] Notificaciones, vida de la respuesta en línea y rechazo de acciones en las no persistentes (crbug 574610030)

**`e3beeb9960`** de la **8078** (03-12; main `bb64f50bd3`; Change-Id `Ie1f2556de9…`). Merge M156; gemelo M159 8154
`37112a86c9` idéntico (estaba en espera desde el 01-12). Gravedad sin publicar.

- **El fallo:** las notificaciones no persistentes (sin *service worker*) podían llegar al navegador con acciones,
  incluida la respuesta en línea, que solo tienen sentido en las persistentes; y el contenedor de la respuesta en línea
  de `message_center` (`NotificationInputContainer`) podía usarse tras destruirse.
- **El arreglo:** `BlinkNotificationServiceImpl` rechaza como mensaje malo una notificación no persistente con acciones,
  y `NotificationInputContainer` protege la vida de su `Textfield` y su delegado. Pruebas nuevas en
  `blink_notification_service_impl_unittest.cc` y `notification_view_base_unittest.cc`.
- **Adaptación [FlyWeb 156]:** solo en la prueba: el bloque que añade `kBadMessageNonPersistentNotificationWithActions`
  entra con *fuzz* 2 (el contexto de la 156 es distinto); comprobado a mano que cae tras
  `kBadMessageInvalidNotificationTriggerTimestamp`. Todas las utilidades de la prueba existen en la 156. El código no
  cambia.
- **Aplica a Mac y Linux** (`message_center` se compila en las dos). **Para LOCAL:** `content_unittests
  --gtest_filter='BlinkNotificationServiceImplTest.*'` y `message_center_unittests --gtest_filter='NotificationViewBaseTest.*'`.

## `skia/0002`: [M156] Skia (Ganesh), no se mapean búferes con el dispositivo perdido (crbug 580866659)

**`e8a57c8a`** de Skia `chrome/m156` (03-12; *cherry-pick* de `5a1e22c488`; bugs 592896376 y 580866659), traído por el
roll de la 8078 `f99146e058`. Gravedad sin publicar.
- **El fallo:** `GrGpuBuffer::map()` seguía mapeando (y leyendo) un búfer cuando el dispositivo de la GPU se había
  perdido.
- **El arreglo:** una línea: `map()` devuelve `nullptr` también si `getGpu()->isDeviceLost()`. `isDeviceLost()` existe
  en la 156 y por defecto da `false`; en la práctica solo lo implementa Vulkan, así que en Mac (Metal/GL) es inocuo.
- **Cómo entra:** encima de `skia/0001`, limpio con `git am`; da `8c40027f12`.

## `chromium/0039`: [M156] WebAuthn, `FidoHidDevice` publica de forma asíncrona las respuestas de cancelación (crbug 590513444)

**`e3ff88567f`** de la **8078** (03-12; main `f42b57e58c`; Change-Id `I06c34a17ca…`). Merge M156, aplica limpio; gemelo
M159 8154 `fca6689a67` idéntico. Gravedad sin publicar.

- **El fallo:** al cancelar una transacción en cola de una llave de seguridad USB (HID), `FidoHidDevice::Cancel()`
  llamaba a la respuesta de forma síncrona; esa respuesta podía destruir la tarea y la `Ctap2DeviceOperation` que
  seguían en la pila, y `Ctap2DeviceOperation::Cancel()` / `MakeCredentialTask::Cancel()` tocaban memoria liberada.
- **El arreglo:** las cancelaciones en cola se publican en el bucle de tareas; `Ctap2DeviceOperation` suelta su
  *token* antes de cancelar (`std::exchange`) y el contrato de `FidoDevice::Cancel()` prohíbe responder en el acto. No
  cambia ninguna firma. Brave parchea otros ficheros de `device/fido` (Touch ID en Mac), no estos.
- **Aplica a Mac y Linux** (WebAuthn con llaves USB). **Para LOCAL:** `device_unittests
  --gtest_filter='FidoHidDeviceTest.*'`.

## `chromium/0040`: [M156] Aplicaciones web, el cierre de los diálogos modales por cambio de visibilidad se aplaza (crbug 590077500)

**`e9cd3941dc`** de la **8078** (03-12; main `e1e4f1f13f`; Change-Id `I8aade1a47f…`; bugs 592450969 y 590077500).
Merge M156, aplica limpio con `git am`. Sustituye a la espera del M159 8154 `a663dc33f2` (estaba en «Pendientes»).
Gravedad sin publicar.

- **El fallo:** los diálogos modales de aplicaciones web (instalación, acceso directo, lanzamiento…) se cierran solos
  cuando su pestaña se oculta o queda tapada, y lo hacían de forma síncrona. Al mostrar el diálogo se recalcula la
  oclusión de la ventana: si la pestaña quedaba tapada, el diálogo se cerraba a mitad de `Show()` y liberaba el gestor
  de diálogos y el *delegate* que seguían en la pila (uso tras liberar).
- **El arreglo:** el cierre por visibilidad se publica en el bucle de tareas (`CloseDialogAsIgnoredSoon()` con
  `GetWeakPtr()`), y el diálogo del flujo de instalación no se abre si la pestaña ya tiene otro diálogo modal activo
  (`WebContentsModalDialogManager::IsDialogActive()`). Brave no parchea ninguno de los 16 ficheros.
- **Gemelo M159 `a663dc33f2`:** igual en 14 de los 16 ficheros. Difiere en dos detalles propios de cada rama: en la 156
  `CloseDialogAsIgnored()` deja de informar «ignorado» (ya lo hace `OnDestroyed()`, que ahora marca
  `received_user_response_`) y la prueba del flujo de instalación añade un `#include` que la 159 ya tenía.
- **Aplica a Mac y Linux.** **Para LOCAL:** `browser_tests --gtest_filter='WebAppInstallFlowBrowserTest.OccludedDuringShowClosesDialogSafely:WebAppInstallFlowBrowserTest.DoesNotQueueBehindActiveModalDialog'`
  y `browser_tests --gtest_filter='*NotSupportedDialogAfterTabSwitching*'` (`web_install_browsertest.cc`, ahora espera
  al cierre diferido).

## `skia/0003`: [M156] Skia (Ganesh), las coordenadas se recortan en los subconjuntos *nearest* con borde (b/580510188)

**`8aa94375`** de Skia `chrome/m156` (03-12; *cherry-pick* de `a41398cce7`; bugs 592451620 y b/580510188), traído por
el roll de la 8078 `b3c7b11a9e`. Gemelo M159 `ec865a10`: el código de `GrTextureEffect.cpp` es idéntico. Gravedad sin
publicar.
- **El fallo:** con filtrado *nearest* y modo de borde (`kClampToBorder_Nearest`), `GrTextureEffect` no recortaba las
  coordenadas al rectángulo del subconjunto antes de muestrear; solo comprobaba después con `floor(coord + 0.001) + 0.5`.
  Por el redondeo a coma fija del muestreador, algunas coordenadas leían téxeles vecinos fuera del subconjunto y pasaban
  la comprobación: lectura de píxeles que no se debían ver (p. ej. de otra imagen del mismo atlas).
- **El arreglo:** se activa el recorte al rectángulo con margen de medio téxel también en ese caso, y se mantiene la
  comprobación de borde. Más pruebas de Ganesh (`GrTextureEffectTest.cpp`, `FilterResultTest.cpp`) y casos comunes en
  `tests/NearestDecalSubsetTestCases.h`.
- **Adaptación «[FlyWeb 156]»:** se deja fuera el bloque de `tests/graphite/ImageShaderTest.cpp` (prueba de Graphite):
  su contexto depende del *reland* de Graphite `20fe3a4b`, que FlyWeb no lleva, y FlyWeb no compila Graphite. El
  arreglo y las pruebas de Ganesh van tal cual. Nota en el mensaje del commit.
- **Cómo entra:** encima de `skia/0002`; da `a98849cbe8`. Aplica a Mac y Linux (Ganesh, GL y Metal).
- **Para LOCAL:** `dm --src tests --match GrTextureEffect FilterResult` si se compilan las pruebas de Skia (opcional).

## `skia/0004`: [M156] Skia, las pruebas de `skia/0003` quedan dentro de la precisión fp16 (b/580510188) — solo pruebas

**`fab8f48d`** de Skia `chrome/m156` (03-12; *cherry-pick* de `2f1436ba8e`; bugs 592451620 y b/580510188), traído por
el roll de la 8078 `5461d7c1a5`. Gemelo M159 `d4a5f1a7`, idéntico. No cambia código: rehace los casos de
`tests/NearestDecalSubsetTestCases.h` y `tests/FilterResultTest.cpp` que añadió `skia/0003` para que no fallen en GPU
con *shaders* de solo fp16 (fuente de 3×3 con el téxel central como subconjunto). Se lleva para que esas pruebas no
den falsos fallos.
- **Cómo entra:** encima de `skia/0003`, limpio con `git am`; da `a8dac03f47`.

## `chromium/0041`: [M156] Aplicaciones web, el *throttle* de apps con pestañas publica el foco y la apertura (crbug 590077504)

**`693ce404b1`** de la **8078** (03-12; Change-Id `I42cdcf00b8…`; bugs 592897691 y 590077504). Merge M156, aplica limpio
con `git am`. Sustituye a la espera del M159 8154 `de7c473d4a` (estaba en «Pendientes»). Gravedad sin publicar.

- **El fallo:** `TabbedWebAppNavigationThrottle` activaba la pestaña de inicio o abría una pestaña nueva dentro de
  `WillStartRequest()`, en plena navegación; eso podía cerrar o destruir objetos que la navegación seguía usando (uso
  tras liberar).
- **El arreglo:** el foco y la apertura se publican en el bucle de tareas con `WeakPtr`, y la tarea no hace nada si la
  ventana ya se está cerrando o no quedan pestañas.
- **Gemelo M159 `de7c473d4a`:** igual en la cabecera y en las pruebas. En el `.cc`, la 156 no tiene el ayudante
  `IsBrowserClosing()` y el merge lo sustituye por la comprobación equivalente (`IsDeleteScheduled()` y
  `UnloadController::is_attempting_to_close_browser()`, que existen en la 156); tampoco lleva el cambio de `BUILD.gn` de
  la 159. Brave no parchea esos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** `browser_tests --gtest_filter='*WebAppTabStripBrowserTest.*NotSynchronousOnLoadIfNecessary*:*WebAppTabStripBrowserTest.*TaskAfterAllTabsClosed*:*WebAppTabStripBrowserTest.*TaskWhenWindowIsClosing*'`.

## `chromium/0042`: [M156] *Layout*, `LayoutText::SecureText` no recalcula la asignación de *slots* (crbug 589800521)

**`2db516add8`** de la **8078** (03-12; main `f793231228`; Change-Id `Ieff624535c…`; bugs 592896842 y 589800521). Merge
M156, aplica limpio. Gravedad sin publicar. Gemelo M159: 8154 `60d155d54a` (04-12; mismo commit de main), **idéntico**
en los 5 ficheros (líneas `+`/`-` comparadas fichero a fichero).

- **El fallo:** con `-webkit-text-security` (texto de contraseña), `LayoutText::SecureText()` recorría el árbol plano y
  forzaba un recálculo síncrono de la asignación de *slots* durante el desmontaje o al cambiar el texto, con el árbol a
  medio modificar.
- **El arreglo:** se sube por `ParentOrShadowHostNode()` en vez del árbol plano y no se marca nada mientras
  `DocumentLifecycle::InDetach()`; `SlotAssignmentRecalcForbiddenScope` pasa a `StyleEngine::DOMRemovalScope`, de modo que
  `ContainerNode::ParserRemoveChild()` y el resto de quitas lo prohíben. Todas las API existen en la 156; Brave no
  parchea esos ficheros. Añade cuatro pruebas y un *crashtest*.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='LayoutTextTest.*SecureText*:LayoutTextTest.*ShadowHostWithSecureText*:LayoutTextTest.SetDataOnSecureTextWithPendingSlotUnassign'`
  y el *crashtest* `wpt_internal/css/webkit-text-security/detach-dirty-slot-capitalize-crash.html`.

## `chromium/0043`: [M156] Blink, `CancelAnimation()` no registra animación al desligar un `ScrollableArea` (crbug 589800514)

**`b2dc08033e`** de la **8078** (03-12; main `daa727119b`; Change-Id `I6cc1d1a284…`; bugs 592452385 y 589800514). Merge
M156, idéntico al commit de main y al gemelo M159 8154 `1168500db3` (estaba en «Pendientes»). Gravedad sin publicar.

- **El fallo:** al desligar un `ScrollableArea`, `CancelAnimation()` lo registraba para un fotograma de animación y
  escribía en un `Member` desde un prefinalizador de Oilpan.
- **El arreglo:** una función (`scroll_animator_compositor_coordinator.cc`): `element_detached_` se marca antes de
  cancelar y no se registra si ya está desligado. Aplica a Mac y Linux (`ProgrammaticScrollPromise` es *stable* en la
  156). Sin pruebas nuevas.

## `chromium/0044`: [M156] *Canvas*, `CanvasResourceDispatcher` puede destruirse dentro de `BeginFrame()` (crbug 523691608)

**`6480372d9b`** de la **8078** (03-12; main `2968e2367f`; Change-Id `I500102acdf…`; bugs 592451965 y 523691608).
Merge M156. Gravedad sin publicar.

- **El fallo:** `CanvasResourceDispatcher::OnBeginFrame()` y `OnFakeFrameTimer()` llaman a `Client()->BeginFrame()` y
  luego siguen usando sus miembros; pero `BeginFrame()` puede destruir el *dispatcher* (p. ej. un `OffscreenCanvas` que
  pierde el contexto al enviar un fotograma): uso tras liberar.
- **El arreglo:** las dos funciones se protegen con un `WeakPtr` y vuelven en cuanto el *dispatcher* ha desaparecido.
  Brave no parchea esos ficheros.
- **Adaptación «[FlyWeb 156]», solo en la prueba:** el bloque de *includes* de `offscreen_canvas_test.cc` entra con
  *fuzz* porque la 156 ya incluye `base/test/bind.h`; se deja una sola vez. El resto (arreglo, `canvas_resource_dispatcher_test.cc`
  y las demás partes de la prueba) entra tal cual. Las API que usa la prueba (`IsValidImageSize()`, `IsPendingFrame()`,
  la firma de `OnBeginFrame()`) existen en la 156. Nota en el mensaje del commit.
- **Aplica a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='OffscreenCanvasTest.OnBeginFrameWithInvalidSizeDiscardsDispatcher:CanvasResourceDispatcherTest.OnBeginFrameDestroyingDispatcher:CanvasResourceDispatcherTest.OnFakeFrameTimerDestroyingDispatcher'`.
- **Gemelo M159 8154 `4d8d56f33a`** (04-12): el mismo arreglo (`WeakPtr` tras `BeginFrame()` en las dos funciones). Solo
  cambia el contexto: la 159 guarda además `last_begin_frame_time_`, que la 156 no tiene, y su prueba usa un ayudante
  propio. No hace falta tocar 0044.

## `chromium/0045`: [M156] NTP, `ContextualSearchboxHandler` y `ComposeboxHandler` sobreviven a `OpenUrl()` (crbugs 580286718 y otros 3)

**`6e4c3363e1`** de la **8078** (04-12; main `537741cfae`; Change-Id `I1a2237563c…`; crbugs 580286718, 589815793,
583149235, 583149616). Merge M156, aplica limpio. Gemelo M159 8154 `3248d57327`: mismo código (solo cambia el nombre de
tipo `ui::mojom::WindowOpenDisposition` y el formato de un comentario).

- **El fallo:** `OpenUrl()` puede navegar en el acto y destruir el *handler* de la WebUI (p. ej. por un cambio temprano de
  `RenderFrameHost`), y el código seguía usando sus miembros: uso tras liberar.
- **El arreglo:** se comprueba un `WeakPtr` tras `CreateSearchUrl()`/`OpenUrl()` en los dos *handlers*; prueba nueva
  `SubmitQuery_SynchronousDestructionSafe`. Brave parchea la clase base `searchbox_handler.cc`, no estos ficheros.
- **Alcance en FlyWeb:** dudoso (es la caja de búsqueda con contexto de la NTP de Google; FlyWeb usa la NTP de Brave),
  pero el merge es oficial, limpio e inocuo. **Para LOCAL:** `unit_tests --gtest_filter='ComposeboxHandlerTest.*'`.

## `chromium/0046`: [M156] Safe Browsing, `PasswordProtectionRequest` guarda `mime_type_` por valor (crbugs 583104622, 590059309)

**`b8d30b84e8`** de la **8078** (04-12; main `92aed0cd9f`; Change-Id `Iba8e0e4fba…`). Merge M156, idéntico al M159 8154
`6e663b1d90` (estaba en «Pendientes»). `mime_type_` era una referencia a la cadena de la página, que podía destruirse al
navegar durante una comprobación asíncrona. Afecta si la protección de contraseñas de Safe Browsing está activa (pregunta
abierta a COORDINACIÓN); inocuo si no. **Para LOCAL:** `components_unittests --gtest_filter='*PasswordProtectionServiceTest*'`.

## `chromium/0047`: [M156] WebCodecs, `media_encoder_` se borra con `DeleteSoon` (crbug 590253993)

**`bde105883e`** de la **8078** (04-12; main `67c793e5ce`; Change-Id `I7da7f005fb…`). Merge M156, idéntico al M159 8154
`92ea28b114` (estaba en «Pendientes»). `~EncoderBase` (que puede correr durante el barrido del recolector) y
`VideoEncoder::ContinueConfigureWithGpuFactories` destruían el codificador desde sus propias *callbacks*: uso tras
liberar. Mac y Linux. **Para LOCAL:** `blink_unittests --gtest_filter='VideoEncoderTest.*'`.

## `chromium/0048`: [M156] Logotipos del buscador, `LogoCache` no sigue enlaces simbólicos ni duros (crbug 582744956)

**`9faa56c7c3`** de la **8078** (04-12; main `36b80cfcea`; Change-Id `I0fc83907d5…`). Merge M156, idéntico al M159 8154
`34e3dcd498` (estaba en «Pendientes»). La caché de logotipos leía, escribía y borraba con funciones que siguen enlaces;
ahora abre el directorio con `O_NOFOLLOW`/`O_DIRECTORY` y trabaja con `openat()`/`unlinkat()` (ficheros nuevos
`logo_cache_dir*`). Ataque local; es dudoso que FlyWeb use esa caché (la NTP de Brave no muestra *doodles*), pero es
inocuo. **Para LOCAL:** `components_unittests --gtest_filter='LogoCacheTest.*:LogoCacheDirTest.*'`.

## `chromium/0049`: [M156] Optimization Guide, HTTPS obligatorio para descargar modelos (crbug 582925773)

**`65b8e8fab2`** de la **8078** (04-12; main `c5717603e7`; Change-Id `Ib25cd41b84…`). Merge M156 (sustituye a la espera
del M159 8154 `3601aecd28`). `PredictionManager::StartModelDownload()` solo comprobaba que la URL fuera válida
(aceptaba `http://` y `file://`); ahora `IsValidModelDownloadURL()` exige HTTPS. Importa solo si FlyWeb descarga modelos
de Optimization Guide (pregunta abierta a COORDINACIÓN); inocuo si no. **Para LOCAL:** `components_unittests
--gtest_filter='ModelUtilTest.*:PredictionManagerTest.*'`.

## `chromium/0050`: [M156] Pruebas, `ShowCreatedPopupWidgetInterceptor` sobrevive al cierre del *popup* (crbug 575312381) — solo pruebas

**`af0f41351e`** de la **8078** (04-12; Change-Id `I41fcaeffac…`). Merge M156 del M159 8154 `c510667766`: preparación de
pruebas (`site_per_process_browsertest.cc`) para 0051 y para el arreglo de *popups* huérfanos que vendrá después. Sin
cambios de código.

## `chromium/0051`: [M156] Contenido, se cierran los *popups* cuyo marco creador no tiene el foco (crbug 573982579)

**`7c0658eb99`** de la **8078** (04-12; main `03d7cb3447`; Change-Id `I1b96d169e6…`; bugs 592451785 y 573982579). Merge
M156, idéntico al M159 8154 `8bfeec1526` (estaba en «Pendientes»). Gravedad sin publicar.

- **El fallo:** un *popup* (p. ej. el de un `<select>`) creado por un marco sin foco podía recibir las pulsaciones de
  teclado destinadas a otro marco, quizá de otro sitio (en Aura, el `RenderWidgetHostViewAura` raíz reenvía las teclas
  al *popup*).
- **El arreglo:** `WebContentsImpl::ShowCreatedWidget()` no muestra un *popup* si su creador no es el marco con foco, y
  `SetFocusedFrame()` cierra los *popups* de otros marcos; *feature* `kPopupWidgetRequiresFocusedCreator` (activa por
  defecto). Afecta sobre todo a Linux (Aura); la parte de `WebContentsImpl` es común a Mac.
- **Brave:** el parche `content-browser-web_contents-web_contents_impl.cc.patch` (toca `CreateNewWindow`) **sigue
  aplicando** encima; su `chromium_src/content/common/features.cc` no toca la *feature* nueva.
- **Para LOCAL:** `content_browsertests --gtest_filter='RenderWidgetHostSitePerProcessTest.*:*Popup*'`.

## `chromium/0052`: [M156] Ruby, las anotaciones se asignan por ascendencia de cajas (crbug 591950863)

**`4668688a9c`** de la **8078** (04-12; Change-Id `I996af89853…`; bugs 592895704 y 591950863). Merge M156, aplica limpio;
gemelo M159 8154 `2928081d78` idéntico. Gravedad sin publicar.

- **El fallo:** cuando un ruby se parte en varias líneas, una caja en línea de la base podía quedarse con la anotación
  de otra columna, y las anotaciones anidadas quedaban sin dueño; si esa caja es el bloque contenedor de elementos
  posicionados, se corrompía la propagación del bloque contenedor (memoria en mal estado en el *layout*).
- **El arreglo:** en `inline_box_state.cc` se comprueba la ascendencia de `LayoutObject` antes de asignar una columna
  de ruby, se propagan las anotaciones anidadas y se aplaza el fragmento de la caja; interruptor
  `RubyAnnotationPropagationByAncestry` (*stable*, activo). **El parche de Brave a `runtime_enabled_features.json5`
  sigue aplicando encima.** Va después de 0015 (ruby y *floats*) sin conflicto.
- **Aplica a Mac y Linux.** **Para LOCAL:** la prueba de *layout* `fast/ruby/ruby-annotation-oof-containing-block.html`.

## `chromium/0053`–`0055`: [M156] Edición y DOM, nada de pseudoelementos en `OffsetMapping` ni en las mutaciones del árbol (crbugs 591079666, 591919003)

Tres merges M156 de la **8078** (04-12) que van juntos; aplican limpio y Brave no toca esos ficheros (salvo
`runtime_enabled_features.json5`, cuyo parche sigue aplicando encima).

- **`0053`** = **`1885cac2ce`** (main `468db9074f`; Change-Id `I460776d2cd…`): `OffsetMappingUnit::AssociatedNode()`
  devuelve `NonPseudoNode()`; antes, un `::before`/`::after` en línea podía anclar una posición de edición en un
  pseudoelemento y los comandos de edición corrompían la lista de hijos del DOM. Interruptor
  `OffsetMappingSkipPseudoElement` (activo). Idéntico al M159 8154 `5e1b241dd5` (estaba en «Pendientes»).
- **`0054`** = **`16b2b480d0`**: solo expectativas de pruebas (`FlagExpectations/force-renderer-accessibility`): el
  *crashtest* nuevo de 0053 falla con accesibilidad forzada por un `DCHECK` conocido.
- **`0055`** = **`464e316a88`** (crbug 591919003): refuerzo. `ContainerNode` comprueba con `CHECK` que el nodo de
  referencia o el que se quita está de verdad en la lista de hijos (un pseudoelemento no lo está) y la vía rápida de
  `EnsurePreInsertionValidity()` ya no deja pasar pseudoelementos. Va encima de 0042, que también toca
  `container_node.cc`, sin conflicto.
- **Aplican a Mac y Linux.** **Para LOCAL:** `blink_unittests --gtest_filter='OffsetMappingTest.AtomicInlinePseudoElement:ContainerNodeTest.*'`
  y el *crashtest* `external/wpt/editing/crashtests/insert-paragraph-after-lineboundary-with-inline-block-after-pseudo.html`.

## `chromium/0056`: [M156] Medios, se cierran el `MediaSource` y el reproductor activos antes de recargar (crbug 589323181)

Merge M156 de la **8078** **`b5eb48cefe`** (04-12; main `ee991c0e78`; bugs 592892311 y 589323181; Change-Id
`I29a0c91ccf…`). Aplica limpio. Gemelo M159 8154 **`0de0afeb05`**, idéntico.

- **El fallo:** si `HTMLMediaElement::LoadResource()` o `ExecuteDeferredLoad()` se ejecutaban con un
  `MediaSourceAttachment` o un `WebMediaPlayer` aún activos (reentrada síncrona desde `SetNetworkState()` o reanudación
  de la carga diferida tras quitar `src`), se sobrescribía `media_source_attachment_` sin `Close()`; con un
  `MediaSourceHandle` de un solo uso, el `CrossThreadMediaSourceAttachment` anterior quedaba abierto tras
  `~ChunkDemuxer`: **uso tras liberar** en el hilo del *worker*.
- **El arreglo:** `ResetActiveLoadIfNeeded()` desmonta el estado activo antes de diferir, de `LoadResource()` y de
  `ExecuteDeferredLoad()`, y los `DCHECK` pasan a `CHECK`; `CloseMediaSource()` mueve los miembros a locales antes de
  cerrar; `HTMLVideoElement` ya no pasa a carga diferida con un reproductor o `MediaSource` activos; el temporizador de
  carga se cancela y no selecciona el recurso dos veces.
- Brave sustituye `html_media_element.cc` por `chromium_src` solo para la macro `RequestAutoplayUnmute`, que el merge no
  toca. **Aplica a Mac y Linux.**
- **Para LOCAL:** `blink_unittests --gtest_filter='*HTMLVideoElementTest.PosterLazyLoadDoesNotDefer*:*HTML*Element*:*LazyLoadMedia*'`.

## `chromium/0057`–`0058`: [M156] Estilo y prerenderizado: recálculo reanudado de contenedores y `NavigationRequest` destruida (crbugs 589815788, 591378379)

Dos merges M156 de la **8078** (04-12). Aplican limpio; sus gemelos M159 de la 8154 son idénticos.

- **`0057`** = **`62ad18a8`** (main `9725dc2718`; bugs 592898007 y 589815788; Change-Id `I134175c0f2…`): al reanudar en
  `Element::RecalcStyle()` el recálculo de estilo saltado de un contenedor (*container queries*), se marca
  `SetChildNeedsStyleRecalc()` para recorrer los hijos aunque el `child_change` guardado no lo pida; antes podía quedar
  un subárbol sin recalcular si se impedía el salto en un contenedor y se permitía en otro más abajo (*crash* en el
  diseño). Más el *crashtest* WPT `container-queries/crashtests/chrome-bug-589815788-crash.html`. Brave no toca
  `element.cc`. Gemelo M159 8154 `2de38342`, idéntico.
- **`0058`** = **`d0637c01`** (main `a4e391b7c4`; bugs 593322283 y 591378379; Change-Id `Ic1a74c0dff…`):
  `NavigationRequest::OnPrerenderingActivationChecksComplete()` comprueba un `WeakPtr` tras `ReserveHostToActivate()` y
  sale si la `NavigationRequest` ya no existe (**uso tras liberar** en el proceso del navegador si la reserva la
  destruye). Es un *Pure-Cherry-Pick*: gitiles dio 000 con el diff del merge y se montó con el de main (mismo contenido;
  en la 156 entra con desplazamiento de −122 líneas). `ReservedPrerenderHostInfo` y `weak_factory_` existen en la 156.
  Brave sustituye `navigation_request.cc` por `chromium_src` (solo `#include`, sin macros) y lo parchea en otras
  funciones (`patches/content-browser-renderer_host-navigation_request.cc.patch` sigue aplicando encima). Gemelo M159
  8154 `20eee673`, *Pure-Cherry-Pick* del mismo commit.
- **Aplican a Mac y Linux.** **Para LOCAL:** ninguno de los dos trae pruebas unitarias; el *crashtest* de arriba y, como
  comprobación general (filtros sugeridos, no del merge), `blink_unittests --gtest_filter='*ContainerQuery*'` y
  `content_browsertests --gtest_filter='*Prerender*'`.

## `chromium/0059`: [M156] Estilo, un contenedor de tamaño saltado se promueve para rehacer el árbol de *layout* (crbug 591937780)

Merge M156 de la **8078** **`7ad889ba`** (04-12; main `d35727576d`; bugs 592897097 y 591937780; Change-Id
`Ib4dc1a9c86…`). Aplica limpio encima de `0057` (mismo orden que en la 8078). Gemelo M159 8154 **`91b3d54b`**, idéntico
(estaba en «Pendientes»).

- **El fallo:** un contenedor de tamaño saltado en el recálculo de estilo podía necesitar después rehacer su árbol de
  *layout* (si el *layout* de un contenedor antepasado provocaba un recálculo intercalado que reconstruía un antepasado
  suyo); `AttachLayoutTree` se paraba en el contenedor interior a la espera de su *layout*, pero no se reanudaba la
  reconexión desde el `child_change_` original: árbol de *layout* incoherente. También faltaba actualizar los
  pseudoelementos cuando `MarkReattach()` es cierto.
- **El arreglo:** al parar `AttachLayoutTree()` en un contenedor saltado, `Element` llama a
  `ContainerQueryData::NotifyReattachLayoutTreeWasBlocked()` (nueva), que pasa el `child_change_` guardado a
  `ForceReattachLayoutTree()`; y `StyleRecalcChange` también recorre los pseudoelementos cuando
  `MarkReattachLayoutTree()` es cierto. Más la prueba WPT
  `container-queries/nested-size-container-box-tree-changes.html`. Brave no toca estos ficheros.
- **Aplica a Mac y Linux.** **Para LOCAL:** no trae pruebas unitarias; la WPT de arriba y, como comprobación general
  (filtro sugerido, no del merge), `blink_unittests --gtest_filter='*ContainerQuery*'`.

## `chromium/0060`–`0061`: [M156] Red y medios: validadores de la caché HTTP y `WebMediaPlayerMS` destruido al copiar un fotograma (crbugs 590196190, 580847195)

Dos merges M156 de la **8078** (04-12). Aplican limpio.

- **`0060`** = **`121d8bea`** (main `1c8fdeca02`; bugs 593322003 y 590196190; Change-Id `I58a237bd92…`; *Pure-Cherry-Pick*):
  en `net/http/http_cache_util.cc`, `ValidationHeaders::Match()` daba por buena una respuesta **sin** el validador
  (`ETag`/`Last-Modified`) que pedía la petición condicional (`if (validator && …)` → `if (!validator || …)`), así que
  la caché podía tratar como coincidente una entrada que no lo era. Además exporta `ValidationHeaders` y añade la prueba
  `ValidationHeadersTest.Match` (`net/http/http_cache_util_unittest.cc`, en `net/BUILD.gn`). Brave parchea
  `net/BUILD.gn` (`patches/net-BUILD.gn.patch`): sigue aplicando encima. Gemelo M159 8154 `0aaaed30`, del mismo commit
  de main. Todas las plataformas.
- **`0061`** = **`8444227c`** (main `98bfc32342`; bugs 585801120 y 580847195; Change-Id `I5494ce22ec…`):
  `WebMediaPlayerMSCompositor::CopyFrame()` recibe un `base::WeakPtr<WebMediaPlayerMS>` en vez del renderizador y
  comprueba que el reproductor sigue vivo tras obtener el *context provider* (que puede vaciar tareas del hilo principal
  y destruirlo): **uso tras liberar** con `getUserMedia`/WebRTC en `<video>`. Con su prueba. Brave no toca estos
  ficheros. Mac y Linux. Efecto colateral: el pendiente M159 `8c0b3a1b0a` (591378381) ya aplica limpio encima.
- **Para LOCAL:** `net_unittests --gtest_filter='ValidationHeadersTest.*'` y
  `blink_unittests --gtest_filter='*WebMediaPlayerMSTest.ReplaceCurrentFrameWithACopyHandlesPlayerShutdownDuringCopy*'`.

## `chromium/0062`–`0063`: [M156] Memoria compartida descartable de ancho fijo y XSLT sin `CheckLoaded()` prematuro (crbugs 587592978, 590263462)

Dos merges M156 de la **8078** del 04-12. Aplican limpio. Verificados con `git am` (árbol `8a3572e903`). Gravedad sin
publicar. Brave no parchea esos ficheros.

- **`0062`, 8078 `8077068b21`** (main `f9d558580e`; bugs 590972282 y 587592978; Change-Id `Ia81e191c7b…`):
  `DiscardableSharedMemory` guardaba su estado compartido (cerrojo y marca de tiempo de uso) en un `intptr_t`, cuyo
  tamaño y codificación dependían de los bits del proceso; procesos de distinto ancho que comparten un segmento (en
  Android, WebView de 32 bits con *renderer* de 64) no se ponían de acuerdo. Ahora es siempre una palabra de 64 bits con
  `std::atomic_ref`, y desaparece la codificación de 32 bits en tiempo Unix (que dejaba de funcionar en 2038). **Alcance
  en FlyWeb:** Mac y Linux solo publican x86_64, así que en la práctica no cambia el comportamiento; es un merge inocuo
  y se lleva como los demás. Compilación: usa `std::atomic_ref` (C++20), que la rama 8078 ya compila con su libc++.
  **Para LOCAL:** `base_unittests --gtest_filter='DiscardableSharedMemoryTest.*'` (la nueva es
  `SharedStateLayoutIsIndependentOfBitness`).
- **`0063`, 8078 `86599c8419`** (main `4801d1ea6c`; bugs 592897137 y 590263462; Change-Id `I29f85b954b…`): las hojas XSL
  hijas (`xsl:import`/`xsl:include`) se cargan de forma síncrona dentro de `ParseString()`, y `XSLStyleSheet::LoadChildSheet()`
  llamaba además a `CheckLoaded()`, que podía avisar al nodo dueño de la hoja antes de terminar el análisis. Se quita esa
  llamada (la hace ya `ProcessingInstruction` al acabar). Trae la WPT `xml/xslt/import-stylesheet-child-load-reentrancy.html`.
  Mac y Linux. Gemelo M159 8154 `daca3e8d18`, **idéntico**. **Para LOCAL:** esa WPT.

## `chromium/0064`–`0066`: [M156] CSS +0/−0, permiso del *sandbox* de la GPU en macOS y `OnWheelEventAck` (crbugs 590200884, 41485470, 590106538)

Tres merges M156 de la **8078** del 04-12. Aplican limpio y se han verificado con `git am` (árbol `ec3d6ddbef`).
Gravedad sin publicar. Brave no parchea estos ficheros. Los tres gemelos M159 de la 8154 son **idénticos**:
`a6991483e3`, `9b9bc843b1` y `2327dc9421`.

- **`0064`, 8078 `e26ef0f44f`** (main `c82cf954b7`; bugs 593322996 y 590200884; Change-Id `I9b77a7ce28…`). Sustituye la
  espera del M159 `a6991483e3`.
  - **El fallo:** `CSSNumericLiteralValue::Equals()` daba por iguales +0 y −0, aunque `CustomHash()` los distingue.
    Dentro de un `calc()` donde el signo importa (dividir por `-0px`), una colisión en la caché de propiedades casadas
    hacía que una declaración reutilizara el estilo de otra.
  - **El arreglo:** se compara también `std::signbit()`. Toca `calculation_expression_node.cc`,
    `calculation_value.cc` y `math_extras.h`.
  - **Para LOCAL:** `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.Calc*SignedZeroNotEquated'`.
- **`0065`, 8078 `aafc3ec15e`** (main `5be6f5e84c`; bugs 41485470, 562398047 y 353750118; Change-Id `I75bd27e701…`).
  - **El cambio:** en el perfil del *sandbox* de la GPU de macOS (`sandbox/policy/mac/gpu.sb`), el permiso
    `file-issue-extension` de clase `com.apple.app-sandbox.read` sobre todo el disco era incondicional. Metal lo usa para
    que `MTLCompilerService` lea ficheros fuente. Ahora solo se concede en macOS 14 y con el ejecutable bajo `/Volumes/`.
    Es un endurecimiento: en macOS 10.14, 10.15, 12 y 15 el permiso desaparece.
  - **Comprobado en la 156:** `executable-path`, `os-version` y `string-prefix?` están definidos en `common.sb`. El mismo
    `gpu.sb` ya usa `(if (and (>= os-version 1400) …))`, que funciona en 10.14.
  - **Riesgo propio de FlyWeb:** Chrome 156 no admite macOS 10.14, así que Google no lo ha probado ahí. Si Metal pidiera
    esa extensión en Mojave o Catalina, la GPU fallaría al compilar *shaders* de Metal. FlyWeb usa OpenGL en Mojave
    (`docs/gpu-red-129-132.md`), así que el riesgo parece bajo, pero hay que probarlo.
  - **Para LOCAL:** en la 5,1/6,1 (Mojave), en una Catalina (MacBook Pro 2012, con las dos GPU) y en la A1398 (Monterey),
    abrir `chrome://gpu` y una página WebGL, y comprobar que el proceso de la GPU no cae.
- **`0066`, 8078 `c6a8a7d814`** (main `d73df716f7`; bugs 592896892 y 590106538; Change-Id `Ia1762e8df8…`).
  - **El fallo:** `HandleWheelEvent()` puede abrir interfaz del navegador, como la burbuja de zoom con Ctrl+rueda, que
    cierra un *popup* y borra su `RenderWidgetHostImpl`. `OnWheelEventAck()` leía después `view_` del objeto liberado:
    uso tras liberar en el proceso del navegador.
  - **El arreglo:** se comprueba un `WeakPtr` tras `HandleWheelEvent()`, como ya hacían `OnMouseEventAck()` y
    `OnKeyboardEventAck()`. Afecta a Mac y Linux.
  - **Para LOCAL:** `content_unittests --gtest_filter='RenderWidgetHostTest.DestroyingHostDuringHandleWheelEvent'`.

## `chromium/0067`–`0069`: [M156] Web Bluetooth, *subgrid* y *grid-lanes* (crbugs 591240686, 591927073, 592157376)

Tres merges M156 de la **8078** del 04-12. Aplican limpio y están verificados con `git am` (árbol `8391afafc7`). La
gravedad no está publicada y Brave no parchea esos ficheros. Los gemelos M159 de la 8154 son **idénticos**:
`eb3e2fcf8b`, `2e4e6096f9` y `f34ff3854a`.

- **`0067`, 8078 `accc356538`** (main `633d6dde07`; bugs 592897243 y 591240686; Change-Id `I84e2740bef…`).
  - **El fallo:** `WebBluetoothServiceImpl::OnGetDevice()` vaciaba siempre `device_chooser_controller_`. Un *callback*
    retrasado de una petición `requestDevice()` anterior, ya sustituida, podía destruir el selector activo de la
    siguiente. Al cerrar ese selector se podía destruir el `RenderFrameHost` y el propio servicio, y la llamada siguiente
    a `render_frame_host().IsActive()` usaba memoria liberada en el proceso del navegador.
  - **El arreglo:** un identificador por petición (`device_chooser_request_id_`), y además se comprueba un `WeakPtr`.
  - **Para LOCAL:** `content_unittests --gtest_filter='WebBluetoothServiceImplTest.StaleOnGetDeviceDoesNotResetActiveChooser:WebBluetoothServiceImplTest.DestroyedDuringOnGetDeviceReset'`.
- **`0068`, 8078 `094976e142`** (main `1ecf6bae23`; bugs 593321895, 591927073 y 575916165; Change-Id `I5c9d3ab7c0…`).
  - **El fallo:** un elemento de *grid* medido directamente por su *subgrid* podía sustituir su fragmento guardado
    mientras el *subgrid* en caché seguía apuntando al viejo (fragmentos obsoletos en el *layout*).
  - **El arreglo:** se marca cuándo el padre de un elemento es un *subgrid* y entonces se desactivan los efectos
    secundarios del *layout*.
  - **Contrapartida, dicha por Google:** empeora el rendimiento de `nested-grid-subgrid-resize.html`, que pasa a
    `[ Skip Timeout ]` en `TestExpectations`.
  - **Para LOCAL:** la prueba `fast/css-grid-layout/subgrid-item-remeasure-stale-fragment.html`.
- **`0069`, 8078 `c261dd2611`** (main `4c4246662b`; bugs 592896815 y 592157376; Change-Id `I35a682c856…`).
  - **El fallo:** en *grid-lanes*, `CompleteFinalBaselineAlignment()` también se ejecutaba al calcular los tamaños
    mínimo y máximo, y dejaba referencias a fragmentos obsoletos.
  - **Alcance:** en la 156 `CSSGridLanesLayout` es `experimental`, así que no se alcanza por defecto. Se lleva por ser
    un merge limpio e inocuo.
  - **Para LOCAL:** la WPT `css/css-grid/grid-lanes/baseline/grid-lanes-baseline-min-max-container-query.html`.

## `chromium/0070`: [M156] Gestor MIME (visor de PDF), la política de permisos solo se sustituye en la carga del propio gestor (crbug 589112215)

**`d9641d1e3c`** de la **8078** (04-12; main `055faeb992`; bugs 592897819 y 589112215; Change-Id `I9a06099d7b…`).
Sustituye la espera del M159 `b383bd892b`, que es **idéntico**. Verificado con `git am` (árbol `8605445305`). Gravedad
sin publicar.

- **El fallo:** `ChromeContentBrowserClient::GetContainerPolicyOverrideForCommit()` solo miraba el marco. Aplicaba la
  política de permisos del gestor MIME a cualquier navegación dentro del marco del gestor, y no solo a la carga inicial
  de la extensión registrada.
- **El arreglo:**
  - La política solo se sustituye en la primera navegación a la URL y el origen de la extensión registrada.
  - `MimeHandlerStreamManager::IsExtensionFrameTreeNodeIdForUrl()` exige el esquema de extensión.
  - Cada declaración pasa a `self_if_matches` en vez de `matches_all_origins`.
  - Afecta a Mac y Linux.
- **Montaje:** a la prueba `chrome_content_browser_client_unittest.cc` le entra con *fuzz* el bloque de *includes*,
  porque el contexto siguiente es distinto en la 156. Los *includes* caen justo tras `url/origin.h`, como en el merge.
  Va como commit con autor y fechas originales y nota «[FlyWeb 156]»; no hay cambio de código. Las API de la prueba
  existen en la 156: el *fixture* `ChromeContentBrowserClientMimeHandlerFilePickerTest`,
  `GetClaimedStreamInfoForTesting()` y `SetDidExtensionFinishNavigation()`.
- **Brave:** sustituye `chrome_content_browser_client.cc` por `chromium_src`, pero sus macros
  (`HandleNewTabURLRewrite`…) no tocan esa función.
- **Para LOCAL:** `unit_tests --gtest_filter='ChromeContentBrowserClientMimeHandlerContainerPolicyTest.*'` y
  `MimeHandlerStreamManagerTest.IsExtensionHostForUrl` (gana una comprobación).

## `chromium/0071`–`0073`: [M156] Burbuja de descargas, lista de precarga de MEI y `PostMessageSupport` del gestor MIME (crbugs 574522445, 591180079, 590071828)

Tres merges de la **8078** (04-12, 23:47–00:02 UTC). Verificados con `git am` (árbol `afd50dae2d`). Los tres aplican
limpio y van como commits con autor y fechas originales. Gravedad sin publicar; afectan a Mac y Linux. Brave no parchea
ni sustituye ninguno de estos ficheros.

- **`0071`** = 8078 **`11e9b4fc43`** (main `38f17ff0ea`; Change-Id `I6cea49c00c…`). **Sustituye la espera del M159
  `7cb256bd64`**, que es **idéntico**.
  - **El fallo:** con Ctrl/Cmd+C, una fila completada de Background Fetch copiaba `file:///` (la raíz) al portapapeles.
    `AcceleratorPressed()` solo miraba que la fila estuviera completa.
  - **El arreglo:** como en `OnMouseDragged()`, solo copia en modo normal, en estado completo, con `DownloadItem` y con
    ruta absoluta. Es un fallo de lógica de poca gravedad.
  - **Para LOCAL:** `--gtest_filter='DownloadBubbleRowViewTest.CopyAccelerator*'` (cinco pruebas nuevas).
- **`0072`** = 8078 **`7a02c7cf0a`** (main `e751ebf304`; Change-Id `Iaa52eb32f0…`). **Nuevo.** Su gemelo M159 8154
  `bc01f0db95` es **idéntico** (solo cambia una línea de contexto que se borra: `DCHECK` en la 156, `CHECK` en la 159).
  - **El fallo:** `ComponentReady()` del componente «MEI Preload» mandaba `LoadFromFile()` a un hilo del *pool*. Ese
    método soltaba el comprobador de secuencia y cambiaba el vector DAFSA del *singleton* mientras el hilo de la
    interfaz lo consultaba (carrera de datos en el proceso del navegador).
  - **El arreglo:** `ParseFromFile()` estático lee y analiza el fichero en una secuencia propia `SKIP_ON_SHUTDOWN`. El
    resultado se aplica con `LoadFromData()` en la secuencia de origen, mediante `WeakPtr`. Los miembros pasan a
    `GUARDED_BY_CONTEXT`.
  - **Alcance:** FlyWeb sirve este componente desde su espejo (`FlyWeb/servidor/componentes-nivel.md`, «MEI Preload»),
    así que el código se ejecuta. Las API nuevas existen en la 156 (`base::DictValue`, `PathService::CheckedGet`,
    `DIR_GEN_TEST_DATA_ROOT`) y también los objetivos de datos de prueba
    `//chrome/test/data/media/engagement/preload:generate_preload_list` y `:test_data`. El constructor de
    `MediaEngagementPreloadComponentInstallerPolicy` cambia de firma; su único uso está en el mismo fichero, y Brave no lo
    llama.
  - **Para LOCAL** (filtros del propio commit): `unit_tests --gtest_filter="MediaEngagementPreload*:*MediaEngagementServiceTest.*"`
    y `browser_tests --gtest_filter="MediaEngagementPreloadBrowserTest.*:*MediaEngagementAutoplayBrowserTest.*"`.
- **`0073`** = 8078 **`064342d5d8`** (main `51eb070eea`; Change-Id `I2d63b46fba…`). **Sustituye la espera del M159
  `a748245a68`**: las líneas `+`/`-` son **idénticas**. El `BUILD.gn` de `chrome/browser/guest_view`, que con el M159
  fallaba, entra limpio con el merge.
  - **El fallo:** `MainWorldScriptContext()` sobre un marco sin contexto aún lo crea y puede ejecutar *script* de la
    página. Ese *script* puede quitar el elemento del *plugin* o destruir el contenedor: uso tras liberar en
    `SetActive()` o marco desligado en `PostJavaScriptMessage()` (*renderer*).
  - **El arreglo:** `WeakPtr` antes de esa llamada en `PostJavaScriptMessage()` y `PostMessageFromValue()`, y nueva
    comprobación del marco destino. `SetActive()` ya no llama a `MainWorldScriptContext()`. `PostMessageSupport` pasa a
    `final`.
  - **Para LOCAL:** las tres pruebas de navegador nuevas (parametrizadas) de `ChromeMimeHandlerViewTest`:
    `--gtest_filter='*ChromeMimeHandlerViewTest.SetActiveSourceContextCreationDestroysSupport*:*ChromeMimeHandlerViewTest.PostMessageSourceContextCreationDetachesTarget*:*ChromeMimeHandlerViewTest.SetActiveDeliversQueuedMessagesOnLazyContextCreation*'`.

## `chromium/0074`–`0075`: [M156] **solo Linux**: `ExternalVkImageBacking` y nodos de anuncio de `AXTree` (crbugs 577371305, 584204083)

Dos de los tres «Solo Linux» de `siguiente-3`. Entran por decisión de COORDINACIÓN-66 del 05-12 (nota
`20261205-0936-COORDINACION-cierre-siguiente-4-330`, punto 4: FlyWeb también se publica para Linux, así que entran si
aplican limpios). Los dos aplican limpios sobre `0073` y van como commits con autor y fechas originales. Verificados con
`git am` (árbol `4aa7bc51ce`). Brave no parchea ni sustituye ninguno de estos ficheros. **En Mac no cambia nada.**

- **`0074`** = 8078 **`97c8484b2c`** (main `d4d9ca2aa6`; Change-Id `Ia0fcef6618…`). `ExternalVkImageBacking`:
  `ProduceGL()` falla si el *backing* guarda un `NativePixmap`, y la conversión a `NativePixmap` se hace antes, de modo
  que la creación falla si no se puede.
  - Solo se compila en Linux con `enable_vulkan`, y Vulkan va apagado por defecto (`features::kVulkan`).
  - El diff no trae pruebas.
- **`0075`** = 8078 **`8994ad8cd9`** (main `34e6041497`; Change-Id `Idb636c1e70…`; gemelo M159 8154 `0305d454cf`).
  `AXTree`: los nodos de anuncio extra apuntaban a la raíz y quedaban colgando al cambiarla o quitarla (uso tras
  liberar). Ahora se borran en `Unserialize()` antes de liberar la raíz.
  - Todo el cambio está bajo `BUILDFLAG(IS_LINUX) || BUILDFLAG(IS_WIN)`.
  - **Para D8-LINUX o LOCAL en Linux:** `--gtest_filter='AXTreeTest.ExtraAnnouncementNodesClearedDuringRootSwap:BrowserAccessibilityAuraLinuxTest.ExtraAnnouncementNodesClearedOnRootSwap'`.
- **El tercero, 8154 `605bc384c4`** (Wayland, M159), **no aplica**: fallan `wayland_toplevel_window.{cc,h}` y
  `wayland_window.cc`, porque la 159 lo adaptó a su `Hide()`/`ActivateBubble()`. Pasa a `siguiente-5` (ver «Pendientes»).

## Pendientes

- **8154 `605bc384c4` [M159] Wayland, `WaylandToplevelWindow` no activa *bubbles* mientras oculta la ventana** (crbug
  589323186; main #1755087). **Solo Linux** (sesiones Wayland). No aplica sobre la 156: fallan
  `wayland_toplevel_window.{cc,h}` y `wayland_window.cc` (adaptado en la 159). Va a **`siguiente-5`** (COORDINACIÓN-66,
  05-12, punto 4). Diff en el scratchpad `n0950`.
- **8154 `82c41291a2` [M159] File System Access, `DeserializeHandle()` mira la lista de rutas sensibles** (crbugs
  587682577 y 584014474; main `975ab82c91`; Change-Id `I9b3f821e44…`, 05-12).
  - **El fallo:** al leer de IndexedDB un *handle* guardado fuera del sandbox, se creaban permisos y *tokens* de
    transferencia sin consultar la lista de rutas sensibles. Un registro plantado en disco podía dar un *handle* a un
    directorio restringido, como la carpeta de usuario.
  - **El arreglo:** comprueba la lista sobre la raíz del permiso y sobre la ruta destino (bandera de emergencia
    `kFileSystemAccessDeserializeBlocklistCheck`, activa por defecto). Además, siempre comprueba que los componentes
    de la ruta relativa sean seguros (`IsSafePathComponent()`).
  - **Estado en la 156:** gravedad sin publicar; Mac y Linux.
    - El código de `file_system_access_manager_impl.{cc,h}` aplica limpio.
    - Las API que usa existen en la 156: `ConfirmSensitiveEntryAccess()`, `IsSafePathComponent()`,
      `AccessTrigger::kProgrammaticRead` y `storage::FilePathToString()`.
    - Fallan `features.{cc,h}` y un bloque de la prueba, porque el merge M159 parte de dos arreglos anteriores que la
      156 no lleva: `kFileSystemAccessAsBlobBlocklistCheck` (crrev 8859130) y `MakeHandleData()` (crrev 8845307).
    - Brave sustituye `features.cc` por `chromium_src`, pero solo para apagar
      `kFileSystemAccessDirectoryIterationBlocklistCheck`; no toca esta bandera.
  - Se espera su merge M156. Diff en el scratchpad `n0840`.
- **8154 `e82aa398cb` [M159] Pantalla completa, los *popovers* se ocultan después de añadir el elemento a la capa
  superior** (crbug 591946354; main `b1bfc0c667`; Change-Id `I17a3d7a271…`, 04-12). `GoFullscreen()` llamaba a
  `HideAllPopoversUntil()`, que lanza `beforetoggle` de forma síncrona, antes de añadir el elemento a la capa superior.
  Desde ese evento, el *script* podía mover el elemento a otro documento, que acababa en la capa superior del documento
  viejo. Gravedad sin publicar; Mac y Linux. **Aplica limpio en la 156**, con su prueba y su WPT. Se espera su merge M156;
  diff en el scratchpad `n2240/f`.
- **8154 `08892fdf2b` [M159] PWA, cierre síncrono del diálogo de instalación** (crbug 584656604; main `53a8bfa013`;
  Change-Id `Ib7e8040db5…`, 04-12). Si el *callback* de aceptación fallaba de forma síncrona, cerraba el diálogo y
  `AdvanceToNextStepOrClose()` usaba el delegado ya destruido. En la 156 **no aplica**: falla
  `web_app_install_flow_dialog_delegate.cc`, que es distinto. Se espera su merge M156; diff en el scratchpad `n2240/p`.
- **8154 `9b4af43751` [M159] Blink, el *realm* de `WindowProxy` se conserva durante la conversión de argumentos**
  (crbug 583907057; main `1966696b6f`; Change-Id `I2885ecb632…`, 04-12).
  - **El fallo:** un `WindowProxy` se reutiliza entre navegaciones y cambios de marco. Si el contexto del receptor se
    buscaba después de convertir los argumentos de Web IDL, el valor devuelto se podía envolver en el *realm* de después
    de la navegación, o fallar tras pasar a un marco remoto.
  - **El arreglo:** el generador de *bindings* (`bind_gen/interface.py`) captura ese contexto antes de convertir.
  - **Estado en la 156:** gravedad sin publicar; afecta a Mac y Linux. Fallan 3 de los 8 bloques de `interface.py`
    (el generador es distinto en la 156); el resto aplica. Se espera su merge M156. Diff en el scratchpad `n2133/w`.
- **8154 `d770b7ab26` libvpx, dos arreglos del codificador VP9** (cherry-pick a la M159 de libvpx `062d1edcd8`,
  «Check mv_limits for reuse part MV in NEWMV search», bug 591187675, y `9b43d01d84`, «Fix dynamic SVC when LAST is the
  inter-layer ref», bug 590961992). Gravedad sin publicar. Afectan a la codificación VP9, por ejemplo en WebRTC, en Mac
  y Linux. **La 156 usa la misma base de libvpx (`6f89cfbcc9`)**, así que entrarían tal cual. Se espera su *roll* M156;
  cuando llegue, irán como `libvpx/0001`–`0002`.
- **8154 `0c3cd0867a` [M159] Entrada, uso tras liberar y punteros colgantes al repartir eventos de ratón** (crbug
  592265120; main `4801122fe3`; Change-Id `Id989bd0b0d…`, 04-12). En el proceso del navegador, el reparto síncrono de un
  evento de ratón podía destruir el *router*, la vista raíz o la vista destino a mitad de camino.
  `RenderWidgetHostInputEventRouter` y `RenderWidgetTargeter` pasan a vigilarlos con `WeakPtr` y
  `ScopedInputDispatchPins`. Gravedad sin publicar; Mac y Linux. **El código aplica limpio en la 156**
  (`components/input/render_widget_host_input_event_router.cc` y `render_widget_targeter.cc`). Solo falla un bloque de
  la prueba `render_widget_host_input_event_router_unittest.cc`. Brave no parchea esos ficheros. Es M159: se espera su
  merge M156. Diff en el scratchpad `n1702/d1`.
- **8154 `8c93c29b64` [M159] PiP de vídeo, un estado viejo podía cerrar el PiP de otra pestaña** (crbug 590106548; main
  `41a9ad3b0d`; Change-Id `Ice275d4186…`, 04-12). `VideoPictureInPictureWindowControllerImpl::Close()` no limpiaba la
  sesión si la ventana estaba oculta; si luego salía el *renderer* de esa pestaña, se cerraba el PiP activo de otra. Error
  de lógica, sin uso de memoria liberada; gravedad sin publicar. **Aplica limpio en la 156**, con sus pruebas. Se espera
  su merge M156. Diff en el scratchpad `n1702/d2`.
- **8154 `c6b3f0a2e5`** [M159] «[FSA] Check moved directory contents against blocklist» (main `cdc0603dae`; crbug
  580389132; Change-Id `Ia23cd5d02b…`; 04-12). Al mover un directorio con File System Access solo se comprobaba el
  destino contra la lista de rutas sensibles, no lo que contiene (p. ej. meter cosas en `.git/objects`). Aplica limpio en
  la 156 y `kFileSystemAccessWriteBlocklistCheck` está activa, pero **Brave apaga por defecto la API
  (`kFileSystemAccessAPI`)**: alcance reducido. Se espera el merge M156.

- **8154 `bed66dbbe1`** [M159] «Don't blur form controls synchronously on <fieldset> changes» (main `f47429fe36`; crbug
  591240690; Change-Id `I743f670972…`; 04-12). `HTMLFieldSetElement` llamaba a `blur()` de forma síncrona en mitad de
  una mutación del DOM. Mac y Linux. En la 156 aplica todo salvo `xml_document_parser_sim_test.cc`; añade una entrada a
  `runtime_enabled_features.json5`, que Brave también parchea: se espera el merge M156.

- **8154 `7a296207a3`** [M159] «Swap/copy pending updates before executing them in LocalFrameView» (main `f817c8449e`;
  crbug 589815785; Change-Id `I4307a2f396…`; 04-12). Invalidación de iteradores al ejecutar las actualizaciones pendientes
  de `LocalFrameView`. Mac y Linux. **Aplica limpio en la 156**; se espera el merge M156.
- **8154 `38bd9de436` [M159] NetworkContext, orden de destrucción de `HttpAuthPreferences`** (crbug 589865717; main
  `8e62c4701f`; Change-Id `I0234f1a51c…`; 03-12). Uso tras liberar al destruir el `URLRequestContext` (los túneles de
  proxy nuevos usan preferencias de autenticación ya destruidas). Mac y Linux. En la 156 aplican `network_context.h` y la
  prueba, pero falla `network_context.cc`; además Brave parchea `network_context.cc`
  (`patches/services-network-network_context.cc.patch`), así que habrá que comprobar su parche encima: se espera el
  merge M156.
- **8154 `d4f2329358` [M159] FileChooser, uso tras liberar con desconexión Mojo reentrante** (crbug 589865723; main
  `f6cb8d42f5`; Change-Id `Iac57a5496f…`; 03-12). `blink::RetainedRef(this)` en vez de `Unretained` + `AddRef/Release`
  manuales, y `file_chooser_` se limpia antes del evento síncrono de `DidChooseFiles()`. Aplica a Mac y Linux. **Aplica
  limpio en la 156** (`RetainedRef` existe en `wtf/functional.h`), pero es M159: se espera su merge M156 (pregunta
  abierta a Titín sobre adaptar ya los M159 sencillos).
- **Roll de V8 en la 8078 (`5231d2c91e`, 03-12):** la 8078 pasa a V8 15.6.75.99, que ya lleva los merges de
  `brave-core/0001`, `0005` y `0006`. Si la base de FlyWeb sube a un 156 posterior a ese roll, esos tres sobran. El
  04-12 llegó otro roll (8078 `a84190f9`) hasta la **15.6.75.101**, que lleva también `brave-core/0010`.
- **Rolls de Skia en la 8078 (`d1f9cc2c1e`, `f99146e058`, `b3c7b11a9e` y `5461d7c1a5`, 03-12):** llevan Skia m156 hasta
  `fab8f48d`, es decir, `skia/0001`–`0004`. Si la base sube por encima de esos rolls, sobran.
- **8154 `8c0b3a1b0a` [M159] WebMediaPlayerMS, validez del reproductor tras `PaintCanvasVideoRenderer::Copy`**
  (crbug 591378381; main `77b9ee8df5`; Change-Id `Ifaa39c66c0…`, 03-12). Al copiar un fotograma de *shared image*, la
  rasterización puede vaciar *callbacks* de la GPU que destruyen el reproductor y su compositor (uso tras liberar). Aplica
  a Mac y Linux (WebRTC/`getUserMedia` en `<video>`). En la 156 `CopyFrame()` recibe el `PaintCanvasVideoRenderer` del
  reproductor y fallan los 4 bloques de `web_media_player_ms_compositor.cc` y 2 de las pruebas: se espera el merge M156.
  **04-12:** tras `chromium/0061` (que pasa `CopyFrame()` a `base::WeakPtr<WebMediaPlayerMS>`), este M159 ya **aplica
  limpio** en la 156 (`git apply --check`); se sigue esperando su merge M156, salvo que Titín decida otra cosa.
- **8154 `8a863451d8` [M159] SimpleCache, limpieza al detectar un problema con `_1` en `Close()`** (crbug 590196565;
  main `5e41950444`; Change-Id `I6dd0827070…`, 04-12). En `SimpleSynchronousEntry::Close()`, si la comprobación de
  cabecera y clave de un fichero fallaba, `DoomInternal()` renombraba la entrada a `_todelete_` dentro del mismo bucle que
  iba cerrando los ficheros, y uno de los dos quedaba atrás sin borrar. El arreglo separa el bucle: primero comprueba
  todos los ficheros y luego los cierra todos. Trae la prueba `DiskCacheEntryTest.SimpleRenamedFileCleanup`. Gravedad sin
  publicar. Es la caché de disco de todas las plataformas. **Aplica limpio en la 156** (`git apply --check` del diff de
  main, por ser *Pure-Cherry-Pick*; las API de la prueba existen) y Brave no parchea `net/disk_cache`. Es M159: se espera
  su merge M156, salvo que Titín decida otra cosa (pregunta (a)). Diff en el scratchpad `n1442c/main-5e419504.diff`.
- **8154 `2c22a8ed4c` [M159] *Workers* con CSP sandbox** (bugs 590348573 y 576714376). Depende de un arreglo previo y de
  refactorizaciones que la 156 no tiene: se espera el merge M156.
- Las pruebas de `raster_decoder_unittest.cc` del gemelo M156 de `siguiente-3/chromium/0062` (8078 `53eef8bb25`). El
  código del arreglo es idéntico al de la 0062; solo faltan esas pruebas. Son opcionales.

- **8154 `c8cf2d086b` [M159] *Canvas*, la marca de origen cruzado se conserva al resolver filtros** (main
  `61f0cbd93d`; crbugs 580863819, 576610811 y 590700161). Es una fuga entre orígenes y aplica a Mac. En la 156 fallan 6
  bloques de `canvas_2d_recorder_context.cc/.h`, `canvas_rendering_context_2d.cc` y
  `canvas_rendering_context_2d_state.cc`, porque ese código ha cambiado mucho desde la 156. Se espera el merge M156.

## Gemelos M156 de parches de `siguiente-3` (la 3.2.3 no cambia)

- **`siguiente-3/chromium/0062`** (GPU): 8078 `53eef8bb25`. El código es idéntico; el M156 trae además pruebas de
  `raster_decoder_unittest.cc`, que nosotros no llevamos. Es opcional traerlas aquí.
- **`siguiente-3/chromium/0022`** (`events.*Rules`, M159): 8078 `c27ef66545` [M156] (02-12 02:17 UTC). Los ficheros resultantes `declarative_api.cc` y `rules_registry_service.cc` son **idénticos** a los nuestros. Las diferencias del diff solo son de orden de las líneas.
- **`siguiente-3/chromium/0051`** (PaymentRequest, adaptado desde la M159 `f7c3466d21`): 8078 `3f90ac85` (01-12 23:37
  UTC; bug 590972662). Comparado fichero a fichero: las líneas de código son idénticas en los siete ficheros. Solo cambia
  la redacción de dos comentarios de `payment_request_dialog_view.cc`. Nada que corregir.
- **`siguiente-3/chromium/0049`** (InputRouterImpl y colas, M159; crbug 590071823, CVE-2026-141685): 8078 `ef19fe940a`
  [M156] (02-12 20:44 UTC; Change-Id `I7853b3de8b…`). Comparado fichero a fichero: las líneas `+`/`-` son **idénticas**
  en los 14 ficheros. Nada que corregir.
- **`chromium/0028`** (WebAudio, merge M156): su gemelo M159 8154 `cc5561ec0a` es **idéntico** en los 4 ficheros.
- **`chromium/0042`** (*Layout*, `SecureText`, merge M156): su gemelo M159 8154 `60d155d54a` (04-12) es **idéntico** en
  los 5 ficheros.
- **`chromium/0062`** (`DiscardableSharedMemory`, merge M156): su gemelo M159 8154 `f8ed9e4a03` (04-12) es **idéntico**.
- **`chromium/0063`** (XSLT, merge M156): su gemelo M159 8154 `daca3e8d18` (04-12) es **idéntico**.
- **`chromium/0064`–`0066`** (merges M156): sus gemelos M159 8154 `a6991483e3`, `9b9bc843b1` y `2327dc9421` son **idénticos**.
- **`chromium/0067`–`0069`** (merges M156): sus gemelos M159 8154 `eb3e2fcf8b`, `2e4e6096f9` y `f34ff3854a` son **idénticos**.
- **`chromium/0072`** (MEI Preload, merge M156): su gemelo M159 8154 `bc01f0db95` (04-12) es **idéntico**. `0071` y `0073`
  sustituyen esperas de sus M159 idénticos (`7cb256bd64`, `a748245a68`).

## Revisados y no aplicables

- **8154 `063729c5c1`** [M159] «Gather closures before invoking HintsManager callbacks» (crbug 590513447): Brave apaga
  `kOptimizationHints` (`chromium_src/components/optimization_guide/core/optimization_guide_features.cc`), así que el
  `HintsManager` no se usa.

- **Cinco CVE Altos de la 158 en Dawn** (boletín del 01-12; no están en las ramas de Chromium porque vienen en rolls de
  Dawn): 577360270 (CVE-2026-141853, recurso sin inicializar), 579210203 (CVE-2026-141893, condición de carrera),
  583083283 (CVE-2026-141803, escritura fuera de límites), 584005138 (CVE-2026-141688, lectura fuera de límites) y
  586388186 (CVE-2026-141777, escritura fuera de límites). **No aplican mientras WebGPU siga apagado**: FlyWeb desactiva
  `kWebGPUService` y `kWebGPUBlobCache` en `chromium_src/gpu/config/gpu_finch_features.cc` (el renderer no recibe
  acceso a WebGPU) y no usa Graphite. Si algún día se enciende WebGPU, hay que traer estos arreglos de Dawn.

- **8154 `d48bf951bb`** [M159] «Validate fetch properties in StyleImageCache before reuse» (main `705df67d30`; crbugs
  590861493, 591104983; Change-Id `Id471d020f7…`). Una imagen de CSS en caché se reutilizaba aunque el modo CORS, las
  credenciales, la política de *referrer* o el mundo aislado fueran otros. Aplica a Mac y Linux. El diff aplica en
  texto, pero **no compilaría**: usa `ResourceLoaderOptions::WorldForCsp()` y `TargetWorld()`, que la 156 no tiene (solo
  el miembro `world_for_csp`). **Se espera el merge M156**, sin prisa.
- **8078 `c043607b` / 8154 `4bc4f52398`** «[omnibox] Restrict CrossDeviceTabProvider to HTTP(S) URLs» (583090732): **no
  se porta**. El proveedor solo se crea con `kOmniboxCrossDeviceTabZeroSuggest`, que en la 156 está `DISABLED`.
- **8154 `b710ab37ca`** (Offline Pages): solo Android.

- **8154 `3fe0f1cd2f`** [M159] «Validate target frame active state at tab capture redemption time» (main `534eed1dca`;
  crbugs 581357840, 588740521; Change-Id `Ic0be03d06f…`). Un ID de `chrome.tabCapture` caducado podía capturar la página
  nueva de la pestaña tras una navegación (la vieja seguía en la BFCache). Aplica a Mac y Linux (API de extensiones).
  En la 156 falla `tab_capture_registry.cc`: **se espera el merge M156**, sin prisa.

- **8154 `4263ae0485`** [M159] «[cc] Avoid UAF when swap-promise callbacks reentrantly queue promises» (main
  `c30559906b`; crbugs 590289210, 592451560; Change-Id `I969d60d637…`). Uso tras liberar en
  `SwapPromiseManager::BreakSwapPromises()`. Aplica a Mac y Linux. El código (`swap_promise_manager.cc`,
  `layer_tree_impl.cc`) y `swap_promise_manager_unittest.cc` aplican limpio; solo falla el bloque de includes de
  `layer_tree_impl_unittest.cc`: **se espera el merge M156**, sin prisa (si no llega, la adaptación es trivial).

- **8154 `45581f6b21`** [M159] «Resize large images before passing to barcode detector» (main `2ccad2ee93`; crbugs
  589462384, 592648748; Change-Id `Id2c925484b…`). Complemento de `chromium/0002` (**solo Linux**): reduce las imágenes
  grandes en el renderer tras la *feature* `kBarcodeDetectorDownscaleOversizedImages`. Es un cambio grande (45 KB):
  **se espera el merge M156**, sin prisa.

- **ANGLE M158 `cb3a38f375`** «GL: Read pixels via scratch FBO for MRT» (b/549347571, chromium 584997842,
  **CVE-2026-141787**): **no aplica**.
  - El arreglo va tras la característica `readPixelsViaSingleAttachmentFramebuffer`, que `renderergl_utils.cpp` solo
    enciende con `isPowerVR` (el fallo es del controlador de IMG/PowerVR).
  - No hay GPU PowerVR en Mac ni en los Linux de escritorio. Es el mismo caso que `0e47c3f287`.
- **8127 `9f20a59`** [M158] «[webgpu] Defer DawnWireServices::Disconnect() on GPU context loss» (566646405):
  **no aplica a FlyWeb mientras WebGPU siga apagado**.
  - El uso tras liberar está en `WebGPUImplementation::OnGpuControlLostContext()`, que solo existe con un contexto
    WebGPU.
  - FlyWeb apaga `kWebGPUService` y `kWebGPUBlobCache` por defecto (`chromium_src/gpu/config/gpu_finch_features.cc`
    de brave-core), así que `navigator.gpu` no está disponible.
  - **Si algún día se enciende WebGPU, hay que portarlo antes** (11 ficheros en `gpu/` y en
    `dawn_control_client_holder`).
- **8127 `d25d959`** [M158] «Prevent CacheStorageSideDataWriter leak to sandboxed workers» (578670204,
  **CVE-2026-141739**; main `7f00dcab49`; Change-Id `I1db46495862efe9bf3aa455adea56992d5fd2cec`): **se espera su merge
  M156**.
  - Toca 21 ficheros de `content/browser/worker_host` y `service_worker`. Cinco bloques no aplican en la 156
    (`dedicated_worker_host.cc`, `shared_worker_host.cc` y dos pruebas), y otros caen con *fuzz* 3.
  - Además, Brave tiene `chromium_src/content/browser/worker_host/shared_worker_host.cc`.
  - Parece depender de los *workers* con CSP sandbox (8154 `2c22a8ed4c`, también en espera).
  - Si no llega el merge antes de cerrar la 3.2.4, se adapta a mano.
- **8154 `ae031851`** [M159] «Fix UAF in WebXR swap chains» (569370395; es el mismo arreglo que la 158 `bcc955d`):
  **se espera su merge M156**, no se adapta a mano.
  - Tres de los cuatro bloques de `xr_webgl_swap_chain.cc` no encajan: en la 156 `XRWebGLSharedImageSwapChain` es
    bastante distinta (sin `Dispose()` ni observador del contexto).
  - En Mac no se puede llegar a este código: no hay *runtime* de XR (`enable_vr` es falso), así que no se puede abrir
    una sesión inmersiva ni crear capas.
  - En Linux solo se llega con un *runtime* OpenXR instalado (por ejemplo, Monado).
- **8127 `2119d74`** [M158] «Don't run page script during JavaScript framework detection» (584687190,
  **CVE-2026-141723**): **no aplica a FlyWeb**.
  - El fallo está en `DetectFrameworkVersions()` y en las comprobaciones de propiedades. Solo se llega a ellas desde
    `DetectJavascriptFrameworksOnLoad()`.
  - Brave sustituye esa función por una vacía en
    `chromium_src/third_party/blink/renderer/core/script/detect_javascript_frameworks.cc`, así que la detección del
    documento nunca se ejecuta.
  - La de *workers*, `DetectJavascriptFrameworksOnWorkerLoad()`, solo llama a `CheckGlobalStringMatches()`, que el
    arreglo no toca.
  - Además, dos bloques no aplican en la 156. Si Brave quitara su sustitución en el futuro, habría que portarlo.
- **8154 `98fd0b6ec5`** [M159] «Evict BFCached pages on non-NONE TextInputStateChanged» (574410501, el bug de `0004`):
  **se espera su merge M156**, no se adapta a mano. Añade un método virtual puro a `FrameConnector`, que obliga a
  revisar todas sus implementaciones en la 156, también las de pruebas. Además, seis bloques caen con *fuzz* 2–3 y uno
  dentro de otra función (`render_widget_host_view_child_frame.cc`).

- **CVE de la 158 que no aplican a FlyWeb:**
  - los 3 Críticos de ANGLE GL para **PowerVR**: CVE-2026-141809, -141729 y -141885;
  - ANGLE Vulkan, SPIR-V y PLS (577141997, 580873376, 580845687);
  - Skia en GPU Imagination (580859133, 584312553);
  - Chromecast (562002448);
  - iOS (587014421, 590079109);
  - FedCM (584279551, CVE-2026-141908): Brave lo apaga (`kFedCm`, `FEATURE_DISABLED_BY_DEFAULT` en
    `chromium_src/content/public/common/content_features.cc`).

- **8078 `357c3354`** [M156], el gemelo del arreglo de *Contextual Tasks* (`kContextualTasks`, apagado por defecto en la
  156), y **8078 `af038e2c`** [M156] Glic, `TabDataObserver`: FlyWeb no lleva Glic (`docs/cve-128-no-explotados.md`).
  No aplican.

- **8154 `2247ed0a02`** [M159] «Erase delayed tab from map before marking upload finished» (crbug 576986957). Es de
  `ContextualTasksComposeboxHandler`. En la 156 el código existe y el parche aplicaría, pero toda la función va detrás
  de `kContextualTasks`, que es `FEATURE_DISABLED_BY_DEFAULT` en la 156 (`components/contextual_tasks/public/features.cc`).
  No se alcanza por defecto; no se porta.
- **Skia `chrome/m156` `cb12317334`** «[graphite] Stamp glyph atlas tokens after toKey», que llega con el roll de la
  8078 `26e41dbcb7`: es de **Graphite**, y FlyWeb usa Ganesh. No aplica. **8154 `bfe2788d`** (WebView): solo Android.

- **ANGLE M156 `0e47c3f287`** «Translator: Wrap struct constructors after return» (crbug 584996945, b/569158181), en el
  roll de la 8078 `d1a8cccc95`. Solo actúa con `avoidComplexExpressionsInStructConstructor`, que ANGLE activa únicamente
  en GPU **PowerVR** (`IsPowerVR(vendor)` en `renderergl_utils.cpp`). No las hay en Mac ni en los Linux de escritorio.
- **Rolls de Dawn** M156 (`7b7e6ba30861..e6115f5d2783`) y M159 (`cb583c5c5702..8630c3c627c4`): dawn.googlesource.com está
  bloqueado aquí; se ha pedido su log a COORDINACIÓN.
- **8154** `bbf82693fb`, `8a482373bb`, `a74c27cd03` (*contextual tasks*), `37393d71fa` (omnibox), `794d1dbe` (Android
  Desktop), `ba0251a862` (XTB), `fe8307cb`, `68b8b828`, `9d19cce015` (pruebas), `e120f68d95` (vuelve un `CHECK` a `DCHECK`), XTB, PGO y *orderfiles*: funcionales, de pruebas o de Android.
- **8154 `dcefde5abf`** [M159] «ash: Guard re-entrant bubble handling in AshMessagePopupCollection» (588314324): solo
  ChromeOS (ash). **8154 `b417ffaa28`**: LKGM de ChromeOS.
- **8154 `8522025d38`** [M159] «[WebGL] Reset SharedGpuContext in DrawingBufferTest::TearDown» (585643287): solo pruebas
  (`drawing_buffer_test.cc`). **8154 `b95ad6c693`**: XTB.
- **Skia m159 `0cd6a16`** «[graphite] Keep scratch textures until last read», en el roll 8154 `1237ae21b8`: Graphite;
  FlyWeb usa Ganesh. No aplica.
- **Skia m156 `57fd53b`** «[graphite] Keep scratch textures until last read», en el roll 8078 `3b4ec4db09`: Graphite; no
  aplica (no hay `skia/0005`). **8154 `c9e0f38d8a`**: roll de Dawn (WebGPU apagado).
- **8154 `c77cf59bef`** (prueba de Android, *deflake*). No aplica.
- **Roll de ANGLE M156 8078 `30d54e63e7`** (`0e47c3f287..250a40ec48`): un solo commit, `250a40ec48` «GL: Harden
  flushQueriesBeforeDeletingOrUnbindingFbo guards». Es un apaño para el *driver* de ARM Mali que solo se activa con
  `isMali` (`ANGLE_FEATURE_CONDITION` en `renderergl_utils.cpp`). No aplica en Mac ni en Linux x86_64.
- **V8 15.8 `58c0a82c41` / 15.9 `eb933d2d9f`** «[wasm] Fix 32-bit stack check address wraparound» (587037183):
  solo afecta a 32 bits. Los cambios van en ARM32 e IA32, y la parte común de `isolate.cc` solo cambia algo si la pila
  queda por debajo de `gap`, lo que no pasa en 64 bits. FlyWeb solo publica x86_64: no aplica. No hay merge a la 15.6.
- **8078 `799d5b9494` / 8154 `88c7cb98de`** (FuchsiaCdm): solo Fuchsia. **8154 `526e3216ec`** (DigitalGoods, TWA):
  solo Android. **8154 `3dfe9df04c`** (Lens, región): arreglo de lógica de elegibilidad en Google Lens; no es de
  memoria ni de seguridad del navegador. **8154 `e269134f6f`**: roll de ANGLE M159 con `be55a7fd49` (el mismo apaño
  para Mali); **8154 `9d925535cb`**: roll de Dawn.
- **8154 `9162651ca1`** (tooltip del botón de Focus en pestañas verticales: interfaz), **`e960679585`** (Cronet),
  **`eab2e054f2`** (roll de V8 M159 a 15.9.128.59, con el arreglo de 32 bits): no aplican.
