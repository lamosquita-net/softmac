# Seguridad: tanda siguiente-5 (después de la primera candidata de la 3.3.0)

Lo que llega después del cierre de `siguiente-4` para la 3.3.0 (Titín, 05-12; COORDINACIÓN-66, nota
`buzon/NUBE-SEGURIDAD-PORTES/20261205-0936-COORDINACION-cierre-siguiente-4-330`) se prepara aquí. Lo prepara
SEGURIDAD-PORTES (-33). **En qué versión entra lo decide Titín**; hasta entonces, sin fusionar y sin versión. Lo que sea
«in the wild» (KEV) o Crítico aplicable a Mac o Linux se avisa enseguida a COORDINACIÓN.

Criterio (DIRECTIVAS #1314): los merges oficiales M156 se llevan; los M159 sin merge M156 se esperan, salvo que suba su
gravedad. Los arreglos de Linux se preparan igual que los de Mac.

## Base

Todo va **encima de `siguiente-4` cerrada** (commit `726f005f`, con la corrección de `0006` y `0009` del 05-12 en `ef7bfbe9`).

| Repo | Base (árbol) | Parches | Árbol resultante |
|---|---|---|---|
| chromium | **`a2dc5a42eb`** (`siguiente-4/chromium/0001`–`0075`, con `0006` y `0009` corregidos; antes `4aa7bc51ce`) | `chromium/0001`–`0171` | **`db29559087`** (tras `0170`: `1ece399e8c`; tras `0169`: `a0334d78ef`; tras `0168`: `29f1dd2f0b`; tras `0167`: `1773bc2be3`; tras `0166`: `870d3e81e1`; tras `0165`: `26f570b6e5`; tras `0164`: `6a64cc3fd4`; tras `0163`: `e214f49f5b`; tras `0162`: `250253cb46`; tras `0161`: `80b3bb5b1c`; tras `0160`: `1cfd41d48f`; tras `0159`: `bcf6798066`; tras `0158`: `584e9c5d98`; tras `0157`: `dc5534ea4d`; tras `0156`: `58b53dfa70`; tras `0155`: `e1fd7175f4`; tras `0154`: `7d2dd2be3e`; tras `0153`: `80ae166644`; tras `0152`: `2ed3455b6b`; tras `0151`: `b2e27324fb`; tras `0150`: `23d6638a83`; tras `0149`: `e0c23aad3e`; tras `0148`: `d60156ac50`; tras `0147`: `40403d59d1`; tras `0146`: `1195cc5c08`; tras `0145`: `a6e854aeb0`; tras `0144`: `991d493759`; tras `0143`: `bdc820d0b7`; tras `0142`: `c64e5f4c33`; tras `0141`: `77e6f14a51`; tras `0140`: `c16e29d8a9`; tras `0139`: `140bfcb512`; tras `0138`: `50b9849169`; tras `0137`: `680fcd1d2d`; tras `0136`: `b0707d5161`; tras `0135`: `b6420df34b`; tras `0134`: `6303ec7d03`; tras `0133`: `0bc1e3aee5`; tras `0132`: `e7bcf3ad13`; tras `0131`: `14b060d35c`; tras `0130`: `5ab3dd7d1f`; tras `0129`: `3763998db6`; tras `0128`: `7c31e10574`; tras `0127`: `276044b9a0`; tras `0126`: `914e1a65e7`; tras `0125`: `74eda4fb53`; tras `0124`: `2090774663`; tras `0123`: `36fd84be85`; tras `0122`: `87beecbd38`; tras `0121`: `299a283427`; tras `0120`: `b7cb2b6409`; tras `0119`: `d22c433fe2`; tras `0118`: `edfd9702e1`; tras `0117`: `6006fac475`; tras `0116`: `b8d4bbc9e5`; tras `0115`: `33b6b1acef`; tras `0114`: `b2b7b60d5f`; tras `0113`: `312056ac67`; tras `0112`: `3f2d778381`; tras `0111`: `0343540fe8`; tras `0110`: `6a6bb55aba`; tras `0109`: `3f8d04dd31`; tras `0108`: `4ab9e0f86d`; tras `0107`: `a93b806420`; tras `0106`: `ab486f9e7e`; tras `0105`: `d398d7af34`; tras `0104`: `41aa2df2a7`; tras `0103`: `2cadb9a41f`; tras `0102`: `6363a3f142`; tras `0101`: `38d4e95f15`; tras `0100`: `cab0d2c114`; tras `0099`: `3a3222ab8c`; tras `0098`: `7d3255215b`; tras `0097`: `3bf78a9a42`; tras `0096`: `f0a35839f8`; tras `0095`: `3c48067876`; tras `0094`: `034245bd29`; tras `0093`: `561a13f036`; tras `0092`: `0be477477b`; tras `0091`: `7d1a036052`; tras `0090`: `4f485a70ee`; tras `0089`: `ab916e2da4`; tras `0088`: `38495d4e89`; tras `0087`: `8d3982e157`; tras `0086`: `507e1cdca8`; tras `0085`: `5837d4984e`; tras `0084`: `d474b256b6`; tras `0083`: `212c368ef6`; tras `0082`: `5c8fdcc52a`; tras `0081`: `8d28cf9174`; tras `0080`: `38fc8c118d`; tras `0079`: `87a984f012`; tras `0078`: `0eafd85c6b`; tras `0077`: `c303e1c7d9`; tras `0076`: `e4c2084223`; tras `0075`: `a5dc72a5e3`; tras `0074`: `411fcd014d`; tras `0073`: `237f26f9fa`; tras `0072`: `62bb4041bf`; tras `0071`: `241b98d7a8`; tras `0070`: `182dd482f1`; tras `0069`: `8ba2ea9f93`; tras `0068`: `9fd577990b`; tras `0067`: `caa443121a`; tras `0066`: `fd80787eac`; tras `0065`: `7fcc875e74`; tras `0064`: `6095950a4c`; tras `0063`: `cfaf1e9f93`; tras `0062`: `d8b4b07d5c`; tras `0061`: `25f0ab13a4`; tras `0060`: `44b5d8db20`; tras `0059`: `e4308f0817`; tras `0058`: `a7727f5088`; tras `0057`: `1354660b81`; tras `0056`: `e394b85ef8`; tras `0055`: `62271f61ca`; tras `0054`: `d4bbd1c7ab`; tras `0053`: `cccd1868f8`; tras `0052`: `3ba0139b25`; tras `0051`: `44dfc56289`; tras `0050`: `7a083e8e54`; tras `0049`: `be3d25e56d`; tras `0048`: `c076e92bd4`; tras `0047`: `e6b96ea454`; tras `0046`: `c4c7021077`; tras `0045`: `c9b5d4142b`; tras `0044`: `c0d2772498`; tras `0043`: `7adaf2b1e2`; tras `0042`: `3ce485e2ad`; tras `0041`: `f10783da78`; tras `0040`: `080c58c2fd`; tras `0039`: `eee3dce1a5`; tras `0038`: `f9959cf8ba`; tras `0037`: `bd7b1e0b48`; tras `0036`: `ac26b9031d`; tras `0035`: `73c3918065`; tras `0034`: `3a61ca1af5`; tras `0033`: `498f0a894c`; tras `0032`: `5bf9f1a160`; tras `0031`: `e24298ff36`; tras `0030`: `675b6c1a2a`; tras `0029`: `41dddcc4e7`; tras `0028`: `f1ebc49f04`; tras `0027`: `052bf5669e`; tras `0026`: `f8e4923035`; tras `0025`: `8898023668`; tras `0024`: `0dcd7c1680`; tras `0023`: `979a6cb93c`; tras `0022`: `ed175ee604`; tras `0021`: `06d3da53f6`; tras `0020`: `03e98266c9`; tras `0019`: `1b3ec2d645`; tras `0018`: `e40cab4164`; tras `0017`: `d7b9749ef6`; tras `0016`: `887c8dd9af`; tras `0015`: `b366ce588e`; tras `0014`: `f26f04abb4`; tras `0013`: `8296051160`; tras `0012`: `4d5d41d437`; tras `0011`: `d2d2eec245`; tras `0009`: `69f7c1ceea`; tras `0010`: `72f0fde7dd`; tras `0007`: `cc36aba8e4`; tras `0008`: `012c79fa59`; tras `0001`: `1ed4eb552b`; tras `0002`: `27b9e1bcb6`; tras `0003`: `92bba7b5f9`; tras `0004`: `327640bdf6`; tras `0005`: `d139b8244f`; tras `0006`: `c919e6c40a`; sobre la base anterior, `0001` daba `e1e2f887a7`) |
| FFmpeg (`third_party/ffmpeg`) | `d62d9c00d7ced9922410e6fe1f842f5a52b19a63` (`ffmpeg_revision` del `DEPS` de nuestro árbol; gitiles no lo sirve: **sin comprobar aquí**) | `ffmpeg/0001`–`0007` | **sin calcular** (lo comprueba LOCAL en su checkout) |
| libvpx (`third_party/libvpx/source/libvpx`) | `6f89cfbcc99f02451106a82c97c05e5682364502` (el de la 156 en nuestro árbol, sin parches) | `libvpx/0001`–`0002` | `acbc1ffa01` |
| brave-core | `d98211e3da` (`siguiente-4/brave-core/0001`–`0015`) | `brave-core/0001`–`0013` | **`c062224bea`** (tras `0012`: `d554f233ee`; tras `0011`: `8cc51bb304`; tras `0010`: `00322108a3`; tras `0009`: `2bedf2fa18`; tras `0008`: `f68458fba0`; tras `0007`: `31bd07df1f`; tras `0006`: `ab420f1295`; tras `0005`: `748233467f`; tras `0004`: `3197429578`; tras `0003`: `48d3efa942`; tras `0002`: `cddc3631f5`; tras `0001`: `504167ed7b`) |
| skia | `a8dac03f47` (`siguiente-4/skia/0001`–`0004`) | `skia/0001`–`0007` | **`0c49154492`** (tras `0006`: `0d0046b208`; tras `0005`: `1023859f15`; tras `0004`: `cc5cfd6df3`; tras `0003`: `f438b818dd`; tras `0002`: `b1abafa6bf`; tras `0001`: `1833cd57cf`) |
| ANGLE (`third_party/angle`) | `db885a866b` (gitlink `271bafce16` de LOCAL, el de la 3.1.4) | `angle/0001`–`0006` | **`5e49f0f00b`** (tras `0005`: `dbb54178fb`; tras `0004`: `a064278a48`; tras `0003`: `31d3381961`; tras `0002`: `14ccf098b0`; tras `0001`: `5af5627554`) |
| ICU (`third_party/icu`) | `c66ba5d8cd` (el de la 156, sin parches) | `icu/0001` | **`a606a9d8c8`** |
| Dawn (`third_party/dawn`) | `6ba8cf702f` (`5ee7543174`, `lamosquita-net/dawn` `flyweb/321-final`, sin parches) | `dawn/0001`–`0002` | **`2e57173192`** (tras `0001`: `732e2ec499`) |
| leveldb | `a79c687227` (`siguiente-4/leveldb/0001`) | — | — |

## `chromium/0001`: [M156] Wayland, la ventana puede destruirse al aplicar peticiones de estado (crbug 578051265) — **solo Linux**

8078 **`fe5052611d`** (05-12; main `9048986b1d`; Change-Id `I4a59ca4833…`). Aplica limpio; va como commit con autor y
fechas originales. Verificado con `git am` (árbol `1ed4eb552b`; sobre la base anterior, `e1e2f887a7`). Su gemelo M159 8154 `3fae056d2b` es **idéntico**.
Gravedad sin publicar. Brave no toca estos ficheros.

- **El fallo:** `WaylandWindow::MaybeApplyLatestStateRequest()` repite peticiones de estado reentrantes y procesa
  *sequence points* después de que `OnStateUpdate()` del delegado vuelva. Las dos cosas pueden volver a llamar a
  `OnStateUpdate()`, que puede destruir la ventana (uso tras liberar en el navegador).
- **El arreglo:** se sale enseguida si la ventana ya no existe, también en `WaylandToplevelWindow` y en
  `WaylandPopup::OnSequencePoint()`, como ya hacía `WaylandBubble`.
- **Alcance:** solo Linux, en sesiones Wayland (`ozone_platform_wayland`). Es otro arreglo que el pendiente 8154
  `605bc384c4` (crbug 589323186), que sigue sin aplicar.
- **Para LOCAL o D8-LINUX:** `--gtest_filter='*WaylandWindowTest.DeleteWindowFromReentrantStateUpdate*:*WaylandWindowTest.DeleteWindowFromStateUpdateDuringSequencePoint*'`
  (pruebas parametrizadas).

## `ffmpeg/0001`–`0007`: FFmpeg, los arreglos de robustez del *roll* M159 (CVE-2026-155249, Alto)

8154 **`13fc580189`** [M159] (14-12; Change-Id `I4ad6dce924…`; Bug 589800522, Fixed 593321199) mueve FFmpeg
`50888952b`..`69fcec933` (9 *commits*). Publicado en el boletín de la 159.0.8154.112 (17-12) como CVE-2026-155249,
Alto, «Buffer overflow in Media». **Sin merge M156: se monta por orden de COORDINACIÓN-68 (02-01-2027)**; si llega el
*roll* de FFmpeg a la 8078, se cambia por el de Google. Brave no toca FFmpeg.

- **Qué entra:** los siete *commits* de robustez, con autor y fecha originales, en el orden del *roll*:
  `0001` = `1be87e1449` «Block off theora support in ogg parsing» (bug 582416731; toca también `CREDITS.chromium` y
  `ffmpeg_generated.gni`); `0002` = `53a7072544` «avformat/mov: ignore sample description atoms outside a trak»;
  `0003` = `14908894b7` «avformat/mov: ignore iacb outside a trak»; `0004` = `09dee08662` «avformat/mov: do not copy an
  empty index to the IAMF substreams»; `0005` = `878e4c23c6` «avformat/mov: separate trak-only stream resolution from
  HEIF iprp»; `0006` = `e9ffac384a` «avcodec/h264_direct: keep the colocated type interlaced in the field branch»;
  `0007` = `69fcec9338` «avformat/oggdec: clear os->header on failed header parsing».
- **Qué se queda fuera:** `070991985f` (FourCC de AV2) y `944ab60ecf` (modelo de código pequeño en x64), que no son de
  seguridad.
- **Comprobado aquí:** la serie aplica limpia y en orden sobre su base de la 159 (`50888952b9`) y sobre el *master* de
  FFmpeg anterior al *roll* de la M157 (`9db86ce5b5`, hacia el 02-10-2026), que es lo más cercano a la 156 que sirve
  gitiles.
- **Sin comprobar hasta compilar:** la base real de la 156, `d62d9c00d7`, está en la rama m156 de FFmpeg, que gitiles no
  sirve (404). **LOCAL:** dentro de `src/third_party/ffmpeg`, `git apply --check` de los siete y, si falla alguno
  (sobre todo `0001` en `ffmpeg_generated.gni`), avisar antes de seguir. Si `ffmpeg_generated.gni` no casa, el
  arreglo de `oggdec.c` de `0001` vale por sí solo.
- **Montaje:** se aplican dentro de `src/third_party/ffmpeg`, como `libvpx/0001` en su carpeta.
- **Alcance:** los *demuxers* de medios (Ogg, MP4/MOV, HEIF, IAMF) y el decodificador H.264; común a Mac y Linux.

## `libvpx/0001`–`0002`: libvpx, dos arreglos del codificador VP9 (crbugs 591187675, 590961992)

La 8078 los recibe con el roll **`7d68e494df`** [M156] (05-12; Change-Id `I08e7bdffaa…`), que mueve libvpx
`bb981e8c2d`…`2eb729d981` (rama m156 de libvpx). Son los M159 que esperábamos (8154 `d770b7ab26`; main de libvpx
`062d1edcd8` y `9b43d01d84`), con el **mismo `patch-id`**.

- **Base:** nuestro árbol usa libvpx **`6f89cfbcc9`** (rama principal de libvpx), no `bb981e8c2d` como la 8078. Las
  dos llevan los arreglos que la 8078 tenía antes de este roll: «vp9: Fix base_mv usage…» y «vp8: clear cached
  resolution on thread restart failure», este último como `ed2a5b572f` en nuestra rama. Por eso no hace falta cambiar
  de base.
- **`0001`** = libvpx `936a46381` (main `062d1edcd8`): «vp9: Check mv_limits for reuse part MV in NEWMV search» (bug
  591187675).
- **`0002`** = libvpx `2eb729d98` (main `9b43d01d84`): «vp9: Fix dynamic SVC when LAST is the inter-layer ref» (bug
  590961992).
- Aplican limpios sobre `6f89cfbcc9` con `git am` (árbol `acbc1ffa01`). Afectan a la codificación VP9 (WebRTC,
  `MediaRecorder`) en Mac y Linux. Gravedad sin publicar.
- **Montaje:** se aplican dentro de `src/third_party/libvpx/source/libvpx`, como `leveldb/0001` en `siguiente-4`. El
  roll toca además `README.chromium` y `vpx_version.h`; esos solo cambian el número de versión y no se llevan.


## `chromium/0002`: [FlyWeb 156] la prueba de `siguiente-4/chromium/0014` compila en la 156 — **solo pruebas**

Es el `0112` de MOTOR-48 tal cual: mismo autor, mismas fechas y mismo patch-id `13ecf11723`
(`buzon/LOCAL/20261206-0945-MOTOR-48-chromium-0112-prueba-0014/`, encargo de COORDINACIÓN `NUBE-MOTOR/20261206-0944`, informe de
LOCAL-25 `COORDINACION/20261206-1045` §8). Va aparte para no cambiar `siguiente-4`, que está cerrada, ni sus árboles intermedios.
Verificado con `git am` sobre `1ed4eb552b`: árbol **`27b9e1bcb6`**. Revisión regla 17: **APTO**.

- **El fallo:** la prueba de `0014` (EditorCommand de M158) usa `GetElementById("…")`. En la 156 ese ayudante está en
  `PageTestBase` (de la que hereda `EditingTestBase`), pero **no en `SimTest`**. Las tres llamadas de
  `EditingCommandSubframeTest` no compilan; la de `EditingCommandTest` sí compilaba.
- **El arreglo:** las cuatro llamadas pasan a `GetDocument().getElementById(AtomicString("…"))`, que existe en las dos
  bases y hace lo mismo. Cambiar también la de `EditingCommandTest` no hacía falta, pero no tiene efecto.
- **Alcance:** solo `editing_command_test.cc`, así que el navegador no cambia.
- **Para LOCAL:** `blink_unittests --gtest_filter='EditingCommand*'`. MOTOR dice que compila y pasa.

## `chromium/0003`: [M156] WebMemoryAggregator, *workers* dedicados de origen opaco (crbug 585386594)

8078 **`f733475b02`** (06-12; main `2b200f9447`; Change-Id `I237c96ef6f…`; *Pure-Cherry-Pick*). Aplica limpio; va como
commit con autor y fechas originales. Verificado con `git apply --cached` sobre `27b9e1bcb6`: árbol **`92bba7b5f9`**. Gravedad sin
publicar. Brave no toca `components/performance_manager/v8_memory`.

- **El fallo:** `AggregationPointVisitor::OnWorkerEntered()` daba por hecho que un *worker* dedicado tiene siempre el
  origen de su padre y tenía un `NOTREACHED()` para el caso `kCrossOriginAggregationPoint`. Un *worker* de origen opaco
  (URL `data:`, *worker* con CSP sandbox o anidado en uno) llega a ese caso, y el `NOTREACHED()` cierra el proceso del
  navegador al medir la memoria (`performance.measureUserAgentSpecificMemory()`).
- **El arreglo:** acepta los *workers* opacos cuyo origen precursor es el de su cliente y los cuenta como «origen cruzado
  agregado», sin enseñar su URL.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL:** `components_unittests --gtest_filter='WebMemoryAggregatorTest.*'` (nueva: `AggregateOpaqueOriginWorker`).

## `chromium/0004`: [M156] *Workers*, los identificadores de errores pendientes no caen en las claves reservadas (crbug 590795360)

8078 **`c0032d8835`** (06-12; main `ccef545a05`; Change-Id `Idb38d4bec7…`). **Adaptado:** el merge de la 8078 choca con
la fontanería de `SanitizeScriptErrors` que ya llevamos (de main `6da616e5ce`, en la 3.0.1/`0011` y la 3.1.5/`0026`). Por
eso el código es el del commit de main, que encaja con nuestro árbol, y las pruebas siguen al merge de la 8078: se
añaden `console_message.h` y `console_message_storage.h` a `dedicated_worker_test.cc`, como hace ese merge. Lleva autor y
fechas del merge 8078 y una nota en el mensaje. Verificado con `git apply --cached` sobre `92bba7b5f9`: árbol **`327640bdf6`**. Las
diferencias con el merge de la 8078 son solo el parámetro `SanitizeScriptErrors` de `ExceptionThrown()` y
`ReportException()`. Gravedad sin publicar.

- **El fallo:** `WorkerGlobalScope` guardaba los `ErrorEvent` pendientes en un `HeapHashMap` con clave `int` de 32 bits
  que crecía sin límite. Al dar la vuelta podía valer 0 o −1, que son las claves vacía y borrada de la tabla. Una entrada
  con esa clave no se recorre en el GC de Oilpan ni se encuentra después (uso tras liberar posible en el *renderer*).
- **El arreglo:** el mapa pasa a `DedicatedWorkerGlobalScope` con clave `uint64_t` en [1, UINT64_MAX − 1], saltando las
  que siguen ocupadas. Las entradas canceladas o huérfanas se borran en `ExceptionHandled()`. Se quita el parámetro
  `exception_id`, que no se usaba, de `ReportException()` de los *workers* compartidos y de servicio.
- **Alcance:** Mac y Linux, *renderer* (*workers* dedicados, compartidos y de servicio).
- **Para LOCAL:** `blink_unittests --gtest_filter='DedicatedWorkerTest.*'` (nuevas: `PendingErrorEventIdAdvancesPast32BitAndWrapsSafely`,
  `CanceledErrorEventClearedFromPendingErrorEvents` y `MissingWorkerObjectClearsPendingErrorEvents`).

## `chromium/0005`: [M156] Fetch, no se toca el *heap* de JS al terminar de cargar el cuerpo de una respuesta (crbug 589392172)

8078 **`291789f020`** (07-12; main `2ac7e7c337`; Change-Id `Ida38ae1949…`; *Pure-Cherry-Pick*). Aplica limpio; va como
commit con autor y fechas originales. Sustituye a la espera del M159 8154 `1e943c2c84`, que es idéntico. Verificado con
`git apply --cached` sobre `327640bdf6`: árbol **`d139b8244f`**. Gravedad sin publicar. Brave no toca `core/fetch`.

- **El fallo:** el cuerpo puede terminar de cargar con el contexto congelado (por ejemplo, en la caché de ida y vuelta).
  Entonces `json()` analizaba el cuerpo y rechazaba la promesa con un `SyntaxError` en el acto, y una carga fallida
  creaba un `TypeError` en el acto: los dos crean objetos JS en el contexto congelado. En un *worker* congelado dentro
  de una interrupción de V8, eso puede cambiar el *map* de un prototipo bajo código optimizado que sigue en la pila.
- **El arreglo:** las dos cosas pasan a una tarea del *task runner* de red, que se congela con el contexto.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL:** `blink_unittests --gtest_filter='ServiceWorkerResponseTest.JsonWaitsUntilUnfrozen'`.

## `chromium/0006`: [M156] *Workers*, los *binders* de `DedicatedWorkerHost` esperan a que empiece la carga del *script* (crbug 585386594)

8078 **`88bf7cf5e0`** (07-12; main `2aaf64039e`; Change-Id `I3b36d6407a…`). Mismo crbug que `0003`. Sustituye a la espera
del M159 8154 `f5678432e9`. Va con autor y fechas originales. **Un bloque de pruebas adaptado:** el de los `#include` de
`dedicated_worker_test.cc` no aplicaba porque ese fichero ya lleva `0004`; las siete cabeceras se añaden a mano, las
mismas del merge (lo dice una nota en el mensaje). El código, incluido `dedicated_worker_global_scope.cc` encima de
`0004`, aplica limpio. Verificado con `git apply --cached` sobre `d139b8244f`: árbol **`c919e6c40a`**. Gravedad sin
publicar. Brave sustituye `content/common/features.cc` por `chromium_src`, pero para cambiar valores por defecto de
otras banderas; la nueva bandera no se toca.

- **El fallo:** un *worker* dedicado podía pedir interfaces Mojo al navegador por `BrowserInterfaceBroker` antes de que
  `DidStartScriptLoad()` terminase. Además, un *worker* de URL `data:` u origen opaco podía conservar
  `is_isolated_context_` y Direct Sockets.
- **El arreglo:** el *broker* se envuelve en `DedicatedWorkerInterfaceBroker`, que exige `VerifyScriptLoadStarted()`
  (bandera `kVerifyScriptLoadStartedForDedicatedWorkerBinders`; para `DedicatedWorkerHostFactory`, siempre), y
  `DedicatedWorkerGlobalScope::Initialize()` quita el contexto aislado y Direct Sockets a esos *workers*.
- **Alcance:** Mac y Linux, proceso del navegador y *renderer*.
- **Para LOCAL:** `content_unittests --gtest_filter='DedicatedWorkerServiceImplTest.*'` y
  `blink_unittests --gtest_filter='DedicatedWorkerTest.*:DedicatedWorkerOpaqueOriginIsolationTest.*'` (junto con la de `0004`).

## `chromium/0007`: [M156] *Service workers*, tiempos de vida al enfocar un cliente (crbug 581368754)

8078 **`124a773b72`** (07-12; main `d45b3f26b7`; Change-Id `Ib6bcaa2d84…`; *Pure-Cherry-Pick*). Aplica limpio; va como
commit con autor y fechas originales. Su gemelo M159 es 8154 `0a061a72f4`. Verificado con `git apply --cached` sobre
`c919e6c40a`: árbol **`cc36aba8e4`**. Gravedad sin publicar. Brave no toca `service_worker_client_utils.cc`.

- **El fallo:** en `clients.focus()` y `openWindow()`, enfocar el marco o su vista, o activar el `WebContents`, puede
  disparar de forma síncrona avisos de foco, llamadas al método de entrada de la plataforma o *callbacks* del delegado
  que destruyan el `WebContents` o el `ServiceWorkerClient`; luego se seguía con objetos ya destruidos (uso tras
  liberar en el navegador).
- **El arreglo:** vigila esos objetos con `WeakPtr` en `FocusWindowClient()` y `DidOpenURL()` y, si alguno desaparece,
  devuelve `FocusError::CLIENT_NOT_FOUND`.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL:** `content_unittests --gtest_filter='*ServiceWorkerVersionTest.FocusClient*'` (pruebas parametrizadas).

## `chromium/0008`: [M156] `ResponseBodyLoader`, sin `OnStateChange()` reentrante (crbugs 589555669 y 589824263)

8078 **`c145bb65a9`** (07-12; main `2a777cfdf9`; Change-Id `I3d1b20b532…`). Aplica limpio; va como commit con autor y
fechas originales. Su gemelo M159 es 8154 `f9ebd36dd0`. Verificado con `git apply --cached` sobre `cc36aba8e4`: árbol
**`012c79fa59`**. Gravedad sin publicar. Brave no toca `platform/loader/fetch`.

- **El fallo:** `ResponseBodyLoader::OnStateChange()` y el de su `DelegatingBytesConsumer` podían ejecutarse de forma
  reentrante cuando un bucle de mensajes anidado corría durante un *callback* síncrono del cliente (por ejemplo, al
  congelar o reanudar un *worker*).
- **El arreglo:** protege `OnStateChange()` contra la reentrada, recuerda cuándo el cargador ha terminado para ignorar
  avisos posteriores, separa los trozos en `Buffer::DispatchChunk()` antes de avisar al dueño y exige que
  `DataPipeBytesConsumer::BeginRead()` no se reentre con una lectura en dos fases abierta.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL:** `blink_platform_unittests --gtest_filter='ResponseBodyLoader*'`.

## `chromium/0009`: [M156] CacheStorage, `cache_dir` del índice tiene que ser un UUID en minúsculas (crbug 577334550)

8078 **`5126cc44d1`** (07-12; main `c747910939`; Change-Id `I332c5a84b9…`). Aplica limpio; va como commit con autor y
fechas originales. Verificado con `git apply --cached` sobre `012c79fa59`: árbol **`69f7c1ceea`**. Gravedad sin
publicar. Brave no toca `content/browser/cache_storage`. No es ninguno de los dos CacheStorage pendientes (`6d6aa59c08`
y `d25d959`).

- **El fallo:** al leer el índice de CacheStorage solo se comprobaba que `cache_dir` existiera antes de añadirlo a la
  ruta con `AppendASCII()`. Chrome siempre lo genera como UUID, así que un índice manipulado en disco podía apuntar
  fuera del directorio de la caché.
- **El arreglo:** `ReadAndMigrateIndexInPool()` exige `base::Uuid::ParseLowercase(cache_dir).is_valid()` (si una
  entrada no vale, empieza con un índice vacío) y `LoadIndexDidReadIndex()` lo comprueba con `CHECK`.
- **Alcance:** Mac y Linux, proceso del navegador (*storage*).
- **Para LOCAL:** `content_unittests --gtest_filter='CacheStorageManagerTest.IndexInvalidCacheDirStartsFresh'`.

## `chromium/0010`–`0011`: [M156] *Workers*, no se desmonta un *worker* congelado dentro de una interrupción de V8 (crbugs 575891843 y 592893701)

8078 **`656cc0fd6c`** (07-12; main `13b112f613`; Change-Id `I797cb48b7e…`) y **`5602e2a9b4`** (07-12; main `9430b534c8`;
Change-Id `If5957d6165…`). El segundo corrige una regresión del primero (2 s de espera al navegar con un *worker* así), por
eso van juntos. Aplican limpio; van como commits con autor y fechas originales. Verificado con `git apply --cached` sobre
`69f7c1ceea`: árboles **`72f0fde7dd`** y **`d2d2eec245`**. Gravedad sin publicar. Brave no toca `core/workers/worker_thread*`.
Es el mismo problema de fondo que `0005` (escrituras en el *heap* dentro de una interrupción de V8).

- **El fallo:** un *worker* ocupado se pausa o congela con una interrupción de la API de V8, que ejecuta un bucle de
  mensajes anidado encima del *script* interrumpido. V8 puede atender esas interrupciones en puntos donde el código
  optimizado da por hecho que nadie escribe en el *heap*. Los pasos de cierre que se ejecutaban en ese bucle (tras
  `self.close()` o cuando `Terminate()` publicaba `PrepareForShutdownOnWorkerThread()`) destruían el contexto con el
  *script* interrumpido aún en la pila.
- **El arreglo (`0010`):** mientras el *worker* está pausado dentro de una interrupción, `DidProcessTask()` aplaza el
  final de la tarea (microtareas y `close()`), y `PrepareForShutdownOnWorkerThread()` solo sale del bucle anidado y deja
  el resto para cuando termine la tarea interrumpida. **`0011`:** en vez de esperar a la terminación forzosa a los 2 s,
  termina el *script* interrumpido en el acto; se para en la primera comprobación de pila al volver de la interrupción.
- **Alcance:** Mac y Linux, *renderer* (*workers*).
- **Para LOCAL:** `blink_unittests --gtest_filter='WorkerThreadTest.*'` (nuevas: `FreezeClosingScript`,
  `TerminateFrozenScriptThatFinishes`, `ResumeFrozenClosingScript` y `TerminateFrozenScriptSkipsMicrotasks`; solo se
  desactivan en Linux con TSan).

## `chromium/0012`: [M156] *Shared workers*, `ConnectToWorker()` vigila sus objetos alrededor de `AllowSharedWorker()` (crbug 591240684)

8078 **`17332eabe8`** (07-12; main `31b1bcdea5`; Change-Id `Ica5c091a28…`). Aplica limpio; va como commit con autor y
fechas originales. Su gemelo M159 es 8154 `d5ff281f77`. Verificado con `git apply --cached` sobre `d2d2eec245`: árbol
**`4d5d41d437`**. Gravedad sin publicar. Brave sustituye `shared_worker_host.{cc,h}` por `chromium_src` (para la
aleatorización de huellas), pero no `shared_worker_service_impl.*`, y sus macros no tocan lo que cambia aquí.

- **El fallo:** `ContentBrowserClient::AllowSharedWorker()` avisa a `PageSpecificContentSettings`, que puede actualizar de
  forma síncrona la barra de direcciones, mover el foco y provocar cambios o cierres de marco que destruyen el
  `RenderFrameHostImpl`, el `SharedWorkerConnectorImpl` o el propio `SharedWorkerServiceImpl` antes de volver (uso tras
  liberar en el navegador).
- **El arreglo:** `storage_key_override` pasa por valor, `ScriptLoadFailed()` pasa a ser estática y, tras
  `AllowSharedWorker()`, se comprueban el `WeakPtr` del servicio, el `WeakDocumentPtr` y el `GlobalRenderFrameHostId`.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL:** `content_unittests --gtest_filter='SharedWorkerServiceImplTest.*'` (nuevas: `AllowSharedWorker*`).

## `chromium/0013`: [M156] `CustomizeButtonsHandler`, sin uso tras liberar al abrir o cerrar el panel lateral (crbug 589895018)

8078 **`6fe8b46a41`** (07-12; main `f73dcc4e39`; Change-Id `I23875fc52b…`; *Pure-Cherry-Pick*). Aplica limpio; va como
commit con autor y fechas originales. Verificado con `git apply --cached` sobre `4d5d41d437`: árbol **`8296051160`**.
Gravedad sin publicar. Brave no toca `customize_buttons`. `weak_ptr_factory_` ya existe en la 156.

- **El fallo:** abrir o cerrar el panel lateral de «Personalizar Chrome» desde `SetCustomizeChromeSidePanelVisible()`
  podía destruir de forma síncrona el `WebContents` dueño del manejador, que seguía usándose después (uso tras liberar
  en el navegador).
- **El arreglo:** toma un `WeakPtr` antes y sale si el manejador ya no existe.
- **Alcance:** Mac y Linux, proceso del navegador; solo donde se use esa página interna (alcance probablemente menor en
  FlyWeb, que usa su propia página de nueva pestaña).
- **Para LOCAL:** `browser_tests --gtest_filter='*CustomizeButtonsHandlerBrowserTest.*SidePanelDestroysHandler*'`
  (pruebas parametrizadas).

## `chromium/0014`: [M156] *Ruby*, se conserva el *break token* al desbordar la línea (crbug 591937782)

8078 **`d3aab7de43`** (07-12; main `d3196b8474`; Change-Id `Id03ecd906d…`). Aplica limpio; va como commit con autor y
fechas originales. Sustituye a la espera del M159 8154 `b7c044ee69`, que es idéntico. Verificado con `git apply --cached`
sobre `8296051160`: árbol **`f26f04abb4`**. Gravedad sin publicar. Brave parchea `runtime_enabled_features.json5`, pero
sus bloques acaban hacia la línea 2816 y este entra hacia la 5514: no se pisan.

- **El fallo:** al tratar el desbordamiento de línea, reintentar una columna *ruby* partible después del principio de la
  línea podía partir la base sin acortarla. Sin otra oportunidad de corte anterior, el corte de línea seguía desde la
  mitad de la base, se perdía el *break token* del *ruby* y la anotación se maquetaba dos veces.
- **El arreglo:** se para la línea cuando el desbordamiento acaba en una columna *ruby* partida al final de la línea y se
  descartan los candidatos de corte viejos al rebobinar. Bandera de emergencia `RubyHandleOverflowBreakToken` (activa).
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL:** la prueba de choque WPT `css/css-ruby/crashtests/ruby-overflow-rewind-duplicate-annotation.html`.

## `chromium/0015`: [M156] *View transitions*, se limpia `::view-transition` si se sustituye `<html>` a mitad de la transición (crbug 591927059)

8078 **`cad7c791ce`** (07-12; main `c3b89124d9`; Change-Id `I41e7331135…`). Merge con notas de conflicto de la propia
rama M156 (mantiene `OriginatingElement()` y usa `scope_element` en `HasContainmentBoundary()`). El código aplica limpio.
**Un bloque de pruebas adaptado:** nuestra `view_transition_test.cc` ya lleva pruebas de parches anteriores al final,
así que las dos pruebas nuevas se añaden al final, tal cual (lo dice una nota en el mensaje). Los ayudantes que usan
existen en la 156. Va con autor y fechas originales. Su gemelo M159 es 8154 `3d2f4afd96`. Verificado con
`git apply --cached` sobre `f26f04abb4`: árbol **`b366ce588e`**. Gravedad sin publicar. Brave no toca `view_transition`.

- **El fallo:** `ViewTransitionStyleTracker` guardaba el `<html>` inicial. Si se sustituía `<html>` durante la
  transición, `::view-transition` se quedaba colgado del `<html>` nuevo al terminar, y la invalidación se hacía sobre
  el elemento viejo, ya separado del documento.
- **El arreglo:** no guarda el elemento raíz y vuelve a `documentElement()`; la comprobación de nulo de
  `InvalidateStyleAndCompositing()` solo protege `SetNeedsStyleRecalc()`.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL:** `blink_unittests --gtest_filter='*ViewTransitionTest.ReplaceDocumentElement*'` (pruebas parametrizadas).

## `chromium/0016`: [M156] *Triggers* de animación, el merge oficial que sustituye a `siguiente-4/chromium/0024` (crbug 584278375) — **solo pruebas**

8078 **`763022cbc3`** (07-12; main `d0465f127f`; Change-Id `I019ef007ae…`). Es el merge M156 que esperaba
`siguiente-4/chromium/0024` (adaptado a mano desde el M159 8154 `cc99242d`). **Sustitución anotada:** su bloque de
`document_animations.cc` es idéntico al de `0024`, que ya está en el árbol (comprobado con `git apply --check -R`), así
que se deja fuera con `git am --exclude` y lo dice una nota en el mensaje. Este parche trae el resto del merge:
`GetTriggersForTesting()` en `document_animations.h` y la prueba de regresión, que `0024` dejó fuera. Las API que usa la
prueba (`TimelineTrigger(TimelineTriggerRangeList*)`, `CreateCompositorTrigger()` virtual, `UpdateBehaviorMap()`,
`AddAnimationTrigger()`) existen en la 156; `document_animations_test.cc` ya está en la lista de pruebas de
`core/animation/build.gni`. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `b366ce588e`:
árbol **`887c8dd9af`**. Gravedad sin publicar. Brave no parchea ni sustituye estos ficheros.

- **El fallo (ya arreglado por `0024`):** al crear el *trigger* en el compositor se puede recalcular el estilo y crear
  *triggers* nuevos dentro del conjunto que se está recorriendo: uso tras liberar.
- **Alcance:** no cambia el binario del navegador; solo `blink_unittests`.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='DocumentAnimationsTest.UpdateCompositorAnimationTriggersAllowsTriggerAdditionDuringUpdate'`.

## `chromium/0017`: [M156] Pantalla completa, los *popovers* se ocultan después de añadir el elemento a la capa superior (crbug 591946354)

8078 **`24b203d6cc`** (07-12; main `b1bfc0c667`; Change-Id `I17a3d7a271…`). Sustituye a la espera del M159 8154
`e82aa398cb` (sale de «Pendientes»); el código es idéntico y solo cambia la prueba, que en la 156 busca los elementos con
`main_doc.getElementById()`. Aplica limpio, con su prueba, su WPT y el alta de `fullscreen_test.cc` en
`core/fullscreen/build.gni`. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `887c8dd9af`:
árbol **`d7b9749ef6`**. Gravedad sin publicar. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `GoFullscreen()` llamaba a `HideAllPopoversUntil()`, que lanza `beforetoggle` de forma síncrona, antes de
  añadir el elemento a la capa superior. Desde ese evento, el *script* podía mover el elemento a otro documento (un
  *iframe*), y acababa en la capa superior del documento viejo.
- **El arreglo:** `HideAllPopoversUntil()` pasa al final de `GoFullscreen()`, como en `HTMLDialogElement::showModal()`;
  si `beforetoggle` mueve o quita el elemento, `Fullscreen::ElementRemoved()` sale de pantalla completa limpiamente.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='FullscreenTest.MoveTargetToIframeInPopoverBeforetoggle'`
  y la WPT `external/wpt/fullscreen/api/element-request-fullscreen-and-remove-in-beforetoggle.tentative.html`.

## `chromium/0018`: [M156] Presentation API, sin uso tras liberar en `PresentationAvailabilityState` (crbug 586152802)

8078 **`91aaab738b`** (07-12; main `5d622427d6`; Change-Id `Ifb4c484ffd…`; *Pure-Cherry-Pick*). No estaba en el corpus.
Aplica limpio. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `d7b9749ef6`: árbol
**`e40cab4164`**. Gravedad sin publicar. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `PresentationAvailabilityState` guardaba un puntero crudo al `PresentationService` del `HeapMojoRemote`
  de `PresentationController`. Al resolver una promesa o lanzar un evento en `UpdateAvailability()`, el *script* podía
  separar el *frame*; `ContextDestroyed()` reiniciaba el *remote* y `MaybeStopListeningToURL()` usaba el puntero ya
  liberado.
- **El arreglo:** guarda el `PresentationController` y pide el servicio con el nuevo
  `GetPresentationServicePtr()`, que devuelve `nullptr` con el contexto destruido; `UpdateAvailability()` vuelve a
  comprobarlo tras cada *callback* y limpia la escucha con `ClearListeners()`. Las pruebas nuevas llegan en un CL
  aparte; este solo adapta las existentes al constructor nuevo.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='PresentationAvailabilityStateTest.*'`.

## `chromium/0019`: [M156] Entrada, sin uso tras liberar ni punteros colgantes al repartir eventos de ratón (crbug 592265120)

8078 **`b8d1bed007`** (07-12; main `4801122fe3`; Change-Id `Id989bd0b0d…`). Sustituye a la espera del M159 8154
`0c3cd0867a` (sale de «Pendientes»). El merge M156 aplica entero, también el bloque de la prueba que fallaba con el M159.
Va con autor y fechas originales. Verificado con `git apply --cached` sobre `e40cab4164`: árbol **`1b3ec2d645`**.
Gravedad sin publicar. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** en el proceso del navegador, el reparto síncrono de un evento de ratón podía destruir el *router*, la
  vista raíz o la vista destino a mitad de camino, y se seguían usando.
- **El arreglo:** `RenderWidgetHostInputEventRouter` y `RenderWidgetTargeter` los vigilan con `WeakPtr` y
  `ScopedInputDispatchPins`, limpian los punteros crudos del resultado del *hit test* antes de repartir y comprueban que
  siguen vivos antes de seguir vaciando la cola o de actualizar el cursor.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='RenderWidgetHostInputEventRouterTest.*'` (siete
  pruebas nuevas, entre ellas `SendMouseEnterOrLeaveDestroysRootView` y `MouseUpCaptureReleaseDestroysHitTestView`).

## `chromium/0020`: [M156] PWA, cierre síncrono del diálogo de instalación (crbug 584656604)

8078 **`61a0fa9205`** (07-12; main `53a8bfa013`; Change-Id `Ib7e8040db5…`). Sustituye a la espera del M159 8154
`08892fdf2b` (sale de «Pendientes»), que no aplicaba en la 156: el merge M156 viene ya adaptado a nuestro
`web_app_install_flow_dialog_delegate.cc` y aplica limpio, con su prueba. Va con autor y fechas originales. Verificado
con `git apply --cached` sobre `1b3ec2d645`: árbol **`03e98266c9`**. Gravedad sin publicar. Brave no parchea ni
sustituye estos ficheros.

- **El fallo:** si el *callback* de aceptación de la instalación fallaba de forma síncrona, cerraba el diálogo y
  `AdvanceToNextStepOrClose()` usaba el delegado ya destruido (uso tras liberar en el navegador).
- **Alcance:** Mac y Linux, proceso del navegador (instalación de apps web).
- **Para LOCAL y D8-LINUX:** `browser_tests --gtest_filter='*WebAppInstallDialogClosedTest.SynchronousInstall*'`
  (pruebas parametrizadas).

## `chromium/0021`: [M156] Pantalla completa, los `WeakPtr` se toman antes de enfocar o activar la ventana (crbug 591405838)

8078 **`26e1abb5a3`** (07-12; main `3b782e2d16`; Change-Id `I77c20de627…`; *Pure-Cherry-Pick*). Sustituye a la espera
del M159 8154 `c4c953be4b` (sale de «Pendientes»). Las líneas cambiadas son las mismas que las del M159; el merge M156
trae el contexto de la prueba de la 156 y aplica entero. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `03e98266c9`: árbol **`06d3da53f6`**. Gravedad sin publicar. Brave parchea
`render_frame_host_impl.cc` y `web_contents_impl.cc` (y sustituye el primero con `chromium_src`), pero en otras
funciones (`ComputeIsolationInfoInternal()`, `CreateNewWindow()`); no se solapan.

- **El fallo:** `RenderFrameHostImpl::EnterFullscreen()` y `WebContentsImpl::EnterFullscreenMode()` tomaban sus
  `WeakPtr` después de `Focus()` y `Activate()`, que avisan en el acto a los observadores de activación; ese código
  puede cerrar el `WebContents` (en el crbug, una ventana PiP de documento que se cierra sola) y luego se usaba el
  `RenderFrameHostImpl` liberado.
- **El arreglo:** toma los `WeakPtr` antes de `Focus()` y `Activate()` y sale si ya no existen.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='WebContentsImplTest.EnterFullscreenDestroyedDuring*'`.

## `chromium/0022`: [M156] FileChooser, sin uso tras liberar con una desconexión Mojo reentrante (crbug 589865723)

8078 **`6375eb633e`** (07-12; main `f6cb8d42f5`; Change-Id `Iac57a5496f…`; *Pure-Cherry-Pick*). Sustituye a la espera
del M159 8154 `d4f2329358` (sale de «Pendientes»). Aplica limpio, con su prueba. Va con autor y fechas originales.
Verificado con `git apply --cached` sobre `06d3da53f6`: árbol **`ed175ee604`**. Gravedad sin publicar. Brave no parchea
ni sustituye estos ficheros.

- **El fallo:** los *callbacks* Mojo de `FileChooser` usaban `Unretained(this)` con `AddRef()`/`Release()` a mano, y un
  bucle anidado podía llamar a `DidCloseChooser()` en mitad del reparto síncrono de `DidChooseFiles()`.
- **El arreglo:** `RetainedRef(this)` en los *callbacks*, y `file_chooser_` se limpia antes del reparto síncrono.
- **Alcance:** Mac y Linux, *renderer* (`<input type=file>`).
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='FileInputTypeTest.DisconnectDuring*'`.

## `chromium/0023`: [M156] Blink, `TaskAttributionId` pasa a 64 bits (crbug 592597760)

8078 **`330d6cf2c0`** (07-12; main `9661ecb88c`; Change-Id del merge `I41255039d5…`). Sustituye a la espera del M159
8154 `b315cbd87b` (sale de «Pendientes»). Aplica limpio, con su prueba. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `ed175ee604`: árbol **`979a6cb93c`**. Gravedad sin publicar. Brave no parchea ni sustituye
estos ficheros.

- **El fallo:** el contador de 32 bits de `TaskAttributionId` podía dar la vuelta o caer en los valores centinela de
  `HashMap` (vacío y borrado) que usa el mapa de tareas pendientes de `MessagePort`.
- **El arreglo:** el identificador y su tipo Mojo pasan a 64 bits; solo valen los positivos con signo, y se comprueba al
  asignarlos, al deserializarlos y al indexar las tareas de `MessagePort`.
- **Alcance:** Mac y Linux, *renderer* y el límite Mojo.
- **Para LOCAL y D8-LINUX:** `blink_common_unittests --gtest_filter='TaskAttributionIdMojomTraitsTest.*'`.

## `chromium/0024`: [M156] Apps web, `ManifestUrlChanged()` resiste que se destruya su *host* (crbug 591378380)

8078 **`3723de2105`** (07-12; main `c89d205150`; Change-Id `Ibdf25ea2f5…`). Sustituye a la espera del M159 8154
`34e2f79fa7` (sale de «Pendientes»); el merge M156 trae la prueba de navegador adaptada a la 156 y aplica entero. Va con
autor y fechas originales. Verificado con `git apply --cached` sobre `979a6cb93c`: árbol **`0dcd7c1680`**. Gravedad
sin publicar. Brave parchea `web_contents_impl.cc` en `CreateNewWindow()`, lejos de estos bloques.

- **El fallo:** `PageImpl::UpdateManifestUrl()` avisa en el acto a los observadores; si uno navega, el
  `ManifestManagerHost` se destruía y se seguía usando, y `WebContentsImpl::OnManifestUrlChanged()` seguía recorriendo
  observadores con un `RenderFrameHost*` colgante.
- **El arreglo:** `WeakPtr` del *host* alrededor de `UpdateManifestUrl()`, y un aviso nuevo
  `NotifyDidUpdateWebManifestURL()` que deja de avisar si la página se destruye o deja de ser la principal.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests --gtest_filter='ManifestBrowserTest.ManifestUrlChanged_*'`.

## `chromium/0025`: [M156] Formularios, `<fieldset>` deja de quitar el foco de forma síncrona (crbug 591240690)

8078 **`c30e568d61`** (07-12; main `f47429fe36`; Change-Id `I743f670972…`). Sustituye a la espera del M159 8154
`bed66dbbe1` (sale de «Pendientes»); el merge M156 aplica entero. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `0dcd7c1680`: árbol **`8898023668`**. Gravedad sin publicar. Añade la bandera
`AvoidSynchronousBlurOnFieldsetChange` (`stable`) en `runtime_enabled_features.json5` hacia la línea 853. Brave parchea
ese fichero, pero sus bloques más cercanos están en las líneas 568 y 1383, así que no se solapan.

- **El fallo:** `HTMLFieldSetElement::DisabledAttributeChanged()` y `ChildrenChanged()` llamaban a `blur()` en mitad de
  una mutación del DOM, lo que podía actualizar el estilo y el árbol de *layout* a destiempo.
- **El arreglo:** con la bandera activa, el foco se corrige de forma asíncrona al pintar (regla de *focus fixup* de
  HTML). Quita una prueba interna que dependía del `blur()` síncrono y ajusta otras dos.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** las WPT de `external/wpt/html/semantics/forms/the-fieldset-element/` (entre ellas
  `remove-child-with-focused-disabled-legend-control-crash.html`) y
  `blink_unittests --gtest_filter='InsertTextCommandTest.*:ReplaceSelectionCommandTest.*'`.

## `chromium/0026`: [M156] `LocalFrameView`, no se toca `plugins_` mientras se recorre (crbug 591965513)

8078 **`5c4453d6c2`** (07-12; main `6d509a19a5`; Change-Id `I7ca6ec1502…`). No estaba en el corpus. Aplica limpio, con su
prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `8898023668`: árbol
**`f8e4923035`**. Gravedad sin publicar. Añade la bandera `LocalFrameViewCheckPluginsIteration` (`stable`) en
`runtime_enabled_features.json5` hacia la línea 4027; los bloques de Brave más cercanos están en las líneas 3913 y 4286,
así que no se solapan.

- **El fallo:** durante `UpdateStyleAndLayoutIfNeededRecursive()`, un recálculo perezoso de la asignación de *slots*
  podía quitar un *plugin* (`RemovePlugin()`) y rehacer la tabla `plugins_` bajo el iterador activo (uso tras liberar).
- **El arreglo:** `ForAllPlugins()` lleva la cuenta de los recorridos activos y `AddPlugin()`/`RemovePlugin()` hacen
  `CHECK` si se llaman en mitad de uno (cierre controlado en vez de memoria corrupta); con la bandera apagada se recorre
  una copia.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='LocalFrameViewDeathTest.*:LocalFrameViewTest.PluginsMutationUsesSnapshotWhenKillSwitchDisabled'`.

## `chromium/0027`: [M156] BFCache, los bytes en búfer se cuentan con RAII en los *loaders* (crbug 590196192)

8078 **`9f3bdf9901`** (07-12; main `46e107ae57`; Change-Id `I5b2a623300…`); es la etiqueta **156.0.8078.149**. No estaba
en el corpus. Cambio grande (30 ficheros: *loaders* de `platform/loader/fetch`, `LocalDOMWindow`, `LocalFrame`,
`DedicatedWorkerGlobalScope`), pero aplica limpio sobre la serie, también encima de `0004`–`0011` (*workers*) y de
`0008` (`ResponseBodyLoader` reentrante). Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`f8e4923035`: árbol **`052bf5669e`**. Gravedad sin publicar. Brave sustituye `local_dom_window.{cc,h}` y
`local_frame.{cc,h}` con `chromium_src` y parchea `local_dom_window.cc`, pero sus macros (`outerHeight`, `screenX`,
`ScriptEnabled`, `CopyImageAtViewportPoint`…) y su bloque (`CanExecuteScripts()`, línea 497) no tocan lo que cambia
aquí; ningún `chromium_src` ni parche de Brave en `third_party/blink` usa las funciones que se quitan
(`DidBufferLoadWhileInBackForwardCache()` y compañía).

- **El fallo:** la cuenta de bytes en búfer de una página en la BFCache se llevaba a mano en varios sitios (por *frame*,
  por *worker* y en todo el proceso) y no siempre se devolvía al cancelar, abortar o destruir el *loader*.
- **El arreglo:** `BackForwardCacheBufferLimitTracker::ScopedBufferedBytes`, guardado en cada dueño del búfer
  (`MojoURLLoaderClient`, `BackgroundURLLoader::Context`, `ResponseBodyLoader`), devuelve la cuenta él solo.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_platform_unittests --gtest_filter='ResponseBodyLoaderTest.BackForwardCache*:BackgroundResourceFecherTest.BufferIncoming*'`
  (el nombre `Fecher` es el de la prueba original) y las pruebas modificadas de `MojoURLLoaderClient*`,
  `ResourceRequestSender*` y `URLLoader*`.

## `chromium/0028`: [M156] Web Bluetooth, sin reentrada al destruir `WebBluetoothServiceImpl` (crbug 590071820)

8078 **`833700bae3`** (08-12; main `158a12beda`; Change-Id `I5f063049dc…`). No estaba en el corpus. Aplica limpio, con su
prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `052bf5669e`: árbol
**`f1ebc49f04`**. Gravedad sin publicar. Brave no parchea `web_bluetooth_service_impl.cc`; sus `chromium_src` de
Bluetooth son los controladores del selector (`components/permissions/bluetooth_*_controller`), que no cambian aquí.

- **El fallo:** al destruirse `WebBluetoothServiceImpl`, cerrar el selector o el aviso de escaneo podía disparar
  observadores de `WebContents` o del `BluetoothDelegate` que volvían a entrar en el servicio a medio destruir.
- **El arreglo:** el destructor da de baja esos observadores antes de destruir los miembros.
- **Alcance:** Mac y Linux, proceso del navegador (Web Bluetooth).
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='WebBluetoothServiceImplTest.*DuringDestruction'`.

## `chromium/0029`: [M156] CacheStorage, los *blobs* dejan de leer los datos laterales cuando se sobrescriben en el sitio (crbugs 589800509 y 585751738)

8078 **`545962be51`** (08-12; main `2979c2c3c3`; Change-Id `I7e4c9a21b8…`). Sustituye a la espera del M159 8154
`6d6aa59c08` (sale de «Pendientes»), cuyo bloque de `PutWriteBlobToCache()` no aplicaba en la 156; el merge M156 viene
adaptado y aplica entero, con su prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`f1ebc49f04`: árbol **`41dddcc4e7`**. Gravedad sin publicar. Brave no toca `content/browser/cache_storage`.

- **El fallo:** una respuesta de `match()` lee el cuerpo y los datos laterales más tarde, con el tamaño que tenían al
  hacer `match()`. `WriteSideData()` sobrescribía la entrada en el sitio, así que el *blob* podía leer un trozo truncado o
  mezclado; V8 se fía de la caché de código que lee de CacheStorage, de modo que una página podía hacer que el
  *renderer* deserializase una caché de código corrupta.
- **El arreglo:** antes de sobrescribir, corta la lectura de datos laterales de todos los *blobs* de esa entrada, y
  `Put()` sobre una entrada existente la descarta y crea una nueva.
- **Alcance:** Mac y Linux, proceso del navegador (*storage*) y *renderer*.
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='*CacheStorageCacheTestP.WriteSideData*:*CacheStorageCacheTestP.PutReopeningEntryKeepsReplacedEntryReadable*'`
  (pruebas parametrizadas).

## `chromium/0030`: [M156] `RenderProcessGone()` resiste que se borre su propio `RenderFrameHost` (crbug 590106540)

8078 **`f715d1153d`** (08-12; main `1b2a0b68b2`; Change-Id `I8c660f340b…`). No estaba en el corpus. Aplica limpio, con
su prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `41dddcc4e7`: árbol
**`675b6c1a2a`**. Gravedad sin publicar. Brave parchea y sustituye `render_frame_host_impl.cc`, pero en
`ComputeIsolationInfoInternal()`, `CreateNewWindow()` y `BindTrustTokenQueryAnswerer`, lejos de estos bloques (líneas
4515–4622, 4959 y 19344).

- **El fallo:** si un `RenderFrameHost` especulativo con una navegación pendiente perdía su proceso,
  `ResetOwnedNavigationRequests()` podía soltar la última `SiteInstance`, cerrar el proceso, expulsar de la BFCache la
  página que se iba a restaurar y descartar ese mismo `RenderFrameHost`; `RenderProcessGone()` seguía usándolo.
- **El arreglo:** `WeakPtr` en `RenderProcessGone()` y salida temprana tras cada llamada que ejecuta observadores o
  *callbacks*.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests --gtest_filter='BackForwardCacheBrowserTest.EvictDuringRestoreDiscardsDyingSpeculativeRFHSafely'`.

## `chromium/0031`: [M156] BFCache, los parámetros de *commit* se validan en `CommitPageActivation()` (crbugs 590071824 y 590106544)

8078 **`354501180f`** (08-12; main `604cada33e`; Change-Id `I0e8264e196…`). No estaba en el corpus. Aplica limpio, con
sus pruebas. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `675b6c1a2a`: árbol
**`e24298ff36`**. Gravedad sin publicar. Brave parchea y sustituye `navigation_request.cc` (sin macros) y
`render_frame_host_impl.h` (macros `CopyImageAt`, `embedding_token_`, `BindTrustTokenQueryAnswerer`), pero sus bloques
(4007, 6052, 6176 y 6859) no se solapan con los del merge (2413, 7540 y 7711) y el merge no toca esas macros.

- **El fallo:** al restaurar una página de la BFCache, el `RenderFrameHost` principal pasaba a
  `speculative_render_frame_host_` antes de validar los parámetros de *commit*; si la validación fallaba, la página se
  quedaba ahí con sus documentos hasta que el proceso moría en una tarea posterior, rompiendo invariantes.
- **El arreglo:** valida una copia de los parámetros al principio de `CommitPageActivation()`; si falla, cancela la
  navegación (`kFailedSecurityCheck`) y expulsa la entrada de la caché antes de que entre en
  `speculative_render_frame_host_`.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests --gtest_filter='BackForwardCacheBrowserTest.FailedRestore*:HighCacheSizeBackForwardCacheBrowserTest.FailedRestoreValidationWithEvictionOfOtherCachedPage'`.

## `chromium/0032`: [M156] `RenderProcessHostIsReadyObserver` se borra antes de ejecutar su tarea (crbug 589891956)

8078 **`916e09ab40`** (08-12; main `12f5e29455`; Change-Id `I2db36a49fc…`). Sustituye a la espera del M159 8154
`d526109377` (sale de «Pendientes»). **Un bloque de pruebas adaptado:** el último bloque de
`render_process_host_browsertest.cc` (las pruebas nuevas al final del fichero) no aplicaba porque en la 156 el fichero
termina con otra prueba; se han añadido tal cual antes del cierre de `namespace content` (lo dice una nota en el
mensaje). El código aplica limpio. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`e24298ff36`: árbol **`5bf9f1a160`**. Gravedad sin publicar. Brave no parchea `render_process_host_impl.cc`.

- **El fallo:** `RenderProcessHostIsReadyObserver::CallTask()` ejecutaba la tarea antes de borrarse; si la tarea
  destruía el `RenderProcessHost`, el observador se borraba dos veces.
- **El arreglo:** el observador se borra antes de ejecutar la tarea.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests --gtest_filter='RenderProcessHostUnitTest.PostTaskWhenProcessIsReadyCleanupDuringTask'`
  y `content_browsertests --gtest_filter='RenderProcessHostTestBase.EarlySwapCrashedFrameInRenderViewReady'`.

## `chromium/0033`: [M156] Gamepad, tamaño mínimo de los informes de salida de los mandos de Switch (crbug 589385544)

8078 **`ab4f563400`** (08-12; main `5b89d44620`; Change-Id `I94fb09919a…`; *Pure-Cherry-Pick*). Sustituye a la espera
del M159 8154 `4c4f4f87de` (sale de «Pendientes»). Aplica limpio sobre la serie, con su prueba. Va con autor y fechas
originales. Verificado con `git apply --cached` sobre `5bf9f1a160`: árbol **`498f0a894c`**. Gravedad sin publicar.
Brave solo parchea `game_controller_data_fetcher_mac.mm`, otro fichero.

- **El fallo:** sin descripción pública; por las pruebas, `NintendoController` aceptaba dispositivos con un informe de
  salida más corto que el mínimo.
- **El arreglo:** `Create()` rechaza los tamaños de informe de salida por debajo del mínimo.
- **Alcance:** Mac y Linux, servicio de dispositivos (mandos HID).
- **Para LOCAL y D8-LINUX:** `device_unittests --gtest_filter='NintendoControllerTest.*OutputReportSizes'`.

## `chromium/0034`: [M156] BFCache, `MojoURLLoaderClient::BodyBuffer` se pausa en vez de tirar trozos (crbug 590196192)

8078 **`8ce1b24355`** (08-12; main `02a709af1e`; Change-Id `I48a7929a51…`). Continúa `0027` (mismo crbug). No estaba en el
corpus. Aplica limpio encima de `0027`, con sus pruebas. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `498f0a894c`: árbol **`3a61ca1af5`**. Gravedad sin publicar. Brave no toca
`mojo_url_loader_client.cc`.

- **El fallo:** al pasar el límite de búfer de la BFCache, `BodyBuffer` descartaba trozos del cuerpo y el *loader* podía
  desmontarse antes de vaciar lo que tenía.
- **El arreglo:** con la bandera `kPauseBodyBufferOnBackForwardCacheLimitExceeded` (activa), deja de leer del *pipe* sin
  tirar datos y retrasa `OnComplete(net::OK)` hasta vaciar el búfer.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_platform_unittests --gtest_filter='*WebMojoURLLoaderClientTest.DeferredWithBackForwardCache*:BackgroundResourceFecherTest.BufferIncomingExceedLimitThenResumePreservesFullBody'`.

## `chromium/0035`: [M156] Web Serial, `Flush()` y la E/S del *data pipe* en `BluetoothSerialPortImpl` (crbug 585117773)

8078 **`6ed8547ad5`** (08-12; main `d6a8b2bc32`; Change-Id `I242389c8e8…`; *Pure-Cherry-Pick*, idéntico al M159). Sustituye a
la espera del M159 8154 `8f7fd4840b` (sale de «Pendientes»). Aplica limpio, con su prueba. Va con autor y fechas
originales. Verificado con `git apply --cached` sobre `3a61ca1af5`: árbol **`73c3918065`**. Gravedad sin publicar.
Brave no toca `services/device/serial`.

- **El fallo:** sin descripción pública; `Flush()` y la lectura y escritura del *data pipe* de los puertos serie por
  Bluetooth no manejaban bien los *pipes* llenos, vacíos o cerrados a mitad de operación.
- **Alcance:** Mac y Linux, servicio de dispositivos.
- **Para LOCAL y D8-LINUX:** `services_unittests --gtest_filter='BluetoothSerialPortImplTest.*'`.

## `chromium/0036`: [M156] `ResourceFetcher`, copia de los conjuntos de imágenes antes de recorrerlos (crbug 576850257)

8078 **`89c848e642`** (08-12; main `cdaf43b7de`; Change-Id `I6f6968c939…`). No estaba en el corpus. Aplica limpio, con su
prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `73c3918065`: árbol
**`ac26b9031d`**. Gravedad sin publicar. Brave sustituye `resource_fetcher.{cc,h}` con `chromium_src`, pero sus macros
(`DefaultCacheIdentifier`, `HandleLoaderError`) no tocan estas funciones.

- **El fallo:** `UpdateImagePrioritiesAndSpeculativeDecodes()` y `ReloadImagesIfNotDeferred()` recorrían
  `not_loaded_image_resources_` y `speculative_decode_candidate_images_` mientras los observadores o las cargas nuevas
  podían pedir imágenes de forma síncrona y cambiar esos conjuntos (iterador invalidado).
- **El arreglo:** recorre una copia (`HeapVector`) de cada conjunto.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_platform_unittests --gtest_filter='*ResourceFetcherTest.UpdateImagePrioritiesWithAdditionalRequests*'`
  (prueba parametrizada).

## `chromium/0037`: [M156] *Shared workers*, congelado estricto de los *loaders* (crbug 590196192)

8078 **`35edd027b6`** (08-12; main `c103437d5f`; Change-Id `I2df27f6928…`). Tercera pieza del crbug de `0027` y `0034`. No
estaba en el corpus. Aplica limpio encima de nuestros parches de *workers*, con su prueba. Va con autor y fechas
originales. Verificado con `git apply --cached` sobre `ac26b9031d`: árbol **`bd7b1e0b48`**. Gravedad sin publicar. Brave
solo sustituye `shared_worker_content_settings_proxy.{cc,h}`, otros ficheros.

- **El fallo:** `WebSharedWorkerImpl::Freeze()` congelaba los hilos como si estuvieran en la BFCache
  (`LoaderFreezeMode::kBufferIncoming`), aunque `SharedWorkerGlobalScope` no lleva la cuenta del límite de búfer ni
  sabe expulsarse: podía acumular datos sin límite.
- **El arreglo:** con la bandera `kStrictFreezeSharedWorker` (activa), los *shared workers* se congelan con
  aplazamiento estricto de los *loaders*.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='WebSharedWorkerMixedContentUseCounterTest.*'` (incluye
  `FreezeUsesStrictLoaderFreezeModeAndResumeRestoresExecution`).

## `chromium/0038`: [M156] CSS, las referencias locales de `mask-image` dependen del ámbito del árbol (crbug 591913153)

8078 **`c4b5c2ce0d`** (08-12; main `b8888f6760`; Change-Id `I9ec8175074…`; bugs 593676927 y 591913153). No estaba en el
corpus. El diff de main no aplica en la prueba unitaria (otros `#include` de cabecera), pero el del merge de la 8078 aplica
limpio y cambia exactamente las mismas líneas. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`bd7b1e0b48`: árbol **`f9959cf8ba`**. Gravedad sin publicar. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** las referencias locales de `mask-image` (`url(#m)`) se resuelven contra el ámbito del árbol del que sale
  la regla (`OriginatingTreeScope()`), pero el estilo calculado no se marcaba como dependiente de ese ámbito; con la caché
  de propiedades (`MatchedPropertiesCache`) podía compartirse entre el documento y un *shadow DOM* y apuntar a la máscara
  equivocada.
- **El arreglo:** `StyleResolverState::GetStyleImage()` llama a `SetHasTreeScopedReference()` para los `mask-image`
  locales, como ya hacía `GetSVGResource()`.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.LocalMaskImageNotSharedAcrossTreeScopes'`
  y las WPT `css/css-masking/crashtests/mask-image-local-mask-shadow-dom-crash.html` y
  `css/css-masking/mask-image/mask-image-url-local-mask-shadow-dom.html`.

## `chromium/0039`: [M156] DOM, `ParserRemoveChild()` comparte la lógica de `RemoveChild()` (crbug 593211514)

8078 **`912ca7ff1f`** (08-12; main `3d6e67b274`; Change-Id `I6a152baa9a…`; bugs 593916714 y 593211514). Es el merge M156 que
esperaba en «Pendientes» la 8154 `2c03dff4ff` (su versión M159 no aplicaba en la 156); sale de ahí. Aplica limpio, con su
WPT. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `f9959cf8ba`: árbol **`eee3dce1a5`**.
Gravedad sin publicar. Brave no parchea `container_node.{cc,h}`.

- **El fallo:** `ContainerNode::ParserRemoveChild()` duplicaba `RemoveChild()` pero se saltaba pasos previos
  (`RemoveFocusedElementOfSubtree()`, `WillRemoveChild()` con `NodeWillBeRemoved()` y el aviso a `DisplayLockContext`, y el
  `CHECK(IsInParentChildList())`). Las retiradas del analizador (p. ej. el algoritmo de la «agencia de adopción» de HTML)
  dejaban estado viejo en la selección, los `Range`, los `NodeIterator`, la asignación de *slots*, el `StyleEngine`, el
  `EventHandler` y el foco.
- **El arreglo:** las dos funciones comparten la lógica de retirada.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** la WPT `html/syntax/parsing/adoption-agency-remove-steps.html`.

## `chromium/0040`: [M156] Permisos, `PermissionPromptBubble::ShowBubble()` vigilado alrededor de `Show()` (crbug 589392169)

8078 **`7c2149430e`** (08-12; main `5f43a4d97c`; Change-Id `Ib3e2d14ab7…`; bugs 592896428 y 589392169). No estaba en el
corpus. Aplica limpio, con su prueba. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`eee3dce1a5`: árbol **`080c58c2fd`**. Gravedad sin publicar. Brave sustituye `permission_prompt_bubble_base_view.{cc,h}`
(`chromium_src` y un `.patch`), pero este merge toca `permission_prompt_bubble.{cc,h}` y solo añade una prueba al
*browsertest* de la vista base.

- **El fallo (uso tras liberar):** dentro de `ShowBubble()`, `prompt_bubble->Show()` podía activar, enfocar o cambiar de
  pestaña de forma síncrona (p. ej. al restaurar el foco en una vista dividida) y destruir el `PermissionPromptBubble`
  mientras `ShowBubble()` seguía en la pila.
- **El arreglo:** un `WeakPtr` alrededor de `Show()`; la burbuja y el *widget* se vuelven a leer del *tracker* antes de
  observar el *widget*; `parent_was_visible_when_activation_changed_` se inicializa y `CleanUpPromptBubble()` comprueba
  el *widget* nulo.
- **Alcance:** Mac y Linux, navegador.
- **Para LOCAL y D8-LINUX:** `browser_tests --gtest_filter='PermissionPromptBubbleBaseViewBrowserTest.ShowBubbleDoesNotUafWhenTabSwitchesDuringShow'`.

## `chromium/0041`: [M156] Navegación, `NavigationRequest` vigilado alrededor de `AddOrUpdateFrameEntry()` (crbug 590077502)

8078 **`494e1e066f`** (08-12; main `d92260059e`; Change-Id `I8fd4946428…`; bugs 593916682 y 590077502). Es el merge M156
que esperaba en «Pendientes» la 8154 `9309aa081c`; sale de ahí. Aplica limpio, con su prueba. Va con autor y fechas
originales. Verificado con `git apply --cached` sobre `080c58c2fd`: árbol **`f10783da78`**. Gravedad sin publicar. Brave
parchea `navigation_request.cc` (bloques en 4007, 6052, 6176 y 6859) y lo envuelve en `chromium_src` (sin macros); el
bloque del merge está en 5604, sin solaparse.

- **El fallo (uso tras liberar):** en `SelectFrameHostForOnResponseStarted()`, sustituir la entrada raíz de una
  `NavigationEntry` sin sitio podía soltar la última `SiteInstance` de un grupo, cerrar el proceso y expulsar de la BFCache
  la página que se estaba restaurando, destruyendo en el acto la `NavigationRequest` en curso.
- **El arreglo:** un `WeakPtr` a `this` alrededor de `AddOrUpdateFrameEntry()` y de la destrucción de la referencia local;
  si la petición se ha destruido, sale.
- **Alcance:** Mac y Linux, navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests --gtest_filter='*UnassignedSiteInstanceBfCacheBrowserTest.SelectFrameHostForOnResponseStarted_BfCacheEvictionOnChildEntryClear*'`
  (prueba parametrizada; se salta si la BFCache está desactivada).

## `chromium/0042`: [M156] CSS, `StyleImageCache` no guarda una referencia a su entrada durante `Fetch()` (crbug 589392168)

8078 **`27378e93f5`** (08-12; adaptación a mano de Google de main `628c2d5988`; Change-Id `I45c46ed88b…`; bugs 589094220 y
589392168; arreglo de 593916313). No estaba en el corpus. Aplica limpio, con su prueba. Va con autor y fechas originales.
Verificado con `git apply --cached` sobre `f10783da78`: árbol **`3ce485e2ad`**. Gravedad sin publicar. Brave no parchea
`style_image_cache.*`; su `.patch` de `runtime_enabled_features.json5` no tiene bloques cerca del de este merge.

- **El fallo (uso tras liberar):** `CacheImageContent()` guardaba una referencia a su entrada de `fetched_image_map_`
  mientras corría `ImageResourceContent::Fetch()`. `Fetch()` puede maquetar una imagen SVG de forma síncrona, resolver
  estilo del mismo documento e insertar en el mapa, que crece y libera el *array* al que apuntaba la referencia.
- **El arreglo:** el resultado se guarda con `Set()` después de `Fetch()`. Va detrás de la bandera
  `StyleImageCacheSetAfterFetch` (`stable`, activa) como interruptor de emergencia.
- **Nota:** el merge dice que la 156 no tiene `705df67d30` («Validate fetch properties in StyleImageCache before reuse»),
  que es el de la 8154 `d48bf951bb` que sigue en «Pendientes»; este arreglo no lo sustituye.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='StyleImageCacheWithLoadingTest.CacheImageContentReenteredDuringFetch'`.

## `chromium/0043`: [M156] *Contextual tasks*, sin iterador de mapa tras avisar al modelo (crbug 590071827)

8078 **`4b4f009db8`** (08-12; main `6d553ad547`; Change-Id `I9d4478fd24…`; bugs 592897113 y 590071827). Es el merge M156
que esperaba en «Pendientes» la 8154 `1adfd4db1b`; sale de ahí. Aplica limpio, con su prueba. Va con autor y fechas
originales. Verificado con `git apply --cached` sobre `3ce485e2ad`: árbol **`7adaf2b1e2`**. Gravedad sin publicar. Brave
no parchea `chrome/browser/contextual_tasks/`. No he comprobado si esta función de Google está activa en FlyWeb; el arreglo
va igual.

- **El fallo (iterador inválido):** `GetOrCreateInputStateModel()` guardaba un iterador de un `flat_map` mientras
  `SetIdentityState()` y `UpdateConfig()` avisaban a suscriptores que podían volver a entrar e insertar en el mismo mapa.
- **El arreglo:** el modelo en caché se guarda con un `WeakPtr`; el aviso reentrante no cambia.
- **Alcance:** Mac y Linux, navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests --gtest_filter='ContextualTasksWebContentsUserDataTest.*'` (el merge cambia dos
  pruebas de ese grupo).

## `chromium/0044`: [M156] Navegación, `FrameNavigationDisabler` activo durante `CommitDocumentLoader()` (crbug 589891964)

8078 **`87f07d2dda`** (08-12; main `96e248a482`; Change-Id `If4a542a5db…`; bugs 593678159 y 589891964; *Pure-Cherry-Pick*).
No estaba en el corpus. Aplica limpio, con su WPT. Va con autor y fechas originales. Verificado con `git apply --cached`
sobre `7adaf2b1e2`: árbol **`c0d2772498`**. Gravedad sin publicar. Brave envuelve `document_loader.cc` en `chromium_src`
con la macro `ExperimentalSetNulledName`, que no toca lo que cambia este merge; no parchea `frame_loader.cc`.

- **El fallo:** en `FrameLoader::CommitNavigation()` quedaba una ventana durante `CommitDocumentLoader()` (`SetDOMWindow()`,
  `InstallNewDocument()`, `UpdateFocusOnNavigationCommit()`) en la que se podía navegar el marco mientras
  `document_loader_` y el documento activo estaban a medio cambiar y antes de avisar al navegador del *commit*.
- **El arreglo:** un único `FrameNavigationDisabler` desde antes de cancelar la carga provisional hasta el final de
  `CommitDocumentLoader()`; `StartLoadingResponse()` se saca de `DocumentLoader::CommitNavigation()` y se llama después,
  para que los *scripts* en línea y las cabeceras `Refresh` sigan pudiendo navegar.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** la WPT
  `html/browsers/browsing-the-web/navigating-across-documents/navigate-in-blur-during-commit.html`.

## `chromium/0045`: [M156] MimeHandlerView, los contenedores de marco se vacían al navegar (crbugs 589215599, 586382780)

8078 **`4499cf1f9a`** (08-12; main `c7042e6eee`; Change-Id `If07d44f4fc…`; bugs 594607230, 589215599 y 586382780;
*Pure-Cherry-Pick*). No estaba en el corpus. Aplica limpio, con sus pruebas. Va con autor y fechas originales.
Verificado con `git apply --cached` sobre `c0d2772498`: árbol **`c9b5d4142b`**. Gravedad sin publicar. Brave no parchea
ni sustituye ninguno de los ficheros.

- **El fallo:** `MimeHandlerViewContainerManager` sobrevive a las navegaciones entre documentos que reutilizan el mismo
  `RenderFrame`, y `ReadyToCommitNavigation()` no vaciaba `frame_containers_`: contenedores viejos, mensajes
  `postMessage` en cola y los `embed.postMessage` retenidos pasaban al documento nuevo y se ejecutaban en su contexto.
  Además, `AreFramesAlive()` no comprobaba que el elemento siguiera en el documento y la jerarquía del marco de origen,
  así que `DidLoad()` podía activar un elemento reubicado solo por la URL.
- **El arreglo:** `ReadyToCommitNavigation()` vacía `frame_containers_` y llama a `SelfDeleteIfNecessary()`;
  `AreFramesAlive()` comprueba documento y marco padre, sin efectos secundarios, y `DidLoad()` descarta los contenedores
  viejos y sigue buscando.
- **Alcance:** Mac y Linux, *renderer* (visor de PDF y otros tipos MIME con MimeHandlerView).
- **Para LOCAL y D8-LINUX:** `browser_tests` con
  `--gtest_filter='*ChromeMimeHandlerViewTest.RetainedPostMessageClearedAcrossSameSiteNavigation*:*ChromeMimeHandlerViewTest.QueuedPostMessageClearedAcrossSameSiteNavigation*:*ChromeMimeHandlerViewTest.ReparentedEmbedDoesNotHijackDidLoad*'`
  (pruebas parametrizadas de `chrome/browser/guest_view/mime_handler_view/chrome_mime_handler_view_browsertest.cc`).

## `chromium/0046`: [M156] DOM, el *detach* del *layout* de nodos movidos espera a que la asignación de *slots* esté limpia (crbugs 581933391, 577332498)

8078 **`e38831cfb0`** (08-12; main `bbf2432695`; Change-Id `Ia21e7a7b99…`; bugs 593322355, 581933391 y 577332498).
Es el merge M156 de la 8154 `d12ba1705d`, que estaba en «Pendientes» (allí fallaban bloques de tres pruebas; este aplica
limpio, con sus pruebas y su WPT). Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`c9b5d4142b`: árbol **`c4c7021077`**. Gravedad sin publicar. Brave tiene `chromium_src` de `document.cc` (solo incluye
el original y añade código, sin macros) y de `html_canvas_element.cc` (el merge solo toca su prueba); no parchea el resto.

- **El fallo:** `Node::FlatTreeParentChanged()` miraba el árbol plano (si el nodo entraba en un subárbol con *display
  lock*, para desmontar su `LayoutObject`) con la asignación de *slots* sucia.
- **El arreglo:** `StyleEngine` apunta los nodos movidos y, en la siguiente actualización de estilo, tras actualizar
  los *slots*, desmonta los que han quedado bajo un *display lock* (`DetachDisplayLockedFlatTreeMovedNodesIfNeeded()`).
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='NodeTest.moveBefore_DetachInDisplayLockedSubtree:NodeTest.moveBefore_DirtyStyleRecalcRootMovedViaDirtySlotIntoLock:NodeTest.SingleStyleRecalcRootDetachedWhenMovedIntoDisplayLock:*HTMLCanvasElementTest.MoveBeforeIntoDisplayLockedElementDetachesLayout*'`
  y la WPT `html/canvas/element/manual/draw-element-image/privacy/box-reflect-images-ignored.tentative.https.sub.html`.

## `chromium/0047`: [M156] Credenciales HTTP, `LoginHandler` vigila su propia vida al avisar a los demás y al desmontarse (crbug 591012090)

8078 **`2d0b2847c5`** (08-12; main `b6d6d1af5b`; Change-Id `Ia675172adf…`; bugs 593678185 y 591012090). Es el merge
M156 de la 8154 `b05530db5a`, que estaba en «Pendientes» (allí no aplicaba; este aplica limpio, con sus pruebas). Va con
autor y fechas originales. Verificado con `git apply --cached` sobre `c4c7021077`: árbol **`e6b96ea454`**. Gravedad sin
publicar. Brave no parchea ni sustituye ninguno de los ficheros. El cambio de `login_handler_android.cc` no se compila
en Mac ni en Linux.

- **El fallo:** `LoginHandler::SetAuth()` y `CancelAuth()` avisaban a los demás *handlers* y cerraban su diálogo antes
  de llamar a `auth_required_callback_`; si eso provocaba una navegación o un cambio de `WebContents` síncrono (por
  ejemplo, `PopunderPreventer` activando un *popup* descartado y `LoginTabHelper` reiniciando su *handler*), el propio
  *handler* y su `WebContents` se destruían mientras seguían en la pila (UAF).
- **El arreglo:** comprobación con `WeakPtr` tras `NotifyAuthSupplied()`, `NotifyAuthCancelled()` y `CloseContents()`,
  con salida temprana; las credenciales se pasan desde la pila; `NotifyOtherHandlers()` recibe un `WeakPtr`; la
  limpieza del destructor pasa a `PrepareForDestruction()`, que `LoginHandlerViews` llama antes de cerrar su diálogo.
  Cambio de comportamiento: si el *handler* se destruye a mitad, el *callback* pendiente ya no se ejecuta.
- **Alcance:** Mac y Linux, proceso del navegador (diálogo de autenticación HTTP).
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='LoginHandlerWithWebContentsTest.*'` y `browser_tests`
  con `--gtest_filter='LoginHandlerViewsDiscardBrowserTest.*'`.

## `chromium/0048`: [M156] DOM, `ChildrenChanged()` se salta los nodos que un *script* mueve durante la inserción (crbug 590760710)

8078 **`086ece91ce`** (08-12; main `916ad1e6ab`; Change-Id `Iab4b29c152…`; bugs 593323266 y 590760710;
*Pure-Cherry-Pick*). No estaba en el corpus. Aplica limpio, con su WPT. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `e6b96ea454`: árbol **`c076e92bd4`**. Gravedad sin publicar (no sale en el boletín del
08-12). Brave no parchea ni sustituye `container_node.cc`.

- **El fallo:** `ContainerNode::DidInsertNodeVector()` avisa de cada nodo insertado por turno; el aviso de uno puede
  ejecutar *script* (por ejemplo, un `<script>` vacío y conectado que recibe texto) y ese *script* puede mover un nodo
  posterior a otro sitio antes de su aviso. El aviso viejo se ejecutaba entonces sobre un nodo que ya no era hijo del
  contenedor y, si su padre nuevo era un *shadow host*, borraba sus datos del árbol plano: el nodo seguía entre los
  asignados del *slot* pero sin *slot* asignado.
- **El arreglo:** no se avisa de los nodos cuyo padre ya no es este contenedor (su padre nuevo recibe su propio aviso).
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** la WPT
  `shadow-dom/slot-assignment-node-moved-by-script-during-insertion.html`.

## `chromium/0049`: [M156] Navegación y BFCache, el ciclo de vida y la limpieza de *proxies* se protegen contra la reentrada (crbugs 590106539, 590106542, 591253701)

8078 **`75ba15f0a3`** (08-12; main `94fd699c7e`; Change-Id `Ib894726130…`; bugs 592896472, 590106539, 590106542 y
591253701; adaptado por Google a la rama: `FromID(int, int)`). No estaba en el corpus ni sale en el boletín del 08-12.
Aplica limpio, con sus pruebas. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`c076e92bd4`: árbol **`be3d25e56d`**. Gravedad sin publicar. Brave no parchea ni sustituye ninguno de los ficheros.

- **El fallo:** desalojar una página de la BFCache puede descartar de forma síncrona un `RenderFrameHost` especulativo
  (y su `PageLifecycleStateManager`), y borrar un `RenderFrameProxyHost` puede borrar otros; el código seguía usando
  los objetos ya destruidos.
- **El arreglo:** se comprueba si el objeto se ha borrado antes de seguir, y los *proxies* se sacan del mapa antes de
  destruirlos (`page_lifecycle_state_manager.cc`, `browsing_context_state.cc`, `render_frame_host_manager.cc`).
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests` con
  `--gtest_filter='BackForwardCachePrioritizedLifecycleBrowserTest.OnPageLifecycleStateChangedDestroysSelf:BackForwardCacheBrowserTest.CommitPendingClearProxiesDeletesSiblingProxy'`.

## `chromium/0050`: [M156] Red, `HttpAuthPreferences` y sus *matchers* sobreviven al `URLRequestContext` (crbug 589865717), **adaptado**

8078 **`4502af8a1d`** (08-12; main `8e62c4701f`; Change-Id `I0234f1a51c…`; bugs 592050030 y 589865717). Es el merge M156
de la 8154 `38bd9de436`, que estaba en «Pendientes». Va con autor y fechas originales. Verificado con `git apply
--cached` sobre `be3d25e56d`: árbol **`7a083e8e54`**. Gravedad sin publicar (no sale en el boletín del 08-12).

- **El fallo:** la `HttpAuthHandlerFactory` del `URLRequestContext` guarda un puntero crudo a las
  `HttpAuthPreferences` del `NetworkContext`, cuyo filtro de esquemas usa los `URLMatcher` del `NetworkContext`. Todos
  se declaraban después de `url_request_context_owner_` y se destruían antes que el `URLRequestContext`; pero
  `~URLRequestContext()` cancela peticiones, que pueden abrir túneles de proxy nuevos y crear *handlers* de
  autenticación con las preferencias ya destruidas (UAF).
- **El arreglo:** `url_matcher_` y `http_auth_merged_preferences_` se declaran antes de `url_request_context_owner_`.
- **Adaptación FlyWeb:** nuestro árbol lleva además `proxy_url_matcher_` (de `3.1.4/parte5/chromium/0009`, la
  transición del soporte de proxies de `AllHttpAuthSchemesAllowedForOrigins`), que el filtro usa igual que
  `url_matcher_`. El bloque que quitaba `url_matcher_` de su sitio viejo no aplicaba; los dos *matchers* se mueven
  juntos (nota FlyWeb en el mensaje del commit). El resto aplica limpio.
- **Brave:** parchea `network_context.cc` (`patches/services-network-network_context.cc.patch`, bloques en las líneas
  309 y 343, lejos de los del merge); comprobado que su parche sigue aplicando encima de este. No toca
  `network_context.h`.
- **Alcance:** Mac y Linux, servicio de red.
- **Para LOCAL y D8-LINUX:** que compile `services/network` (orden de inicialización, `-Wreorder`) y `services_unittests`
  con `--gtest_filter='NetworkContextTest.CreateAuthHandlerOnReportingServiceShutdown'`.

## `chromium/0051`: [M156] Edición, los comandos se abortan si el marco navega a un documento nuevo (crbug 589891966), **adaptado**

8078 **`b4b9afbe42`** (08-12; main `a04cc796a8`; Change-Id `Ie51322e3cd…`; bugs 593321297 y 589891966). No estaba en el
corpus ni sale en el boletín del 08-12. Va con autor y fechas originales. Verificado con `git apply --cached` sobre
`7a083e8e54`: árbol **`44dfc56289`**. Gravedad sin publicar.

- **El fallo:** los comandos de edición y del portapapeles pueden ejecutar *script* de forma síncrona (análisis de
  fragmentos, eventos, *layout*); si una navegación en el mismo `LocalFrame` confirma un documento nuevo en medio, el
  comando seguía leyendo o modificando el documento nuevo en vez del de origen.
- **El arreglo:** `Editor` apunta el documento de origen mientras se ejecuta un `EditorCommand` y el comando se aborta
  si el documento actual del marco cambia; `EditCommand` y `ReplaceSelectionCommand` comprueban la identidad del
  documento. Bandera `EditingCommandAbortOnDocumentChange` (estable).
- **Adaptación FlyWeb:** nuestro árbol ya lleva el arreglo anterior «EditorCommand ligado a su documento» (crbug
  584675195, `siguiente-4/chromium/0014`, puerto del M158), que la 8078 no tiene; por eso no aplicaban los bloques de
  `editor_command.cc` y de la prueba. El código y las pruebas salen del commit de main `a04cc796a8`, escrito sobre ese
  arreglo (`EditorCommand::document_`, `IsCurrentDocument()`); los demás ficheros son idénticos en main y en el merge
  (comparadas las líneas cambiadas), y `runtime_enabled_features.json5` sale del merge. Nota FlyWeb en el mensaje.
- **Brave:** sustituye `clipboard_commands.cc` en `chromium_src` (solo define `BRAVE_CLIPBOARD_COMMANDS_CHECK_SOURCE`)
  y lo parchea para meter esa macro en `ExecuteCopy()`, tras los retornos nuevos; su parche y el de
  `runtime_enabled_features.json5` siguen aplicando encima.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='EditingCommandTest.ReplaceSelectionCommandCrashesOnCrossDocumentFragment:EditingCommandTest.EditCommandCrashesOnExecutingCommandDocumentMismatch:EditingCommandTest.InsertHtmlNoOpWhenFrameNavigatesDuringFragmentParsing:EditingCommandTest.CopyNoOpWhenFrameNavigatesDuringCopyEvent'`
  (las dos primeras son de muerte: `EXPECT_CHECK_DEATH`).

## `chromium/0052`: [M156] File System Access, los permisos se buscan por ruta al revocarlos (crbug 589895021)

8078 **`e86511280e`** (08-12; main `18fc1d5f9f`; Change-Id `I8526c283bc…`; bugs 592897747 y 589895021; Google lo
adaptó a la rama: tipo del mapa de permisos de la 156, bucle de `NotifyEntryRemoved()` sin el cambio previo de main y
sin las cuatro pruebas `*GrantDestroyedOn*` de aquel CL). No estaba en el corpus ni sale en el boletín del 08-12. Aplica
limpio, con sus pruebas. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `44dfc56289`: árbol
**`3ba0139b25`**. Gravedad sin publicar. Brave no parchea ni sustituye el fichero.

- **El fallo:** `RevokeActiveGrants()`, `RevokeAllActiveGrants()` y `NotifyEntryRemoved()` recorrían el mapa de
  permisos y llamaban a `SetStatus()`, que avisa a los observadores; un observador podía soltar la última referencia de
  otro permiso y borrar su entrada del mapa, y el bucle leía un nodo liberado (UAF alcanzable desde una página con
  `FileSystemObserver`).
- **El arreglo:** `PermissionGrantImpl::UpdateGrant()` busca por ruta y `UpdateGrants()` reúne primero las rutas y
  actualiza cada permiso, saltándose los ya destruidos.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='ChromeFileSystemAccessPermissionContextTest.*'` (línea
  `Test:` del commit; cinco pruebas nuevas `NextGrant*`).

## `chromium/0053`: [159 Alto] `moveBefore` a un *shadow root* o a un `<slot>`, invalidación de estilo (crbugs 576136338, 577332970; CVE-2026-148009, CVE-2026-148081)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`b358be4d8c`** (03-11; Change-Id `I3fee8b5661…`; también arregla 575200203). Va con autor y fechas
originales. **Adaptado:** el bloque de prueba de `node_test.cc` no aplicaba porque nuestro árbol lleva más pruebas de
`moveBefore` tras `moveBefore_PreserveComputedStyleBetweenTrees`; la prueba nueva se ha puesto a mano justo detrás de
esa (nota FlyWeb en el mensaje). El código aplica sin cambios, con desplazamientos (el de `container_node.cc` cae junto a
`0048`, sin solaparse). Árbol **`cccd1868f8`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** al mover un elemento con `moveBefore()` dentro de un *shadow root* o de un `<slot>` no se invalidaba su
  estilo en cuatro casos, y su `LayoutObject` sobrevivía al movimiento y seguía pintando en el sitio anterior.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='NodeTest.moveBefore_ShadowDomInvalidationAndDetach:*HTMLCanvasElementTest.MoveBeforeOutOfCanvasIntoShadowDom*'`;
  WPT `external/wpt/dom/nodes/moveBefore/moveBefore-shadow-root.html`.

## `chromium/0054`: [159 Alto] *Layout*, `ExclusionSpace` con copia en escritura (crbug 578672563; CVE-2026-148117)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`c7c486fbdf`** (30-10; Change-Id `Ic0f4e49fc9…`). Aplica limpio, con sus pruebas, con autor y fechas
originales. Árbol **`d4bbd1c7ab`**. Bandera nueva `ExclusionSpaceCopyOnWrite` (activa por defecto) en
`runtime_enabled_features.json5`; el parche de Brave sobre ese fichero sigue aplicando encima (`git apply --check`).

- **El fallo:** copiar un `ExclusionSpace` reservaba en el *heap* de Oilpan dentro de la copia de
  `HeapVector<InlineItemResult>`, antes de la barrera de escritura diferida; el GC podía barrer objetos recién creados
  (UAF en *ruby*).
- **El arreglo:** `ExclusionSpaceInternal` se comparte entre copias y solo se clona al modificarlo.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='ExclusionSpaceTest.*'`.

## `chromium/0055`: [159 Alto] DOM, sin inicializar el *window proxy* al añadir un elemento con nombre (crbugs 584675198, 584687193; CVE-2026-148107, CVE-2026-148051)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). M159 **`bbe7b0a5e9`** (20-11; main `b08240eb78`; Change-Id `I22da5a9f35…`). Va con autor y fechas originales.
**Adaptado:** el primer bloque de *includes* de `web_frame_test.cc` no aplicaba (la 156 no incluye ahí
`base/strings/strcat.h`); `base/no_destructor.h` se ha añadido a mano (nota FlyWeb). El resto aplica sin cambios; las API
de la prueba (`CreateChildFrame`, `CreateLocalChild`, `set_sandbox_flags`) existen en la 156. Árbol **`62271f61ca`**.
Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `HTMLDocument::AddNamedItem()`/`RemoveNamedItem()` (durante una mutación del DOM, con
  `ScriptForbiddenScope`) podían inicializar el contexto principal; eso avisa al *embedder*, que podía ejecutar *script*
  de la página y mutar el árbol a mitad de la inserción (UAF).
- **El arreglo:** los accesores se instalan sobre el *wrapper* del documento si ya existe, sin tocar el *window proxy*.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='WindowProxyTest.*:NamedItemInsertionTest.*'`; WPT
  `external/wpt/html/dom/documents/dom-tree-accessors/nameditem-sandboxed-iframe.html`.

## `chromium/0056`: [159 Alto] viz, sin `DrawAndSwap()` síncrono desde `OnDisplayDamaged()` (crbug 574377140; CVE-2026-148012)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`b8a2bf7be2`** (28-10; Change-Id `I8626fa2d97…`). Aplica limpio, con sus pruebas, con autor y fechas
originales. Árbol **`e394b85ef8`**.

- **El fallo:** `DisplayScheduler::OnDisplayDamaged()` (llamado al activar una *surface*) dibujaba y recogía *surfaces*
  de forma síncrona, y podía destruir `Surface` y `SurfaceAllocationGroup` que la pila estaba usando (UAF en el proceso
  de GPU).
- **El arreglo:** el intercambio para el *frame* anterior se hace en una tarea aparte.
- **Alcance:** Mac y Linux, proceso de GPU (viz).
- **Para LOCAL y D8-LINUX:** `viz_unittests` con `--gtest_filter='*DisplayScheduler*'`.

## `chromium/0057`: [159 Alto] viz, el ID del *render pass* raíz no se duplica (crbug 584656606; CVE-2026-148078)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). M159 **`eaa15ae747`** (17-11; Change-Id `I9023d2e820…`; también 582442902). Aplica limpio, con sus pruebas, con
autor y fechas originales. Árbol **`1354660b81`**.

- **El fallo:** la *surface* nueva hereda el ID del *render pass* raíz de la anterior; si se dibujaban las dos, había dos
  `AggregatedRenderPass` con el mismo ID (lectura fuera de límites).
- **El arreglo:** la *surface* anterior pierde el ID cuando la nueva lo toma.
- **Alcance:** Mac y Linux, proceso de GPU (viz).
- **Para LOCAL y D8-LINUX:** `viz_unittests` con `--gtest_filter='ResolvedFrameData*:SurfaceAggregatorValidSurfaceTest.OldAndNewSurfaceSameFrameSinkAggregatedTogether'`.

## `chromium/0058`: [159 Alto] Views, UAF al cerrar un menú mientras `MenuModelAdapter` lo reconstruye (crbug 577364358; CVE-2026-147905)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`efc7f057c2`** (29-10). Aplica limpio, con sus pruebas, con autor y fechas originales. Árbol
**`a7727f5088`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** si el menú se cerraba y se soltaba su `MenuRunner` durante `MenuModelAdapter::BuildMenu()` (p. ej. un
  `EditableCombobox` con tecnología de asistencia), se usaban elementos ya liberados.
- **El arreglo:** la destrucción se aplaza hasta que termina la reconstrucción.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `views_unittests` con `--gtest_filter='MenuRunnerTest.*DuringRebuildOfShowingMenuDefersDestruction'`.

## `chromium/0059`: [159 Alto] GPU cliente, tamaño comprobado en `ScopedSharedMemoryPtr` y la *transfer cache* (crbug 575525279; CVE-2026-147910)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`b385c7d8dd`** (07-11). Aplica limpio, con sus pruebas, con autor y fechas originales. Árbol
**`e4308f0817`**.

- **El fallo:** `TransferBuffer::AllocUpTo()` puede devolver menos bytes de los pedidos y solo se comprobaba que el
  puntero no fuera nulo (escritura fuera de límites).
- **El arreglo:** se rechazan peticiones de tamaño cero o desbordadas, se comprueba el tamaño obtenido y, si es menor, se
  recurre a `MappedMemoryManager`.
- **Alcance:** Mac y Linux, cliente del *command buffer* (*renderer* y navegador).
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con `--gtest_filter='MappedMemoryManagerTest.*:RasterImplementationTest.*:TransferBuffer*'`.

## `chromium/0060`: [159 Alto] PAC, microtareas de V8 entre hilos (crbug 577324848; CVE-2026-148091)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`be3c0af213`** (29-10). Aplica limpio, con sus pruebas, con autor y fechas originales. Árbol
**`44b5d8db20`**.

- **El fallo:** el *isolate* del resolvedor PAC se comparte entre hilos; al soltar el candado para resolver un nombre,
  las microtareas encoladas por un contexto podían ejecutarse en otro hilo con el contexto equivocado (UAF).
- **Alcance:** Mac y Linux, servicio `proxy_resolver` (solo con PAC).
- **Para LOCAL y D8-LINUX:** `services_unittests` con `--gtest_filter='ProxyResolverV8*'`.

## `chromium/0061`: [159 Alto] Contraseñas, sin relleno manual si el relleno está desactivado (crbug 562276485; CVE-2026-147866)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`5d9c10cf15`** (27-10; Change-Id `If1e4526685…`). Aplica limpio, con sus pruebas, con autor y fechas
originales. Árbol **`25f0ab13a4`**. Bandera nueva `kPasswordManualFallbackSkipOpaqueOrigins` (activa por defecto). Brave
sustituye `password_features.cc` en `chromium_src`, pero solo incluye el original y cambia otra bandera: no le afecta.

- **El fallo:** el relleno manual de contraseñas se ofrecía en orígenes opacos (*iframes* aislados), perfiles de
  invitado o páginas con error de SSL.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con `--gtest_filter='PasswordAutofillManagerTest.ManualFallback_FillingDisabled_*'`.

## `chromium/0062`: [159 Alto] GPU, bordes de `BlitRGBAToYUVA()` en destinos impares submuestreados (crbug 574790796; CVE-2026-148007)

Altos del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12, `buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Main **`d37c03f266`** (05-11; Change-Id `Ib64cec52c4…`). Va con autor y fechas originales. **Adaptado:** el último
bloque de `raster_decoder_unittest.cc` no aplicaba (la 156 no tiene la prueba `MakeCurrentAndDestroyWithGrContextTypeNone`);
las pruebas nuevas se han puesto a mano al final del fichero (nota FlyWeb). El código de `skia/ext` aplica sin cambios.
Árbol **`d8b4b07d5c`**.

- **El fallo:** en imágenes de tamaño impar, la última fila o columna de los planos submuestreados no se escribía y aun
  así la *SharedImage* se marcaba como inicializada (lectura de memoria sin inicializar).
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `skia_unittests` con `--gtest_filter='RGBAToYUVATest.*'` y `gpu_unittests` con
  `--gtest_filter='RasterDecoderOOPTest.CopySharedImageOddSize*'`.

## `chromium/0063`: [M156] *Speculation rules*, la actualización forzada de candidatos espera si el estilo sigue sucio (crbugs 589816930, 567651964)

Merge oficial 8078 **`e9e2a2fdf7`** (09-12; main `8045c08a7a`; Change-Id `Ic990ea571f…`; bugs 594608642, 567651964 y
589816930). No sale en el boletín de la 159: gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas
originales. Verificado con `git apply --cached` sobre `d8b4b07d5c`: árbol **`cfaf1e9f93`**. Brave no parchea ni sustituye
estos ficheros.

- **El fallo:** `UpdateSpeculationCandidatesMicrotask()` daba por limpio el árbol tras `UpdateStyleAndLayoutTree()`,
  que vuelve antes de tiempo si el renderizado está limitado; luego `AddLinkBasedSpeculationCandidates()` podía lanzar
  un recálculo de *slots* que modificaba `pending_links_` mientras se recorría (UAF en el *renderer*).
- **El arreglo:** si el árbol sigue sucio, se espera a la siguiente actualización de estilo; `CHECK` y
  `ScriptForbiddenScope` en la evaluación, y `pending_links_` se copia antes de recorrerlo.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='DocumentRulesTest.RemoveRuleSetWhileRenderThrottledWithDirtySlotAssignment'`.

## `chromium/0064`: [M156] SimpleCache, ranura EOF a ceros hasta `Close()` (crbug 589852955)

Merge oficial 8078 **`99830d2c6d`** (09-12; main `86b28a5a0d`; Change-Id `I6686833d31…`; bugs 593677255 y 589852955).
No sale en el boletín de la 159: gravedad sin publicar. No es el `8a863451d8` de «Pendientes», que sigue esperando. Aplica
limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached` sobre `cfaf1e9f93`: árbol
**`6095950a4c`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** mientras se creaba, crecía o truncaba un fichero de entrada de SimpleCache, podían quedar bytes del
  contenido o de la clave al final físico del fichero antes de que `Close()` escribiera el registro `SimpleFileEOF`; una
  entrada a medias podía leerse como válida.
- **El arreglo:** se mantiene una ranura EOF a ceros al final de las entradas sin confirmar, y `Close()` confirma los
  *streams* en orden (1, 0, 2) y escribe el número mágico el último.
- **Alcance:** Mac y Linux, caché de disco (proceso de red).
- **Para LOCAL y D8-LINUX:** `net_unittests` con `--gtest_filter='*SimpleCacheZeroEOF*'`.

## `chromium/0065`: [159 Alto, «revisar»] Views, `CHECK` si `MenuModelAdapter` se destruye durante `BuildMenu()` (crbug 580863747; CVE-2026-148083)

Uno de los 17 «revisar» del boletín de la 159 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Main
**`e05ab7f378`** (03-11; Change-Id `I1392449f70…`). No aplicaba sobre la 156 porque depende de `chromium/0058`; con
0058 montado aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached` sobre
`6095950a4c`: árbol **`7fcc875e74`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** quien posee directamente un `MenuModelAdapter` (como `ToolkitDelegateViews`) podía destruirlo dentro de
  un evento de accesibilidad lanzado al reconstruir el menú, y `BuildMenu()` seguía sobre memoria liberada.
- **El arreglo:** `~MenuModelAdapter()` hace `CHECK(!is_building_)`, que convierte el UAF en un cierre controlado.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `views_unittests` con `--gtest_filter='MenuRunnerTest.DestroyAdapterDuringRebuildOfShowingMenuCrashes'`.

## `chromium/0066`: [M156] *Speculation rules*, sin recorrido del árbol plano tras una actualización forzada si el estilo sigue sucio (crbug 567651964)

Merge oficial 8078 **`fdc1483e9c`** (09-12; main `169b46f78b`; Change-Id `Id853a8089d…`; bugs 594608642 y 567651964;
*Pure-Cherry-Pick*). Continúa `chromium/0063`. No sale en el boletín de la 159: gravedad sin publicar. Aplica limpio, con
su prueba, con autor y fechas originales. Verificado con `git apply --cached` sobre `7fcc875e74`: árbol **`fd80787eac`**.
Brave no parchea ni sustituye estos ficheros.

- **El fallo:** al terminar `ScopedForcedUpdate`, `DisplayLockedRootsForceUpdateEnded()` recorría el árbol plano aunque
  la actualización forzada no hubiera limpiado el estilo, y lanzaba `SlotAssignment::RecalcAssignment()` fuera del
  recálculo de estilo.
- **El arreglo:** se salta ese recorrido si `NeedsLayoutTreeUpdate()` sigue activo o la raíz está desconectada, con
  `CHECK(!IsSlotAssignmentDirty())` y `ScriptForbiddenScope`.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='DocumentRulesTest.ForcedUpdateWhileRenderThrottledDoesNotWalkDirtyFlatTree'`.

## `chromium/0067`: [159 Alto, «revisar»] *html-in-canvas*, se conserva la marca de subárbol dibujable en contenedores SVG ocultos (crbug 575832235; CVE-2026-147871)

Uno de los 17 «revisar» del boletín de la 159 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Main
**`0a1d370d73`** (27-10; Change-Id `I18879b88a0…`). Aplica limpio, con su WPT, con autor y fechas originales. Verificado con
`git apply --cached` sobre `fd80787eac`: árbol **`caa443121a`**. Brave no parchea ni sustituye el fichero.

- **Por qué se monta:** la función va tras la bandera `CanvasDrawElement`, que en la 156 es experimental pero tiene
  *origin trial* (`HTMLInCanvas`), así que una web puede activarla. El cambio es de cuatro líneas.
- **El fallo:** al reiniciar el contexto de propiedades de pintado en contenedores SVG ocultos se perdía
  `is_in_drawable_canvas_subtree`, y `drawElementImage()` podía usar filtros con contenido de otro origen (fuga entre
  orígenes).
- **Alcance:** Mac y Linux, *renderer*, solo con la función activa.
- **Para LOCAL y D8-LINUX:** WPT `external/wpt/html/canvas/element/manual/draw-element-image/privacy/svg/svg-pattern-with-feImage-transformed-text.tentative.https.sub.html`.

## `chromium/0068`: [M156] Estilo, no se salta el recálculo de un contenedor de tamaño si cambian los contadores (crbug 591937781)

Merge oficial 8078 **`a685b06337`** (09-12; main `2d5f025df3`; Change-Id `I0c46347f68…`; bugs 594608526 y 591937781).
Gravedad sin publicar. Aplica limpio, con su *crashtest* WPT, con autor y fechas originales. Verificado con
`git apply --cached` sobre `caa443121a`: árbol **`9fd577990b`**. Brave no parchea ni sustituye el fichero.

- **El fallo:** si cambiaban contadores CSS fuera de un contenedor de tamaño (*container queries*) y se saltaba el
  recálculo de su subárbol, `UpdateCounters()` podía marcar como raíz de *layout* algo de dentro del subárbol saltado,
  que se maquetaba antes que el contenedor.
- **El arreglo:** `LocalFrameView` no deja saltar el recálculo si los contadores ya están sucios.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** WPT `external/wpt/css/css-conditional/container-queries/crashtests/chrome-bug-591937781-crash.html`.

## `chromium/0069`: [M156] Autorrelleno, pausa del seguimiento de oclusión al ocultar el *popup* (crbug 591913148) — **solo Linux**

Merge oficial 8078 **`7fdf6ada28`** (09-12; main `22f4829569`; Change-Id `I8d13257568…`; bugs 594608545 y 591913148). Sustituye la
espera del M159 `09b7bf9ed8`, que sale de «Pendientes». Gravedad sin publicar. Aplica limpio, con su prueba, con autor y
fechas originales. Verificado con `git apply --cached` sobre `9fd577990b`: árbol **`8ba2ea9f93`**. Brave sustituye
`autofill_features.cc` en `chromium_src`, pero solo incluye el original y cambia otras banderas; la nueva
`AutofillPopupPauseOcclusionOnHide` queda activa por defecto.

- **El fallo:** `Close()` del *popup* podía recalcular la oclusión de ventanas de forma síncrona y destruir objetos de
  más arriba en la pila.
- **El arreglo:** `WindowOcclusionTracker` se pausa hasta la siguiente tarea. Todo va bajo `USE_AURA`: en Mac no cambia
  nada.
- **Para D8-LINUX:** `browser_tests` con `--gtest_filter='PopupBaseViewBrowsertest.HidePausesOcclusionTracking'`.

## `chromium/0070`: [M156] `ResourceFetcher::StartLoad()` no deja completar la carga de forma síncrona (crbug 590435432)

Merge oficial 8078 **`0ca0d15829`** (09-12; main `8800c5da27`; Change-Id `I9c801fef6a…`; bugs 593320640 y 590435432).
Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached`
sobre `8ba2ea9f93`: árbol **`182dd482f1`**. Brave sustituye `document.cc` y `resource_fetcher.{cc,h}` en `chromium_src`
(macros `DefaultCacheIdentifier` y `HandleLoaderError`, que el merge no toca) y parchea `document.cc` lejos de este
bloque; ni sus macros ni sus parches usan `IsInRequestResource()`, que pasa a llamarse `IsInitiatingRequest()`. Su
parche de `document.cc` sigue aplicando encima (`git apply --check`).

- **El fallo:** dentro de `StartLoad()` el evento `load` del documento podía dispararse de forma síncrona y ejecutar
  *script* a mitad de la carga (reentrada en el *renderer*).
- **El arreglo:** `StartLoad()` recibe el mismo trato que `RequestResource()`: `IsInitiatingRequest()` es cierto mientras
  dura, y `Document::ShouldComplete()` espera.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='*ResourceFetcherTest.IsInitiatingRequest*'`.

## `chromium/0071`: [159 Alto, «revisar»] viz, el *BeginFrame* perdido se aplaza en `StartObservingBeginFrames()` (crbug 580864107; CVE-2026-147862)

Uno de los 17 «revisar» del boletín de la 159 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Main
**`f3e2efa43b`** (06-11; Change-Id `I15ed43fb00…`; también 40900977). Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `182dd482f1`: árbol **`241b98d7a8`**.

- **El fallo:** `OnRootFrameMissing()` llama a `StartObservingBeginFrames()` desde la pila de `OnSurfaceDamaged()` sin
  marcar `inside_surface_damaged_`, así que el *BeginFrame* perdido se ejecutaba en el acto (dibujo y recogida de
  *surfaces* reentrantes, como en `chromium/0056`); con `SetVisible()` pasaba igual.
- **Adaptado (nota FlyWeb en el commit):** en la 156 ese camino va tras la bandera `DisplaySchedulerAsClient` (activa por
  defecto, así que el fallo existe), y con la bandera apagada el `BeginFrameSource` sigue entregando el *BeginFrame*
  perdido a través del observador. Por eso:
  - solo cambian `StartObservingBeginFrames()` (con la comprobación de la bandera) y sus llamadas;
  - se conservan `inside_surface_damaged_` y su reenvío en `OnBeginFrame()`, que main quita;
  - en `DisplaySchedulerTest` (parametrizada con la bandera), las comprobaciones nuevas de `RootFrameMissing` solo se
    hacen con la bandera activa, y `RootFrameMissingDoesNotDrawSynchronously` va como `TEST_P` y se salta con la bandera
    apagada.
- **Alcance:** Mac y Linux, proceso de GPU (viz).
- **Para LOCAL y D8-LINUX:** `viz_unittests` con `--gtest_filter='*DisplaySchedulerTest.*'`. Tienen que pasar las dos
  variantes, `DisplaySchedulerAsClient_Enabled` y `_Disabled`. Si falla alguna `_Disabled`, el sospechoso es el cambio
  del *fake* `TestDisplayDamageTracker`, que trae main y avisa de que falta el *frame* raíz al dañar la *surface* raíz.

## `chromium/0072`: [M156] IntersectionObserver, poda incondicional de entradas obsoletas (crbug 589824264)

Merge oficial 8078 **`1351c8a45b`** (09-12; main `5344239fc2`; Change-Id `I8559943f93…`; bugs 593321240 y 589824264). Sustituye
la espera del M159 `06fbecf611`, que sale de «Pendientes». Gravedad sin publicar. Va con autor y fechas originales.
**Adaptado** solo en la prueba: el bloque que añade `#include ".../dom/shadow_root.h"` a `intersection_observer_test.cc`
sobra, porque nuestro árbol ya lo incluye (nota FlyWeb en el mensaje). El código aplica tal cual. Verificado con
`git apply --cached` sobre `241b98d7a8`: árbol **`62bb4041bf`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** si la raíz o el objetivo de un observador pasaba a otro marco, el controlador del marco antiguo seguía
  calculando sus intersecciones fuera de las pasadas con `kUpdateTracking`, con riesgo de cierre en
  `IntersectionGeometry` o de un recálculo síncrono de *slots*.
- **El arreglo:** las pasadas de poda previas al bucle se hacen siempre.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='IntersectionObserverTest.PostLayoutComputePrunesMovedCrossFrameObservers'`.

## `chromium/0073`: [159 Alto, «revisar»] File System Access, bloqueo de los ficheros y carpetas ocultos directamente bajo `DIR_HOME` (crbug 577353741 y 15 más; CVE-2026-147852)

Uno de los 17 «revisar» del boletín de la 159 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Main
**`7cdaeeeed7`** (04-11; Change-Id `I4b4d6053cf…`; arregla 578803790, 576706201, 576760119, 577353741, 578235591,
578245639, 578497832, 578512145, 579104858, 579106174, 579263288, 579265619, 579267804, 579268650, 579270168 y 579273280).
Va con autor y fechas originales. Verificado con `git apply --cached` sobre `62bb4041bf`: árbol **`237f26f9fa`**. Brave no
parchea ni sustituye estos ficheros.

- **El fallo:** la lista de bloqueo de FSA enumeraba uno a uno los ficheros ocultos de `~` (`.ssh`, `.gnupg`, `.config`,
  `.bashrc`…); el resto (configuración de agentes de código, guiones de arranque, almacenes de credenciales) se podía
  abrir o escribir desde una web con el selector de ficheros.
- **El arreglo:** todo `~/.*` (y lo que cuelga de ahí) se bloquea con `kBlockAllChildren`, tras la bandera
  `FileSystemAccessBlockHomeDotFiles` (activa por defecto); los ficheros ocultos dentro de subcarpetas normales de `~`
  siguen permitidos.
- **Adaptado (nota FlyWeb en el commit):** nuestro árbol ya declara `path_components` (const) al principio de
  `ShouldBlockAccessToPath()`, por el arreglo de rutas con mayúsculas distintas que llevamos, así que no se mueve esa
  declaración como hace main. El *include*, el bloque de `home_path_` en `GenerateBlockPaths()` y la prueba nueva se han
  colocado a mano (solo cambiaba el contexto). La lógica es la de main.
- **Observación:** `GetBlockedHomeDotPath()` usa `AppendRelativePath()`, que distingue mayúsculas, así que la regla nueva no
  cubre una ruta de `~` escrita con otras mayúsculas (`/USERS/x/.foo` en un disco de Mac que no las distingue). Las
  entradas sueltas de la lista (`.ssh`, `.bashrc`…) sí se cubren, por nuestro arreglo de mayúsculas. Si Google lo arregla,
  se monta.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='ChromeFileSystemAccessPermissionContextTest.ConfirmSensitiveEntryAccess_*'`
  (incluye la nueva `..._HomeDotFilesBlocked` y la nuestra `..._CaseInsensitivePathBlock`).

## `chromium/0074`: [159 Alto, «revisar»] WebGL, el `DrawingBuffer` se desmonta en el *pre-finalizer* (crbug 583036777; CVE-2026-148105)

Uno de los 17 «revisar» del boletín de la 159 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). M159
**`86befca343`** (14-11; Change-Id `Ie66ef0e880…`). Va con autor y fechas originales. Verificado con `git apply --cached`
sobre `237f26f9fa`: árbol **`411fcd014d`**.

- **El fallo:** `DrawingBuffer` (fuera del *heap* de Oilpan, con referencias desde `cc::TextureLayer`) guarda un puntero
  sin trazar al `WebGLRenderingContextBase`; si un *canvas* WebGL salía del DOM antes de pintar, la capa podía llamar a
  `PrepareTransferableResource()` con el contexto ya barrido (UAF en el *renderer*).
- **El arreglo:** el contexto se desmonta en `Dispose()`, durante la pre-finalización, y `DrawingBuffer` suelta el cliente
  y se separa de la capa antes del barrido; los conjuntos de contextos se consultan sin reservar memoria
  (`TryActiveContexts()`, `TryForciblyEvictedContexts()`).
- **Adaptado (nota FlyWeb en el commit):** el código aplica tal cual. La 156 no tiene `webgl_rendering_context_base_test.cc`
  ni objetivo de pruebas en `modules/webgl`, así que esa prueba y sus bloques de `BUILD.gn` y `DEPS` se quedan fuera. La
  prueba nueva de `DrawingBuffer` se ha añadido a mano al final de `drawing_buffer_test.cc`.
- **Brave:** sustituye `webgl_rendering_context_base.{cc,h}` en `chromium_src` (macros de `getExtension` y
  `getSupportedExtensions`, que no se tocan) y parchea el `.cc` lejos de estos bloques. Su parche sigue aplicando encima
  (`git apply --check`).
- **Alcance:** Mac y Linux, *renderer* (WebGL).
- **Para LOCAL y D8-LINUX:** `blink_platform_unittests` con `--gtest_filter='DrawingBufferTest.*'`.

## `chromium/0075`: [M156] `Event::pseudoTarget()` ya no deja escapar nodos de *shadow DOM* (crbug 591885440)

Merge oficial 8078 **`d4f430a79c`** (09-12; main `a32ddd0bfb`; Change-Id `I5bb482a911…`; bugs 595017348 y 591885440;
*Pure-Cherry-Pick*). Sustituye la espera del M159 `808655eec5` (las líneas cambiadas son idénticas), que sale de
«Pendientes». Gravedad sin publicar. Aplica limpio, con su WPT, con autor y fechas originales. Verificado con
`git apply --cached` sobre `411fcd014d`: árbol **`a5dc72a5e3`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** el *retargeting* de `pseudoTarget` usaba el `TreeScope` del nodo, que cambia al sacarlo de la *shadow
  root*, y el objetivo no se borraba tras el reparto, así que una página podía quedarse con nodos de *shadow roots*
  internas (de agente de usuario) volviendo a disparar el evento. Función `EventPseudoTargetProperty`, estable en la 156.
- **El arreglo:** se reapunta con `RawTarget` y `pseudoTarget` se borra en `DispatchEventPostProcess`.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** WPT `external/wpt/css/css-pseudo/events-on-pseudo-element-shadow-dom.html`.

## `chromium/0076`: [M156] `WebContentsModalDialogManager`, UAF reentrante resuelto con `Reconcile()` (crbug 590077499)

Merge oficial 8078 **`6e9872ffb0`** (09-12; main `ce03c20775`; Change-Id `I94309006912…`; Google resolvió en la rama un
conflicto de `#include` de la prueba). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas
originales. Verificado con `git apply --cached` sobre `a5dc72a5e3`: árbol **`e4c2084223`**. Brave no parchea ni sustituye
estos ficheros.

- **El fallo:** `HostChanged()` podía disparar observadores que abrían o cerraban diálogos modales y reubicaban
  `child_dialogs_` mientras `UpdateDialogHost()` lo recorría; `ShowDialogWithManager()` también dejaba en cola un diálogo
  ya cerrado (UAF en el navegador).
- **El arreglo:** todas las transiciones pasan por un único bucle no reentrante, `Reconcile()`; `CloseAllDialogs()` sigue
  siendo síncrono.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con `--gtest_filter='WebContentsModalDialogManagerTest.*'`.

## `chromium/0077`: [M156] `StyleEngine` y el registro de `TextTrack` al día con el documento dueño (crbug 591253717)

Merge oficial 8078 **`a8e186b759`** (09-12; main `1a63e92f5c`; Change-Id `Ifcfa6eb4d8…`; bugs 593676796 y 591253717; Google
lo adaptó a la rama). Sustituye la espera del M159 `42e9db1d33`, que sale de «Pendientes». Gravedad sin publicar. Va con
autor y fechas originales. **Adaptado:** el bloque de `text_track.cc` que añade `TextTrack::SetKind()` no aplicaba porque
nuestro árbol lleva el *backport* anterior de CueTimeline/TextTrack (89897f8ab2, que cambió `SetTrackList()`); se ha puesto
a mano justo antes de `IsVisualKind()`, como en el merge (nota FlyWeb). El resto aplica tal cual. Verificado con
`git apply --cached` sobre `e4c2084223`: árbol **`c303e1c7d9`**. Brave sustituye `html_media_element.cc` en `chromium_src`
(macro `RequestAutoplayUnmute`, que no se toca).

- **El fallo:** al sacar o adoptar un elemento multimedia en otro documento, el `StyleEngine` antiguo conservaba la pista
  y podía ensuciar el estilo del elemento durante el recálculo del documento nuevo.
- **El arreglo:** `StyleEngine::text_tracks_` se vacía al desmontar, y `HTMLMediaElement` mantiene el registro al día al
  conectar, desconectar o cambiar de modo o de tipo.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='StyleEngineSimTest.TextTrackStyleEngine*'`; WPT
  `html/semantics/embedded-content/media-elements/track/track-element/track-adopt-media-query.html`.

## `chromium/0078`: [M156] Filtros de `box-reflect` con máscara de otro origen marcados como contaminados (crbug 581885400)

Merge oficial 8078 **`00652a933d`** (09-12; main `5bda004141`; Change-Id `Icc3b0a28cc…`; bugs 595017196 y 581885400).
Sustituye la espera del M159 `6efb84dd1a`, que sale de «Pendientes». Gravedad sin publicar. Aplica limpio, con autor y
fechas originales. Verificado con `git apply --cached` sobre `c303e1c7d9`: árbol **`0eafd85c6b`**. Brave no parchea ni
sustituye estos ficheros.

- **El fallo:** las reflexiones CSS nunca marcaban sus filtros como contaminados por otro origen; si la marca de subárbol
  de *canvas* quedaba desfasada, una máscara de otro origen podía llegar a un *canvas* dibujable (*html-in-canvas*, la
  función de `chromium/0067`).
- **El arreglo:** `kBoxReflect` contamina el filtro cuando la máscara es de otro origen, y la puerta de propiedades de
  pintado lo descarta.
- **Alcance:** Mac y Linux, *renderer*, con *html-in-canvas* activo (bandera con *origin trial*).
- **Para LOCAL y D8-LINUX:** compila; el merge no trae prueba.

## `chromium/0079`: [M156] PDF, las actualizaciones de selección y de entrada de texto a Blink se aplazan (crbug 585383535)

Merge oficial 8078 **`a40694d16d`** (09-12; main `19fb1c70c7`; Change-Id `I74c51eae1d…`; bugs 593678258 y 585383535).
Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached`
sobre `0eafd85c6b`: árbol **`87a984f012`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `TextSelectionChanged()`, `UpdateTextInputState()` y `UpdateSelectionBounds()` llamaban de forma síncrona a
  Blink, y eso podía forzar estilo y *layout*, desmontar el elemento del *plugin* y destruir `PdfViewWebPlugin` con él aún
  en la pila (UAF en el *renderer* del PDF).
- **El arreglo:** las notificaciones se publican de forma asíncrona con un puntero débil, y `GetFrame()` comprueba
  `plugin_container_`.
- **Alcance:** Mac y Linux, visor de PDF.
- **Para LOCAL y D8-LINUX:** `components_browsertests` con `--gtest_filter='PdfViewWebPluginClientTest.*'`.

## `chromium/0080`: [M156] `ReplaceSelectionCommand` aguanta las mutaciones del DOM (crbug 593141610)

Merge oficial 8078 **`f65287b4e7`** (09-12; main `dda0579774`; Change-Id `I1f38dc4b02…`; bugs 595017252 y 593141610). Sustituye la
espera del M159 `7e0a4c7c0d` (las mismas líneas), que sale de «Pendientes». Gravedad sin publicar. Aplica limpio, con su
prueba, con autor y fechas originales. Verificado con `git apply --cached` sobre `87a984f012`: árbol **`38fc8c118d`**. Brave
no parchea ni sustituye estos ficheros.

- **El fallo:** oyentes síncronos al quitar o sustituir nodos podían mover los nodos insertados a otro documento o
  desactivar el del comando, y el comando seguía consultando estilo y posiciones en un documento ajeno o inactivo.
- **El arreglo:** se saltan los nodos desconectados en la limpieza de estilos y el comando se aborta si el documento se
  desactiva, si los nodos cambian de documento o si el nodo de referencia se desconecta.
- **Alcance:** Mac y Linux, *renderer* (edición).
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='ReplaceSelectionCommandTest.*'`.

## `chromium/0081`: [M156] `MediaStream::clone()` copia las pistas antes de clonarlas (crbug 593140830)

Merge oficial 8078 **`5c7698eb11`** (09-12; Change-Id `I7e307e3388…`; bugs 594608150 y 593140830). Gravedad sin publicar.
Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached` sobre `38fc8c118d`: árbol
**`8d28cf9174`**. Brave parchea `third_party/blink/renderer/modules/BUILD.gn` en otro sitio; su parche sigue aplicando encima.

- **El fallo:** `clone()` recorría directamente `audio_tracks_` y `video_tracks_` mientras `track->clone()` podía lanzar
  eventos y *script* que llamara a `addTrack()`/`removeTrack()`, reubicando el vector (UAF en el *renderer*).
- **El arreglo:** las pistas se copian primero con `getTracks()`.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='MediaStreamTest.Clone*'`.

## `chromium/0082`: [M156] `TouchEventContext` se restaura tras el reparto del evento (crbug 591913137)

Merge oficial 8078 **`ef183136e7`** (09-12; Change-Id `I159b210b34…`; bugs 595017386 y 591913137). Gravedad sin publicar.
Aplica limpio, con su WPT, con autor y fechas originales. Bandera nueva `RetargetTouchEventLists` (estable). Verificado con
`git apply --cached` sobre `8d28cf9174`: árbol **`5c8fdcc52a`**. El parche de Brave sobre `runtime_enabled_features.json5`
sigue aplicando encima.

- **El fallo:** si la propagación se paraba dentro de un árbol *shadow*, un `TouchEvent` guardado en la captura conservaba
  nodos de *shadow DOM* sin reapuntar (fuga de nodos internos a la página).
- **El arreglo:** `DispatchEventPostProcess` restaura el `TouchEventContext`, o vacía las listas táctiles si se borra el
  objetivo de un `TouchEvent` de confianza.
- **Alcance:** Mac y Linux, *renderer* (pantallas táctiles).
- **Para LOCAL y D8-LINUX:** WPT `external/wpt/touch-events/touch-retargeting-dom-mutation.html`.

## `chromium/0083`: [M156] PiP de vídeo, un estado viejo ya no cierra el PiP de otra pestaña (crbug 590106548)

Merge oficial 8078 **`69e1b523a1`** (09-12; main `41a9ad3b0d`; Change-Id `Ice275d4186…`; bugs 592451945 y 590106548).
Sustituye la espera del M159 `8c93c29b64`, que sale de «Pendientes». Gravedad sin publicar. Aplica limpio, con sus pruebas,
con autor y fechas originales, también sobre nuestros parches de PiP de siguiente-4. Verificado con `git apply --cached`
sobre `5c8fdcc52a`: árbol **`212c368ef6`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** si el PiP de vídeo terminaba con la ventana oculta, `Close()` no desmontaba la sesión y
  `HasPictureInPictureVideo()` seguía a cierto; si luego moría el *renderer* de esa pestaña, se cerraba el PiP activo de
  otra (error de lógica en el navegador; la prueba de Google se llama `VideoPictureInPictureCrossTabUafBrowserTest`).
- **El arreglo:** `Close()` desmonta la sesión aunque la ventana esté oculta, salvo que no haya PiP o que el `WebContents`
  se esté destruyendo, y `OnServiceDeleted()` limpia el estado.
- **Alcance:** Mac y Linux, navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests` con `--gtest_filter='PictureInPictureServiceImplTest.*'` y `browser_tests`
  con `--gtest_filter='VideoPictureInPictureCrossTabUafBrowserTest.*'`.

## `chromium/0084`: [M156] Mac, UAF del oyente de `FocusManager` en `ImmersiveModeControllerMac` (crbug 591440936) — **Mac**

Merge oficial 8078 **`ec4bba07ed`** (09-12; main `9fdc5e5e54`; Change-Id `Ifb484f4474…`; bugs 592897338 y 591440936;
*Pure-Cherry-Pick*). Gravedad sin publicar. Aplica limpio, con autor y fechas originales. Verificado con `git apply --cached`
sobre `212c368ef6`: árbol **`d474b256b6`**. Brave sustituye `browser_view.cc` en `chromium_src` (macros de clases de vistas y
de `UpdateExclusiveAccessBubble`, que el merge no toca); `Browser::IsDeleteScheduled()` existe en la 156.

- **El fallo:** al cerrar el navegador en pantalla completa en Mac, `ImmersiveModeControllerMac` seguía observando los
  cambios de foco con punteros `FocusTraversable` colgados (UAF en el navegador).
- **El arreglo:** el controlador se desactiva al desmontar el navegador y desengancha sus punteros; `BrowserView` deja de
  tocar la pantalla completa si la ventana está cerrada o el navegador va a borrarse, con `CHECK` de vida.
- **Alcance:** Mac (el resto de `browser_view.cc` vale también para Linux), proceso del navegador.
- **Para LOCAL:** compila en la 7,1; abrir y cerrar ventanas en pantalla completa (la línea `Test:` del commit solo pide
  compilar). D8-LINUX: compila.

## `chromium/0085`: [M156] DomStorage, `CachedStorageArea::ResetConnection()` reinicia todo el estado (crbug 588924710)

Merge oficial 8078 **`b8bff36c67`** (10-12; Change-Id `I6ac5b52817…`; bugs 592896897 y 588924710). Gravedad sin publicar.
Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached` sobre `d474b256b6`: árbol
**`5837d4984e`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** al perder la conexión con el servicio de almacenamiento, `CachedStorageArea` no vaciaba las colas de
  mutaciones pendientes, y avisos tardíos de la conexión vieja podían casar con mutaciones nuevas (estado incoherente de
  `localStorage`/`sessionStorage`).
- **El arreglo:** `ResetConnection()` vacía las dos colas y regenera los identificadores de origen de las mutaciones.
- **Alcance:** Mac y Linux, *renderer*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='CachedStorageAreaTest.ResetConnection*'`.

## `chromium/0086`: [M156] `NativeWebContentsModalDialogManagerViews`, UAF reentrante (crbug 590071831)

Merge oficial 8078 **`664766e50c`** (10-12; Change-Id `Ibcc29bf829…`; bug 590071831; Google resolvió en la rama conflictos de
`native_web_contents_modal_dialog_manager_views.{h,cc}`). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y
fechas originales. Verificado con `git apply --cached` sobre `5837d4984e`: árbol **`507e1cdca8`**. Brave no parchea ni
sustituye estos ficheros. Complementa a `chromium/0076` (`WebContentsModalDialogManager`).

- **El fallo:** `OnPositionRequiresUpdate()` y `HostChanged()` recorrían un `std::set` de *widgets* mientras llamadas
  síncronas podían recalcular la oclusión y cerrar el diálogo, que borra `this` (UAF en el navegador); `Show()` y `Focus()`
  tenían el mismo problema.
- **El arreglo:** un solo diálogo con `base::ScopedObservation`, sin conjuntos que recorrer.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con `--gtest_filter='NativeWebContentsModalDialogManagerViewsTest.*'`.

## `chromium/0087`: [M156] ServiceWorker, `ServiceWorkerVersion` protege su vida en `FinishRequest` (crbug 591500833)

Merge oficial 8078 **`9418fb7400`** (10-12; main `7c22a25554`; Change-Id `I07b0d3e5b8…`; bugs 594604110 y 591500833).
Sustituye la espera del M159 `dc1508a1a5`, que sale de «Pendientes» (el merge está adaptado a la 156 y no aplicaba el M159).
Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached`
sobre `507e1cdca8`: árbol **`8d3982e157`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `StartExternalRequest()` guardaba `this` en la *callback* de error de `inflight_requests_`; al terminar la
  petición (por ejemplo, desde `HidService` o `WebUsbServiceImpl`), borrarla podía destruir la versión antes de usar sus
  miembros (UAF en el navegador).
- **El arreglo:** se usa un `WeakPtr`, y `FinishRequestWithFetchCount()` retiene la versión con un `scoped_refptr` durante
  la limpieza.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests` con `--gtest_filter='ServiceWorkerVersionTest.*'`.

Revisado y **ya cubierto**: 8078 **`a241c92ff1`** (`BrowserInterfaceBrokerImpl` y `MojoBinderPolicyApplier` con
`kLazyBrowserInterfaceBroker`, crbug 567216197), que ya llevamos desde `3.0.1/chromium/0037` (CVE-2026-121035): el diff entero
se revierte limpio sobre nuestro árbol.

## `chromium/0088`: [M156] Extensiones, UAF de `WebContents` en `UpdateControlsVisibility()` (crbug 583119511)

Merge oficial 8078 **`8244c3f98d`** (10-12; main `cbdc76e82f`; Change-Id `Iee42bae847…`; bugs 588195831 y 583119511).
Sustituye la espera del M159 `d27af75522`, que sale de «Pendientes» (aquel no aplicaba a la 156; este viene adaptado).
Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached`
sobre `8d3982e157`: árbol **`38495d4e89`**. Brave tiene `chromium_src` en `views/extensions` y `views/toolbar`, pero no
de estos ficheros.

- **El fallo:** al actualizar el botón de extensiones o las acciones de la barra, `ViewAccessibility::SetName()` lanza
  un evento de accesibilidad síncrono; quien lo escucha puede cerrar o cambiar la pestaña activa (o la ventana) y dejar
  colgado el `WebContents*` guardado o destruir las vistas de la barra que hay en la pila (UAF en el navegador).
- **El arreglo:** tras esos eventos se vuelve a comprobar que el `WebContents` sigue existiendo y que las vistas siguen
  vivas.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `browser_tests` con
  `--gtest_filter='ExtensionsToolbarDesktopBrowserTest.UpdateControlsVisibility_TabClosedDuringAccessibilityEvent'` y
  `unit_tests` con `--gtest_filter='ToolbarActionViewUnitTest.UpdateState_*'`.

## `chromium/0089`: [159 Alto, «revisar»] GPU, el decodificador *passthrough* no deja redefinir una textura de SharedImage (crbug 574216445; CVE-2026-147881)

Uno de los 17 «revisar» del boletín de la 159. Main **`57275c36ae`** (29-10; Change-Id `Ia043db0834…`; bug 574216445).
Sin merge M156. Es el primero de una cadena de cuatro arreglos de GPU (le siguen 574216398, 577339422 y 573265737, que van
en este orden). Va con autor y fechas originales. Verificado con `git apply --cached` sobre `38495d4e89`: árbol
**`ab916e2da4`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** un renderizador con acceso a WebGL podía llamar a `glTexImage2D`/`glTexStorage2D` (y sus variantes) sobre
  una textura que es una SharedImage y redefinirla con otro tamaño o formato; el resto del proceso de GPU seguía usándola
  con las medidas antiguas (desbordamiento de búfer en el proceso de GPU).
- **El arreglo:** `CanRedefineBoundTexture()` rechaza esas siete llamadas si la textura enlazada es una SharedImage, tras
  la bandera `DisallowSharedImageRedifinition` (activa por defecto).
- **Adaptado (nota FlyWeb en el commit):** la 156 no tiene el manejador de `glTrimMemoryANGLE`, así que
  `CanRedefineBoundTexture()` va tras `CheckErrorCallbackState()`; las guardas de `DoTexImage2D()` y `DoTexImage3D()` se han
  puesto a mano (la condición de `ScopedUnpackStateButAlignmentReset` es otra en la 156), y se incluye
  `base/feature_list.h`, que main ya tenía. La lógica es la de main.
- **Alcance:** Mac y Linux, proceso de GPU (el decodificador *passthrough* es el de ANGLE).
- **Para LOCAL y D8-LINUX:** el commit no trae pruebas; `gpu_unittests` con
  `--gtest_filter='GLES2DecoderPassthroughTest.*'` para ver que no rompe nada.

## `chromium/0090`: [159 Alto, «revisar»] GPU, `SHARED_IMAGE_USAGE_MIPMAP` pasa a ser solo del servicio y el `SharedImageStub` valida los usos del cliente (crbug 574216398; CVE-2026-147874)

Uno de los 17 «revisar» del boletín de la 159; segundo de la cadena de GPU (tras `0089`). Main **`5c04ddb341`** (31-10;
Change-Id `Ib4d89fb13a…`; bug 574216398). Sin merge M156. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `ab916e2da4`: árbol **`4f485a70ee`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** un cliente del proceso de GPU (un renderizador) podía pedir por IPC una SharedImage con
  `SHARED_IMAGE_USAGE_MIPMAP`, que solo debe usar Viz; la imagen se creaba con niveles de *mipmap* que nadie inicializaba
  (lectura de memoria sin inicializar en el proceso de GPU). El *stub* tampoco rechazaba usos reservados al servicio.
- **El arreglo:** `SHARED_IMAGE_USAGE_MIPMAP` pasa a `1u << 30`, por encima de `LAST_CLIENT_USAGE`, y el *stub* comprueba
  `IsValidClientUsage()` al crear imágenes (`OnCreateSharedImage()`, `OnCreateSharedImageWithData()` y
  `CreateSharedImage()`); si falla, cierra el canal.
- **Adaptado (nota FlyWeb en el commit):** el *stub* de la 156 no tiene `IsSupportedFormat()` (llegó a main después de la
  156), así que `ValidateClientInfo()` solo comprueba el uso; las tres llamadas se han puesto a mano donde las pone main.
  En la 156 solo pide `MIPMAP` el `SkiaRenderer` de Viz, dentro del proceso de GPU y nunca por IPC, así que nada legítimo
  se rechaza.
- **Observación:** la comprobación de formatos de `IsSupportedFormat()` (formatos con *sampler* externo en Mac, YUV con
  `k16F`) es un endurecimiento aparte; la 156 solo tiene la parte de *sampler* externo en `CreateSharedImage()`. Si sale
  en un boletín, se monta.
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con `--gtest_filter='GpuChannelTest.CreateSharedImageWithMipmapRejected:SharedImageUsage.*'`.

## `chromium/0091`: [159 Alto, «revisar»] GPU, no se importa una SharedImage que no se ha podido limpiar (crbug 577339422; CVE-2026-147856)

Uno de los 17 «revisar» del boletín de la 159; tercero de la cadena de GPU (tras `0090`). Main **`58a22a83bc`** (07-11;
Change-Id `Iee522c5adc…`; bug 577339422). Sin merge M156. Va con autor y fechas originales. Verificado con
`git apply --cached` sobre `4f485a70ee`: árbol **`7d1a036052`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** al importar en WebGL una SharedImage sin inicializar, el decodificador *passthrough* intenta limpiarla con
  un FBO temporal; si eso falla (por ejemplo, una imagen `RGBA16F` en un contexto WebGL2 sin `EXT_color_buffer_float`),
  enlazaba igualmente la textura sin limpiar al identificador del cliente, y la página podía leer memoria de GPU sin
  inicializar.
- **El arreglo:** `EnsureClear()` comprueba que el FBO está completo antes de `glClear()` y cierra el acceso y los estados
  temporales antes de mirar los errores; si la imagen sigue sin limpiar, `DoCreateAndTexStorage2DSharedImageINTERNAL()`
  da `GL_INVALID_OPERATION` y deja una textura vacía en su lugar. Va tras la bandera
  `RejectUnclearedSharedImageOnClearFailure` (activa por defecto).
- **Adaptado (nota FlyWeb en el commit):** la 156 no lleva main `48ba8c215d` (crbug 582302547, solo SharedImages en
  adjuntos de color; no está en el boletín), así que no hay `kRestrictSharedImageAttachmentsToColorAttachments` junto a la
  que poner la bandera, ni `AddSharedImage()`, ni `shared_image_client_ids_by_service_id`. La bandera se declara y define
  sola (con `base/feature_list.h` en la cabecera), la importación sigue usando `texture_shared_image_map` como en la 156 y
  se quitan las tres comprobaciones de las pruebas sobre ese mapa. Los *includes* de `gl_unallocated_texture_unittest.cc`
  se han puesto a mano. Los cambios de `EnsureClear()` aplican como en main.
- **Actualización:** `0093` (main `a7bd770318`, 577345414) trae `AddSharedImage()` y
  `shared_image_client_ids_by_service_id`, y con él la importación y esas tres comprobaciones vuelven a ser las de main.
- **Alcance:** Mac y Linux, proceso de GPU (WebGL con ANGLE).
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con
  `--gtest_filter='GLES2DecoderPassthroughTest.*:GLES3WebGLDecoderPassthroughTest.*'` y `gl_tests` con
  `--gtest_filter='GLUnclearedSharedImageTest.*'`.

## `chromium/0092`: [159 Alto, «revisar»] GPU, estado «limpio» de `CompoundImageBacking` (crbugs 573265737 y 577359426; CVE-2026-148096)

Uno de los 17 «revisar» del boletín de la 159; cuarto y último de la cadena de GPU (tras `0091`). Main **`a5f0464fb4`**
(09-11; Change-Id `Iaf2e507137…`; bugs 573265737 y 577359426). Sin merge M156. Va con autor y fechas originales.
Verificado con `git apply --cached` sobre `7d1a036052`: árbol **`0be477477b`**. Brave no parchea ni sustituye estos
ficheros.

- **El fallo:** una `CompoundImageBacking` creada desde memoria compartida nace «limpia», pero su copia en GPU, que se crea
  más tarde, no. Al copiar el estado «limpio» a esa copia, el decodificador *passthrough* la enlazaba como limpia antes de
  subir los píxeles, y una página con WebGL podía leer memoria de GPU sin inicializar.
- **El arreglo:** el estado «limpio» solo se copia si el contenido ya está en la GPU; `IsBackingCleared()` nuevo, y
  `EnsureClear()` lo usa y falla cerrado (la importación se para en vez de enlazar una textura sin inicializar). Los
  *readback* del decodificador de *raster* validan los parámetros antes de producir la representación, para que uno
  inválido no reserve memoria de GPU. Las partes de D3D (Windows) no nos afectan.
- **Adaptado (nota FlyWeb en el commit):** va sobre `0089`–`0091`. En la 156, el *readback* YUV lee directamente (sin
  `CopySharedImageHelper`), así que la producción tardía va tras la última comprobación de memoria compartida; el cambio
  de `DoBeginRasterCHROMIUM()` a `ProduceSkiaFromClientMailbox()` se queda fuera porque la 156 aún tiene ahí la ruta
  *raw draw* (no cambia el comportamiento). En la prueba de `CompoundImageBacking`, `GetDynamicAllocationFactoryRef()`
  conserva la forma de crear la fábrica de la 156, y el *include*, las comprobaciones del estado «limpio» y la prueba nueva
  `TransientBackingWritePropagatesClearedRectOnEndAccess` se han puesto a mano (solo cambiaba el contexto).
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con
  `--gtest_filter='CompoundImageBacking*:RasterDecoderOOPReadbackOrderTest*:GLES2DecoderPassthroughTest.*:GLES2DecoderPassthroughCompoundImageTest.*'`.

## `chromium/0093`: [159 Alto, «revisar»] GPU, el decodificador *passthrough* exige acceso activo para leer una SharedImage por GL (crbug 577345414; CVE-2026-148108)

Uno de los 17 «revisar» del boletín de la 159. Main **`a7bd770318`** (05-11; Change-Id `I0deaaa928c…`; bug 577345414).
Sin merge M156. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `0be477477b`: árbol
**`561a13f036`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** una SharedImage solo debe leerse por GL entre `BeginSharedImageAccessDirectCHROMIUM` y
  `EndSharedImageAccessDirectCHROMIUM`, pero el decodificador *passthrough* no lo exigía: `glReadPixels`,
  `glCopyTexImage2D`, `glCopyTexSubImage2D/3D`, `glBlitFramebufferCHROMIUM`, `glCopyTextureCHROMIUM` y
  `glCopySubTextureCHROMIUM` podían leerla fuera de un acceso, sin sincronizar con los demás usuarios (memoria sin
  inicializar en el proceso de GPU).
- **El arreglo:** esas llamadas dan `GL_INVALID_OPERATION` si leen una SharedImage sin acceso activo, tras la bandera
  `EnforceSharedImageAccessForGLReads` (activa por defecto). `PassthroughResources` guarda un índice de identificador de
  servicio a identificadores de cliente (`AddSharedImage()`, `RemoveSharedImage()`, `shared_image_client_ids_by_service_id`).
- **Adaptado (nota FlyWeb en el commit):** en main va antes que `0091`; aquí va detrás de la cadena `0089`–`0092`, así que la
  bandera, el *include* de `strcat`, las dos funciones nuevas y las comprobaciones de `ReadPixels`/`ReadPixelsAsync` se han
  puesto a mano (solo cambiaba el contexto) y la prueba nueva va al final del fichero. Además devuelve `0091` a la forma de
  main: la importación pasa por `AddSharedImage()` y vuelven las tres comprobaciones de las pruebas que `0091` tuvo que
  quitar.
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con
  `--gtest_filter='*GLES2DecoderPassthroughSharedImageReadAccessTest*:GLES2DecoderPassthroughTest.*:GLES3WebGLDecoderPassthroughTest.*'`.

## `chromium/0094`: [M159, caso 0011] File System Access, al mover un directorio se comprueba lo que contiene contra la lista de bloqueo (crbug 580389132)

Merge oficial 8154 **`c6b3f0a2e5`** (04-12; main `cdc0603dae`; Change-Id `Ia23cd5d02b…`; bugs 592897488 y 580389132).
Sale de «Pendientes». El 10-12 llegó su merge M156 (8078 **`b036b5fc6e`**, bugs 592898140 y 580389132), pero está
resuelto para una 156 **sin** el crrev 8775387 (el *handle* no sabe su tipo y el movimiento no comprueba el origen), y
nosotros sí lo llevamos (M159 `bd44413f3d`, «FSA: validate source entry type before moving or renaming»). Es el caso
`0011`: se queda nuestra base, y por tanto la versión M159, que aplica limpia; el merge M156 no aplica sobre nuestro
árbol. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `561a13f036`: árbol **`034245bd29`**.

- **El fallo:** al mover o renombrar un directorio solo se comprobaba el destino contra la lista de rutas sensibles, no lo
  que contiene; se podían meter, por ejemplo, ficheros bloqueados dentro de `.git/objects` o `.git/refs`.
- **El arreglo:** tras confirmar el origen, se listan sus descendientes en un hilo bloqueante (sin seguir enlaces) y se
  comprueba cada ruta de destino con `AccessTrigger::kProgrammaticWrite`, tras `kFileSystemAccessWriteBlocklistCheck`.
  Una entrada bloqueada, un listado incompleto o un origen que no se puede listar hacen fallar el movimiento.
- **Brave:** sobrescribe `file_system_access_handle_base.cc/.h` (`chromium_src`) para que `move()` y `rename()` solo
  funcionen en el sistema de ficheros privado del origen (OPFS); en el disco real ya devuelven «no soportado», y además
  Brave apaga por defecto la API (`kFileSystemAccessAPI`). El diff no toca `DoMove`, `DoRename` ni `GetChildURL`, así que
  sus macros no le afectan. Alcance reducido, pero se lleva como cualquier arreglo oficial.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** las del commit, `content_unittests` con `--gtest_filter='*FileSystemAccess*'` y
  `browser_tests` con `--gtest_filter='ChromeFileSystemAccessPermissionContextBrowserTest.*'`.

## `chromium/0095`: [159 Alto, «revisar»] Blink, animaciones: se revalida el `ComputedStyle` al resolver fotogramas clave (crbug 580999992; CVE-2026-147960)

Uno de los 17 «revisar» del boletín de la 159. Main **`cae7dcce0a`** (05-11; Change-Id `I09333d8b8c…`; bug 580999992).
Sin merge M156. Va con autor y fechas originales. Verificado con `git apply --cached` sobre `034245bd29`: árbol
**`3c48067876`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** `StyleResolver::ComputeValue()` guardaba el `ComputedStyle` del elemento antes de crear
  `StyleResolverState`, que recorre el árbol plano y puede recalcular la asignación de *slots*; si el elemento se quedaba
  sin *slot*, su estilo se borraba y el puntero guardado quedaba colgado (UAF en el renderizador). Las curvas de animación
  del compositor y los *paint worklets* nativos daban por hecho que el estilo seguía ahí.
- **El arreglo:** se vuelve a pedir y comprobar `GetComputedStyle()` tras crear el estado, y se añaden comprobaciones de
  nulo y de estado en `CompositorAnimationCurve`, `CompositorAnimationColorCurve`, `ClipPathPaintDefinition` y
  `NativePaintWorkletData`.
- **Adaptado (nota FlyWeb en el commit):** el `ComputeValue()` de la 156 no tiene el parámetro `has_attr`, así que su bloque
  se ha puesto a mano (el cambio es el mismo). En `compositor_animation_curve_test.cc`, los *includes*, la base
  `RenderingTest`, `GetAnimation(id)` y las dos pruebas nuevas se han colocado a mano (solo cambiaba el contexto).
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='CompositorAnimationCurveTest.*:BackgroundColorPaintDefinitionTest.*'`
  y la prueba web nueva `animations/web-animations/iframe-shadow-dom-keyframe-snapshot-crash.html`.

## `chromium/0096`: [M156] Descargas, ciclo de vida de `DownloadRequestLimiter` (crbug 590484045)

Merge oficial 8078 **`47b0e21718`** (10-12; main `222d8e1c8c`; Change-Id `I53754a79bf…`; bugs 593321033 y 590484045). Su
gemelo M159 es 8154 `bcaf6ead55`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales.
Verificado con `git apply --cached` sobre `3c48067876`: árbol **`f0a35839f8`**. Brave tiene `chromium_src` en
`chrome/browser/download`, pero no de estos ficheros.

- **El fallo:** actualizaciones reentrantes de la barra de direcciones, *callbacks* síncronos y avisos de ajustes de
  contenido podían borrar el `TabDownloadState`, soltar el `DownloadRequestLimiter` o invalidar un `url::Origin` del
  llamante mientras `CanDownloadImpl()` y los manejadores de la decisión del aviso seguían en marcha (UAF en el
  navegador).
- **El arreglo:** el contador se actualiza antes de las llamadas reentrantes, `TabDownloadState` se sigue con su propio
  `WeakPtrFactory`, el *limiter* se retiene con un `scoped_refptr` durante los *callbacks*, el origen se copia por valor y
  las entradas del mapa se gestionan con `std::unique_ptr`.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='DownloadRequestLimiterTest.*'` (el commit trae siete pruebas
  nuevas).

## `chromium/0097`: [M156] *html-in-canvas*, `MailboxTextureBacking` se queda en un solo hilo (crbug 569129173)

Merge oficial 8078 **`0fac7a1243`** (10-12; main `bf298c5fc5`; Change-Id `Ide09e9375d…`; bugs 572178208 y 569129173).
Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached`
sobre `f0a35839f8`: árbol **`3bf78a9a42`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** con *html-in-canvas* anidado, `GetCanvasSnapshot` grababa la instantánea de un *canvas* interno sin
  pasarla antes a no acelerada; al enviarla a un *worker* mediante `ElementImage`, un `MailboxTextureBacking` atado al
  contexto de GPU del hilo principal se usaba desde varios hilos a la vez (carrera en el renderizador).
- **El arreglo:** `GetCanvasSnapshot` solo dibuja instantáneas no aceleradas, como el caso no anidado, y las
  comprobaciones de hilo de `MailboxTextureBacking` pasan a `CHECK`.
- **Alcance:** Mac y Linux, renderizador; solo con *html-in-canvas* (`drawElementImage`), función experimental.
- **Para LOCAL y D8-LINUX:** la prueba web
  `external/wpt/html/canvas/offscreen/manual/draw-element-image/offscreenCanvas-drawElementImage-worker.tentative.html`.

## `chromium/0098`: [M156] Descargas (2/7), `ParallelDownloadJob` conserva la identidad de la petición (crbug 574520172)

Merge oficial 8078 **`c46cd3eaaa`** (10-12; main `06216cc9ac`; Change-Id `I13be6fa6e7…`; bugs 595016872 y 574520172).
Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached`
sobre `3bf78a9a42`: árbol **`7d3255215b`**. Brave sobrescribe `download_task_runner.cc/.h` (`chromium_src`): su `.cc`
incluye el original y su macro solo afecta a `SetIOTaskRunner`, que el merge no cambia; el `ScopedIOTaskRunnerForTesting`
nuevo convive con su `ClearIOTaskRunnerForTesting()`.

- **El fallo:** las peticiones adicionales de una descarga en paralelo se creaban sin el modo de *fetch*, el modo de
  credenciales, el iniciador ni la `IsolationInfo` de la descarga original, así que podían salir con otro contexto de
  seguridad (por ejemplo, con *cookies* que la original no llevaba).
- **El arreglo:** `ParallelDownloadJob::CreateRequest()` copia esos cuatro datos de la descarga original.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con
  `--gtest_filter='ParallelDownloadJobTest.CreateRequestPreservesRequestSecurityContext'`.

## `chromium/0099`: [M156] Descargas (3/9), Background Fetch sin descargas en paralelo (crbug 574520172)

Merge oficial 8078 **`1e21693df2`** (10-12; main `fa0fc0cb94`; Change-Id `I25b41f328b…`; bugs 595016872 y 574520172).
Misma serie que `0098`. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached`
sobre `7d3255215b`: árbol **`3a3222ab8c`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** Background Fetch y otras peticiones que no son de navegación podían repartirse en varias peticiones en
  paralelo, lo que complica respetar las reglas de CORS y de credenciales.
- **El arreglo:** `DownloadJobFactory` solo usa descarga en paralelo para peticiones de navegación con credenciales
  `include`.
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con `--gtest_filter='DownloadJobFactoryTest.*'`.

## `chromium/0100`: [M156] Blink, `SVGImage::ServiceAnimations()` retiene la `SVGImage` (crbug 593151081)

Merge oficial 8078 **`8da18df778`** (10-12; main `b99edf468d`; Change-Id `I2c67699712…`; bugs 594603993 y 593151081).
Sustituye la espera del M159 `85a76d21ae`, que sale de «Pendientes» (mismo cambio). Gravedad sin publicar. Aplica limpio,
con autor y fechas originales. Verificado con `git apply --cached` sobre `3a3222ab8c`: árbol **`cab0d2c114`**. Brave no
parchea ni sustituye este fichero.

- **El fallo:** los avisos a observadores durante `UpdateAllLifecyclePhasesExceptPaint()` podían llamar a
  `ImageResourceContent::ClearImage()` y soltar la última referencia a la `SVGImage`; con el apagado diferido de
  `~SVGImage()` (`SvgImageDeferShutdown`, que nuestro árbol ya lleva), `ServiceAnimations()` seguía sobre un objeto
  liberado (UAF en el renderizador).
- **El arreglo:** `ServiceAnimations()` retiene un `scoped_refptr<SVGImage>` hasta que termina.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** el commit no trae pruebas; `blink_unittests` con `--gtest_filter='SVGImage*'` para ver que no
  rompe nada.

## `chromium/0101`: [M156] Los documentos MHTML solo reciben la `URLLoaderFactory` de `data:` (crbug 585383377)

Merge oficial 8078 **`b61641278d`** (10-12; main `e83c16ff77`; Change-Id `I5ae95b5ab5…`; bugs 595016742 y 585383377). Gravedad
sin publicar. Aplica limpio, con sus dos pruebas nuevas (Google resolvió un conflicto en las pruebas al bajarlo a la 156), con autor y fechas originales. Verificado con `git apply --cached` sobre
`cab0d2c114`: árbol **`38d4e95f15`**. Brave tiene un parche y `chromium_src` sobre `render_frame_host_impl.{cc,h}`: sus
bloques quedan lejos (solo se desplazan 6 líneas), sus macros no aparecen en el diff y su parche sigue aplicando sobre el
árbol resultante (comprobado).

- **El fallo:** los documentos de un árbol de marcos MHTML recibían al confirmar la navegación todas las factorías por
  esquema (por ejemplo, la de `file:` o la de WebUI), elegidas según el origen o su precursor, y en los submarcos MHTML las
  comprobaciones de origen están relajadas.
- **El arreglo:** a esos documentos solo se les da la factoría de `data:`, que es lo único que Blink les deja cargar fuera
  del archivo MHTML; tras la bandera `MhtmlDataOnlySchemeSpecificFactories` (activa por defecto).
- **Alcance:** Mac y Linux, proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests` con
  `--gtest_filter='RenderFrameHostImplTest.Mhtml*'`.

Revisado y **ya cubierto**: 8078 **`af74b80eb2`** «[M156] Crash on incrementing counter overflow in cc animations» (crbug
567321055), que ya llevamos desde `3.0.1/chromium/0044` (CVE-2026-121083): el diff entero se revierte limpio sobre nuestro
árbol.

## `chromium/0102`: [M156] PDF, `handleScriptingMessage()` valida el origen del remitente (crbug 589392173)

Merge oficial 8078 **`dc3992357d`** (10-12; main `af6acaab76`; Change-Id `I5f6463c489…`; bugs 593677602 y 589392173).
Sustituye la espera del M159 `49f7afa7d4`, que sale de «Pendientes» (Google ya adaptó las pruebas a la 156: mantiene
`IN_PROC_BROWSER_TEST_P`, salta el PDF de GuestView y quita las de `post_message_proxy_test.ts` que dependían de un cambio
que la 156 no tiene). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con
`git apply --cached` sobre `38d4e95f15`: árbol **`6363a3f142`**. Brave solo parchea el `manifest.json` del visor, que este
merge no toca.

- **El fallo:** cualquier marco podía registrarse como `parentWindow_` del visor de PDF y mandarle órdenes de *scripting*
  con `postMessage()`.
- **El arreglo:** `handleScriptingMessage()` solo acepta el mismo origen, el origen del propio PDF y, para `print` e
  `initialize`, los marcos que lo incrustan.
- **Alcance:** Mac y Linux, visor de PDF (extensión).
- **Para LOCAL y D8-LINUX:** `browser_tests` con `--gtest_filter='*PDFExtension*'` y las pruebas WebUI del visor
  (`chrome/test/data/pdf/post_message_proxy_test.ts`, `ink2_test.ts`).

## `chromium/0103`: [M156] Blink, invalidación de estilo en `moveBefore` de nodos *slotted* (crbugs 576125502, 577329463)

Merge oficial 8078 **`4d5e5d1c1b`** (10-12; main `3bea7d665d`; Change-Id `I4d90ae0bf0…`; bugs 594897515, 576125502 y
577329463). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con
`git apply --cached` sobre `6363a3f142`: árbol **`2cadb9a41f`**. Brave no parchea ni sustituye estos ficheros.

- **El fallo:** al mover con `moveBefore` un elemento *slotted* entre el *slot* y el *host* sin cambiar su padre en el
  árbol plano, se evitaban invalidaciones de estilo con asignaciones de *slot* ya caducadas y quedaba estilo obsoleto.
- **El arreglo:** se relajan las condiciones para llamar a `ParentSlotChanged()` en
  `HTMLSlotElement::UpdateFlatTreeNodeDataForAssignedNodes` y se invalida lo que hace falta.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='*MoveElementBetweenShadowHostAndSlot*'`.

## `chromium/0104`: [M156] Blink, sin eventos `blur`/`change` al quitar un elemento mientras el *script* está prohibido (crbug 593057701)

Merge oficial 8078 **`c6143468da`** (10-12; main `21a936d8ed`; Change-Id `I010a6d552c…`; bugs 594197813 y 593057701).
Sustituye la espera del M159 `0f0fe61558`, que sale de «Pendientes». Gravedad sin publicar. **Adaptado (nota FlyWeb en el
commit):** solo el bloque de *includes* de `document_test.cc` se ha puesto a mano (la lista de la 156 es otra). Va con autor
y fechas originales. Verificado con `git apply --cached` sobre `2cadb9a41f`: árbol **`41aa2df2a7`**. Brave tiene
`chromium_src` y parche sobre `document.cc` y parche sobre `runtime_enabled_features.json5`: su `chromium_src` no define
macros y sus dos parches siguen aplicando sobre el árbol resultante (comprobado).

- **El fallo:** al quitar un elemento con foco dentro de un `ScriptForbiddenScope` (por ejemplo, al reconstruir el árbol
  *shadow* de un `<use>` de SVG) se despachaban eventos `blur` y `change` síncronos, y escuchadores nativos como
  Observable podían reentrar.
- **El arreglo:** se omiten esos eventos siempre que el *script* esté prohibido, tras una bandera de emergencia estable,
  y se prohíbe despachar eventos al actualizar árboles *shadow* de `<use>`.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='DocumentTest.RemoveFocusedElementOfSubtreeOmitsBlurWhenScriptForbidden:SVGUseElementTest.RebuildShadowTreeWithFocusedInstanceOmitsBlurEvents'`.

## `chromium/0105`: [M156] Blink, el cursor no se ancla en pseudoelementos (crbug 589701327)

Merge oficial 8078 **`96841650d6`** (10-12; main `a2f044cad5`; Change-Id `I9dbde92798…`; bugs 593676889 y 589701327). Su
gemelo M159 es 8154 `c056d646ba`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales.
Verificado con `git apply --cached` sobre `41aa2df2a7`: árbol **`d398d7af34`**. El parche de Brave sobre
`runtime_enabled_features.json5` sigue aplicando.

- **El fallo:** `PositionForPoint()` e `InlineCaretPosition::ToPositionInDOMTreeWithAffinity()` podían crear posiciones
  ancladas en un `PseudoElement` (por ejemplo, en `::view-transition-group()`), que no es un nodo del DOM normal.
- **El arreglo:** esas posiciones se llevan al elemento de origen del pseudoelemento.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='CaretPositionTest.DisplayLockedPseudoElementWithPointerEventsNone:CaretPositionTest.BidiAdjustmentNextToInlineBlockPseudoElement'`.

Revisado y **ya cubierto**: 8078 **`6fd717855d`** «[M156] Guard against re-hashing in SVGResource::ResourceContainer»
(crbug 566377255), que ya llevamos desde `3.0.1/chromium/0043` (CVE-2026-121118): el diff entero se revierte limpio sobre
nuestro árbol.

## `chromium/0106`: [M156] Blink, `CanvasNon2DResourceProvider::OnFlushForImage()` sin uso tras liberar (crbug 589323194)

Merge oficial 8078 **`aafb480866`** (11-12; main `419e8c8c94`; Change-Id `Ib40659829c…`; bugs 595016820 y 589323194). Su
gemelo M159 es 8154 `34dfc101b2`. Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales.
Verificado con `git apply --cached` sobre `d398d7af34`: árbol **`ab486f9e7e`**. Brave no toca estos ficheros.

- **El fallo:** `OnFlushForImage()` leía el identificador de contenido con `cached_snapshot_->PaintImageForCurrentFrame()`.
  Con el contexto de GPU compartido perdido, eso acaba en `EstablishGpuChannelSync()`, que puede lanzar una recolección
  de Oilpan y el `Dispose()` del contexto WebGL dueño: se libera el proveedor mientras sigue en la pila (uso tras liberar).
- **El arreglo:** se compara directamente con `cached_content_id_`, que ya guarda ese identificador.
- **Alcance:** Mac y Linux, renderizador (WebGL y canvas no 2D).
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='CanvasNon2DResourceProviderTest.OnFlushForImageReleasesCachedSnapshotOnMatchingContentId'`.

## `chromium/0107`: [M156] GPU, el decodificador *passthrough* rechaza `ReadPixels` con un paso de fila de 256 MiB o más (crbug 591908983)

Merge oficial 8078 **`2f96e513e5`** (11-12; main `7718390d20`; Change-Id `I21e89ca363…`; bugs 595017282 y 591908983).
Su gemelo M159 es 8154 `5fcebfa8f7` (quitado de «Pendientes»). Gravedad sin publicar. Va con autor y fechas originales,
con sus pruebas. **Adaptado:** los dos bloques de `gles2_cmd_decoder_passthrough_doers.cc` se han puesto a mano delante de
las comprobaciones `CheckReadFramebufferSharedImageAccess()` que ya llevamos (`chromium/0093`, de main `a7bd770318`), en
el mismo orden que en main; las líneas cambiadas son idénticas a las del merge (nota FlyWeb en el commit). Verificado con
`git apply --cached` sobre `ab486f9e7e`: árbol **`a93b806420`**. Brave no toca estos ficheros.

- **El fallo:** `ReadPixels` a memoria del cliente y su versión asíncrona no tenían el límite `kMaxReadbackRowBytes` que
  ya tiene `ReadbackARGBImagePixelsINTERNAL`. Con un ancho enorme, algunos controladores GLES calculan el paso de fila en
  32 bits con signo, que da la vuelta y escribe filas antes del destino.
- **El arreglo:** `ReadPixelsRowPitchTooLarge()` rechaza con `GL_INVALID_VALUE` las lecturas con paso de fila de 256 MiB
  o más.
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con
  `--gtest_filter='GLES2DecoderPassthroughTest.ReadPixelsRejectsLargeRowPitch:GLES2DecoderPassthroughTest.ReadPixelsAllowsRowPitchBelowLimit:GLES3DecoderPassthroughTest.ReadPixelsAsyncRejectsLargeRowPitch'`.

## `chromium/0108`: [M156] Live Caption, `CaptionBubbleContextViews::Activate()` sin uso tras liberar (crbug 590106545)

Merge oficial 8078 **`edd54ad47a`** (11-12; main `47aaba96b5`; Change-Id `I73bb7337d7…`; bugs 590106545 y 592452494). Su
gemelo M159 es 8154 `293ddf5700`. Gravedad sin publicar. Trae dentro el arreglo de la prueba de crrev.com/c/8886849.
Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached` sobre `a93b806420`: árbol
**`4ab9e0f86d`**. Brave no toca estos ficheros.

- **El fallo:** al volver a una pestaña en segundo plano marcada para recargar, `ActivateTabAt()` podía sustituir su
  `RenderFrameHost` y destruir el `DocumentService` dueño de `CaptionBubbleContextViews` antes de volver; luego se leía
  `this->web_contents_` (uso tras liberar en el navegador).
- **El arreglo:** se guarda un `WeakPtr` al `WebContents` antes de activar la pestaña y se comprueba después.
- **Alcance:** Mac y Linux, proceso del navegador (subtítulos automáticos).
- **Para LOCAL y D8-LINUX:** `interactive_ui_tests` con
  `--gtest_filter='*CaptionBubbleControllerViewsTest.BackToTabButtonReloadsInactiveTab*'` (prueba parametrizada).

## `chromium/0109`: [M156] SVG/SMIL, sin uso tras liberar en `ElementSMILAnimations::RemoveAnimation()` (crbug 589666181)

Merge oficial 8078 **`c6998e784d`** (11-12; main `d9339ed0d5`; Change-Id `I7eb31a88d5…`; bugs 590700123 y 589666181). Su
gemelo M159 es 8154 `2452f0ec77` (quitado de «Pendientes»). Gravedad sin publicar. Aplica limpio (el M159 no aplicaba),
con autor y fechas originales; no trae pruebas. Verificado con `git apply --cached` sobre `4ab9e0f86d`: árbol
**`3f8d04dd31`**. Brave no toca estos ficheros.

- **El fallo:** `RemoveAnimation()` guardaba un iterador de `sandwiches_` mientras `SMILAnimationSandwich::Remove()`
  llamaba a `ClearAnimationValue()`, que puede cambiar ese mapa (por ejemplo, con `<feImage href>` animado) y dejar el
  iterador colgando.
- **El arreglo:** `Remove()` devuelve si hay que limpiar el valor animado, y la entrada vacía se borra antes de llamar a
  `ClearAnimationValue()`; además, `registered_animation_` se limpia antes de `RemoveAnimation()`.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** sin prueba propia; `blink_unittests` y las web tests de `svg/animations/` como humo.

## `chromium/0110`: [M156] Commerce, `CommerceUiTabHelper` resiste su destrucción reentrante (crbug 584266380)

Merge oficial 8078 **`b244753553`** (11-12; main `f14df77139`; Change-Id `I0b2d7a5ff2…`; bugs 595016914 y 584266380). Su
gemelo M159 es 8154 `acb6ca5a98` (quitado de «Pendientes»). Gravedad sin publicar. Aplica limpio (el M159 no aplicaba),
con autor y fechas originales; el merge M156 no trae la prueba de main. Verificado con `git apply --cached` sobre
`3f8d04dd31`: árbol **`6a6bb55aba`**. Brave no toca este fichero.

- **El fallo:** `MakeShoppingInsightsSidePanelUnavailable()` guardaba un puntero crudo a `SidePanelEntry` a través de
  `SidePanelUI::Close()`, que puede acabar destruyendo la pestaña y el propio *helper* (uso tras liberar en el navegador).
- **El arreglo:** tras `Close()` se comprueba un `WeakPtr` antes de tocar el estado.
- **Alcance:** Mac y Linux, proceso del navegador (panel lateral de compras).
- **Para LOCAL y D8-LINUX:** sin prueba propia en el merge; `unit_tests` con `--gtest_filter='*CommerceUiTabHelperTest*'`
  (pruebas parametrizadas) como humo.

## `chromium/0111`: [M156] CSS, `pseudo_ancestor_index` no avanza en sub-coincidencias fallidas ni en `@scope` (crbug 591883281)

Merge oficial 8078 **`aacbedd74a`** (11-12; main `75f1d47ffa`; Change-Id `I47e94220e3…`; bugs 594608036 y 591883281). Su gemelo M159 es 8154
`64b9a01a85`. Gravedad sin publicar. Aplica limpio, con sus pruebas (unitarias y dos WPT), con autor y fechas originales.
Verificado con `git apply --cached` sobre `6a6bb55aba`: árbol **`0343540fe8`**. Brave no toca estos ficheros.

- **El fallo:** al casar reglas contra un pseudoelemento (como `::marker`), `SelectorChecker` podía avanzar
  `pseudo_ancestor_index` en coincidencias que luego fallaban (`:not()`, `:has()`, `:nth-child(… of …)`, `::slotted()`) o
  al activar `@scope`; reglas que no nombran `::marker` acababan aplicándose a él y se saltaban su filtro de propiedades.
- **El arreglo:** el índice solo se propaga cuando la sub-coincidencia acierta, y `@scope` aísla ese estado.
- **Alcance:** Mac y Linux, renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='SelectorCheckerTest.ScopeActivationPreservesFlagsAndIsolatesPseudoState:SelectorCheckerTest.UncachedPseudoHasDoesNotAdvancePseudoAncestorIndex'`,
  y las WPT `css/css-cascade/scope-pseudo-element-matching.html` y
  `css/css-pseudo/marker-not-matched-by-other-pseudo-selectors.html`.

Revisado y **ya cubierto**: 8078 **`ea9a01ccab`** «[M156] Fix style invalidation for moveBefore into shadow root and/or
slot» (main `b358be4d8c`; crbugs 584768584, 576136338, 577332970, 575200203), que ya llevamos como `chromium/0053` (Alto
de la 159): sus líneas cambiadas son idénticas a las de nuestro commit; solo cambia el sitio de la prueba de
`node_test.cc`, que pusimos a mano. No se monta.

## `chromium/0112`: [M156] Views, `SublevelManager` no guarda iteradores a través del apilado nativo (crbug 590077497)

Merge oficial 8078 **`3141021fba`** (12-12; main `f1c76613ec`; Change-Id `If26e66eaf1…`; bugs 593676891 y 590077497). Su
gemelo M159 es 8154 `687f0b363e`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales.
Verificado con `git apply --cached` sobre `0343540fe8`: árbol **`3f2d778381`**. Brave no toca estos ficheros.

- **El fallo:** `SublevelManager::OrderChildWidget()` guardaba iteradores de `children_` mientras llamaba a
  `Widget::StackAboveWidget()`; en Aura eso recalcula la oclusión de forma síncrona y sus observadores pueden crear,
  reordenar o destruir *widgets* hijos, dejando los iteradores colgando (uso tras liberar en el navegador).
- **El arreglo:** se termina de actualizar `children_` antes de cualquier apilado nativo y, en Aura, la oclusión se
  aplaza durante toda la operación.
- **Alcance:** Linux (Aura, las dos partes) y Mac (la parte independiente de plataforma); proceso del navegador.
- **Para LOCAL y D8-LINUX:** `views_unittests` con `--gtest_filter='*SublevelManagerTest.Reentrant*:*SublevelManagerTest.OcclusionDeferredAcrossTwoStepNextWidgetStacking*'`
  (pruebas parametrizadas).

## `chromium/0113`: [M156] Service Worker, los metadatos de una respuesta se omiten si la lectura no da el tamaño esperado (crbug 583757594)

Merge oficial 8078 **`f7a9161601`** (14-12; main `22dedd0bd0`; Change-Id `Ie6017e020b…`; bugs 595017510 y 583757594).
Su gemelo M159 es 8154 `b29744f242` (sale de «Pendientes»); las líneas cambiadas son las mismas. Gravedad sin publicar.
Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached` sobre `3f2d778381`:
árbol **`312056ac67`**. Brave no toca estos ficheros.

- **El fallo:** al leer la cabecera de una respuesta guardada, `ServiceWorkerResourceReaderImpl` reservaba el búfer de
  metadatos con el tamaño declarado (un `int64_t` que pasaba a `int` sin comprobar) y lo entregaba entero aunque la
  lectura del disco devolviera menos bytes.
- **El arreglo:** comprueba que el tamaño cabe en un `int`, lee con el tamaño real del búfer y, si la lectura no da
  exactamente ese número de bytes, devuelve la cabecera sin metadatos y con el estado original.
- **Alcance:** Mac y Linux; servicio de almacenamiento (proceso del navegador o de utilidad).
- **Para LOCAL y D8-LINUX:** `components_unittests` con `--gtest_filter='ServiceWorkerStorageControlImplTest.ReadResponseHeadConcurrentMetadata*'`.

## `chromium/0114`: [M156] Storage, las bases de datos del sistema de ficheros del *sandbox* solo se reparan si están corruptas (crbug 583008762)

Merge oficial 8078 **`b27e28b210`** (14-12; main `f2e8cb80c2`; Change-Id `Ied395875f2…`; bugs 596733681 y 583008762;
*Pure-Cherry-Pick*). Su gemelo M159 es 8154 `0cd045d3de`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con
autor y fechas originales. Verificado con `git apply --cached` sobre `312056ac67`: árbol **`b2b7b60d5f`**. Brave no
toca estos ficheros.

- **El fallo:** `SandboxOriginDatabase::Init()` y `SandboxDirectoryDatabase::Init()` trataban cualquier `IOError` al
  abrir la base de datos como corrupción. Un error pasajero las hacía reparar la base (lo que puede perder entradas) o,
  si la reparación también fallaba, borrarla junto con los ficheros que registra.
- **El arreglo:** solo se repara o se borra ante corrupción, incluido el `IOError` de un `MANIFEST` que falta (el caso
  que describían los comentarios originales); los demás errores hacen fallar la apertura, que se puede reintentar.
- **Alcance:** Mac y Linux; proceso del navegador (sistema de ficheros del *sandbox* de las webs).
- **Para LOCAL y D8-LINUX:** `storage_unittests` con `--gtest_filter='SandboxDirectoryDatabaseTest.NoRecoveryForTransientErrorTest:SandboxOriginDatabaseTest.NoRecoveryForTransientErrorTest'`.

## `chromium/0115`: [M156] File System, se quita el IPC sin uso `FileSystemManager::GetPlatformPath` (crbug 583672969)

Merge oficial 8078 **`f37cea1baa`** (14-12; main `7383405301`; Change-Id `I4f2a81c6b9…`; bugs 584272432, 583672969 y
40810215). Su gemelo M159 es 8154 `691b55781e` (sale de «Pendientes»); las líneas cambiadas son las mismas (el merge
M156 trae el contexto de `file_system.mojom` adaptado a la 156). Gravedad sin publicar. Aplica limpio, con autor y
fechas originales. Verificado con `git apply --cached` sobre `b2b7b60d5f`: árbol **`33b6b1acef`**. Brave no toca estos
ficheros.

- **El fallo:** el método Mojo síncrono `FileSystemManager::GetPlatformPath()` (con `DoGetPlatformPath()`,
  `SyncGetPlatformPath()` y `kGetLocalPath`) se añadió para Pepper y no tiene llamantes desde que Pepper se quitó, pero
  seguía expuesto al renderizador.
- **El arreglo:** borra el método Mojo y toda su fontanería en el navegador y en `storage` (15 ficheros), con sus
  pruebas.
- **Alcance:** Mac y Linux; frontera renderizador-navegador.
- **Para LOCAL y D8-LINUX:** no trae pruebas nuevas (solo borra las del método quitado); basta con que compilen
  `content_unittests`, `storage_unittests` y `blink_unittests`.

## `chromium/0116`: [M156] Blink, `Document::CheckCompletedInternal()` se aplaza con el *script* prohibido (crbug 591409498)

Merge oficial 8078 **`64393e44c2`** (14-12; main `fae17f7a71`; Change-Id `I22984c72b3…`; bugs 594603388 y 591409498).
Su gemelo M159 es 8154 `0add0a0a31` (sale de «Pendientes»; no aplicaba a la 156 por contexto); las líneas cambiadas son
las mismas. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales. Verificado con
`git apply --cached` sobre `33b6b1acef`: árbol **`b8d4bbc9e5`**. **Brave toca dos de los ficheros, sin choque:**
`chromium_src/.../dom/document.cc` solo envuelve el original con `#include` (no toca `CheckCompletedInternal()`), y sus
parches de `document.cc` (bloque en la línea ~7692) y de `runtime_enabled_features.json5` (bloques en ~1455 y ~2811)
quedan lejos de los bloques del merge (~362, ~4484 y ~2315).

- **El fallo:** llamar a `CheckCompletedInternal()` de forma síncrona con el *script* prohibido o durante el estilo o el
  *layout* podía entrar en `DispatchLoadEventAndFinalize()`, lanzar eventos `load` o un `UpdateStyleAndLayout()` anidado
  en un documento padre, y dejar que el JS de la página cambiara el DOM mientras otro marco estaba en `PerformLayout()`.
- **El arreglo:** en esos casos se aplaza con `CheckLoadEventSoon()` (salvo en imágenes SVG aisladas), bajo el
  interruptor `DeferCheckCompletedWhenScriptForbidden` en `runtime_enabled_features.json5`.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='DocumentSimTest.DeferCheckCompletedWhenScriptForbidden:DocumentSimTest.CheckCompletedSyncWhenKillswitchDisabled'`.

## `chromium/0117`: [M156] Content Settings, un observador que se destruye al ser avisado ya no causa un uso tras liberar (crbug 591887565)

Merge oficial 8078 **`850033d02c`** (14-12; main `37259eedde`; Change-Id `I2e044a1156…`; bugs 594604111 y 591887565).
Su gemelo M159 es 8154 `d232e1cf11`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas
originales. Verificado con `git apply --cached` sobre `b8d4bbc9e5`: árbol **`6006fac475`**. **Brave toca dos de los
ficheros, sin choque:** `chromium_src/.../host_content_settings_map.cc` solo renombra `PrefProvider` a
`BravePrefProvider` alrededor del `#include` del original, y su parche de `core/browser/BUILD.gn` (bloques en ~2 y ~90)
queda lejos de las dos líneas que añade el merge (~15 y ~124). Los observadores de Brave
(`BraveShieldsTabHelper`, `DefaultBraveShieldsHandler`, `BravePrefProvider`, `PermissionLifetimeManager`) sobrescriben
una sola de las dos sobrecargas, así que siguen recibiendo el aviso.

- **El fallo:** `HostContentSettingsMap` y `ObservableProvider` llamaban seguidas a las dos sobrecargas de
  `Observer::OnContentSettingChanged()` sobre el mismo observador; si la primera lo destruía, la segunda lo usaba ya
  liberado (navegador).
- **El arreglo:** la sobrecarga con `ContentSettingsTypeSet` pasa a reenviar por defecto a la antigua (nuevo
  `content_settings_observer.cc`), y los bucles solo llaman a una sobrecarga por observador.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='HostContentSettingsMapTest.ObserverSelfDestroysOnContentSettingChanged'`
  y `components_unittests` con `--gtest_filter='ContentSettingsObservableProviderTest.*'`.

## `chromium/0118`: [M156] Media Router, el diálogo de enviar a pantalla aguanta que se destruya su pestaña al activarla (crbug 591883273)

Merge oficial 8078 **`8658ba56dd`** (14-12; main `ef2c15ac0b`; Change-Id `Ia9cd93f8eb…`; bugs 595016990 y 591883273).
Su gemelo M159 es 8154 `e7578329d6`. Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas
originales. Verificado con `git apply --cached` sobre `6006fac475`: árbol **`edfd9702e1`**. Brave tiene
`chromium_src/chrome/browser/media/router/media_router_feature.cc`, que no está entre los ficheros del merge.

- **El fallo:** activar la pestaña que inicia el diálogo (o mostrar el *widget*) puede avisar de forma síncrona a los
  observadores de activación de ventana y destruir esa pestaña, que es dueña de `MediaRouterDialogController` como
  `WebContentsUserData`; el código seguía usando el controlador ya liberado (navegador).
- **El arreglo:** `WeakPtr` alrededor de `ActivateContents()` / `ShowDialog()` en
  `MediaRouterDialogControllerViews` y `MediaRouterDialogController::FocusOnMediaRouterDialog()`, comprobación de un
  `WebContentsDelegate` nulo y `fullscreen_blocker_` en la pila hasta que la activación termina.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con `--gtest_filter='MediaRouterDialogControllerViewsUnitTest.*'`,
  `components_unittests` con `--gtest_filter='MediaRouterDialogControllerTest.*'` y `browser_tests` con
  `--gtest_filter='CastDialogCoordinatorTest.ShowDialogDestroysCoordinatorDuringShow'`.

## `chromium/0119`: [M156] Blink, View Transitions, se reevalúa el documento dueño tras `SkipTransition()` (crbug 591887568)

Merge oficial 8078 **`2d43c68e6b`** (14-12; main `c4deec65cb`; Change-Id `I90602826198…`; bugs 593676895 y
591887568). Su gemelo M159 es 8154 `f604ac81fc`. Gravedad sin publicar. Aplica limpio, con su WPT, con autor y fechas
originales. Verificado con `git apply --cached` sobre `edfd9702e1`: árbol **`d22c433fe2`**. Brave no toca este
fichero.

- **El fallo:** `SkipTransition()` dentro de `ViewTransitionSupplement::StartTransition()` puede ejecutar *script* que
  mueve el elemento a otro documento, lo desconecta o empieza otra transición; el documento se había guardado antes, así
  que el `ViewTransitionSupplement` viejo se quedaba con una transición cuyo elemento estaba ya en otro marco.
- **El arreglo:** tras cada `SkipTransition()` se vuelven a comprobar la navegación y las transiciones activas, se
  delega en el documento nuevo si el elemento se ha movido y el documento se evalúa después.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** la WPT `external/wpt/css/css-view-transitions/move-element-on-skip-during-start.html` con
  `run_web_tests.py`.

## `chromium/0120`: [M156] Graphite, el proceso de la GPU sale en cuanto Dawn pierde el contexto (crbug 586650575)

Merge oficial 8078 **`5c443f1f43`** (14-12; main `d03ec5fdb0`; Change-Id `Iebd05d003d…`; bugs 588203879 y 586650575).
Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached`
sobre `d22c433fe2`: árbol **`b7cb2b6409`**. Brave no toca estos ficheros. Entra también por la regla de Dawn
(«salvo Graphite-Dawn en macOS 11 o posterior», COORDINACIÓN-67, 14-12).

- **El fallo:** un error recuperable de Dawn (por ejemplo, falta de memoria) puede tirar un *command buffer* sin matar el
  `wgpu::Device`; `DawnSharedContext::MarkContextLost()` solo anotaba la causa, y los comandos y lecturas siguientes se
  ejecutaban contra memoria de la GPU sin inicializar o caducada.
- **El arreglo:** `GpuServiceImpl` (fuera de proceso) registra en `DawnContextProvider` una *callback* de salida, y
  `MarkContextLost()` termina el proceso de la GPU de forma síncrona con `RestartGpuProcessForContextLoss`.
- **Alcance:** macOS 11 o posterior (Skia Graphite sobre Dawn-Metal: la 7,1 y Monterey); en 10.14/10.15 y Linux, Graphite
  no corre.
- **Para LOCAL y D8-LINUX:** `gpu_unittests` con `--gtest_filter='DawnContextProviderTest.ErrorExitCallbackInvokedOnError'`
  (solo se compila con `skia_use_dawn`).

## `chromium/0121`: [M156] WebXR, más puntos de entrada de GL respetan los *framebuffers* opacos (crbugs 580843121, 586238776)

Merge oficial 8078 **`4f337b74d7`** (14-12; main `8a9a56b5af`; Change-Id `I7f02f5dbd3…`; bugs 595017415, 580843121 y
586238776; *Pure-Cherry-Pick*). Su gemelo M159 es 8154 `dc75e91637`. Gravedad sin publicar. Aplica limpio, con sus WPT,
con autor y fechas originales. Verificado con `git apply --cached` sobre `b7cb2b6409`: árbol **`299a283427`**. **Brave
toca tres de los ficheros, sin choque:** sus `chromium_src` de `webgl_rendering_context_base.{cc,h}` y
`webgl2_rendering_context_base.cc` solo envuelven el original con macros de *farbling* y renombran
`getExtension`/`getSupportedExtensions`; sus parches de esos `.cc` (bloques en ~3664–4547 y ~4797–5627) quedan lejos de
los bloques del merge, y Brave no usa `CheckDepthStencilStatus()`, que el merge renombra.

- **El fallo:** varias funciones de extensiones y de WebGL2 podían acceder al *framebuffer* opaco de una capa WebXR fuera
  de un *frame* de animación XR.
- **El arreglo:** comprobación con una función auxiliar en esos puntos de entrada y limpieza de la antigua
  `CheckDepthStencilStatus()`.
- **Alcance:** Mac y Linux; renderizador (WebGL con WebXR).
- **Para LOCAL y D8-LINUX:** las WPT `external/wpt/webxr/xrWebGLLayer_framebuffer_draw.https.html` y
  `xrWebGLLayer_opaque_framebuffer.https.html` con `run_web_tests.py`. Conviene confirmar que los parches de Brave siguen
  aplicando.

## `chromium/0122`: [M156] base, `SequenceToken` y `TaskToken` pasan a 64 bits (crbug 584004150)

Merge oficial 8078 **`2f4bdcf3ab`** (14-12; main `c015900464`; Change-Id `I6cd7af5b9d…`; bugs 592051936 y 584004150).
Gravedad sin publicar. Aplica limpio, con autor y fechas originales. Verificado con `git apply --cached` sobre
`299a283427`: árbol **`87beecbd38`**. Brave no toca estos ficheros ni usa `SequenceToken`/`TaskToken`; la 156 ya tiene
`AtomicSequenceNumberT<int64_t>`.

- **El fallo:** los generadores de `SequenceToken` y `TaskToken` eran contadores atómicos de 32 bits; tras 2^32
  creaciones daban la vuelta y podían volver a emitir fichas ya ligadas a hilos o secuencias vivos (comprobaciones de
  secuencia que pasan cuando no deberían).
- **El arreglo:** las fichas y sus generadores pasan a `int64_t`.
- **Alcance:** Mac y Linux; todos los procesos.
- **Para LOCAL y D8-LINUX:** no trae pruebas nuevas; basta con que compile `base` (y `base_unittests` con
  `--gtest_filter='SequenceTokenTest.*'`, que ya existen).

## `chromium/0123`: [M156] Blink, los puntos táctiles que salen de un árbol *shadow* se reasignan a su anfitrión (crbug 591913137)

Merge oficial 8078 **`4e1eca232d`** (14-12; main `8dba77baa6`; Change-Id `I869705f80b…`; bugs 595017386 y 591913137;
*Pure-Cherry-Pick*; tag 156.0.8078.157). Gravedad sin publicar. Aplica limpio, con su WPT, con autor y fechas
originales. Verificado con `git apply --cached` sobre `87beecbd38`: árbol **`36fd84be85`**. Brave no toca estos ficheros.

- **El fallo:** quitar un nodo tocado (o un antecesor) de un *shadow root* cerrado o de agente de usuario lo devuelve al
  ámbito del documento, y `EventPath::AdjustTouchList` lo dejaba ver al DOM normal en `event.touches` (fuga de nodos
  internos del *shadow*).
- **El arreglo:** `TouchEventManager` guarda en el `pointerdown` la cadena de `OwnerShadowHost()` de cada punto y, si el
  nodo ha salido de su anfitrión, usa el anfitrión en `CreateDomTouch()` y `CurrentTouchDownElement()`.
- **Alcance:** Mac y Linux con pantalla o eventos táctiles; renderizador.
- **Para LOCAL y D8-LINUX:** la WPT `external/wpt/touch-events/touch-retargeting-dom-mutation.html` con
  `run_web_tests.py`.

## `chromium/0124`: [M156] Side Panel, la entrada activa se guarda con un `WeakPtr` al cambiar de pestaña (crbug 590484050)

Merge oficial 8078 **`2a1c79ea03`** (14-12; main `d5bf96e338`; Change-Id `If70b1e4c87…`; bugs 593677052 y 590484050).
Su gemelo M159 es 8154 `1910cda11a` (sale de «Pendientes»; no aplicaba a la 156); las líneas cambiadas son las mismas.
Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con `git apply --cached`
sobre `36fd84be85`: árbol **`2090774663`**. Brave no toca estos ficheros.

- **El fallo:** al cambiar de pestaña, quitar la vista de una entrada contextual del panel lateral puede avisar a
  observadores que dan de baja y destruyen la entrada; después se guardaba la vista a través del puntero crudo a la
  entrada ya liberada (uso tras liberar en el navegador).
- **El arreglo:** un `WeakPtr` a la entrada activa durante la retirada de la vista; solo se guarda la vista si la entrada
  sigue viva.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `browser_tests` con
  `--gtest_filter='*SidePanelCoordinatorTest.TabSwitchDeregisterDuringViewRemovalDoesNotUseAfterFree*'`.

## `chromium/0125`: [M156] Blink, invalidación de pintado dentro de un ancestro `visibility:hidden` (crbug 578678239)

Merge oficial 8078 **`f83c1d9961`** (15-12; main `f207b6aff0`; Change-Id `Id60a8f2a46…`; bugs 584579823 y 578678239).
Su gemelo M159 es 8154 `51d31786d5` (sale de «Pendientes»; no aplicaba a la 156 por `layout_object.cc`); el merge M156
viene adaptado: el cambio va en `object_paint_invalidator.cc`. Gravedad sin publicar. Aplica limpio, con sus pruebas,
con autor y fechas originales. Verificado con `git apply --cached` sobre `2090774663`: árbol **`74eda4fb53`**. Brave no
toca estos ficheros.

- **El fallo:** con un `LayoutObject` en `visibility:hidden`, la invalidación de pintado tomaba un atajo y se saltaba una
  invalidación de subárbol ya pedida, de modo que contenido visible dentro podía quedarse sin repintar.
- **El arreglo:** el atajo respeta la invalidación de subárbol pendiente.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='*ObjectPaintInvalidatorTest.VisibilityHidden*'`.

## `chromium/0126`: [M156] FSA, mapas del vigilante recursivo de inotify sincronizados (crbug 589455408, 576781982)

Merge oficial 8078 **`1fa1b8b796`** (15-12; main `64178bc9e2`; Change-Id `Ic27c830c79…`; bugs 597174655, 589455408 y
576781982). Su gemelo M159 es 8154 `dad5230595` (no estaba en «Pendientes»). Gravedad sin publicar. Aplica limpio, con
sus pruebas, con autor y fechas originales. Verificado con `git apply --cached` sobre `74eda4fb53`: árbol
**`914e1a65e7`**. Brave no toca estos ficheros.

- **El fallo:** el `FilePathWatcher` de inotify (File System Access, observadores recursivos) guarda dos mapas que deben
  ser espejo (vigilancia → ruta y ruta → vigilancia). Al mover o renombrar directorios vigilados quedaban entradas
  obsoletas; además, `UpdateRecursiveWatches()` cortaba antes de tiempo el recorrido de descendientes cuando había un
  hermano con prefijo común («dir-1» entre «dir» y «dir/child») y guardaba una referencia a un mapa que el propio
  recorrido modificaba.
- **El arreglo:** `TrackWatchForRecursion()` quita la entrada antigua antes de anotar la nueva ruta; el recorrido
  empieza tras «dir/»; la ruta del directorio cambiado se copia en vez de referenciarse.
- **Alcance:** solo Linux (inotify; en Mac se usa FSEvents); proceso del navegador.
- **Para D8-LINUX:** `content_unittests` con `--gtest_filter='FilePathWatcherTest.RecursiveWatch*'` (las cuatro pruebas
  nuevas: `RecursiveWatchSymlinkTargetDirectoryOverwrite`, `RecursiveWatchClearsChildWithSiblingPrefix`,
  `RecursiveWatchClearsChildWithTrailingSeparators` y `RecursiveWatchMoveOverwriteWithLexicographicSiblings`). En Mac
  no hay nada que probar.

## `chromium/0127`: [M156] Prerender, la reanudación por la pista No-Vary-Search se hace en una tarea aparte (crbug 588924711)

Merge oficial 8078 **`4eb6bafd47`** (15-12; main `115bb51158`; Change-Id `I2173f7f82c…`; bugs 594196818 y 588924711). Su
gemelo M159 es 8154 `1f6027ab43` (no estaba en «Pendientes»). Gravedad sin publicar. Aplica limpio, con sus pruebas,
con autor y fechas originales. Verificado con `git apply --cached` sobre `914e1a65e7`: árbol **`276044b9a0`**. Brave
tiene `chromium_src` de `chrome/browser/preloading/prerender/prerender_manager` y de `content_features`, pero este cambio
no los toca: va en `content/browser/preloading/prerender/` y su interruptor
(`kPrerenderAsyncResumeNoVarySearchHint`, activo por defecto) se define en el propio `.cc`.

- **El fallo:** `PrerenderNoVarySearchHintCommitDeferringCondition` reanudaba la navegación diferida de forma síncrona
  desde los avisos de `PrerenderHost::Observer` (`OnHeadersReceived`, `OnHostDestroyed`). El mensaje no detalla la
  consecuencia (el bug es restringido); las pruebas nuevas cubren la cancelación y el cierre del *host* mientras la
  navegación espera.
- **El arreglo:** esos avisos publican la reanudación en una tarea aparte (como ya hacía
  `PrerenderCommitDeferringCondition`); `OnBlockUntilHeadTimerElapsed` sigue síncrono; el observador pasa a
  `base::ScopedObservation` y se suelta en los tres avisos.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_unittests` con
  `--gtest_filter='PrerenderHostRegistryTest.*NoVarySearchHint*:PrerenderHostRegistryTest.CancelDeferredNavigation*'`
  (las pruebas nuevas: `TimeoutNoVarySearchHintResumesSynchronously`, `ActivateNoVarySearchHintHostWhenHeadersMatch`,
  `CancelNoVarySearchHintHostSynchronouslyWhileDeferred`,
  `CancelNoVarySearchHintHostSynchronouslyAndDestroyInitiatorOnFallback`,
  `CancelDeferredNavigationBeforePostedHostDestroyedResumeRuns` y `CancelDeferredNavigationDuringPrerenderHostShutdown`).

## `chromium/0128`: [M156] //base, mapas del vigilante recursivo de inotify sincronizados (crbug 589455408)

Merge oficial 8078 **`32c70caa51`** (15-12; main `524c7254e7`; Change-Id `I3c384692df…`; bugs 597211577 y 589455408).
Es el mismo arreglo que `chromium/0126`, pero en la copia de `base/files/file_path_watcher_inotify.cc`. Su gemelo M159 es
8154 `0b31f04566` (sale de «Pendientes»). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas
originales. Verificado con `git apply --cached` sobre `276044b9a0`: árbol **`7c31e10574`**. Brave no toca estos ficheros.

- **El fallo y el arreglo:** los de `chromium/0126` (entradas obsoletas en el mapa ruta → vigilancia al mover o
  renombrar directorios; recorrido de descendientes cortado por un hermano con prefijo común; referencia a un mapa que
  el recorrido modificaba).
- **Alcance:** solo Linux (inotify).
- **Para D8-LINUX:** `base_unittests` con `--gtest_filter='FilePathWatcherTest.RecursiveWatch*'` (las cuatro pruebas
  nuevas, con los mismos nombres que en `chromium/0126`). En Mac no hay nada que probar.

## `chromium/0129`: [M156] Blink, los destinos de *scroll snap* deben ser elementos del documento del *scroller* (crbug 590435429)

Merge oficial 8078 **`c0255f7836`** (15-12; main `edabb39796`; Change-Id `I034de8e666…`; bugs 596998493 y 590435429). Su
gemelo M159 es 8154 `1dbfab7355`. Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales.
Verificado con `git apply --cached` sobre `7c31e10574`: árbol **`3763998db6`**. Brave no toca estos ficheros.

- **El fallo:** la resolución de destinos de *scroll snap* podía devolver nodos que no son elementos, desconectados o de
  otro documento cuando un `DOMNodeId` de 31 bits daba la vuelta y se reutilizaba tras recolectar un área de *snap*
  borrada, o cuando el área se adoptaba en otro documento.
- **El arreglo:** el destino resuelto tiene que ser un elemento conectado del documento del *scroller*.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='*PaintLayerScrollableAreaTest.SnapEventTargetRequiresSameDocumentElement*'`.

## `chromium/0130`: [M156] Blink, los destinos de eventos de *scroll snap* se reorientan al ámbito del *scroller* al encolarlos (crbugs 590435429, 591887553, 584089838, 553349383)

Merge oficial 8078 **`ea4cc69c20`** (15-12; main `606b29e291`; Change-Id `I90e79e08a5…`; bugs 596962132, 590435429,
591887553, 584089838 y 553349383). Va detrás de `0129` (mismo fichero). Su gemelo M159 es 8154 `c24c0d556e`. Gravedad sin
publicar. Aplica limpio sobre `0129`, con sus pruebas, con autor y fechas originales. Verificado con `git apply --cached`
sobre `3763998db6`: árbol **`5ab3dd7d1f`**. Brave no toca estos ficheros.

- **El fallo:** si el destino de *snap* estaba en un *shadow DOM* cerrado o de agente de usuario y se desconectaba antes o
  después de despachar el evento, su ámbito volvía a ser el documento y la reorientación perezosa exponía el nodo
  interno del *shadow*.
- **El arreglo:** el destino se reorienta contra el ámbito del *scroller* al encolar el evento (la reorientación perezosa
  de `SnapEvent::snapTargetBlock/Inline` se mantiene).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con
  `--gtest_filter='*PaintLayerScrollableAreaTest.SnapEventTarget*'` (incluye las dos pruebas nuevas,
  `SnapEventTargetRetargetsClosedShadowElement` y `SnapEventTargetDoesNotRetargetSlottedLightDomElement`, y la de `0129`).

## `chromium/0131`: [M156] Blink, las vinculaciones de *animation-trigger* de CSS se comparan por valor (crbug 593904839)

Merge oficial 8078 **`3951a35b75`** (15-12; main `24eb98756d`; Change-Id `Ie380654dfa…`; bugs 597379193 y 593904839). Su
gemelo M159 es 8154 `22aab87542`. Gravedad sin publicar. Aplica limpio, con su prueba, con autor y fechas originales.
Verificado con `git apply --cached` sobre `5ab3dd7d1f`: árbol **`14b060d35c`**. Brave no toca estos ficheros.

- **El fallo:** al resolver el estilo sin reutilizar el estilo base en caché (p. ej., con un `!important` que pisa una
  propiedad animada) se creaba una lista de vinculaciones nueva que parecía cambiada aunque no lo estuviera; eso
  disparaba actualizaciones de animación espurias y un `DCHECK`.
- **El arreglo:** las vinculaciones se comparan por valor, no por puntero.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='*CSSAnimationsTest.TriggerAttachmentsComparedByValue*'`.
- El otro arreglo del mismo bug, 8154 `d85da62c4e` (cancelación pendiente en el compositor), sigue en «Pendientes».

## `chromium/0132`: [M156, adaptado] Canvas 2D, no se guarda el `PaintCanvas` mientras se mide el texto (crbug 590196548)

Merge oficial 8078 **`9e066abcbc`** (15-12; main `af8d03a739`; Change-Id `Id986e81b26…`; bugs 595984708 y 590196548). Su
gemelo M159 es 8154 `2cf308b73a` (sale de «Pendientes»). Gravedad sin publicar. Con autor y fechas originales.
Verificado con `git apply --cached` sobre `14b060d35c`: árbol **`e7bcf3ad13`**.

- **Adaptación (solo de contexto):** el último bloque de `canvas_rendering_context_2d_test.cc` añade pruebas al final del
  fichero, donde nosotros ya tenemos la prueba `ContextCreationErrorEventReentrancy` de `3.1.4/chromium/0002`. Se cambió
  solo el contexto de ese bloque; el contenido añadido es el del merge.
- **Brave:** tiene `chromium_src` y un parche de `base_rendering_context_2d.cc`, pero en `getImageDataInternal` y en
  `measureText`; el arreglo va en `DrawTextInternal()` y no se solapan.
- **El fallo:** `BaseRenderingContext2D::DrawTextInternal()` tomaba un puntero crudo al `PaintCanvas` y una referencia al
  estado antes de medir el texto, y los usaba después; medir el texto puede cargar fuentes y reentrar en el lienzo, que
  destruye el *recorder* dueño del `PaintCanvas`.
- **El arreglo:** comprueba que hay lienzo antes de medir, vuelve a pedir el `PaintCanvas` después y lee la
  transformación de `GetState()`.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='*CanvasRenderingContext2DFontReentrancyTest*'` (las
  tres pruebas nuevas: `ResizeToZeroDuringMeasurement`, `ResizeToNonZeroDuringMeasurement` y
  `StateRestoreDuringMeasurementCapturesUpdatedTransform`).

## `chromium/0133`: [M156, adaptado] Pantalla completa, sin destrucción reentrante en `NotifyTabExclusiveAccessLost()` (crbug 555547989)

Merge oficial 8078 **`e29e2cf364`** (15-12; main `c24fa56ca5`; Change-Id `I0e407dfe4b…`; bugs 570373516 y 555547989).
Gravedad sin publicar. Con autor y fechas originales. Verificado con `git apply --cached` sobre `e7bcf3ad13`: árbol
**`0bc1e3aee5`**. Brave no toca estos ficheros.

- **Adaptación (solo de contexto):** ya llevamos en `fullscreen_controller.cc` los `CHECK` de `WeakPtr` de
  `3.1.4/parte4/chromium/0009` (otro arreglo, del mismo fichero). El bloque de `NotifyTabExclusiveAccessLost()` se
  adaptó a esa línea de más; las dos protecciones conviven.
- **El fallo:** `FullscreenController::NotifyTabExclusiveAccessLost()` podía acabar destruyendo `this` de forma
  reentrante y volver a un método con `this` colgante.
- **El arreglo:** `NotifyTabExclusiveAccessLost()` se guarda con `base::AutoReset<bool>` y el destructor hace
  `CHECK(!in_notify_tab_exclusive_access_lost_)`, así que la destrucción reentrante se para en el acto.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests` con
  `--gtest_filter='*FullscreenControllerDeathTest.DestructionDuringNotifyTabExclusiveAccessLostChecks*'`.

**Merge M156 que no se monta (caso 0011):** 8078 `f12f9da6cd` (PiP, UAF en `EnterVideoPictureInPicture` con un hijo de
*Document PiP*; crbugs 573452343, 565681453). Ya lo llevamos desde `3.0.1/chromium/0048` (CVE-2026-121185): nuestros
`picture_in_picture_window_manager.cc/.h` son idénticos al resultado del merge, y en
`video_picture_in_picture_window_controller_impl.cc` solo difiere una función nuestra ajena a este arreglo.

## `chromium/0134`: [M156] Blobs, `MojoBlobReader` ya no desmapea el *buffer* activo al fallar una lectura (crbug 589815779)

Merge oficial 8078 **`6b3324ecd7`** (15-12; main `03192c103d`; Change-Id `If638a8653a…`; bugs 597374257 y 589815779). Su
gemelo M159 es 8154 `b5abc38941` (sale de «Pendientes»). Gravedad sin publicar. Aplica limpio, con su prueba, con autor
y fechas originales. Verificado con `git apply --cached` sobre `0bc1e3aee5`: árbol **`6303ec7d03`**. Brave no toca estos
ficheros.

- **El fallo:** ante un error de lectura, `MojoBlobReader::DidRead()` hacía `pending_write_->Complete(0)`, que cerraba la
  tubería Mojo y desmapeaba la memoria compartida aunque un hilo de trabajo aún tuviera un `NetToMojoIOBuffer` que la
  apuntaba; el hilo escribía después en memoria desmapeada del proceso del navegador.
- **El arreglo:** suelta `pending_write_` sin completarlo (la referencia del hilo mantiene viva la memoria hasta que
  termina) y cancela antes el vigilante de cierre de la tubería.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `storage_unittests` con `--gtest_filter='BlobImplTest.ReadAll_ErrorWhileWorkerBufferInFlight'`.

## `chromium/0135`: [M156] LevelDB, `reuse_logs` desactivado (crbugs 595148355, 590196187)

Merge oficial 8078 **`3467014d7f`** (15-12; main `992b2cd6b0`; Change-Id `Ie2b40d2b3e…`; bugs 597379632, 595148355 y
590196187). Gravedad sin publicar. Aplica limpio, con autor y fechas originales. Verificado con `git apply --cached`
sobre `6303ec7d03`: árbol **`b6420df34b`**. Brave no toca estos ficheros.

- **El fallo:** la opción «experimental» `reuse_logs` de LevelDB tiene fallos conocidos y sube la tasa de corrupción de
  bases de datos en todos los sistemas (ya estaba apagada en ChromeOS, en equipos modestos y en algunas instancias).
- **El arreglo:** `env_chromium.cc` la apaga con el interruptor `kLevelDbDisableReuseLogs`, activo por defecto. Cuesta
  algo de rendimiento al abrir una base de datos. También cambia la comprobación de LevelDB de
  `browsing_data_remover_browsertest_base.cc`, que ahora anota las bases y las comprueba después, porque abrirlas puede
  cambiar sus ficheros.
- **Alcance:** Mac y Linux; todos los procesos que usan LevelDB.
- **Para LOCAL y D8-LINUX:** no trae prueba nueva; las afectadas son las de `browser_tests` que usan
  `browsing_data_remover_browsertest_base.cc`.

## `chromium/0136`: [M156] Background Fetch, sin rebajar a GET al reintentar y sin cabeceras viejas (crbug 576203568)

Merge oficial 8078 **`c63077fade`** (16-12; main `70b45644a6`; Change-Id `Ic393bda07b…`; bugs 595017590 y 576203568). Su
gemelo M159 es 8154 `c0dd1668a0` (sale de «Pendientes»). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor
y fechas originales. Verificado con `git apply --cached` sobre `b6420df34b`: árbol **`b0707d5161`**.

- **Brave:** tiene `patches/components-download-internal-common-download_item_impl.cc.patch`, pero en
  `OnDownloadCompleting()` (no filtrar la URL de descarga en los metadatos); este arreglo toca otras funciones. El
  parche de Brave sigue aplicando limpio encima de `0136` (comprobado con `git apply --cached --check`).
- **El fallo:** una petición Background Fetch no GET sin cuerpo (p. ej., un POST vacío) se trataba como sin datos de
  subida y podía reanudarse o reintentarse con `DownloadItemImpl::Resume()`, que la rebaja a GET; y al completar no se
  refrescaban `url_chain` ni `response_headers` de la respuesta final, así que CORS podía evaluar cabeceras de una
  respuesta anterior.
- **El arreglo:** ninguna petición no GET se reanuda ni se reintenta sola, y al completar se toman `url_chain` y
  `response_headers` de la respuesta final.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `components_unittests` con
  `--gtest_filter='DownloadServiceControllerImplTest.*Bodyless*:DownloadServiceControllerImplTest.CompletionRefreshes*:DownloadServiceControllerImplTest.ResolveInitialRequestStates*:DownloadItemTest.NonGetDownloadDoesNotAutoResumeAsGet'`;
  `content_unittests` con `--gtest_filter='BackgroundFetchCrossOriginFilterTest.*:BackgroundFetchJobControllerTest.*'`;
  y en `browser_tests`, la prueba nueva de `BackgroundFetchCorsBrowserTest`.

## `chromium/0137`: [M156] //base, el estado del registro en fichero se sincroniza en todas las plataformas (crbug 584006235; CVE-2026-153131)

Merge oficial 8078 **`ff17f6cc19`** (08-12, posición 8078 #2655; main `a5c15fb699`; bug 584006235). Su gemelo M159 es
8154 `e549bbd112`. **Se me pasó en la vigilancia del 08-12** y lo encontré el 16-12 al cruzar el boletín de la 159.0.8154.107,
que lo publica como **CVE-2026-153131 (High)**. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con
`git apply --cached` sobre `b0707d5161`: árbol **`680fcd1d2d`**. Brave no toca estos ficheros.

- **El fallo:** en Windows, `GetLoggingLock()` no se usaba (se suponía innecesario por `FILE_APPEND_DATA`), así que la
  inicialización perezosa, el cierre, la consulta de ruta y la duplicación del *handle* del fichero de registro iban sin
  sincronizar; si fallaban el fichero configurado y el `debug.log` de reserva, varias llamadas a `LOG()` podían modificar
  `*g_log_file_name` a la vez.
- **El arreglo:** `GetLoggingLock()` común a todas las plataformas, anotaciones de seguridad de hilos en `g_log_file` y
  `g_log_file_name`, y los `CHECK` fuera del cerrojo para evitar interbloqueos.
- **Alcance:** sobre todo Windows; en Mac y Linux el cerrojo ya existía y el cambio unifica el código y añade
  anotaciones. Se monta por ser merge M156 oficial.
- **Para LOCAL y D8-LINUX:** `base_unittests` con `--gtest_filter='LoggingTest.FallbackToCurrentDirectoryDebugLog'`.

## `chromium/0138`: [M156] WebContents, sin destrucción mientras se crea la `RenderWidgetHostView` (crbug 557288875)

Merge oficial 8078 **`98d85fdf4e`** (07-12; main `6850c05d18`; Change-Id `Ib60d24c31c…`; bugs 594197636 y 557288875).
**Se me pasó en la vigilancia del 07-12**; lo encontré el 16-12 repasando el *log* completo de la 8078. Aplica limpio,
con su prueba, con autor y fechas originales. Verificado con `git apply --cached` sobre `680fcd1d2d`: árbol
**`50b9849169`**. Brave tiene `patches/content-browser-web_contents-web_contents_impl.cc.patch` (en `CreateNewWindow`,
otra función); sigue aplicando limpio encima.

- **El fallo:** `WebContentsViewAura::CreateViewForWidget()` crea la vista, llama a `InitAsChild()` y sigue usando el
  puntero; si dentro se ejecuta trabajo que cierra la pestaña (en Windows, un bucle anidado de TSF), la vista y el
  `WebContents` se destruyen y lo que viene después es un uso tras liberar.
- **El arreglo:** `web_contents_impl.cc` impide destruir el `WebContents` mientras se crea la vista.
- **Alcance:** el caso descrito es de Windows; la guarda es común. Proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests` con
  `--gtest_filter='*WebContentsViewAuraReentrantDestructionTest.WebContentsDestroyedDuringInitAsChild*'` (solo donde se
  compila `web_contents_view_aura_browsertest.cc`: Linux).

## `chromium/0139`: [M156] Arrastre de pestañas, ventana de nivel superior pedida al *delegate* si la pestaña está suelta (crbug 590269806; CVE-2026-153256)

Merge oficial 8078 **`cf8a9a023a`** (07-12; main `29e1040b45`; Change-Id `Ibd615b931e…`; bugs 593322154 y b:590269806).
**Se me pasó en la vigilancia del 07-12.** El boletín de la 159.0.8154.107 lo publica como **CVE-2026-153256 (High, «Use
after free in TabStrip»)**. Aplica limpio, con su prueba, con autor y fechas originales. Verificado con
`git apply --cached` sobre `50b9849169`: árbol **`140bfcb512`**.

- **Brave:** tiene `chromium_src` de `tab_drag_controller.cc/.h`, que solo renombra la clase
  (`TabDragControllerChromium`); el arreglo añade `CHECK` con `weak_factory_` dentro de los métodos y encaja.
- **El fallo:** con la pestaña separada de su ventana, `WebContentsViewAura::GetTopLevelNativeWindow()` devolvía una
  ventana equivocada; y `TabDragController` seguía usándose tras llamadas que podían destruirlo.
- **El arreglo:** se pregunta la ventana al `WebContentsViewDelegate` y se añaden `CHECK` de vida del controlador.
- **Alcance:** Mac y Linux (el `TabDragController` es de *views*; `web_contents_view_aura.cc` solo en Linux); proceso del
  navegador.
- **Para LOCAL y D8-LINUX:** `browser_tests` con
  `--gtest_filter='*ContextMenuBrowserTest.GetTopLevelNativeWindowWhenTabDetachedBehindMenu*'`.

## `chromium/0140`: [M156] HTTPS-First, el estado de mejora de la pestaña no se usa en navegaciones no principales ni no GET (crbug 590196556)

Merge oficial 8078 **`3f0d8d319c`** (16-12; main `ec219a8e36`; Change-Id `I0ce3334009…`; bugs 592452357 y 590196556). Su
gemelo M159 es 8154 `4879e26f4d` (sale de «Pendientes»). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor
y fechas originales. Verificado con `git apply --cached` sobre `140bfcb512`: árbol **`c16e29d8a9`**.

- **Brave:** tiene `chromium_src/chrome/browser/ssl/https_upgrades_interceptor.cc`, que envuelve `MaybeCreateLoader` y
  `MaybeCreateLoaderForResponse` (los renombra a `*_ChromiumImpl` y los llama con los mismos parámetros) y redefine
  `IsEnabled()` e `IsLocalhost()`. El arreglo solo cambia el cuerpo de esas funciones y añade la función auxiliar
  `IsPrimaryMainFrameNavigation()`: encaja con las macros. Brave también tiene `chromium_src` de
  `https_upgrades_browsertest.cc`.
- **El fallo:** `HttpsUpgradesInterceptor` corre en toda navegación de marco principal exterior (prerender incluido) y
  podía leer o escribir el estado de mejora que `HttpsOnlyModeTabHelper` guarda para otra navegación de la pestaña; y
  podía volver a HTTP en peticiones no GET, reenviando su cuerpo.
- **El arreglo:** los prerender se siguen mejorando a HTTPS pero sin tocar el estado de la pestaña, y solo las GET
  vuelven a HTTP.
- **Alcance:** Mac y Linux; proceso del navegador. Brave usa este interceptor para su «HTTPS por defecto».
- **Para LOCAL y D8-LINUX:** `browser_tests` con
  `--gtest_filter='*HttpsUpgradesBrowserTest.FailedPostNavigation_DoesNotFallBack*:*HttpsUpgradesPrerenderBrowserTest.Prerender_DoesNotSetTabUpgradeState*'`.
  Brave sobrescribe ese *browsertest* con su `chromium_src`; si no compila o no las encuentra, avisad.

## `chromium/0141`: [159 Crítico] Blink, `LocalFrameView` copia las actualizaciones pendientes antes de ejecutarlas (crbug 589815785; CVE-2026-153315)

**Orden de COORDINACIÓN-67 (16-12, `buzon/SEGURIDAD-PORTES/20261216-1215-COORDINACION-67-orden-criticos-159.md`): se
monta desde la 8154 sin esperar al merge M156 y sale en la 3.3.1.** 8154 **`7a296207a3`** (04-12; main `f817c8449e`;
Change-Id `I4307a2f396…`; bugs 590972421 y 589815785). El boletín de la 159.0.8154.107 (15-12) lo publica como
**CVE-2026-153315, Crítico («Use after free in Paint»)**. Sale de «Pendientes». Aplica limpio a la 156, **tal cual**, con
autor y fechas originales. Verificado con `git apply --cached` sobre `c16e29d8a9`: árbol **`77e6f14a51`**. Brave no toca
estos ficheros.

- **El fallo:** `LocalFrameView` recorría sus listas de actualizaciones pendientes mientras las ejecutaba; una
  actualización podía modificar la lista e invalidar el iterador (uso tras liberar).
- **El arreglo:** intercambia o copia las listas antes de ejecutarlas (`local_frame_view.cc`,
  `paint_property_tree_builder.h`).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** sin prueba nueva; compila y pasa `blink_unittests` como siempre.
- **Si llega el merge M156:** compararlo con este y quedarse con el de Google si difieren.

## `chromium/0142`: [159 Crítico, adaptado] Red, los `ConnectJob` ya no se destruyen unos a otros de forma reentrante (crbug 589666177; CVE-2026-153268)

**Orden de COORDINACIÓN-67 (16-12, misma nota): se adapta a la 156 sin esperar al merge M156 y sale en la 3.3.1.**
8154 **`1bccae4f3b`** (08-12; main `37c70c8dcd`; Change-Id `I4b0c00b4f6…`; bugs 593322287 y 589666177). El boletín de la
159.0.8154.107 lo publica como **CVE-2026-153268, Crítico («Use after free in Network»)**. Sale de «Pendientes». Con
autor y fechas originales. Verificado con `git apply --cached` sobre `77e6f14a51`: árbol **`c64e5f4c33`**. Brave no toca
`net/socket/transport_client_socket_pool.*` ni `connect_job.*`; sus parches de `net/socket/` son de SOCKS5 y SSL.

- **El fallo:** con DoH, `FlushWithError()` vaciaba los `jobs_` de cada grupo, y destruir un `ConnectJob` podía destruir
  otros y borrar el grupo que se estaba recorriendo: uso tras liberar en `TransportClientSocketPool`, en el servicio de
  red.
- **El arreglo:** las destrucciones de `ConnectJob` se encolan (`DestroyConnectJobLater()`) y se hacen al salir de cada
  método público del *pool*; `ConnectJob` gana un aviso de destrucción y nuevos `CHECK`.
- **Qué cambia respecto a la 8154 (adaptación mínima):** las **líneas añadidas son idénticas** a las de `1bccae4f3b`
  (+386, +14, +7, +67, +25 en los cinco ficheros). Solo cambian tres líneas **quitadas**, por diferencias de estilo de
  la 156:
  - `transport_client_socket_pool.cc`: en la 156, `if (!bound_request) RemoveConnectJob(job, group);` va sin llaves. Se
    quitan esas dos líneas en vez de las cuatro con llaves.
  - `client_socket_pool_base_unittest.cc`: la 156 no tiene `~TestConnectJob() override = default;`. El destructor nuevo
    se añade en el mismo sitio, sin quitar nada.
  - Además, solo cambia el contexto: el `#include "base/check.h"` de `connect_job.cc` y dos comentarios del `.h`, que
    en la 156 usan `|job|` en vez de `` `job` ``.
- **Alcance:** Mac y Linux; servicio de red.
- **Para LOCAL y D8-LINUX:** `net_unittests` con `--gtest_filter='ClientSocketPoolBaseConnectJobReentrancyTest.*'` (las
  seis pruebas nuevas, entre ellas `FlushWithErrorClosesIdleSocketInSameGroup`, `CancelBoundRequest` y
  `BoundConnectJobComplete`).
- **Si llega el merge M156:** compararlo con este y quedarse con el de Google si difieren.

## `chromium/0143`: [M156] Prerender, al activar se actualiza el `FrameTree` de los `RenderViewHost` sin marcos (crbug 596801153)

8078 **`b59df55f60`** (16-12; main `8a5343b1e7`; 8154 `ddbbd2d0fd`; Change-Id `I5e053bf6a7…`; bugs 597332173 y
596801153). Merge oficial M156 del **primero** de los dos commits de «Pendientes»; el segundo (8154 `c592d48e10`, el
interruptor `kPrerenderUpdateProxyOnlyRenderViewHostsOnActivation`) llegó después y es `chromium/0144`.
Aplica limpio a la 156, con autor, fechas y committer originales. Verificado con `git apply --cached` sobre
`c64e5f4c33`: árbol **`bdc820d0b7`**. Brave no toca estos ficheros (su `chromium_src` de `frame_tree` es el de Blink).
Frente al de la 8154, solo cambia la prueba: el merge M156 añade un constructor que enciende
`blink::features::kPrerender2CrossOriginIframes` (apagado por defecto antes de la 159), que el mismo fichero de la 156
ya usa en otras pruebas.

- **El fallo:** al activar un prerender, un `SiteInstanceGroup` que seguía vivo solo con *proxies* (por un
  `NavigationStateKeepAlive`) pasaba su `RenderViewHost` al `FrameTree` principal, pero este seguía apuntando al
  `FrameTree` de prerender, ya destruido, y registrado en él (uso tras liberar en el proceso del navegador).
- **El arreglo:** `PrerenderHost::Activate()` limpia antes los marcos raíz pendientes de borrar y llama a
  `SetFrameTree()` para los `RenderViewHost` que aún apuntan al árbol de prerender; `FrameTree::Shutdown()` lo
  comprueba con `CHECK` (`prerender_host.cc`, `frame_tree.cc`).
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests` con
  `--gtest_filter='*PrerenderProxyOnlyRenderViewHostBrowserTest*:*PendingDeletionRootRFHWithKeepAliveOnActivation*'`
  (las pruebas nuevas).

## `chromium/0144`: [M156] Prerender, interruptor de emergencia para el arreglo de `chromium/0143` (crbug 596801153)

8078 **`bf44385925`** (16-12; main `868a310008`; 8154 `c592d48e10`; Change-Id `Ifa3f285fec…`; bugs 597332173 y
596801153). Merge oficial M156 del segundo commit del arreglo de `chromium/0143`; sale de «Pendientes». Aplica limpio
a la 156 (el de la 8154 no, por el contexto de `prerender_features.cc/.h`), con autor, fechas y committer originales.
Verificado con `git apply --cached` sobre `bdc820d0b7`: árbol **`991d493759`**. Brave no toca estos ficheros (su
`chromium_src` de *prerender* es `chrome/browser/preloading/prerender/prerender_manager`, otro fichero).

- **Qué hace:** pone lo que añadió `chromium/0143` (en `prerender_host.cc` y los `CHECK` de `frame_tree.cc`) tras el
  interruptor `kPrerenderUpdateProxyOnlyRenderViewHostsOnActivation`, **activo por defecto**. No cambia el
  comportamiento; solo permite apagar el arreglo a distancia si diera problemas. No cierra nada nuevo.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** sin prueba nueva; las de `chromium/0143` tienen que seguir pasando.

## `chromium/0145`–`0149`: [M156] *Contextual Tasks* y omnibox WebUI, las pestañas que pide el renderizador se validan por perfil y ventana (b:583365959; crbug 597472256)

Cinco merges oficiales M156 de la 8078, en el orden de la rama (17-12), todos del mismo bug: los identificadores de
pestaña (`tabs::TabHandle`) son globales del proceso, y un `tab_id` que manda la página WebUI podía resolver una
pestaña de **otro perfil o de una ventana de incógnito** (o de otra ventana), y capturar su contexto, subirlo, ponerle
el subrayado o cambiar el borrador del omnibox. El arreglo resuelve las pestañas con `GetTabForProfile()`, exige la
ventana de la página y falla cerrado. Aplican limpios, con autor, fechas y committer originales; verificados uno a uno
con `git apply --cached`. Brave no toca ninguno de estos ficheros (su parche de `searchbox_handler.cc` es otro fichero).

| Parche | 8078 | main | Qué hace | Árbol |
|---|---|---|---|---|
| `0145` | `28fb75d22a` | `3d72264d56` | `ContextualSearchboxHandler` busca las pestañas por perfil | `a6e854aeb0` |
| `0146` | `ce7addc0db` | `b1361e6e0c` | `WebuiOmniboxHandler` valida perfil y ventana (8154 `950f2d89de`) | `1195cc5c08` |
| `0147` | `8545713469` | `3f8eaa781b` | ayudantes de contexto de pestaña y `ContextualTasksWebContentsUserData` (8154 `13f5cfdeed`) | `40403d59d1` |
| `0148` | `abd0ce099b` | `897cc9250d` | *composebox* y `PageHandler` de *Contextual Tasks* (8154 `84b7b0304d`) | `d60156ac50` |
| `0149` | `efc96a501c` | `ed37f5a221` | solo pruebas: prefijo de URL de AIM sin duplicar (8154 `12558a2e5a`) | `e0c23aad3e` |

- **Alcance en FlyWeb:** poco. `kContextualTasks` viene apagado por defecto en la 156 y Brave apaga
  `kWebUIOmniboxPopup` (`kWebUIOmniboxFullPopup` también viene apagado); sin *variations* de Google nada los enciende.
  En las rondas del 16-12 los gemelos de la 8154 se dieron por «no aplica» por eso. **Se montan igual** porque son
  merges oficiales M156 (criterio de la tanda), el código se compila, y así los merges siguientes de estos ficheros
  aplican sin conflictos (como `chromium/0043`).
- **Para LOCAL y D8-LINUX** (las líneas `Test:` de los commits): `unit_tests` con
  `--gtest_filter='*ContextualSearchboxHandler*:*GetTabForProfile*:*WebuiOmniboxHandler*:*ActiveTaskContextProviderImplTest*:*ContextualTasksUtilsTest*:*TasksWebContentsUserData*:ContextualTasksPageHandlerTest.*:ContextualTasksUiTest.*:*SidePanelCoordinator*'`
  y `browser_tests` con `--gtest_filter='*ContextualSearchboxHandler*:*WebuiOmniboxHandler*:*ContextualTasksComposeboxHandler*'`.

## `chromium/0150`: [M156, adaptado] `RenderProcessHostImpl::Cleanup()` pospone `FastShutdown()` cuando solo quedan `RenderFrameHost` no vivos (crbug 595728446)

8078 **`998c218077`** (17-12; main `9c54f1ceb3`; 8154 `adc956b6c6`; Change-Id `Ia398cd6c1e…`; cierra 597794322).
Merge oficial M156; sale de «Pendientes». Va con autor, fechas y committer originales. **Adaptado, solo el contexto de
la prueba `render_process_host_browsertest.cc`:** nuestro árbol tiene ahí seis `#include` que la 156
de Google no tiene (entre ellos `bucket_locator.h` y `storage_key.h`), de un parche M159 de una tanda anterior
(«[M159] Reject opaque origins in Direct Sockets and BindCacheStorage»), y los cuatro `#include` nuevos del merge se
ponen a mano en su sitio alfabético. Las líneas que
añade y quita son las mismas que las del merge; el resto de ficheros aplica tal cual. Verificado con
`git apply --cached` sobre `e0c23aad3e`: árbol **`23d6638a83`**. Brave no toca estos ficheros.

- **El fallo:** `Cleanup()` se alcanza desde destructores y al soltar un `scoped_refptr` (por ejemplo
  `SiteInstanceGroup::RemoveSiteInstance()`). Si el proceso solo tenía `RenderFrameHost` no vivos, llamaba a
  `FastShutdown()` en el sitio, y los observadores de `RenderProcessExited()` (BFCache, diálogos, PiP, recarga de
  pestañas descartadas) podían liberar objetos que seguían en la pila del llamante (uso tras liberar en el navegador).
- **El arreglo:** publica una tarea en el hilo de la UI que vuelve a comprobar las condiciones antes de cerrar el
  proceso; la limpieza completa y `ProcessDied()` la cancelan. Tras el interruptor
  `kPostFastShutdownForNonLiveRenderFrameHosts`, activo por defecto (`render_process_host_impl.cc/.h`,
  `render_frame_host_manager.cc`).
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `content_browsertests` con
  `--gtest_filter='PostFastShutdownForNonLiveRenderFrameHostsTest.*'` (las seis pruebas nuevas); el merge cambia
  también pruebas de `back_forward_cache_internal_browsertest.cc` y `unassigned_site_instance_browsertest.cc`.

## `chromium/0151`–`0152`: [M156] *Contextual Tasks*, dos merges más del bug de `0145`–`0149` (b:583365959; crbug 597472256)

Mismo arreglo y mismo criterio que `chromium/0145`–`0149` (funciones apagadas en FlyWeb, pero merges oficiales M156).
Aplican limpios, con autor, fechas y committer originales; verificados uno a uno con `git apply --cached`. Brave no
toca estos ficheros salvo `chrome/test/BUILD.gn`, y su parche (`patches/chrome-test-BUILD.gn.patch`) sigue aplicando
encima.

| Parche | 8078 | main | Qué hace | Árbol |
|---|---|---|---|---|
| `0151` | `2f90bb6c93` | `586a827ac3` | coordinador del panel lateral y manejador de extensiones buscan las pestañas por perfil (8154 `df0d97217e`) | `b2e27324fb` |
| `0152` | `d3824fdbdf` | `fc861c8603` | `DesktopQueryContextualizerDelegate`, Lens y `OmniboxEditModel` comprueban el perfil (8154 `d44958f718`) | `2ed3455b6b` |

- **Para LOCAL y D8-LINUX** (las líneas `Test:` de los commits): `unit_tests` con
  `--gtest_filter='*SidePanelCoordinator*:*QueryContextualizerDelegate*:LensQueryFlowRouter*Test.*:LensSearchControllerTest.*:*TasksWebContentsUserData*:SmartTabSharingTest.*'`,
  `browser_tests` con `--gtest_filter='*ContextualTasksExtensionHandler*:*ComposeboxHandlerSmartTab*'` e
  `interactive_ui_tests` con `--gtest_filter='OmniboxViewAiMode*'`.

## `chromium/0153`: [M156] Optimization Guide, `HintsManager` reúne las *callbacks* antes de llamarlas (crbug 590513447)

8078 **`48c0d6bbce`** (17-12; main `29c4d12f16`; Change-Id `I2ed8931951…`; bugs 592896645 y 590513447). Merge oficial
M156 (Google lo ajustó a la 156, donde la búsqueda en `registered_callbacks_` aún no usaba un iterador). Aplica limpio,
con autor, fechas y committer originales. Verificado con `git apply --cached` sobre `2ed3455b6b`: árbol
**`80ae166644`**. Brave no toca estos ficheros (su `chromium_src` de Optimization Guide es `optimization_guide_features.cc`).
Gravedad sin publicar.

- **El fallo:** `HintsManager::OnReadyToInvokeRegisteredCallbacks()` recorría `registered_callbacks_[navigation_url]`
  llamando a cada *callback* en el sitio; una llamada reentrante a `CanApplyOptimizationAsync()` u
  `OnNavigationFinish()` modificaba el mapa o el vector e invalidaba los iteradores (uso tras liberar en el navegador).
- **El arreglo:** decide una vez por tipo de optimización, reúne las *callbacks* en un vector local, borra la entrada y
  luego las llama (`hints_manager.cc`).
- **Alcance:** Mac y Linux; proceso del navegador, si Optimization Guide está activo.
- **Para LOCAL y D8-LINUX:** `components_unittests` con
  `--gtest_filter='HintsManagerFetchingTest.CanApplyOptimizationAsyncReentrancy:HintsManagerFetchingTest.CanApplyOptimizationAsyncCallbackMutatesHintsDoesNotAffectRemainingCallbacks'`
  (las dos pruebas nuevas).

## `chromium/0154`: [M156] Blink, `FlatTreeParentForChildDirty` comprueba la ranura asignada en caché (crbug 586370038)

8078 **`058c30a9cc`** (18-12; main `0a9f2f8d9f`; Change-Id `I6a4a66c85d…`; bugs 592896768 y 586370038). Merge oficial
M156 (en `UpdateColumnPseudoElements()` Google usa en la 156 una copia del vector en vez del bucle por índice de main).
Aplica limpio, con autor, fechas y committer originales. Verificado con `git apply --cached` sobre `80ae166644`: árbol
**`7d2dd2be3e`**. Brave no toca estos ficheros (ni `chromium_src` ni `patches` de `core/dom/element.cc` o `node.cc`).
Gravedad sin publicar. En el mismo tramo de la 8078, `6f5fdf837e` (*roll* de `glic/e2e_test/internal`, IA de Google)
no se monta.

- **El fallo:** al sacar un `<slot>` con nodos asignados de su árbol *shadow* y moverlo a otro documento, los nodos
  conservaban un `assigned_slot_` caducado. `Node::FlatTreeParentForChildDirty()` lo devolvía sin comprobarlo y
  `MarkAncestorsWithChildNeedsStyleRecalc()` podía instalar un nodo del otro documento como `StyleRecalcRoot`; un
  recálculo reentrante liberaba entonces el vector que `Element::UpdateColumnPseudoElements()` estaba recorriendo
  (uso tras liberar en el renderizador).
- **El arreglo:** `FlatTreeParentForChildDirty()` y `AssignedSlotWithoutRecalc()` solo devuelven la ranura si
  `slot->OwnerShadowHost() == parentElement()` (`node.cc`); `UpdateColumnPseudoElements()` recorre una copia del
  vector (`element.cc`).
- **Alcance:** Mac y Linux; renderizador, cualquier página con *shadow DOM* y `::column`.
- **Para LOCAL y D8-LINUX:** la WPT nueva `external/wpt/shadow-dom/slot-moved-across-documents-style-recalc.html`
  (`run_web_tests.py`), que debe pasar sin fallo.

## `chromium/0155`: [M156] Blink *shadow DOM*, invariante `assigned_nodes_` ↔ `assigned_slot_` [1/3]

8078 **`0fd65617d7`** (19-12; main `5d4e7d5d59`; Change-Id `I34a91687ca…`; arregla los crbugs 591026414, 582922560,
582921929, 590484051, 586370038, 583608877 y 581359201; bug de merge 593916220). Merge oficial M156, que parte de
`058c30a9cc` (`chromium/0154`) y lo absorbe en `node.cc`. Sustituye a la entrada de «Pendientes» de su versión M159
`3d2192d0ec`, que ya no aplicaba limpio. Aplica limpio, con autor, fechas y committer originales. Verificado con
`git apply --cached` sobre `7d2dd2be3e`: árbol **`e1fd7175f4`**. Brave no toca estos ficheros (su `chromium_src` y su
`patches` de `core/dom` son solo de `document.cc`). Gravedad sin publicar. Es la primera de tres partes: las 2/3 y 3/3
aún no han salido.

- **El fallo:** `HTMLSlotElement::assigned_nodes_` y el `assigned_slot_` de `FlatTreeNodeData` podían divergir al
  quitar, mover (también con `moveBefore()`) o adoptar un `<slot>`, o al sacar un hijo del anfitrión. Con punteros
  caducados, `FlatTreeParentForChildDirty()` subía a otro documento y fijaba allí la raíz de recálculo de estilo,
  `ShadowRoot::DetachLayoutTree()` se saltaba hijos aún enganchados tras `moveBefore()` y las marcas de
  `IsInCanvasSubtree()` quedaban obsoletas (usos tras liberar en el renderizador).
- **El arreglo:** `ClearAssignedNodesAndFlatTreeChildren()` borra el puntero inverso de cada nodo y su marca de canvas
  (`html_slot_element.cc`); `ContainerNode::RemoveBetween()` limpia `FlatTreeNodeData` cuando un hijo deja el anfitrión
  (`container_node.cc`); `AssignedSlotWithoutRecalc()` valida `SupportsAssignment()` y la raíz *shadow*, y
  `FlatTreeParentForChildDirty()` delega en él (`node.cc`); `DetachLayoutTree()` separa los hijos que aún tengan
  `LayoutObject` o `ComputedStyle` (`shadow_root.cc`).
- **Alcance:** Mac y Linux; renderizador, cualquier página con *shadow DOM*.
- **Para LOCAL y D8-LINUX:** `blink_unittests` con `--gtest_filter='SlotAssignmentTest.*:*HTMLCanvasElementTest.*'`
  (cinco pruebas nuevas de `SlotAssignmentTest` y cuatro de `HTMLCanvasElementTest`) y las dos WPT nuevas
  `external/wpt/shadow-dom/crashtests/move-slot-cross-document-style-recalc.html` y
  `external/wpt/shadow-dom/crashtests/movebefore-host-or-slot-then-remove.html`.

## `chromium/0156`: [M156] Blink, los `::column` se copian antes de recorrerlos (crbug 585375912)

8078 **`1b72aa8983`** (21-12; main `8a674edb96`; Change-Id `I51d0033c45…`; bug de merge 593916653). Merge oficial M156.
Sustituye a la entrada de «Pendientes» de su versión M159 `27a5a22823`, que llegó el mismo día. Aplica limpio, con sus
pruebas y el alta en `web_tests/VirtualTestSuites` (que en la M159 fallaba por contexto); va con autor, fechas y
committer originales. Verificado con `git apply --cached` sobre `e1fd7175f4`: árbol **`58b53dfa70`**. Brave no toca
estos ficheros (comprobado en brave-core `local/3.1.4`). Gravedad sin publicar.

- **El fallo:** `Element::UpdateColumnPseudoElements()` y `ForEachSupportedPseudo()` de `InspectorDOMAgent` recorrían el
  vector vivo de pseudoelementos `::column`. Si algo reentrante durante el recorrido (por ejemplo, una pausa de DevTools
  por un punto de ruptura DOM en un `::column::scroll-marker`, durante `Unbind` o el recálculo de estilos) separaba el
  elemento y vaciaba el vector, el bucle seguía sobre memoria liberada (uso tras liberar en el renderizador).
- **El arreglo:** se recorre una copia local del vector y se saltan las columnas ya liberadas (`element.cc`,
  `inspector_dom_agent.cc`, `view_transition_utils.cc`).
- **Alcance:** Mac y Linux; renderizador, con DevTools abierto.
- **Para LOCAL y D8-LINUX:** las pruebas `inspector-protocol` nuevas
  `inspector-protocol/dom/dom-breakpoint-column-scroll-marker-removal.js` y
  `virtual/threaded/inspector-protocol/dom/dom-breakpoint-view-transition-unbind.js`.

## `chromium/0157`: [M156] Blink *bindings*, `NativeValueTraitsStringAdapter` conserva la cadena convertida (crbug 593433179)

8078 **`d2e259a151`** (21-12; main `aa4f0f0017`; Change-Id `I7ddf4e22ec…`; bug de merge 599446214). Merge oficial M156.
No estaba en el corpus ni en «Pendientes». Aplica limpio, con su prueba; va con autor, fechas y committer originales.
Verificado con `git apply --cached` sobre `58b53dfa70`: árbol **`dc5534ea4d`**. Brave no toca estos ficheros
(comprobado en brave-core `local/3.1.4`). Gravedad sin publicar.

- **El fallo:** `NativeValueTraitsStringAdapter::ToStringView()` daba por buena la conversión si la cadena de V8 era
  externa (`IsExternal()`), sin comprobar que el recurso externo fuera el suyo. Si trabajo reentrante durante la
  contabilidad de memoria externa externalizaba la misma cadena con otro recurso, `MakeExternal()` fallaba y borraba el
  nuestro, y el `StringView` devuelto quedaba colgando al destruirse el `AtomicString` local; además, la
  internalización y el GC podían liberar el recurso externo con el `StringView` aún vivo (uso tras liberar en el
  renderizador).
- **El arreglo:** el adaptador guarda la cadena convertida durante toda su vida y la reutiliza en conversiones
  repetidas (`native_value_traits_impl.cc`).
- **Alcance:** Mac y Linux; renderizador, cualquier conversión de cadenas de JavaScript a Blink.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='NativeValueTraitsImplTest.StringAdapterToStringView*'`
  (dos pruebas nuevas: `StringAdapterToStringViewReentrantExternalization` y
  `StringAdapterToStringViewSurvivesInternalizationAndGC`).

## `chromium/0158`: [M156] Blink CSS, las consultas `style()` con unidades de contenedor marcan dependencia del contenedor de tamaño (crbug 590196332)

8078 **`0aad00c591`** (22-12; main `1e8cb9902e`; Change-Id `Ia1fb23c1cd…`; bug de merge 591216654; crbugs restringidos).
Merge oficial M156. Sustituye a la entrada de «Pendientes» de su versión M159 `5e6a184445`, que no aplicaba en la 156:
el merge M156 viene adaptado y aplica limpio, con sus dos WPT. Va con autor, fechas y committer originales. Verificado
con `git apply --cached` sobre `dc5534ea4d`: árbol **`584e9c5d98`**. Brave no toca estos ficheros (brave-core
`local/3.1.4`). Gravedad sin publicar.

- **El fallo:** `ContainerQueryEvaluator::EvalAndAdd()` no marcaba `DependsOnSizeContainerQueries()` cuando una
  consulta de estilo usaba unidades de contenedor (`cqw`…) dentro de un contenedor de tamaño; al cambiar este de tamaño
  no se recalculaba y el estilo quedaba obsoleto.
- **El arreglo:** marca la dependencia en `MatchResult` cuando el resultado lleva `UnitFlags::kContainer`
  (`container_query_evaluator.cc/.h`, `media_query_evaluator.cc`, `media_query_exp.cc/.h`).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** las WPT nuevas
  `external/wpt/css/css-conditional/container-queries/style-container-size-unit-invalidation.html` y
  `external/wpt/css/css-conditional/container-queries/style-container-viewport-unit-invalidation.html`.

## `chromium/0159`: [M156] Blink, `NthIndexCache` usa `QualifiedName` como clave en vez de `tagName()` (crbug 590209749)

8078 **`1feb728486`** (22-12; main `899facb658`; Change-Id `I999a0e41c0…`; bug de merge 591216079; crbugs
restringidos). Merge oficial M156; no estaba en el corpus ni en «Pendientes». Aplica limpio sobre `0158`, con su
prueba y su WPT; va con autor, fechas y committer originales. Verificado con `git apply --cached` sobre `584e9c5d98`:
árbol **`bcf6798066`**. Brave no toca estos ficheros. Gravedad sin publicar.

- **El fallo:** la caché de `:nth-of-type()` y `:nth-last-of-type()` usaba `Element::tagName()` como clave, que no
  incluye el espacio de nombres y pasa a mayúsculas los nombres HTML; elementos de espacios de nombres distintos con el
  mismo `tagName()` compartían entrada y reutilizaban el recuento de hermanos de otros en `NthLastOfTypeIndex()`.
- **El arreglo:** la clave pasa a ser `QualifiedName` (nombre local y espacio de nombres, como `QualifiedName::Matches()`),
  con `DCHECK` contra los recuentos sin caché (`nth_index_cache.cc/.h`, `qualified_name.h`).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='QualifiedNameTest.HashIgnoringPrefixAgreesWithMatches'`
  y la WPT `external/wpt/css/selectors/nth-last-of-type-namespace.html`.

## `chromium/0160`: [M156] Extensiones, búsquedas de `ScriptContext` seguras en *service workers* (crbug 587321936)

8078 **`cda511aa21`** (23-12; main `86185c7c1b`; Change-Id `Iadcbe61f6e…`; bug de merge 599822953; crbugs
restringidos). Merge oficial M156; no estaba en el corpus ni en «Pendientes». **Un bloque de pruebas adaptado:** en
`content_settings_apitest.cc` nuestra base (`local/314`) lleva `#include "extensions/browser/extension_registrar.h"`,
que no está en la 8078; el bloque de *includes* se monta con esa línea como contexto y el resto del merge aplica sin
cambios. Va con autor, fechas y committer originales. Verificado con `git apply --cached` sobre `bcf6798066`: árbol
**`1cfd41d48f`**. Brave parchea `extensions/renderer/native_extension_bindings_system.h`, que este merge no toca; no se
solapan. Gravedad sin publicar.

- **El fallo:** varios puntos alcanzables desde *service workers* de extensiones consultaban directamente
  `ScriptContextSet`, que vive en el hilo principal del renderizador, en vez de `GetScriptContextFromV8Context()`; desde
  el hilo del *worker* se podía llegar a estado del hilo principal.
- **El arreglo:** `ContentSetting`, `ModuleSystem`, `ObjectBackedNativeHandler`, `V8ContextNativeHandler` y
  `DOMHooksDelegate` usan `GetScriptContextFromV8Context()`, que en un *worker* solo devuelve su propio contexto; el
  puntero global de `ScriptContextSet` pasa a `thread_local` y sus búsquedas hacen `CHECK` de que no corren en un
  *worker* (`extensions/renderer/`).
- **Alcance:** Mac y Linux; renderizador, extensiones con *service worker* (MV3).
- **Para LOCAL y D8-LINUX:** `extensions_unittests --gtest_filter='ScriptContextSetTest.GetContextByV8ContextIsolatedByThread'`
  y `browser_tests --gtest_filter='*DeprecatedSettingInServiceWorker:*ModuleSystemInServiceWorker:*OpenOrClosedShadowRoot*'`.

## `chromium/0161`: [M156] Container queries, `SkippedContainerRecalc` también para elementos desconectados (crbug 591913138)

8078 **`f370eb0838`** (23-12; main `21e79b64d8`; Change-Id `I14f412e404…`; bug de merge 599820038; crbug restringido).
Merge oficial M156; no estaba en el corpus ni en «Pendientes». Aplica limpio, con su prueba, con autor, fechas y
committer originales. Verificado con `git apply --cached` sobre `1cfd41d48f`: árbol **`80b3bb5b1c`**. Brave no toca
`third_party/blink/renderer/core/css/`. Gravedad sin publicar.

- **El fallo:** `ElementLayoutUpgrade::ShouldUpgrade()` devolvía `false` para los elementos desconectados antes de mirar
  `StyleEngine::SkippedContainerRecalc()`. Si `getComputedStyle()` sobre un pseudoelemento lo quitaba en la misma
  actualización de estilo que se saltaba un contenedor de tamaño, el contenedor se quedaba sin actualizar.
- **El arreglo:** `SkippedContainerRecalc()` se comprueba antes que `isConnected()` (`css/layout_upgrade.cc`).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** la WPT
  `external/wpt/css/css-conditional/container-queries/crashtests/pseudo-element-disconnect-skipped-container-crash.html`.

## `chromium/0162`: [M156] `MatchedPropertiesCache::Find` ya no devuelve punteros internos (crbug 591946342, paso previo)

8078 **`e8c7edcae8`** (23-12; main `a3f570cd84`; Change-Id `If10f0d022f…`; bug de merge 599819836; crbug restringido).
Merge oficial M156. Aplica limpio, con su prueba, con autor, fechas y committer originales. Verificado con
`git apply --cached` sobre `80b3bb5b1c`: árbol **`250253cb46`**. Brave no toca `css/resolver/`. Gravedad sin publicar.

- **Qué hace:** `Find()` devolvía un puntero al interior de un `Vector` de la caché, que el GC puede reescribir en el
  sitio por su debilidad propia (*custom weakness*). Según el propio commit, no cambia el comportamiento: es el paso
  previo del arreglo de verdad, «Guard MatchedPropertiesCache access with GCForbiddenScope» (main `413cd0bad2`), montado
  como `chromium/0163`.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.*'`.

## `chromium/0163`: [M156] `MatchedPropertiesCache`, acceso protegido con `GCForbiddenScope` (crbug 591946342)

8078 **`a5ed891fa5`** (23-12; main `413cd0bad2`; Change-Id `I9a2757b214…`; bug de merge 599819836; crbug restringido).
Merge oficial M156 del arreglo de verdad de `chromium/0162`; sustituye a la espera del [M159] `b33523056b` (quitado de
«Pendientes»; el diff es idéntico). Aplica limpio, con autor, fechas y committer originales. Verificado con
`git apply --cached` sobre `250253cb46`: árbol **`e214f49f5b`**. Brave no toca `css/resolver/`. Gravedad sin publicar.

- **El fallo:** la debilidad propia de la caché (`CleanMatchedPropertiesCache`) podía ejecutarse durante un GC mientras
  se recorrían sus contenedores y modificarlos con iteradores vivos; la caché podía devolver un valor equivocado. El
  commit dice que causó un fallo de seguridad, ya frenado antes con `CHECK`.
- **El arreglo:** el acceso a la caché va dentro de `GCForbiddenScope` (`css/resolver/matched_properties_cache.cc`).
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** el commit no trae prueba (dice que no es reproducible de forma fiable);
  `blink_unittests --gtest_filter='MatchedPropertiesCacheTest.*'` como humo.

## `chromium/0164`: [M156] Permisos, la actualización del indicador de notificaciones sale del *getter* de estado (crbug 593151083)

8078 **`02353e2f3a`** (23-12; *reland* de main `16b1130354`, original `11149bf94f`; Change-Id `I3aa51f388f…`; bug de
merge 599822335; crbug restringido). Merge oficial M156, ya adaptado por Google a la 156 (sin crrev.com/c/8919605).
Aplica limpio, con sus pruebas, con autor, fechas y committer originales. Verificado con `git apply --cached` sobre
`e214f49f5b`: árbol **`6a64cc3fd4`**. Gravedad sin publicar.

- **El fallo:** la consulta del estado del permiso de notificaciones actualizaba el indicador de la página de forma
  síncrona dentro de un *getter*; eso refresca la barra de direcciones, que puede ejecutar código anidado que destruye
  el marco que hizo la petición mientras quien llama aún lo usa (uso tras liberar). Pasa tanto en peticiones como en
  consultas de permisos.
- **El arreglo:** la actualización del indicador se publica como tarea con un puntero débil al documento;
  `RequestPermission()` vuelve a buscar el marco tras la consulta (si ya no está, responde ASK) y `NotifyPermissionSet()`
  lo busca tras `UpdateTabContext()` (`components/permissions/permission_context_base.cc`,
  `chrome/browser/notifications/notification_permission_context.cc`).
- **Brave:** `chromium_src/components/permissions/permission_context_base.cc` renombra la clase con una macro y añade
  métodos propios; el merge solo cambia cuerpos de métodos de Chromium, no se solapan. El bloque de
  `chrome/browser/notifications/BUILD.gn` es de pruebas (`unit_tests`) y no toca el bloque de Android que parchea Brave.
- **Alcance:** Mac y Linux; proceso del navegador.
- **Para LOCAL y D8-LINUX:** `unit_tests --gtest_filter='NotificationPermissionContextTest.StatusCheck*:NotificationPermissionContextSameFrameNavigationTest.*'`
  y `components_unittests --gtest_filter='PermissionContextBaseTests.RequestingFrameDestroyedDuringStatusCheck'`.

## `chromium/0165`: [M156] `RuleSetDiff` incluye las declaraciones anidadas de las reglas `@scope` (crbug 590504057)

8078 **`2ef0cf1c0d`** (23-12; main `e9b10a1c1b`; Change-Id `I20018020e1…`; bug de merge 599820248; crbug restringido).
Merge oficial M156. Aplica limpio, con su prueba, con autor, fechas y committer originales. Verificado con
`git apply --cached` sobre `6a64cc3fd4`: árbol **`26f570b6e5`**. Brave no toca `css/rule_set_diff.cc` ni
`css/style_engine.cc`. Gravedad sin publicar.

- **El fallo:** `RuleSetDiff` daba por redundante añadir la regla interna que guarda las declaraciones anidadas, pero en
  `@scope` esas declaraciones casan con el selector `<scope-start>`, que no entra en el diff por otro camino; la
  invalidación de estilo se quedaba corta y el *layout* podía seguir con un estilo incoherente.
- **El arreglo:** esas reglas se añaden al diff (`css/rule_set_diff.cc`), y un `CHECK` en `css/style_engine.cc` frena
  cambios de `display` durante los recálculos intercalados de OOF, cerca de la causa.
- **Alcance:** Mac y Linux; renderizador.
- **Para LOCAL y D8-LINUX:** la WPT `external/wpt/css/css-cascade/scope-nested-declarations-invalidation-crash.html`.

## `chromium/0166`: [M156] MessageCenter, los ids de las notificaciones se copian antes de llamar a los *callbacks* (crbug 594343928)

8078 **`af384ac7e6`** (23-12; main `a3d13a6293`; Change-Id `I1643eea0d9…`; bug de merge 599821422; crbug restringido).
Merge oficial M156, ya adaptado por Google a la 156; sustituye a la espera del [M159] `140338c918` (quitado de
«Pendientes»: allí fallaba un bloque de `message_center_impl.cc` sobre la 156). Aplica limpio, con sus pruebas, con
autor, fechas y committer originales. Verificado con `git apply --cached` sobre `26f570b6e5`: árbol **`870d3e81e1`**.
Brave no toca `ui/message_center/`. Gravedad sin publicar.

- **El fallo:** varios métodos de `MessageCenterImpl` recorrían punteros crudos a `Notification`, o guardaban
  referencias a una, mientras llamaban a delegados y observadores que pueden quitar otras notificaciones de forma
  síncrona (uso tras liberar en el navegador).
- **El arreglo:** se toma una copia de los ids antes de los *callbacks* y se vuelve a buscar cada notificación
  (`ui/message_center/message_center_impl.cc`, `notification_list.cc`). El merge incluye también una prueba de Ash
  (`notification_grouping_controller_unittest.cc`), que en Mac y Linux no se compila.
- **Alcance:** el centro de notificaciones propio de Chrome solo se usa en Linux (en Mac van las nativas).
- **Para D8-LINUX:** `message_center_unittests --gtest_filter='MessageCenterImplTest.*:NotificationListTest.RemoveNonExistentNotification'`.

## `chromium/0167`: [M156] Blink, no se reutiliza el estilo base cuando se anima `color-scheme` (crbug 591215969)

8078 **`735b1fec90`** (28-12; main `0d08c6b550`; Change-Id `I44388c9849…`; bugs 591215969, restringido, y 590209751).
Merge oficial M156, ya adaptado por Google a la 156. Aplica limpio, con su prueba WPT, con autor, fechas y committer
originales. Verificado con `git apply --cached` sobre `870d3e81e1`: árbol **`1773bc2be3`**. Brave no toca
`third_party/blink/renderer/core/css/resolver/`. Gravedad sin publicar.

- **El fallo:** en las actualizaciones que solo cambian animaciones, `StyleResolver::CanReuseBaseComputedStyle()`
  dejaba reutilizar el estilo base guardado aunque se estuviera animando `color-scheme`. Las propiedades de color
  registradas con `light-dark()`, y los estilos que dependen de ellas (como `if()`), se quedaban con los valores del
  esquema de color anterior.
- **El arreglo:** si las animaciones activas afectan a `color-scheme`, no se reutiliza el estilo base y la cascada se
  vuelve a evaluar entera (`third_party/blink/renderer/core/css/resolver/style_resolver.cc`, 9 líneas).
- **Prueba:** `external/wpt/css/css-color-adjust/rendering/dark-color-scheme/color-scheme-animation-light-dark.html`.
- **Alcance:** Blink, común a Mac y Linux.

## `chromium/0168`: [M156] Media Remoting, el fotograma en vuelo se conserva hasta acabar la escritura tras un *flush* (crbug 592039436)

8078 **`8adf30dae2`** (29-12; main `084cbc4c81`; Change-Id `I2b83ee12a0…`; bugs 592039436 y 599818911, los dos
restringidos). Merge oficial M156, ya adaptado por Google a la 156. Aplica limpio, con sus pruebas, con autor, fechas y
committer originales; los 11 ficheros quedan idénticos a los de la 8078. Verificado con `git apply --cached` sobre
`1773bc2be3`: árbol **`29f1dd2f0b`**. Brave no toca `components/mirroring/`, `media/remoting/` ni `media/mojo/`.
Gravedad sin publicar.

- **El fallo:** al hacer *flush* de un flujo remoto con una escritura a la tubería de datos Mojo a medias, el siguiente
  `ReadUntil` sustituía el fotograma pendiente y liberaba su `DecoderBuffer` mientras `MojoDataPipeWriter` aún tenía
  un *span* sin propiedad sobre sus datos (uso tras liberar en lectura).
- **El arreglo:** `DemuxerStreamAdapter` mantiene vivo el fotograma hasta que terminan la escritura y la RPC
  `SendFrame`, y aplaza las lecturas nuevas mientras tanto; `RemotingDataStreamSender::SendFrame()` devuelve si encoló
  el fotograma (`remoting.mojom`); `MojoDataPipeWriter` añade CHECKs y un `Close()` síncrono; `RemotingSender`
  descarta los fotogramas cancelados a mitad de lectura (`media/remoting/`, `media/mojo/common/`,
  `components/mirroring/service/`).
- **Alcance:** la duplicación y el *remoting* de medios (Cast) de escritorio, común a Mac y Linux.
- **Para LOCAL o D8-LINUX:** `media_unittests --gtest_filter='DemuxerStreamAdapter*:MojoDataPipeReadWriteTest.*'` y
  `mirroring_unittests --gtest_filter='RemotingSenderTest.*'`.

## `chromium/0169`: [M159] Paint, las imágenes decodificadas de un `SaveLayer` se conservan hasta su `restore` (CVE-2026-155245, Alto)

8154 **`9810ee7afd`** (16-12; main `e01917dba8`; Change-Id `I491365ac85…`; bugs 581362637 y 590348915). **Sin merge
M156: se monta por orden de COORDINACIÓN-68 (02-01-2027, buzón `20270102-1246-…-respuestas-159-dawn-hsts.md`)**; si
llega el merge oficial, se cambia por el de Google. Publicado en el boletín de la 159.0.8154.112 (17-12) como
CVE-2026-155245, Alto, «Use after free in Paint». El diff de la 8154 aplica limpio, con su prueba, con autor, fechas y
committer originales. Árbol tras `0169`: **`a0334d78ef`**. Brave no toca `cc/paint/`.

- **El fallo:** `ScopedRasterFlags` soltaba su `DecodeStashingImageProvider` al acabar cada `SaveLayerOp` y con ello
  desbloqueaba la entrada de `SoftwareImageDecodeCache`. Otra decodificación dentro de la capa podía reutilizar esa
  memoria antes de que el `RestoreOp` leyera los píxeles (uso tras liberar).
- **El arreglo:** `PaintOpBuffer::Playback()` guarda esos resultados hasta el `restore` correspondiente
  (`cc/paint/paint_op_buffer.cc`, `scoped_raster_flags.cc/.h`, `decode_stashing_image_provider.cc/.h`).
- **Alcance:** el proceso que rasteriza (GPU o renderizador), común a Mac y Linux.
- **Para LOCAL o D8-LINUX:** `cc_unittests --gtest_filter='PaintOpBufferTest.SaveLayerRetainsDecodedImagesUntilRestore'`.

## `chromium/0170`: [M159] Blink *layout*, `CHECK` de que los hijos de un *break token* siguen enganchados (CVE-2026-155254, Alto)

8154 **`6529b2dc55`** (15-12; main `3f9507864e`; Change-Id `I029671ce45…`; crbugs 597105075 y 591885428). **Sin merge
M156: se monta por orden de COORDINACIÓN-68 (02-01-2027)**; si llega el merge oficial, se cambia. Publicado en el
boletín de la 159.0.8154.112 como CVE-2026-155254, Alto, «Use after free in Layout». Aplica limpio, con su prueba, con
autor, fechas y committer originales. Árbol tras `0170`: **`1ece399e8c`**. Brave no toca `block_child_iterator.*`.

- **El fallo:** si un fallo de invalidación dejaba un `BlockBreakToken` apuntando a un `LayoutBox` ya quitado,
  `BlockChildIterator::NextChild()` se saltaba en silencio los hermanos siguientes y podía acabar en un uso tras liberar.
- **El arreglo:** la comprobación del padre pasa a `CHECK` de *release* dentro de `if (container_break_token_)`; el
  renderizador se cierra en vez de seguir. Es el endurecimiento; el arreglo de fondo del mismo bug, 8154 `41f3fd9b06`,
  no aplica limpio a la 156 y sigue en «Pendientes».
- **Alcance:** Blink, solo *layout* fragmentado (multicolumna, impresión); común a Mac y Linux.
- **Para LOCAL o D8-LINUX:** `blink_unittests --gtest_filter='BlockChildIteratorTest.RemovedBreakTokenChildDeathTest'`.

## `chromium/0171`: [M159] XSLT, una hoja incluida varias veces con alias de espacio de nombres por defecto (CVE-2026-155243, Alto)

8154 **`0c279735e2`** (16-12; main `4c81e904b7`; Change-Id `I6d28c0de8f…`; crbugs 573566109 y 597790552). **Sin merge
M156: se monta por orden de COORDINACIÓN-68 (02-01-2027)**; si llega el merge oficial, se cambia. Publicado en el
boletín de la 159.0.8154.112 como CVE-2026-155243, Alto, «Use after free in XML». Autor, fechas y committer originales.
Árbol tras `0171`: **`db29559087`**. Brave no toca libxslt ni `xsl_style_sheet_libxslt.cc`.

- **Solo el arreglo.** Entran `third_party/libxslt/src/libxslt/pattern.c`, `transform.c` y `xslt.c`, el documento
  `third_party/libxslt/chromium/0014-Avoid-mutating-template-content-across-includes.patch`,
  `third_party/blink/renderer/core/xml/xsl_style_sheet_libxslt.cc` y las cuatro WPT de
  `external/wpt/xml/xslt/xslt-repeated-include*`. **Se quedan fuera**, porque dependen de contexto que la 156 no tiene:
  `third_party/libxslt/chromium/roll.py` (lista de parches para futuros *rolls*), `core/xml/parser/DEPS` (solo un salto
  de línea final), `xml_document_parser_sim_test.cc` con sus datos (`testing/data/inc.xsl`, `inc_simple.xsl` y
  `core_test_bundle_data.filelist`) y `web_tests/TestExpectations`. Anotado también en el mensaje del commit.
- **El fallo:** al incluir varias veces la misma sub-hoja con un alias de espacio de nombres por defecto, libxslt
  volvía a recorrer el documento ya compilado y cambiaba en el sitio los nodos de la plantilla, confundiendo a quién
  pertenecían (uso tras liberar).
- **El arreglo:** no se vuelven a procesar esos documentos, y `ClearDocuments()` libera bien los datos de la hoja (fuga).
- **Alcance:** renderizador (XSLT), común a Mac y Linux.
- **Para LOCAL o D8-LINUX:** las WPT `external/wpt/xml/xslt/xslt-repeated-include-crash.html` y la de
  `xslt-repeated-include.xml`. La prueba unitaria original no entra (ver arriba).

**Merge M156 que no se monta (IA de Google):** 8078 `792aa348a4` (*reland* de «[aim-drive] Verify Drive consent with the
backend before granting it», bug 593321298, 15-12). Toca `chrome/browser/ui/webui/drive_picker_host/`, el selector de
Drive del Modo IA de Google. FlyWeb lo tiene apagado: Brave pone `omnibox::kAimEnabled` desactivado por defecto en
`chromium_src/components/omnibox/browser/aim_eligibility_service_features.cc`. Aplica limpio por si se quisiera montar.

## `brave-core/0001`: V8, fuera el plegado inseguro de `ChangeFloat64ToTagged` (crbug 592434809)

**Merge oficial a la 15.6 `80febacd77`** (15.6.75.102; main `06bca4a4ab`; bugs 593321585 y 592434809; 07-12). Gravedad
sin publicar. Aplica tal cual en el árbol de V8 de FlyWeb, encima de `siguiente-4/brave-core/0001`–`0015`, con sus
pruebas. `simplified-operator-reducer.cc` ya llevaba un parche de FlyWeb; el `.patch` se regenera contra 15.6.75.66
(`917584bd`). Verificado con `git apply --cached` sobre `d98211e3da`: árbol **`504167ed7b`**.

- **El fallo:** `SimplifiedOperatorReducer` plegaba `ChangeFloat64ToTagged(ChangeTaggedToFloat64(x))` en `x`. Pero
  `ChangeFloat64ToTagged` convierte en Smi los enteros de rango Smi, mientras que `ChangeTaggedToFloat64` también acepta
  un HeapNumber con un valor de rango Smi; el grafo plegado podía dejar un HeapNumber donde se esperaba un Smi.
- **El arreglo:** se quita el plegado. Pruebas: mjsunit `compiler/regress-592434809.js` y
  `SimplifiedOperatorReducerTest.ChangeFloat64ToTaggedWithChangeTaggedToFloat64`.
- **Época de caché:** cambia código optimizado. La subida 41 → 42 de `siguiente-4/brave-core/0013` lo cubre solo si va
  en la 3.3.0; en una versión posterior, la época tiene que subir otra vez con esa versión.
- Cuando la base de FlyWeb suba a un 156 con la V8 15.6.75.102, este parche sobra: la 8078 la trae desde el roll
  `9b573eb090` (07-12).
- **Para D8-LINUX:** `d8`, mjsunit `compiler/regress-592434809` y `compiler/*`; `v8_unittests
  --gtest_filter='SimplifiedOperatorReducerTest.*'`.

## `brave-core/0002`: V8, turbofan conserva la entrada de control en las llamadas bajadas de *closures* y *arrays* (crbug 592453632)

**Merge oficial a la 15.6 `561d8a30db`** (15.6.75.103; main `15a524cbb8`; bugs 593676832 y 592453632; 07-12). Gravedad
sin publicar. Aplica tal cual en el árbol de V8 de FlyWeb, encima de `siguiente-4/brave-core/0001`–`0015` y de
`brave-core/0001`, con su prueba. Sustituye a la espera del merge 15.9 `6e078c7e91`. El de la 15.6 viene adaptado por
Google: añade además una sobrecarga de `ReplaceWithRuntimeCall()` con propiedades explícitas. Los tres `.patch` son
nuevos (`js-generic-lowering.{cc,h}` y la prueba), regenerados contra 15.6.75.66 (`917584bd`). Verificado con
`git apply --cached` sobre `504167ed7b`: árbol **`cddc3631f5`**.

- **El fallo:** `LowerJSCreateClosure` y `LowerJSCreateEmptyLiteralArray` quitaban la entrada de control de las llamadas
  a *builtins*, que podían subir por encima del `SwitchOnGeneratorState` de un bucle reanudable (generadores y funciones
  `async`).
- **El arreglo:** se conserva la entrada de control y las llamadas se marcan `kNoDeopt | kNoThrow`. Prueba mjsunit
  `compiler/regress-592453632.js`.
- **Época de caché:** cambia código optimizado; vale lo mismo que en `brave-core/0001`.
- Cuando la base de FlyWeb suba a un 156 con la V8 15.6.75.103, este parche sobra.
- **Para D8-LINUX:** `d8`, mjsunit `compiler/regress-592453632` y `compiler/*`.

## `brave-core/0003`: V8, sin ejecución de JS en `ErrorUtils::MakeGenericError` (crbug 590962346; *sandbox*)

**Merge oficial a la 15.6 `0e8b3265fe`** (15.6.75.104; main `c243dda57c`; bugs 592895808 y 590962346; 07-12). Gravedad
sin publicar. El código y la prueba aplican tal cual. **El bloque de `mjsunit.status` va a mano:** nuestro fichero ya
salta `sandbox/regress/regress-581560002` por un parche anterior de FlyWeb, así que la línea nueva va justo después (nota
en el mensaje del commit de V8). Verificado con `git apply --cached` sobre `cddc3631f5`: árbol **`48d3efa942`**.

- **El fallo (escape de *sandbox*):** `MakeGenericError` pasa el mensaje a `ErrorUtils::Construct`, que llama a
  `Object::ToString()`. Con el *map* de la cadena corrompido desde dentro del *sandbox*, podía ejecutarse un `toString()`
  del usuario al crear el error interno.
- **El arreglo:** un `DisallowJavascriptExecution` en `MakeGenericError`. Prueba mjsunit
  `sandbox/regress/regress-590962346.js`.
- **Época de caché:** no cambia (solo C++ del *runtime*).
- **Para D8-LINUX:** `d8`, mjsunit `sandbox/regress/regress-590962346` (necesita `v8_enable_sandbox` y el modo de
  pruebas del *sandbox*).

## `brave-core/0004`: V8, Maglev no fija los *phi* de receptor de excepción a la ranura del parámetro (crbug 592533078)

**Merge oficial a la 15.6 `d4ad2b3770`** (15.6.75.106; main `5cb7df043a`; bugs 593678537 y 592533078; 08-12). Gravedad
sin publicar. Es la pareja en la 15.6 del merge de la 15.9 `60cf6efeac`, que estaba en «Pendientes». El código y la
prueba aplican tal cual sobre `siguiente-4/brave-core/0001`–`0015` y `siguiente-5/brave-core/0001`–`0003`. Verificado con
`git apply --cached` sobre `48d3efa942`: árbol **`3197429578`**.

- **El fallo (confusión de tipos):** en el asignador de registros de Maglev, los bloques de excepción no *inline* fijaban
  el *phi* del receptor a la ranura de pila del parámetro receptor sin comprobar interferencias. Esa ranura ya es del
  valor inicial del receptor y la comparten bloques `catch` seguidos, así que un trampolín de excepción que escribe un
  receptor Smi podía pisar un puntero vivo a HeapNumber.
- **El arreglo:** se quita ese caso especial; los *phi* de receptor de excepción usan la asignación normal de registros
  y ranuras. Prueba mjsunit `maglev/regress-592533078.js`.
- **Época de caché:** cambia código optimizado (Maglev). Misma nota que `brave-core/0001`: la subida 41→42 lo cubre solo
  si va en la 3.3.0; en una versión posterior, hay que subirla otra vez con esa versión.
- **Para D8-LINUX:** `d8`, mjsunit `maglev/regress-592533078` y `maglev/*`.

## `brave-core/0005`: V8, `SBXCHECK` para `LocalIsolate::AsIsolate()` fuera del hilo principal (crbugs 590863690, 592453996)

**Merge oficial a la 15.6 `d61d84b591`** (15.6.75.107; Change-Id `I462485237…`; 09-12; la 8078 lo trae con el roll
`be1babde`). Gravedad sin publicar. Es la pareja en la 15.6 del merge de la 15.9 `9651a1a12a`, que estaba en
«Pendientes». Aplica tal cual sobre `siguiente-4/brave-core/0001`–`0015` y `siguiente-5/brave-core/0001`–`0004`
(`patches/v8/src-execution-local-isolate.{cc,h}.patch`, nuevos). Verificado con `git apply --cached` sobre
`3197429578`: árbol **`748233467f`**.

- **El fallo:** solo un `DCHECK` impedía llamar a `LocalIsolate::AsIsolate()` desde otro hilo; con la memoria del
  *sandbox* corrompida, un hilo de deserialización podía llegar ahí y corromper estado fuera del *sandbox*.
- **El arreglo:** la comprobación pasa a `SBXCHECK` y la función sale de línea (`V8_NOINLINE`). Sin prueba.
- **Época de caché:** no hace falta; no cambia el código generado.
- **Para D8-LINUX:** compila; `d8` con mjsunit de humo.

## `brave-core/0006`: V8, `implicit_arg` y `call_target` fijos al *inline* de envoltorios JS→Wasm en TurboFan (crbug 591991751)

**Merge oficial a la 15.6 `a994ede6e1`** (15.6.75.108; main `2141ae7375`; Change-Id `I96aa65673c…`; bugs 593677954 y
591991751; 09-12). Gravedad sin publicar. Es la pareja en la 15.6 del merge de la 15.9 `91794db5d5`, que estaba en
«Pendientes». El código aplica tal cual sobre `siguiente-4/brave-core/0001`–`0015` y `siguiente-5/brave-core/0001`–`0005`.
**Adaptado** solo en `mjsunit.status`: nuestra 15.6 tiene una línea `SKIP` más antes (`regress-581560002`), así que la de
`regress-591991751` se ha puesto a mano (nota FlyWeb en el commit de V8). Verificado con `git apply --cached` sobre
`748233467f`: árbol **`ab420f1295`**.

- **El fallo:** al hacer *inline* de un envoltorio JS→Wasm, TurboFan recargaba `implicit_arg` y `call_target` en tiempo
  de ejecución desde la `SharedFunctionInfo` del *sandbox*; con esa memoria corrompida, el cuerpo Wasm leía fuera de
  límites en el espacio de confianza (escape del *sandbox*).
- **El arreglo:** la `WasmInternalFunction` conocida se pasa en `JSWasmCallParameters` y sus valores se fijan como
  constantes al compilar. Prueba mjsunit `sandbox/regress/regress-591991751.js` (con `SKIP` fuera de las
  compilaciones de pruebas del *sandbox*, como en V8).
- **Época de caché:** cambia código optimizado (TurboFan). Misma nota que `brave-core/0001`.
- **Para D8-LINUX:** `d8`, mjsunit `sandbox/regress/regress-591991751` (con las banderas de pruebas del *sandbox*) y `wasm/*`.

## `brave-core/0007`: V8, Turboshaft lleva la cuenta del control emitido en `GraphBuilder` (crbug 592581501)

**Merge oficial a la 15.6 `cfb6af5964`** (15.6.75.109; Change-Id `I3730b2e243…`; bugs 593677703 y 592581501; 09-12).
Gravedad sin publicar. Aplica tal cual, con su prueba, sobre `siguiente-4/brave-core/0001`–`0015` y
`siguiente-5/brave-core/0001`–`0006`. Verificado con `git apply --cached` sobre `ab420f1295`: árbol **`31bd07df1f`**.

- **El fallo:** al bajar una operación, un bloque se puede partir; si un nodo posterior cortaba la continuación
  (`DeadValue`, `Unreachable`), el bloque de entrada seguía acabando en un salto, y el *phi* se quedaba con una entrada
  inválida (código optimizado incorrecto).
- **El arreglo:** cada bloque lleva la cuenta de si emitió aristas de control; se saltan los predecesores que no, y se
  comprueba el número de entradas del *phi*. Prueba mjsunit `turboshaft/regress-592581501.js`.
- **Época de caché:** cambia código optimizado (Turboshaft). Misma nota que `brave-core/0001`.
- **Para D8-LINUX:** `d8`, mjsunit `turboshaft/regress-592581501` y `turboshaft/*`.

## `brave-core/0008`: V8, `LookupIterator` no se salta las propiedades normales con interceptores no enmascarantes (crbug 589215591)

**Merge oficial a la 15.6 `f9ebb026c1`** (15.6.75.110; main `084ccfb290`; Change-Id `I1257adc0d5…`; bugs 593677306 y
589215591; 09-12). Gravedad sin publicar. Es la pareja en la 15.6 del merge de la 15.9 `5772ca4fde`, que estaba en
«Pendientes» (las mismas líneas). Aplica tal cual. Verificado con `git apply --cached` sobre `31bd07df1f`: árbol
**`f68458fba0`**.

- **El fallo:** al reiniciar una búsqueda para procesar interceptores no enmascarantes se saltaban las propiedades
  normales de cada objeto, y `LookupIterator` quedaba incoherente si un interceptor que declina definía una propiedad.
- **Época de caché:** no hace falta; no cambia el código generado.
- **Para D8-LINUX:** `d8` con mjsunit de humo.

## `brave-core/0009`: [159 Alto, «revisar»] V8, `ConstantNoHole` para los campos de datos constantes (crbug 576441685; CVE-2026-148033)

Uno de los 17 «revisar» del boletín de la 159. V8 main **`001a103c5a`** (03-11; Change-Id `I2da4e90e43…`). Sin merge a la
15.6. **Adaptado:** el bloque de `js-create-lowering.cc` se ha puesto a mano (en la 15.6 la caja `HeapNumber` se reserva
con `allocation` y `broker()->heap_number_map()`; el cambio es el mismo), y en la 15.6 no queda ninguna otra llamada a los
`ConstantMaybeHole(double/Float64)` que se quitan. Va con autor y fechas originales en `v8t` (`f704e974`); los
`patches/v8` se regeneran desde la base `917584bd` y la entrada va al principio de `FLYWEB-SECURITY.md`. Verificado con
`git apply --cached` sobre `f68458fba0`: árbol **`2bedf2fa18`**.

- **El fallo:** un campo de datos constante puede guardar un `HeapNumber` con los bits del *hole* o del NaN de
  `undefined` (escrito, por ejemplo, desde un `Float64Array`); TurboFan lo plegaba con `ConstantMaybeHole` y en el código
  optimizado se convertía en el *hole* o en `undefined` (confusión de tipos).
- **El arreglo:** todo NaN pasa a `NaNConstant()` en `JSGraph::ConstantNoHole(Float64)` y
  `TryFoldLoadConstantDataField` usa `ConstantNoHole` para los campos dobles y los demás. Pruebas mjsunit
  `compiler/constant-field-hole-crash.js` y `compiler/constant-field-hole-nan.js`.
- **Época de caché:** cambia el código optimizado (TurboFan); la misma nota que `brave-core/0001`.
- **Para D8-LINUX:** `d8` con mjsunit `compiler/constant-field-hole-*`.

## `brave-core/0010`: [159 Alto, «revisar»] V8, constancia de las propiedades de diccionario (crbug 580984604; CVE-2026-148085)

Uno de los 17 «revisar» del boletín de la 159. V8 main **`f804692773`** (09-11; Change-Id `I18ddbacc15…`). Sin merge a la
15.6. El código aplica tal cual; solo un bloque de comentario de `LookupIterator::WriteDataValue()` se ha puesto a mano.
Va con autor y fechas originales en `v8t` (`9ed207fa`). Verificado con `git apply --cached` sobre `2bedf2fa18`: árbol
**`00322108a3`**.

- **El fallo:** con `V8_DICT_PROPERTY_CONST_TRACKING_BOOL`, los compiladores confían en las propiedades constantes de los
  prototipos en modo diccionario a través de las celdas de validez; un *handler* de StoreIC sobrescribía el valor sin
  invalidar esa constancia, y reconfigurar la propiedad tampoco invalidaba la celda (UAF).
- **El arreglo:** el *handler* va al *runtime* para las propiedades de diccionario `kConst`, y
  `ReconfigureDataProperty` invalida la celda de validez del prototipo.
- **Efecto en FlyWeb: ninguno hoy.** Todo va bajo `V8_DICT_PROPERTY_CONST_TRACKING_BOOL`, que está a `false`
  (`v8_dict_property_const_tracking = false` en el `BUILD.gn` de V8; ni Chromium ni Brave lo encienden). Se lleva por
  paridad, por si eso cambia.
- **Época de caché:** no hace falta; con la bandera apagada no cambia el código generado.
- **Para D8-LINUX:** `d8` con mjsunit de humo.

## `brave-core/0011`: V8, sin efectos secundarios en los manejadores de interrupciones restringidas (crbug 589412816)

**Merge oficial a la 15.6 `fa79e91134`** (15.6.75.112; main `5766b39b1d`; Change-Id `Ie7748adc32…`; bugs 594604145 y
589412816; 10-12). Gravedad sin publicar. Dos bloques de `js-objects.cc` se han puesto a mano (solo cambiaba el contexto:
nuestra V8 parte de la 15.6.75.66). Va con autor y fechas originales en `v8t` (`dc0cf208`). Verificado con
`git apply --cached` sobre `00322108a3`: árbol **`8cc51bb304`**.

- **El fallo:** los bucles optimizados sin escrituras en el *heap* dan por hecho que las interrupciones que no son
  `kAnyEffect` no cambian objetos ni mapas, pero los *getters* `AccessorInfo` «sin efectos», la creación perezosa de
  *closures* y la materialización de funciones de marcos de API sí podían cambiar su estado interno durante ellas.
- **El arreglo:** un ámbito nuevo, `DisallowSideEffectsInInterruptHandler`, salta esos caminos durante esas
  interrupciones; los manejadores del depurador los vuelven a permitir tras desoptimizar. Pruebas: cctest `test-api.cc`
  e inspector `regress/regress-589412816.js`.
- **Época de caché:** no hace falta; no cambia el código generado.
- **Para D8-LINUX:** `cctest` e inspector `regress/regress-589412816`.

## `brave-core/0012`: V8, las ranuras temporales del *gap resolver* se direccionan desde SP (crbug 592265138)

**Merge oficial a la 15.6 `2b5549d293`** (15.6.75.113; main `154c344c90`; Change-Id `Ic8e4c469bb…`; bugs 593677369 y
592265138; 11-12). Gravedad sin publicar. Aplica limpio, con sus pruebas, con autor y fechas originales en `v8t`
(`3f798097`). Sustituye a la espera del merge 15.9 `f6588ace60` (quitado de «Pendientes»). Verificado con
`git apply --cached` sobre `8cc51bb304`: árbol **`d554f233ee`**.

- **El fallo:** al resolver ciclos de movimientos, `CodeGenerator::Push`/`Pop` reservan ranuras temporales bajando SP,
  pero `FrameAccessState::GetFrameOffset` las direccionaba desde FP. Tras un cambio dinámico de SP
  (`kArchPrepareCallCFunction` o `kArchSetStackPointer`) pisaban el SP guardado, los argumentos de la llamada a C o la
  pila anterior: corrupción de pila en código optimizado.
- **El arreglo:** las ranuras por debajo del marco estático se direccionan desde SP. Pruebas: cctest
  `test-code-generator.cc` (`GapMoveTempStackSlotAfterPrepareCallCFunction`, `GapMoveTempStackSlotAfterSetStackPointer`).
- **Época de caché:** cambia código optimizado (TurboFan/Turboshaft, también Wasm); misma nota que `brave-core/0001`.
- **Para D8-LINUX:** `cctest` (las dos pruebas nuevas de `test-code-generator.cc`).

## `brave-core/0013`: V8, ámbito sin GC y recorte de la cadena en el *replace* global vacío (crbug 578471218)

**Merge oficial a la 15.6 `9c465cb578`** (15.6.75.114; main `ada7285124`; Change-Id `Ic7265ac6cb…`; bugs 583015153 y
578471218; 23-12). Gravedad sin publicar; crbug restringido. Aplica limpio, con su prueba, sobre la V8 de FlyWeb
(15.6.75.66 `917584bd` con los `patches/v8` de `brave-core/0012`, árbol `ac4ff32847` → **`5711807ced`**; `v8t` rehecho
tras el reinicio). Quita la línea `answer->ClearPadding()` que nuestro `src-runtime-runtime-regexp.cc.patch` llevaba en
ese punto: ahora lo hace `SeqString::Truncate`. Los `patches/v8` se regeneran desde `917584bd` (comprobado que el método
reproduce byte a byte los `.patch` anteriores) y la entrada va al principio de `FLYWEB-SECURITY.md`. Verificado con
`git apply --cached` sobre `d554f233ee`: árbol **`c062224bea`** (la base `d554f233ee` se ha reconstruido desde
`local/321-final` + `siguiente-2`, `-3`, `-4` y `-5/brave-core/0001`–`0012`, con todos los árboles de corte iguales).

- **El fallo:** `StringReplaceGlobalRegExpWithEmptyString` mantenía un `DisallowGarbageCollection` sobre
  `GlobalExecRunner::FetchNext` y `RegExp::SetLastMatchInfo`, que pueden reservar memoria y lanzar un GC; tras ese GC la
  cadena resultado ya no estaba en una página recién reservada o barrida, y su recorte manual podía competir con el
  barrido y el marcado concurrentes (corrupción del *heap*).
- **El arreglo:** el ámbito sin GC cubre solo las dos llamadas a `String::WriteToFlat`; el recorte pasa a
  `SeqString::Truncate` (`NotifyObjectSizeChange` antes de guardar la longitud con *release* y limpiar el relleno), y
  `SupportsRightTrim` admite las cadenas secuenciales. Prueba mjsunit `regress/regress-578471218.js`.
- **Época de caché:** no hace falta; cambia el *runtime* y el GC, no el código generado.
- **Para D8-LINUX:** `d8` con mjsunit `regress/regress-578471218`.

## `skia/0001`: [M156] Skia, `FilterResult::analyzeBounds()` y la incoherencia entero/flotante (crbugs 580868051, 587060387)

Merge oficial de Skia `chrome/m156` **`964be3829`** (08-12; main `a04a71f69f`; Change-Id `I7d523ce478…`; bugs 592896493,
580868051 y 587060387), que la 8078 trae con el roll `c00487130a` (57fd53bed766..964be38291b5). Aplica limpio sobre nuestra
Skia (`siguiente-4/skia/0001`–`0004`, árbol `a8dac03f47`), con sus pruebas. Va con autor y fechas originales. Verificado
con `git apply --cached`: árbol **`1833cd57cf`**. Gravedad sin publicar.

- **El fallo:** por pérdida de precisión en coma flotante, los filtros de imagen podían muestrear fuera de su zona de
  contenido y leer datos basura.
- **El arreglo:** `FilterResult::analyzeBounds()` (`SkImageFilterTypes.cpp`) y las comprobaciones de `SkRect` /
  `SkRectPriv` tienen en cuenta la incoherencia entre coordenadas enteras y flotantes.
- **Alcance:** Mac y Linux (Skia, *renderer* y GPU).
- **Para LOCAL y D8-LINUX:** pruebas de Skia `Rect_QuadContainsRect_LargeCoords` y
  `ImageFilterSaturatedBounds_Ganesh` (la variante `_Graphite` no aplica: FlyWeb no usa Graphite).

## `skia/0002`: [159 Alto] Skia ganesh, `highp` en los cálculos de desplazamiento y degradado LCD (crbug 577324417; CVE-2026-148038)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Skia main **`898c1e7aee`** (27-10; Change-Id `I22983e96c5…`), que Skia tiene en `chrome/m159` y no en
`chrome/m156`. Aplica limpio sobre `skia/0001` (árbol `1833cd57cf`), con autor y fechas originales. Árbol
**`b1abafa6bf`**. Sin pruebas nuevas.

- **El fallo:** con precisión `half` (fp16) las coordenadas para muestrear el atlas LCD y los campos de distancia no
  bastaban (lectura fuera de límites en el *shader*).
- **El arreglo:** `GrAtlasedShaderHelpers.h` y `GrDistanceFieldGeoProc.cpp` pasan a `float`/`highp`, como Graphite.
- **Alcance:** Mac y Linux, proceso de GPU (Ganesh).
- **Para LOCAL y D8-LINUX:** compila y texto LCD / campos de distancia en páginas normales; no hay prueba unitaria.

## `skia/0003`: [159 Alto] Skia ganesh, sin mezcla por *hardware* en los *clear-as-draw* sobre texturas *float* (crbug 580877531; CVE-2026-148016)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). Skia main **`a06725168a`** (03-11; Change-Id `I543fcf0fe8…`; Chromium lo trae en el roll de main `dd77db8ccc`),
en `chrome/m159` y no en `chrome/m156`. Aplica limpio sobre `skia/0002`, con autor y fechas originales. Árbol
**`f438b818dd`**. Sin pruebas nuevas.

- **El fallo:** un *clear* hecho como dibujo sobre una textura *float* usaba mezcla por *hardware* y podía dejar
  contenido sin inicializar.
- **El arreglo:** `SurfaceFillContext` desactiva la mezcla en ese caso.
- **Alcance:** Mac y Linux, proceso de GPU (Ganesh).
- **Para LOCAL y D8-LINUX:** compila; no hay prueba unitaria.

## `skia/0004`–`0007`: [M156] Skia Graphite, cuatro merges M156 que antes se dieron por «no aplica»

**Por qué entran ahora:** el 04-12 (`siguiente-4/README.md`) di por «no aplica» los arreglos de Graphite porque «FlyWeb usa
Ganesh». La regla de COORDINACIÓN-67 del 14-12 («Dawn no aplica, salvo shared-image, IOSurface y Graphite-Dawn en macOS 11
o posterior»), el estudio de MOTOR-48 y la precisión de DIRECTIVAS del 15-12 (Graphite apagado por debajo de macOS 11 y
**encendido desde macOS 11**) lo cambian: en la 7,1 (Sequoia) y en Monterey, Skia dibuja con Graphite sobre Dawn-Metal.
El boletín de la 159.0.8154.107 (15-12) publica el arreglo de `0007` como **dos High**: CVE-2026-153161 (crbug 582927014) y CVE-2026-153267
(crbug 589891969), «Use of released resource in Skia».

Los cuatro son merges oficiales de Skia `chrome/m156`. Se montan en orden cronológico con *cherry-pick*, con autor,
fechas y *committer* originales, sobre `skia/0003` (`f438b818dd`). `0007` solo aplica detrás de los otros tres.
Verificado con `git apply --cached` de los cuatro sobre `87b842a6`: árbol **`0c49154492`**. Brave no parchea Skia. Solo
afectan al motor Graphite (más `SkMatrixPriv.h` en `0005`), así que en 10.14/10.15 y en Linux (Ganesh) no cambian nada.

- **`skia/0004`** = m156 `16a9d4d9a3` (17-11; bugs 587681113, b/586169898). Los dibujos que tapan todo el lienzo no
  reiniciaban la profundidad del gestor de límites; repetido, la profundidad podía dar la vuelta y pintar fuera de orden.
- **`skia/0005`** = m156 `20fe3a4b77` (*reland*, 30-11; bugs 588740280, b/584283357). Con traslaciones grandes se omitía
  mal el *subset* de una imagen; ahora `KeyContextWithLocalMatrix` desactiva esa optimización.
- **`skia/0006`** = m156 `cb12317334` (27-11; crbug 586074490). En `Device::drawAtlasSubRun` las marcas de uso del atlas de
  glifos se ponían antes de `toKey`; un `SkPictureShader` anidado podía vaciar el *Recorder* y desalojar glifos aún en uso.
- **`skia/0007`** = m156 `57fd53bed7` (26-11; bugs 592895823, 589891969, 582927014). Una textura *scratch* volvía al
  *pool* cuando aún se iba a leer, y otra capa podía recibirla y mostrar píxeles de otra superficie.
- **Alcance:** Mac con macOS ≥ 11 (7,1, Monterey), proceso de GPU. Sin efecto en 10.14/10.15 ni en Linux.
- **Para LOCAL:** compila. Las pruebas nuevas son de Skia (`tests/graphite/`; se ejecutan con `dm` de Skia, no con un binario de Chromium) (`DeviceTestClearResetsOrderingState`,
  `ImageShader_LargeTranslationSubset`, `DrawCoverageMaskClippedOutDropsScratchRead` y las tres `NotifyInUseTest*` nuevas);
  solo tienen sentido en la 7,1 o en Monterey.
- **Comprobado (16-12) que FlyWeb compila y usa Graphite en macOS ≥ 11:** `skia/BUILD.gn` define siempre `SK_GRAPHITE`
  (y `SK_DAWN` en Mac, `skia/features.gni`); `kSkiaGraphite` está activa por defecto en Apple
  (`gpu/config/gpu_finch_features.cc`); FlyWeb solo la apaga **por código por debajo de 10.15** (`a336fb0b2f`,
  `FlyWeb/docs/b1d/README.md`, «Graphite, WebGPU y Dawn»). Lo de «FlyWeb no compila Graphite» de
  `siguiente-4/README.md` (adaptación de la prueba `tests/graphite/ImageShaderTest.cpp`, que se dejó fuera por depender de
  `20fe3a4b`) era un error mío; esa prueba se puede recuperar ahora que `skia/0005` lleva `20fe3a4b`.
- Queda por **revisar con este mismo criterio** el resto de lo que el 04-12 y después se dio por «no aplica: Graphite»
  en `siguiente-4/README.md` y en este README (p. ej. `chromium/0120` ya entró como Graphite-Dawn).

## ANGLE e ICU: cómo se aplican

FlyWeb lleva ANGLE e ICU sin fork, como en la 3.1.4: **LOCAL aplica `angle/` con `git am` sobre su ANGLE (gitlink
`271bafce16` de `local/314`, árbol `db885a866b` = `f10470c77e` + `3.0.1/angle` 0001–0012 + `parches/3.1-angle` 0001–0004 +
`3.1.4/angle` 0001–0003; reproducido aquí con `git am` y comprobado) y `icu/` sobre la ICU de la 156 (`c66ba5d8cd`, la de
todas las tags 156.0.8078), y fija el gitlink y `DEPS` (`angle_revision` y la línea de `icu.git`)** en el commit nuevo.
Dawn va igual, con su apartado propio (`dawn/`, más abajo).

## `angle/0001`: [159 Alto] ANGLE traductor, `gl_ClipDistance`/`gl_CullDistance` como *array* entero sin declarar (crbug 569533072; CVE-2026-147941)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). ANGLE **`e844f40846`** (Change-Id `I5a55163c7d…`). Aplica limpio, con sus pruebas, con autor y fechas originales.
Árbol **`5af5627554`**.

- **El fallo:** el traductor dejaba usar el *array* entero sin declaración explícita en dos sitios más (devuelto desde
  una función y como argumento de un constructor), lo que llevaba a escribir fuera de límites.
- **Alcance:** Mac y Linux, proceso de GPU (WebGL 2).
- **Para LOCAL y D8-LINUX:** `angle_end2end_tests` con `--gtest_filter='*GLSLValidationClipDistanceTest_ES3.Redeclare*After*'`.

## `angle/0002`: [159 Alto] ANGLE traductor, variables de un `switch` con inicializador (crbug 574300655; CVE-2026-147922)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). ANGLE **`35c36ada53`**. Aplica limpio sobre `angle/0001` y sobre `3.1.4/angle/0001` (el arreglo anterior de las
variables de `switch`), con sus pruebas y con autor y fechas originales. Árbol **`14ccf098b0`**.

- **El fallo:** una variable declarada con inicializador en un `case` podía leerse sin inicializar desde otro `case`.
- **El arreglo:** `InitializeVariables` saca esas variables del `switch`.
- **Alcance:** Mac y Linux, proceso de GPU (WebGL).
- **Para LOCAL y D8-LINUX:** `angle_end2end_tests` con `--gtest_filter='*GLSLTest_ES3_InitShaderVariables.*InCase*'`.

## `angle/0003`: [159 Alto] ANGLE, cuenta de los *varyings* de *struct* en *transform feedback* (crbug 535344406; CVE-2026-148023)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). ANGLE M159 **`f55978a48d`** (cherry-pick del de main). Va con autor y fechas originales. **Adaptado:** el bloque de
`TransformFeedbackTest.cpp` no aplicaba (nuestro ANGLE tiene menos pruebas antes de `HardenedTransformFeedbackTest`); la
prueba nueva se ha puesto a mano justo antes de esa clase (nota FlyWeb). El código de `VaryingPacking` aplica sin cambios.
Árbol **`31d3381961`**.

- **El fallo:** los campos de un *struct* capturados en *transform feedback* se empaquetaban mal y podían desbordar el
  mapa de registros de *varyings* (desbordamiento de búfer en WebGL).
- **Alcance:** Mac y Linux, proceso de GPU (WebGL 2).
- **Para LOCAL y D8-LINUX:** `angle_unittests` con `--gtest_filter='*VaryingPackingTest.*'` y `angle_end2end_tests` con
  `--gtest_filter='*StructVaryingExceedsMaxVaryingVectors*'` (líneas `Test:` del commit).

## `angle/0004`: [159 Alto] ANGLE, `glCopyTextureCHROMIUM` entre niveles *mip* de la misma textura (crbug 576940289; CVE-2026-147882)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). ANGLE **`4539a9e553`** (Change-Id `I552f168ff7…`). Aplica limpio, con sus pruebas, con autor y fechas originales.
Árbol **`a064278a48`**.

- **El fallo:** copiar entre dos niveles de la misma textura redefinía el destino e invalidaba el almacenamiento del
  origen (recurso sin inicializar).
- **El arreglo:** la validación rechaza la copia si origen y destino son la misma textura, sea cual sea el nivel.
- **Alcance:** Mac y Linux, proceso de GPU.
- **Para LOCAL y D8-LINUX:** `angle_end2end_tests` con `--gtest_filter='*CopyTextureTestES3.CopyBetweenMips*'` (línea
  `Test:` del commit).

## `angle/0005`: [159 Alto, «revisar»] ANGLE traductor, colisión del nombre de un *struct* largo con un nombre ya resumido (*hash*) (crbug 574209744; CVE-2026-148077)

Uno de los 17 «revisar» del boletín de la 159, sin merge M156. ANGLE **`dd11a4a4f0`** (02-11; Change-Id
`I61389201244…`). Sobre `angle/0004` aplica limpio, con su prueba, con autor y fechas originales. Árbol
**`dbb54178fb`**.

- **El fallo:** el traductor sustituye los nombres de *struct* demasiado largos por su resumen SHA-1 en hexadecimal; un
  nombre algo más corto que el límite no se resumía y podía coincidir con el resumen de otro, de modo que dos *structs*
  distintos acababan con el mismo nombre en el *shader* generado (escritura fuera de límites en el proceso de GPU).
- **El arreglo:** se resume todo nombre más largo que el propio resumen (40 caracteres), así que un nombre sin resumir ya
  no puede coincidir con uno resumido; igual en la salida del IR.
- **Alcance:** Mac y Linux, proceso de GPU (WebGL).
- **Para LOCAL y D8-LINUX:** `angle_end2end_tests` con `--gtest_filter='*GLSLTest_ES3.LongStructNameCollisionWithHashedName*'`.

## `angle/0006`: [159 Alto, «revisar»] ANGLE traductor, sin nombres de variables privadas en modo *release* (crbug 574208695; CVE-2026-147945)

Uno de los 17 «revisar» del boletín de la 159, sin merge M156. ANGLE **`aa349bb7fb`** (03-11; Change-Id
`I61125049153…`; bugs chromium:574208695 y angleproject:579047131). Va con autor y fechas originales. Árbol
**`5e49f0f00b`**.

- **El fallo:** al reordenar código, el traductor por AST podía generar dos variables con el mismo nombre en el *shader* de
  salida; una referencia acababa resolviéndose a la variable equivocada (resolución incorrecta de referencias en el proceso
  de GPU).
- **El arreglo:** en modo *release* (sin `outputDebugInfo`) las variables privadas de usuario se emiten con un nombre
  temporal único en las salidas GLSL, HLSL y Metal (MSL, la que usa Mac); la nueva función `retainShaderDebugInfo` las
  conserva para depurar.
- **Adaptado (nota FlyWeb en el commit):** los bloques de `UtilsHLSL.{h,cpp}` (HLSL, solo Windows) y las entradas de
  `RetainShaderDebugInfo` en `util/autogen/angle_features_autogen.{h,cpp}` se han puesto a mano (solo cambiaba el contexto);
  el bloque de `GLSLTest.cpp` que reactiva `WebGL2GLSLTest._UniformMatrixDynamicIndex` se quita porque esa prueba no
  existe en nuestro árbol.
- **Alcance:** Mac y Linux, proceso de GPU (WebGL).
- **Para LOCAL y D8-LINUX:** `angle_unittests` (las pruebas del compilador cambian de expectativas) y `angle_end2end_tests`
  con `--gtest_filter='*GLSLTest*'`.

## `icu/0001`: [159 Alto] ICU, desbordamiento de `int32_t` en `ReorderingBuffer::resize()` (crbug 496604554; CVE-2026-148039)

Alto del boletín de la 159 sin merge M156 (orden de COORDINACIÓN-67 con el sí de Titín del 09-12). ICU de Chromium **`3cae385c20`** (28-10; Change-Id `I6d2b10ed10…`; cherry-pick de ICU upstream `45aa949774`), que
la rama `m156` de ICU no tiene. Va con autor y fechas originales. **Adaptado:** solo el bloque de `README.chromium`
(nuestra rama tiene entradas hasta la 20; se añade como 21, nota FlyWeb). Árbol **`a606a9d8c8`**.

- **El fallo:** el cálculo de capacidad en `ReorderingBuffer::resize()` y `normalizeSecondAndAppend()` podía desbordar y
  dejar un búfer pequeño (desbordamiento de búfer al normalizar Unicode, alcanzable desde V8 con `String.prototype.normalize`).
- **Alcance:** Mac y Linux, *renderer* y navegador.
- **Para LOCAL y D8-LINUX:** compila; la prueba es `intltest` `TestReorderingBufferOverflow` (línea `Test:`), que
  Chromium no compila.

## `dawn/0001`–`0002`: [159] Dawn, dos arreglos de la 159 sin merge M156 (crbugs 581340668 y 586987942; CVE-2026-148045 Crítico y CVE-2026-153276 Alto)

Orden de COORDINACIÓN-67 (16-12, prioridad baja, después de los dos Críticos). De la tabla de MOTOR-48
(`buzon/COORDINACION/20261216-1516-MOTOR-48-dawn-tint-159-tabla.md`): ninguno de los 16 CVE de Dawn/Tint de la 159 se
alcanza con WebGPU apagado, salvo el dudoso 586987942 (`EncodingContext`, que también usa Skia Graphite sobre Dawn).
Origen: `github.com/google/dawn` (espejo; `dawn.googlesource.com` está bloqueado aquí). Van con autor, fechas y mensaje
originales. **Cómo se aplican:** LOCAL, con `git am` sobre su Dawn `5ee7543174` (`lamosquita-net/dawn`, rama
`flyweb/321-final`; árbol `6ba8cf702f`), y fija el gitlink y `dawn_revision` de `DEPS` en el commit nuevo, como ANGLE.

- **`dawn/0001`** = Dawn `6804256f50` «[tint] Lower temporary storage limit» (James Price, 11-11; Fixed 581340668;
  CVE-2026-148045, **Crítico**). `kMaxTemporaryStorageSize` baja de 64 KiB a 32 KiB en `internal_limits.h`: algunos
  compiladores de *shaders* del sistema fallan con *arrays* privados grandes. **Adaptado:** se quedan las pruebas de
  `validator_value_test.cc` y los tres «(65536)»→«(32768)» de `program_to_ir_test.cc`; se quitan los trozos de
  `var_test.cc` (esas pruebas no existen en nuestra Dawn) y la prueba nueva de `ShaderTests` de end2end con su
  `GetRequiredFeatures`. Árbol **`732e2ec499`**.
- **`dawn/0002`** = Dawn `8cdf25651c` «Only encoder validation errors can be deferred» (Brandon Jones, 19-11; Fixed
  586987942; CVE-2026-153276, **Alto**). `EncodingContext::HandleError()` aplazaba hasta `Finish()` cualquier error del
  *encoder*; si el *encoder* no se terminaba nunca, un error del *backend* (falta de memoria, pérdida del dispositivo) se
  perdía y el dispositivo seguía vivo sin la memoria que esperaba. Ahora solo se aplazan los de validación.
  **Adaptado:** nuestra Dawn no tiene `IsVal()` ni `MaybeValError`/`ValidationError::Create()` (usa `InternalError` con
  `GetType()`), así que la condición es `error->GetType() != InternalErrorType::Validation` y no cambia ningún tipo; las
  dos pruebas nuevas de `AllowedErrorTests.cpp` van enteras, con el `EXPECT_CALL(...).WillOnce(Return(ByMove(
  DAWN_OUT_OF_MEMORY_ERROR(...))))` de nuestra versión en vez de `std::unique_ptr<UnrecoverableError>`. Árbol
  **`2e57173192`**.
- **Alcance:** `0001`, solo con WebGPU encendido (Tint compila el WGSL de la web; en 10.14/10.15 no hay WebGPU, en Linux
  solo a mano). `0002`, WebGPU y, en macOS 11 o posterior (7,1, Monterey), Skia Graphite sobre Dawn-Metal.
- **Para LOCAL y D8-LINUX:** compila Dawn; pruebas `dawn_unittests` con
  `--gtest_filter='AllowedErrorTests.CommandEncoderOom*'` (las dos nuevas) y `tint_unittests` con
  `--gtest_filter='*Excessive*'` (las pruebas de `IR_ValidatorTest` e `IR_FromProgramTest` que tocan los parches).
- **WebGPU:** la 159 tiene 16 CVE de Dawn/WebGPU (tabla de MOTOR-48); portados 2 (estos), los otros 14 no se alcanzan
  con WebGPU apagado y quedan sin portar.

## Pendientes

Vienen de `siguiente-4` (sin el de libvpx, que ya está arriba).

- **8154 `d579f95ab9` [M159] Red, TLS 1.2 *False Start* desactivado por defecto** (main `d5febccf3e`; crbugs 595949497,
  594371204; Change-Id `Ic6266e4880…`, 11-12). *False Start* manda datos de la aplicación antes de comprobar el `Finished`
  del servidor, y eso permite a un atacante en medio rebajar el cifrado a una curva débil. El arreglo deja de poner
  `SSL_MODE_ENABLE_FALSE_START` en `SSLClientSocketImpl`, con el interruptor `kSuppressTLS12FalseStart` (activado por
  defecto). Gravedad sin publicar; Mac y Linux, red. **No aplica limpio a la 156** (fallan `net/base/features.cc` y
  `.h`). Brave tiene `chromium_src` para `net/base/features.cc`, `net/base/features.h` y
  `net/socket/ssl_client_socket_impl.cc`: al montarlo, comprobar que siguen compilando con el cambio. Se espera su merge
  M156; diff en el scratchpad `n1905c/tls.diff`.
- **8154 `71949f9b81` [M159] Blink, las *callbacks* de Streams conservan el contexto *incumbent*** (main `3032b762cd`;
  crbugs 596058771, 589392161; Change-Id `Ifc5be119d4…`, 11-12). Las funciones de fuente, sumidero, transformador y
  estrategia de cola se invocaban sin el *incumbent* de respaldo, de modo que una llamada síncrona (por ejemplo, la
  cancelación de un `pipeTo` al abortar una navegación entre orígenes) podía atribuirse al llamante equivocado. Gravedad
  sin publicar; Mac y Linux, renderizador. **El diff de main aplica limpio a la 156** (con su prueba unitaria y dos WPT);
  se espera el merge M156. Diff en el scratchpad `n2105d/st.diff`.
- **8154 `ec3c50a105` [M159] Blink, `ObservableEventListener` conserva el contexto *incumbent*** (main `57659f8c67`;
  crbugs 596058771, 589392161; Change-Id `I81dbe6a037…`, 11-12). Mismo bug que `71949f9b81` (Streams): los *listeners*
  de `EventTarget.when()` despachaban sin el *incumbent* de respaldo de la suscripción, y un evento síncrono desde otro
  marco podía heredar el contexto del llamante de fuera. Gravedad sin publicar; Mac y Linux, renderizador. **El diff de
  main aplica limpio a la 156** (con dos WPT); toca `observable.cc`, como `e23ce88c0c` (también en espera): al llegar los
  merges, montarlos en el orden de la rama. Se espera el merge M156. Diff en el scratchpad `n2205c/ob.diff`.
- **8154 `a1da94b6a3` [M159] Blink, `Observable.from()` conserva el contexto *incumbent* al abortar iterables** (main
  `904a9032dd`; crbugs 596058771, 589392161; Change-Id `I3c138841b5…`, 12-12). Tercer arreglo del bug de `71949f9b81` y
  `ec3c50a105`. Gravedad sin publicar; Mac y Linux, renderizador. **El diff aplica limpio a la 156** (con dos WPT); toca
  `observable.cc`, como `ec3c50a105` y `e23ce88c0c`: montarlos en el orden de la rama. Se espera el merge M156. Diff en
  el scratchpad `n0005c/ob2.diff`.
- **8154 `29b178fb5b` [M159] Storage, `DatabaseIdentifier` distingue el puerto 0 del puerto por defecto** (main
  `718c50e41b`; crbugs 596141188, 584147751; Change-Id `Id307253742…`, 12-12; *Pure-Cherry-Pick*). `https://x:0` y
  `https://x` daban el mismo identificador de fichero (`https_x_0`) y podían compartir datos de almacenamiento; ahora el
  puerto 0 se codifica `_00`. Gravedad sin publicar; Mac y Linux, navegador. **El diff aplica limpio a la 156** (con su
  prueba); se espera el merge M156. Diff en el scratchpad `n0105c/db.diff`.
- **8154 `d7c706af22` [M159] GPU, las representaciones Dawn de *shared image* toleran que `EndAccess()` falle** (main
  crrev.com/c/8810634 y su requisito c/8801371; crbugs 594450780, 577360270; Change-Id `Ic0d91a34ce…`, 10-12). Si el
  dispositivo Dawn se pierde o se destruye con un acceso abierto, `SharedTextureMemory::EndAccess()` devuelve error: en
  Mac, `IOSurfaceImageBacking::DawnRepresentation::EndAccess()` hacía `CHECK` y tumbaba el proceso de la GPU; en Linux,
  `DawnOzoneImageRepresentation::EndAccess()` salía antes de tiempo y dejaba el acceso marcado como activo. El arreglo
  registra el error y sigue (y corrige los casos de AHardwareBuffer, Vulkan y D3D, que no nos aplican). Gravedad sin
  publicar. **Alcance (MOTOR-48, 14-12, `buzon/COORDINACION/20261214-1829-MOTOR-48-webgpu-activo-respuesta.md`):** en
  macOS ≥ 11 (7,1, Monterey) se alcanza sin WebGPU, porque Skia Graphite va sobre Dawn-Metal; en 10.14/10.15 no (ni
  WebGPU ni Graphite); en Linux solo si el usuario enciende WebGPU a mano. **Entra por la regla definitiva de
  COORDINACIÓN-67 (14-12, `buzon/SEGURIDAD-PORTES/20261214-1830-COORDINACION-67-regla-dawn.md`): «Dawn no aplica, salvo
  shared-image, IOSurface y Graphite-Dawn en macOS 11 o posterior».** Prioridad normal. El diff aplica limpio a la 156
  (los 7 ficheros); Brave no toca estos ficheros. El *roll* de Dawn de la 8078 `44dcd4a01a` no lo trae (solo mueve
  `third_party/dawn`). **Por comprobar al montarlo:** el arreglo cuenta con un comportamiento de Dawn
  (`SharedTextureMemory::EndAccess()` que reexporta *fences* y devuelve error al perder el dispositivo); hay que mirar si
  el Dawn de la 156 ya lo tiene. Se espera el merge M156 (o se porta). Diff en el scratchpad `n1805f/dawn.diff`.
- **8154 `a5f7e4829b` [M159] libxslt, `xsltAddTextString()` valida el estado de la caché de texto y los fallos al añadir**
  (main `a1d8363fa6`; crbugs 589981468, 584257394; Change-Id `Ib0205dffbb…`, 14-12). Un fallo sin comprobar de
  `xmlNodeAddContent()` podía dejar `target->content` apuntando a una cadena del diccionario de libxml mientras
  `ctxt->lasttext` seguía guardando ese puntero, y una comparación sin guarda podía coincidir con los dos nulos; después
  se llamaba a `xmlRealloc()` sobre un búfer que no era propio. El arreglo comprueba los retornos y exige
  `ctxt->lasttext` no nulo antes del atajo de la caché (nuevo parche `chromium/0011-…` de libxslt). Gravedad sin
  publicar; Mac y Linux, renderizador (XSLT). **El arreglo aplica limpio a la 156** (`transform.c`, el parche de
  `chromium/`, `roll.py` y `core/BUILD.gn`); solo falla `xml_document_parser_test.cc` por contexto. Brave no toca
  libxslt. Se espera el merge M156. Diff en el scratchpad `n1705e/xs.diff`.
- **8154 `9762449b90` [M159] libxslt, `xsltAddKey()` parte bien los patrones de las claves y `xsltInitCtxtKey()` valida el
  documento** (main `2b913803f1`; crbugs 573533411, cierra 590348933; Change-Id `I1771465701…`, 14-12). Un literal de
  cadena con corchetes fuera de un predicado desincronizaba el estado de predicados al partir el patrón por `|`, y los
  nodos que casaban podían ser de otro documento (temporales) y quedarse referenciados en la tabla de claves entre
  evaluaciones. El arreglo corrige el partido de patrones, recorta los espacios iniciales y exige que el nodo sea del
  documento antes de añadirlo (nuevo parche `chromium/0009-…` de libxslt). Gravedad sin publicar; Mac y Linux,
  renderizador (XSLT). **El arreglo aplica a la 156** (`keys.c` y el parche de `chromium/`); `roll.py` solo aplica
  después de `a5f7e4829b` (contexto de la lista de parches): montarlos en el orden de la rama. Falla por contexto la
  prueba `xml_document_parser_sim_test.cc`. Brave no toca libxslt. Se espera el merge M156. Diff en el scratchpad
  `n1905f/9762449b90.diff`.
- **8154 `f07a08a9a6` [M159] libxslt, `xsltLoadStylesheetPI()` comprueba que los antecesores son elementos** (main
  `6782102ab0`; crbugs 590699226, cierra 576097083; Change-Id `Ic971e3d341…`, 14-12). Con una hoja de estilos incrustada
  que apunta a un elemento copiado dentro de la declaración de una entidad, al recorrer los antecesores para copiar los
  espacios de nombres se trataban nodos de entidad o de DTD como elementos (que no tienen esos campos). El arreglo
  comprueba el tipo de nodo (nuevo parche `chromium/0010-…` de libxslt) y añade dos WPT. Gravedad sin publicar; Mac y
  Linux, renderizador (XSLT). **El arreglo aplica a la 156** (`xslt.c`, el parche de `chromium/` y las WPT); `roll.py`
  solo aplica detrás de `a5f7e4829b` y `9762449b90`: montar los tres en el orden de la rama. Fallan por contexto la prueba
  `xml_document_parser_sim_test.cc` y `TestExpectations`. Brave no toca libxslt. Se espera el merge M156. Diff en el
  scratchpad `n2005f/f07a08a9a6.diff`.
- **8154 `30f6cb1164` [M159] Blink, `SetEvalForWorld()` no inicializa antes de tiempo el `WindowProxy` de un mundo
  aislado** (main `546aef02ff`; crbugs 596208871, 593537023; Change-Id `I149d852c17…`, 14-12). `SetEvalForWorld()` y
  `SetWasmEvalErrorMessageForWorld()` inicializaban el `LocalWindowProxy` del mundo aislado aunque su contexto V8 no
  existiera; si la CSP del mundo se pedía de forma perezosa antes de `Initialize()`, se reentraba y se creaba una CSP
  duplicada o huérfana antes de guardar la primera. El arreglo usa `GetWindowProxyMaybeUninitialized()` y busca la CSP
  por el `DOMWrapperWorld` del contexto en `V8Initializer`. Gravedad sin publicar; Mac y Linux, renderizador (mundos
  aislados: extensiones). **No aplica limpio a la 156** (fallan `script_controller.cc` y `v8_initializer.cc`); Brave no
  toca estos ficheros. Se espera el merge M156. Diff en el scratchpad `n2105g/30f6cb1164.diff`.
- **8154 `0a9fd58690` [M159] libxslt, mejor recorrido de las estructuras al normalizar índices y limpiar cachés** (main
  `9781769e6e`; crbugs 582442907, 573931285, 575912174, 572578603, 573533410; cierra 592620161; Change-Id
  `Ic360692f7c…`, 14-12). Arregla la causa de los fallos que mitigaba el parche `0008-…` de libxslt (*use-after-free*
  en la caché de patrones, que la 156 ya lleva): `imports.c` y `pattern.c` recorren mejor las hojas importadas y las
  uniones al normalizar y limpiar (nuevo parche `chromium/0012-…`), con WPT. Gravedad sin publicar; Mac y Linux,
  renderizador (XSLT). **Aplica a la 156 detrás de `a5f7e4829b`, `9762449b90` y `f07a08a9a6`** (solo `roll.py` depende
  de ellos); Brave no toca libxslt. Se espera el merge M156. Diff en el scratchpad `n2205f/0a9fd58690.diff`.
- **8154 `0c279735e2` [M159] XSLT, una hoja incluida varias veces con alias de espacio de nombres por defecto no se
  vuelve a modificar** (main `4c81e904b7`; crbug 573566109; cierra 597790552; Change-Id `I6d28c0de8f…`, 16-12). Al
  incluir la misma sub-hoja varias veces, libxslt volvía a recorrer el documento ya compilado y, con un alias de espacio
  de nombres por defecto, cambiaba en el sitio los nodos de la plantilla y confundía a quién pertenecían. El arreglo
  (nuevo parche `chromium/0014-…` de libxslt: `pattern.c`, `transform.c`, `xslt.c`) evita reprocesar esos documentos, y
  `xsl_style_sheet_libxslt.cc` libera bien los datos de la hoja en `ClearDocuments()` (fuga); con prueba y WPT. Gravedad
  sin publicar; Mac y Linux, renderizador (XSLT). **El código aplica limpio a la 156**; fallan `roll.py`, `DEPS` y
  `xml_document_parser_sim_test.cc` del analizador XML y `TestExpectations` (contexto de los otros arreglos de libxslt
  de esta lista). Brave no toca libxslt. Se espera el merge M156. Diff en el scratchpad `n2115b/0c279735e2.diff`.
  **El 17-12 Google lo publica en el boletín de la 159.0.8154.112 como CVE-2026-155243, Alto («Use after free in XML»); sin merge M156 todavía.**
  **Montado el 02-01-2027 como `chromium/0171` por orden de COORDINACIÓN-68; si llega el merge M156, se cambia por el de Google.**
- **8154 `d3d9f3f7e4` [M159] Blink, el estado de `DelayScrollOffsetClampScope` pasa a cada `LocalFrameView`** (main
  `48f0408bfc`; crbugs 593916160, 589094220; 14-12). La lista de áreas por ajustar era estática: ajustar una podía
  maquetar una imagen SVG, que abría su propio ámbito y vaciaba la lista mientras el bucle de fuera la recorría (uso tras
  liberar). Gravedad sin publicar; Mac y Linux, renderizador. **No aplica limpio a la 156** (fallan
  `local_frame_view.cc`, `flex_layout_algorithm.cc` y la prueba `paint_layer_scrollable_area_test.cc`); Brave no toca
  estos ficheros. Se espera el merge M156. Diff en el scratchpad `n2205f/d3d9f3f7e4.diff`.
- **8154 `31a245f319` [M159] Blink, Navigation API, las *callbacks* que ya no se pueden ejecutar no dejan una excepción
  pendiente** (main `c6f20990d0`; crbugs 594608823, 589323187; Change-Id `I36265808fb…`, 14-12). Cuando una *callback*
  de `NavigateEvent` (`intercept()`, *precommit*) o de restauración de la Navigation API venía de un marco desconectado,
  `Invoke()` lanzaba un error en el contexto de la *callback* y dejaba la excepción pendiente en el *isolate* a través de
  una navegación síncrona. El arreglo M159 envuelve esas llamadas en un `v8::TryCatch` y rechaza la promesa con un
  `Error` nuevo en el *realm* propio (solo toca `navigate_event.cc` y `navigation_api.cc`, más tres WPT *tentative*; no
  el generador de *bindings* que describe el commit de main). Gravedad sin publicar; Mac y Linux, renderizador. **El
  diff aplica limpio a la 156**; Brave no toca estos ficheros. Se espera el merge M156. Diff en el scratchpad
  `n1105e/pr.diff`.
- **8154 `ee536829b1` [M159] base, los hilos POSIX arrancan con el entorno de coma flotante por defecto** (main
  `177d52a31f`; crbugs 595017002, 578297817; 10-12). Un hilo creado mientras su creador tenía activado
  *flush-to-zero*/*denormals-are-zero* (p. ej., dentro de un `DenormalDisabler` de audio) heredaba ese estado para siempre,
  y los trabajos de compilación de V8 en el *thread pool* corrían sin semántica IEEE-754. Gravedad sin publicar; Mac y
  Linux. **No aplica limpio a la 156** (falla `platform_thread_posix.cc`); se espera el merge M156. Diff en el scratchpad
  `n2305b/ee536829b1.diff`.
- **8154 `e93d46b9b5` [M159] Blink, sin selección pintada en elementos reemplazados dentro de subárboles de recursos**
  (main `8a44651c0b`; crbugs 589981206, 579287132; 10-12). `ReplacedPainter::Paint()` grababa los límites de la selección al
  pintar un subárbol de recurso SVG (máscara, patrón, `feImage`) durante el *PrePaint*, y eso podía forzar estilo y
  *layout* síncronos en un momento inseguro. Gravedad sin publicar; Mac y Linux, renderizador. **No aplica limpio a la 156**
  (fallan `replaced_painter.cc` y su prueba); se espera el merge M156. Diff en el scratchpad `n2105c/sel.diff`.
- **8154 `e23ce88c0c` [M159] Blink, `ObservableEventListener::Invoke()` bloqueado bajo `ScriptForbiddenScope`** (main
  `2a61311230`; crbugs 579285865, 594465372; Change-Id `I238781d9c5…`, 10-12). Los *pipelines* de `EventTarget.when()`
  podían ejecutarse dentro de un `ScriptForbiddenScope` y llegar a *getters* de JS. Gravedad sin publicar; Mac y Linux,
  renderizador. **Aplica limpio en la 156**; se espera el merge M156. Diff en el scratchpad `n1705b/e23ce88c0c.diff`.
- **8154 `bf9db4c282` [M159] UAF en `ReadingListPageHandler::OpenURL`** (main `b9ed3547e9`; crbug 589815792; Change-Id
  `Ib4ef085425…`, 10-12). Abrir una URL de la lista de lectura podía cambiar de pestaña, cerrar el panel lateral y
  destruir el *handler* antes de que `OpenURL` volviera. Gravedad sin publicar; Mac y Linux, navegador. **Aplica limpio
  en la 156**; se espera el merge M156. Diff en el scratchpad `n1705b/bf9db4c282.diff`.
- **8154 `feca6e9104` [M159] Blink, se suelta el *backing* al redimensionar al mismo tamaño un *canvas* contaminado**
  (main `ed1329bff7`; crbugs 595017874, 592798710, 593151090; Change-Id `I7bccb17695…`, 10-12). Con `canvas.width =
  canvas.width` sobre un *canvas* con contenido de otro origen, se reutilizaba la SharedImage y una lectura posterior
  podía ver aún los píxeles de otro origen si fallaba el orden de los *SyncToken*. Gravedad sin publicar; Mac y Linux,
  renderizador. **No aplica limpio a la 156** (fallan los tres ficheros) y se apoya en crrev 8722196. Se espera su merge
  M156; diff en el scratchpad `n1405b/canvas/canvas.diff`.
- **578048203 (159 Alto «revisar», CVE-2026-147873, recurso sin inicializar en WebXR): sin arreglo identificable.** El
  único commit con ese bug, main `404f110c18` («WebXR: Always force layer shared images to clear», 28-10), se revirtió
  el mismo día (main `07ededd98a`, por fallos en Android) y no hay *reland* en main hasta el 10-11 ni commit con ese bug
  en la 8154. El boletín lo da por arreglado en la 159, quizá por otro cambio (puede que la cadena del estado «limpio»
  de SharedImage, `0089`–`0093`; no confirmado). No se monta un commit revertido. Alcance: las capas WebXR
  (`WebXRLayers`, estable) solo con un *runtime* OpenXR externo en Linux; en Mac no hay *runtime*. Se vigila.
- **8154 `b1809d197e` [M159] `NavigationControllerImpl::SetActive()` aplaza la recarga** (crbugs 592511776, 594971902;
  Change-Id `Ifcb08f26c8…`, 10-12). Al hacer visible una pestaña descartada o caída, la recarga síncrona podía borrar el
  `RenderFrameHost` y sus datos mientras el código que mostraba la pestaña aún los usaba (UAF en el navegador). Interruptor
  `PostLoadIfNecessaryOnSetActive`, activo por defecto. Gravedad sin publicar; Mac y Linux. **No aplica limpio a la 156**
  (falla `content/common/features.h`; trae además pruebas de Glic, que no aplica). Es la causa de fondo del arreglo de
  `chromium/0069`. Se espera su merge M156; diff en el scratchpad `n0105/sa.diff`.
- **8154 `04d67e4bd8` [M159] [base] `SequenceToken` y `TaskToken` pasan a 64 bits** (crbugs 584004150, 592051646;
  Change-Id `I6cd7af5b9d…`, 09-12). Los generadores de 32 bits podían dar la vuelta tras 2^32 creaciones y repetir *tokens*
  ya ligados a hilos o secuencias vivas (comprobaciones de secuencia engañadas). Gravedad sin publicar; Mac y Linux, todos
  los procesos. **No aplica limpio a la 156** (falla `base/sequence_token.h`). Se espera su merge M156; diff en el
  scratchpad `n2305/st.diff`.
- **8154 `bfe879e162` [M159] Navegaciones de historial en el mismo documento solo con el RFH correcto** (crbugs 584893933,
  586072209, 593678125; Change-Id `Ia4adaf26be…`, 09-12). `NavigationControllerImpl` podía dejar un marco sin confirmar o
  mandar URL, `PageState`, datos POST y permisos de ficheros de una entrada a un proceso de otro sitio. Gravedad sin
  publicar; Mac y Linux, navegador. El código aplica a la 156; falla el bloque de `navigation_controller_impl_browsertest.cc`.
  Se espera su merge M156. Diff en el scratchpad `n2205/bfe879e1.diff`.
- **8154 `1345ae0dc5` [M159] DevTools, cabeceras COOP/COEP/CORP estrictas en las respuestas del servidor de depuración**
  (crbugs 584295143, 595017771; main `ac55f71103`; Change-Id `I9163724c32…`, 09-12; *Pure-Cherry-Pick*). Solo importa con
  `--remote-debugging-port`: la página que sirve ese servidor podía compartir *renderer* con una maliciosa y abrir el
  WebSocket de depuración desde su origen. Gravedad sin publicar; Mac y Linux. **No aplica limpio a la 156** (fallan
  `devtools_http_handler.cc` y su prueba; `net/server/http_server.*` sí). Se espera su merge M156; diff en el scratchpad
  `n2005/dt.diff`.
- **8154 `0df9c21e4f` [M159] Accesibilidad, `AXBlockFlowData` con fragmentos sin `LayoutObject`** (crbug 589705850,
  arreglo de 594717234; Change-Id `If4f574d9a8…`, 08-12). Parche corto: con `content-visibility: auto` bloqueado, un
  `AXInlineTextBox` en caché podía reconstruir `AXBlockFlowData` sobre fragmentos cuyo `LayoutObject` ya es nulo. Gravedad
  sin publicar; Mac y Linux, *renderer* (solo con accesibilidad activa). En la 156 el código aplica; falla el bloque de
  prueba (`ax_inline_text_box_test.cc`). Se espera su merge M156; diff en el scratchpad `n1810/m159`.
- **V8 15.9 `a73be17f0d` [M159] [turboshaft] `CanCover` más estricto, sin evaluar dos veces una carga** (crbug
  585625637; main `63f1e5dd94`; Change-Id `Ibe2fe15c5f…`, 08-12). `InstructionSelector::CanCover` dejaba cubrir un nodo
  ya usado en registro (p. ej. al casar direcciones en x64) o usado dos veces por el mismo nodo, y una misma carga podía
  materializarse en registro y plegarse además como operando de memoria: dos lecturas. Gravedad sin publicar; x64, Mac y
  Linux. En nuestra 15.6 **no aplica** tal cual (`instruction-selector.cc`). Se espera su merge a la 15.6 (el de Maglev
  del mismo autor ya llegó: `brave-core/0004`). Diff en el scratchpad `n1612/ts`.
- **V8 15.9 `184e9d7c2a` [M159] [sandbox][wasm] Descomprimir parámetros *tagged*** (crbug 588202889, 336507783;
  main `de018b9af0`; Change-Id `I9879c46ae8…`; merge del 20-11, visto el 08-12 al llegar su puerto a loong64
  `631f9cc120`, que no aplica). Capa extra de defensa del *sandbox*: descomprime al entrar los parámetros *tagged* de
  las funciones Wasm (salvo el 0) y los valores de retorno tras llamadas Wasm en Liftoff, Turboshaft y los
  *wrappers* genéricos, y las ranuras de parámetros de pila al recorrer la pila en el GC. Gravedad sin publicar; x64,
  Mac y Linux. En nuestra 15.6 **no aplica** tal cual (`instruction-selector.cc` y `code-generator-x64.cc`; diff de
  1203 líneas). Se espera su merge a la 15.6 (brave-core/0004+); diff en el scratchpad `n1400`.
- **8154 `4612517729` [M159] Layout, `CHECK` de reentrada en `BlockNode::Layout()`** (crbug 593322593, 592731119,
  591240691, 591913154, 591919004, 590200893; main `980b8c4167`; Change-Id `Ibc1abfcca3…`, 08-12). Marca el `LayoutObject`
  mientras se maqueta y aborta si se vuelve a entrar en su `Layout()` (salvo el pase de medida del balanceo de
  columnas): convierte varios *use-after-free* de maquetación en cierres seguros. Bandera `ReentrantLayoutCheck`
  (estable). Gravedad sin publicar; Mac y Linux, *renderer*. En la 156 **no aplica** (`BlockNode::Layout()` recibe
  `break_token`/`early_break` sueltos en vez de `FragmentationLayoutInput`; `SameSizeAsLayoutObject` distinto). Se espera
  su merge M156; diff en el scratchpad `n1047`.
- **8154 `6012c1b84b` [M159] Page Info, uso tras liberar en `SafetyTipPageInfoBubbleView::RenderFrameDeleted()`** (crbug
  591240683; main `6548cf5797`; Change-Id `I739a6dcae9…`, 07-12). Con la pestaña oculta y el *renderer* caído, ocultar la
  burbuja podía recargar y cambiar de `RenderFrameHost` en mitad del aviso. Gravedad sin publicar; Mac y Linux. En la 156
  **no aplica**: fallan `page_info_bubble_view_base.{cc,h}` y su prueba. Se espera su merge M156; diff en el scratchpad
  `n2345/m159`.
- **8154 `87a4a0f462` [M159] Permisos, la vida del *frame* se vigila entre peticiones de varios permisos** (crbug
  591244122; main `6e2979439f`; Change-Id `I90e39aef67…`, 07-12). Al pedir varios permisos a la vez, atender uno podía
  destruir o desactivar el *frame* o apagar el `PermissionManager`, y el bucle seguía con el puntero viejo. Gravedad sin
  publicar; Mac y Linux, proceso del navegador. En la 156 **no aplica**: falla `components/permissions/permission_manager.cc`.
  Se espera su merge M156; diff en el scratchpad `n2115/m159b`.
- **8154 `fc994536dd` [M159] Restaurar ventana, el grupo de pestañas enfocado solo se aplica al restaurar la ventana
  entera** (crbugs 585798277 y 579214222; main `6045ca7ac2`; Change-Id `Ie429814802…`, 07-12). En
  `TabRestoreServiceHelper::RestoreEntryById()`, al restaurar la última pestaña o grupo de una ventana cerrada,
  `RemoveEntryById()` destruía la entrada y luego se leía `window.tab_groups` (uso tras liberar). Gravedad sin publicar;
  Mac y Linux. **El código aplica limpio en la 156** (`components/sessions/core/tab_restore_service_helper.cc`); solo
  falla un bloque de `tab_restore_service_unittest.cc`. Brave no parchea ese fichero. Se espera su merge M156; diff en
  el scratchpad `n2008/m159`.
- **8154 `b756ca2312` [M159] Safe Browsing, `ChromeControllerClient::Proceed()` comprueba `OpenInChrome()` y su propia
  vida** (crbug 585390410; main `a96a56a327`; Change-Id `I592d77ef25…`, 07-12). Desde la página de aviso de Safe
  Browsing en una ventana de app, `OpenInChrome()` mueve la pestaña y activa la ventana destino; durante eso, el
  `ChromeControllerClient` podía destruirse y se seguía usando (uso tras liberar en el navegador). **El fallo existe en
  la 156**, pero allí el fichero está en `chrome/browser/safe_browsing/chrome_controller_client.cc` (en la 159 se movió
  a `interstitials/`), así que el diff no aplica. Se espera su merge M156. Diff en el scratchpad `n1541/oc`.
- **8154 `fbba8c16ed` [M159] Intersticial SSL, su vida se vigila alrededor de `OpenInChrome()`** (mismo crbug
  585390410; main `6cbc9b9a75`; Change-Id `I3c566fd33b…`, 07-12). Es el hermano del anterior para la página de error
  de certificado (`ssl_error_controller_client.{cc,h}`, `controller_client.h`, `ssl_error_ui.cc`,
  `blocked_interception_ui.cc`). En la 156 **el código aplica**; fallan `chrome/browser/ssl/BUILD.gn` (solo
  dependencias de pruebas) y `ssl_browsertest.cc`. Brave no parchea esos ficheros. Se espera su merge M156 (iría junto
  con el de `b756ca2312`). Diff en el scratchpad `n1648`.
- **8154 `15343d70c7` [M159] `GetMediaDeviceIDSalt()`, sin uso tras liberar del `RenderFrameHost`** (crbug 592700902;
  main `feabb586b4`; Change-Id `I0cabe9bc4c…`, 07-12). `BrowsingDataAccessed()` podía destruir de forma síncrona el
  marco (y empezar a cerrar el `BrowserContext`), y después se usaban su `StorageKey` y el contexto. El arreglo copia
  antes lo necesario y vigila el contexto con un `WeakPtr`. Navegador, Mac y Linux. En la 156 no aplica (fallan
  `chrome_content_browser_client.cc` y su prueba); el `chromium_src` de Brave sobre ese fichero no toca esta función.
  Se espera su merge M156. Diff en el scratchpad `n1437`.
- **8154 `126534cb` [M159] `Range::createContextualFragment()` sin el analizador rápido** (crbug 589812277; main
  `f916599083`; Change-Id `I748975f11f…`, 07-12). Con una política por defecto de Trusted Types que pone
  `runScripts` a falso, el fragmento devuelto al *script* podía salir del analizador rápido con hijos «sin notificar»;
  sus mutaciones posteriores se saltaban versiones del árbol, actualizaciones de `Range`, invalidaciones de `NodeList` y
  `MutationObserver`. En la 156 no aplica (`fragment_parser.{cc,h}` son distintos). Se espera su merge M156. Diff en el
  scratchpad `n1125/fp`.
- **8154 `a6632d9378` [M159] *Prerender*, se cancela con navegaciones del marco principal inesperadas o solapadas**
  (crbugs 537548152, 534328375; main del 1745293; Change-Id `I4292e3fe95…`, 07-12). Un `CHECK` del navegador podía
  saltar con dos navegaciones solapadas en una página pre-renderizada (cierre del navegador). En la 156 no aplica
  (fallan `preload_handler.cc`, `prerender_final_status.h` y la prueba). Se espera su merge M156. Diff en `n1020/p`.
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
- **8154 `9b4af43751` [M159] Blink, el *realm* de `WindowProxy` se conserva durante la conversión de argumentos**
  (crbug 583907057; main `1966696b6f`; Change-Id `I2885ecb632…`, 04-12).
  - **El fallo:** un `WindowProxy` se reutiliza entre navegaciones y cambios de marco. Si el contexto del receptor se
    buscaba después de convertir los argumentos de Web IDL, el valor devuelto se podía envolver en el *realm* de después
    de la navegación, o fallar tras pasar a un marco remoto.
  - **El arreglo:** el generador de *bindings* (`bind_gen/interface.py`) captura ese contexto antes de convertir.
  - **Estado en la 156:** gravedad sin publicar; afecta a Mac y Linux. Fallan 3 de los 8 bloques de `interface.py`
    (el generador es distinto en la 156); el resto aplica. Se espera su merge M156. Diff en el scratchpad `n2133/w`.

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

- **8154 `13fc580189` [M159] *Roll* de FFmpeg `50888952b`..`69fcec933` (9 *commits*)** (Bug 589800522, Fixed 593321199;
  Change-Id `I4ad6dce924…`, 14-12). Arreglos de robustez del *demuxer*: `oggdec` limpia `os->header` si falla la
  cabecera; `h264_direct` mantiene entrelazado el tipo del bloque colocado; `mov` ignora `iacb` y los átomos de
  descripción de muestras fuera de un `trak`, no copia un índice vacío a los subflujos IAMF y separa la resolución de
  `trak` de la de `iprp` (HEIF); Theora bloqueado en Ogg. Los otros dos (FourCC de AV2 y el modelo de código pequeño en
  x64) no son de seguridad. FFmpeg se usa en Mac y en Linux. La 156 fija `ffmpeg_revision` `d62d9c00d7`, que gitiles no
  sirve (404) y no se puede *fetch* por SHA, así que **no está comprobado** que le falten; por las fechas (noviembre y
  diciembre de 2026), lo previsible es que sí. Gravedad sin publicar. Se espera el merge M156 (un *roll* de FFmpeg en
  la 8078).
  **El 17-12 Google lo publica en el boletín de la 159.0.8154.112 como CVE-2026-155249, Alto («Buffer overflow in Media»); sin merge M156 todavía.**
  **Montado el 02-01-2027 como `ffmpeg/0001`–`0007` (sin AV2 ni el modelo de código x64) por orden de COORDINACIÓN-68; falta que LOCAL lo compruebe contra `d62d9c00d7`.**
- **8154 `6529b2dc55` [M159] Blink *layout*, `CHECK` de que los hijos de un *break token* siguen enganchados en
  `BlockChildIterator`** (main `3f9507864e`; crbugs 597105075, 591885428; Change-Id `I029671ce45…`, 14-12). Endurecimiento:
  la comprobación del padre en `BlockChildIterator::NextChild()` pasa a `CHECK` de *release* dentro de
  `if (container_break_token_)`. Si un fallo de invalidación deja un `BlockBreakToken` que apunta a un `LayoutBox` ya
  quitado, antes se saltaban los hermanos siguientes en silencio y podía acabar en UAF; ahora el renderer se cierra. Solo
  afecta al *layout* fragmentado (multicolumna, impresión). Aplica a Mac y Linux. Gravedad sin publicar. El diff
  (`block_child_iterator.cc/.h` y su prueba) aplica limpio a la 156; Brave no toca estos ficheros. Se espera el merge
  M156. Diff en el scratchpad `n0405f/bci.diff`.
  **El 17-12 Google lo publica en el boletín de la 159.0.8154.112 como CVE-2026-155254, Alto («Use after free in Layout»); sin merge M156 todavía.**
  **Montado el 02-01-2027 como `chromium/0170` por orden de COORDINACIÓN-68; si llega el merge M156, se cambia por el de Google.**
- **8154 `41f3fd9b06` [M159] Blink *layout*, sin efectos secundarios en `PrepareForLayout()` y `LayoutLine()`** (main
  `8e89d2c73b`; crbugs 597105075, 591885428; Change-Id `Ie8aecc5644…`, 17-12). **Es el arreglo de fondo del mismo bug
  que `6529b2dc55`** (CVE-2026-155254, Alto, «Use after free in Layout»): mientras `DisableLayoutSideEffectsScope` está
  activo ya no se tocan el anclaje de *scroll*, los `::scroll-marker-group`, los `::column`, los fragmentos de columna
  rota ni los datos de filas de tabla en caché (`block_node.cc`, `box_fragment_builder.cc`, `column_layout_algorithm.cc`,
  `layout_box_hot.cc`; con dos WPT). Mac y Linux, renderizador. **No aplica limpio a la 156** (fallan
  `box_fragment_builder.cc` y `column_layout_algorithm.cc`); Brave no toca estos ficheros. Se espera el merge M156.
  Diff en el scratchpad `n2317/lay.diff`.
- **8154 `4ffe6eb933` [M159] Blink *File API*, `FileReaderLoader::Start()` ya no falla de forma síncrona** (main
  `0a61c4ebe8`; crbugs 598286648, 589815791; Change-Id `I25f5e8b63b…`, 18-12). Si `ExecutePendingRead()` fallaba en el
  acto, `RemoveReader()` corría antes de que el lector entrara en `running_readers_` y este quedaba dentro con un
  puntero colgante en `FileReader::ThrottlingController`. Ahora el fallo de la tubería Mojo se publica como tarea (salvo en
  lectura síncrona) y la inserción lleva `CHECK` (`file_reader.cc`, `file_reader_loader.cc/.h`). Mac y Linux,
  renderizador. Gravedad sin publicar. **Aplica limpio a la 156**; Brave no toca estos ficheros. Se espera el merge M156.
  Diff en el scratchpad `n2209/fr.diff`.
- **8154 `8631f3487c` [M159] Blink *layout*, `CHECK` contra `InlineItem`s obsoletos en floats e `initial-letter`**
  (main `0d7bfd0800`; crbugs 597185487, 590287812; Change-Id `I446dd112c1…`, 15-12). Endurecimiento:
  `CHECK(!NeedsCollectInlines())` tras maquetar o medir floats en `LineBreaker::ShouldPushFloatAfterLine()`,
  `InlineLayoutAlgorithm::PositionFloat()` e `InlineNode::ComputeContentSize()`, y `CHECK` de límites en
  `PostPlaceInitialLetterBox()`, que podía desreferenciar `line_box->end()`. Aplica a Mac y Linux. Gravedad sin publicar.
  En la 156 fallan los `#include "base/check.h"` de 3 ficheros (contexto; trivial) y el bloque de `inline_node.cc`
  (`ComputeContentSize()` ha cambiado); los demás bloques aplican. Brave no toca estos ficheros. Se espera el merge M156.
  Diff en el scratchpad `n1005f/flt.diff`.
- **8154 `d85da62c4e` [M159] Blink, *animation-trigger* conserva la cancelación pendiente en el compositor** (main
  `1a5bc686eb`; crbugs 597378306, 593904839; Change-Id `I6bf3f2dbd9…`, 15-12). Un aviso del *trigger* podía pisar una
  cancelación del compositor ya encolada (p. ej., por un `!important`) y dejar la animación del compositor desfasada del
  hilo principal. Es el segundo arreglo del bug de `chromium/0131`. Aplica a Mac y Linux. Gravedad sin publicar. En la
  156 falla `compositor_animations_test.cc`; el resto, por ver al montarlo. Brave no toca estos ficheros. Se espera el
  merge M156. Diff en el scratchpad `n2055/d85da62c4e.diff`.
- **8154 `c54afe28a5` [M159] Mac, UAF del oyente de `FocusManager` en `ImmersiveModeControllerMac`** (main `9fdc5e5e54`;
  crbugs 592898165, 591440936; Change-Id `Ifb484f4474…`, 16-12). Al cerrar el navegador, `ImmersiveModeControllerMac`
  seguía observando los cambios de foco y dejaba enganchados sus punteros `FocusTraversable`. El arreglo lo desactiva
  durante el cierre (`browser_view.cc`) y añade `CHECK` de ciclo de vida. **Solo Mac**, proceso del navegador. Gravedad sin
  publicar. En la 156 fallan los tres ficheros: `browser_view.cc`, `immersive_mode_controller_mac.h` y `.mm`. La clase ya
  cambió con `chromium/0084` (8078 `ec4bba07ed`). Brave tiene `chromium_src` de `browser_view.cc/.h`. Se espera el merge
  M156. Diff en el scratchpad `n0205g/imm.diff`.
- **8154 `9810ee7afd` [M159] Paint, las imágenes decodificadas de un `SaveLayer` se conservan hasta su `restore`**
  (main `e01917dba8`; bugs 581362637 y 590348915; Change-Id `I491365ac85…`, 16-12). `ScopedRasterFlags` soltaba su
  `DecodeStashingImageProvider` al acabar cada `SaveLayerOp`, y con ello desbloqueaba la entrada de
  `SoftwareImageDecodeCache`; otra decodificación dentro de la capa podía reutilizar esa memoria antes de que el
  `RestoreOp` leyera los píxeles (uso tras liberar). El arreglo guarda esos resultados en `PaintOpBuffer::Playback()`
  hasta el `restore` correspondiente (`cc/paint/`: `paint_op_buffer.cc`, `scoped_raster_flags.cc/.h`,
  `decode_stashing_image_provider.cc/.h`, con prueba en `paint_op_buffer_unittest.cc`). Gravedad sin publicar; no está
  en el boletín de la 159.0.8154.107. Mac y Linux; proceso que rasteriza (GPU o renderizador). **El diff de la 8154
  aplica limpio a la 156**; Brave no toca `cc/paint/`. Se espera el merge M156. Diff en el scratchpad `n1809/sl.diff`.
  **El 17-12 Google lo publica en el boletín de la 159.0.8154.112 como CVE-2026-155245, Alto («Use after free in Paint»); sin merge M156 todavía.**
  **Montado el 02-01-2027 como `chromium/0169` por orden de COORDINACIÓN-68; si llega el merge M156, se cambia por el de Google.**
- **8154 `30677769e6` [M159] WebAudio, `OfflineAudioContext` saca los *resolvers* pendientes antes de resolverlos**
  (main `39d0f878aa`; crbugs 599823002, 593848020, restringidos; Change-Id `Ic3bfb25203…`, 22-12; *Pure-Cherry-Pick*).
  Al resolver o rechazar las promesas de renderizado y de `suspend()`, `OfflineAudioContext` recorría sus contenedores
  en el sitio y con el cerrojo del grafo de audio tomado; resolver una promesa puede reentrar de forma síncrona y
  modificar esos contenedores. El arreglo los vacía antes y suelta los cerrojos, como
  `BaseAudioContext::RejectPendingPromiseResolversWithException()`. Gravedad sin publicar; Mac y Linux, renderizador.
  **No aplica limpio a la 156** (fallan `offline_audio_context.cc` y su prueba). Brave no toca estos ficheros. Se espera
  el merge M156. Diff en el scratchpad `n2248/30677769e6.diff`.
- **V8 15.9 `0d6ce3d996` [M159] [maglev] Conservar los tipos de entrada de los *phi* por arista en el procesador KNA**
  (main `3d0c8633db`; crbugs 599822470, 589701326, restringidos; Change-Id `I02e2b22365…`, 23-12). Con el *peeling* no
  ansioso de bucles, el *untagging* de *phi* podía reetiquetar como Smi un *phi* que optimizaciones previas daban por
  `HeapObject` (confusión de tipos en Maglev/Turbolev). Gravedad sin publicar; Mac y Linux, renderizador. **No aplica
  limpio a la 15.6**: falla el primero de los 13 bloques de `src/maglev/maglev-kna-processor.h`. Se espera el merge a la
  15.6. Diff en el scratchpad `n1130/m159.diff`.
- **8154 `cf8db1aa30` [M159] *views*, `MenuController` aplaza la destrucción de los `MenuItemView` retirados y limpia
  sus referencias** (main `5ea9446c67`; crbugs 516955883, 599820003, públicos: «Use-After-Free in
  MenuController::SetSelection after CommitPendingSelection»; Change-Id `Ie56b0339c4…`, 30-12). Las llamadas reentrantes
  durante `SetSelection()` → `CommitPendingSelection()` podían retirar y borrar `MenuItemView`s que seguían en la pila
  (uso tras liberar en el proceso del navegador). El arreglo aplaza su destrucción mientras el menú está activo, protege
  `SetSelection()`, `CommitPendingSelection()` y `SetHotTrackedButton()` contra la reentrada y limpia las referencias del
  controlador (`menu_controller.cc/.h`, `menu_item_view.cc`, `submenu_view.cc/.h`, con prueba). Menús de *views*: Linux
  seguro; en Mac, los menús que no son nativos. Gravedad sin publicar. **No aplica limpio a la 156** (fallan 5 de los 6
  ficheros; solo `submenu_view.h` entra). Brave toca otros ficheros de `ui/views/controls/menu/` (`menu_config`,
  `menu_separator`), no estos. Se espera el merge M156. Diff en el scratchpad `n2215/menu.diff`.
