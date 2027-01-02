# FlyWeb 1.15.2 para PowerPC: dibujo, sonido y ventanas (bloques 4 y 5)

**Estado (1-1-2027): `content_shell` abre páginas locales en el G5 sin caídas.** Lleva la V8 `66ce2053…` y la instantánea que `mksnapshot` generó en el G5 (22,8 s). Los resultados de cada lote, la base y la red están en [README.md](README.md).

`content_shell` solo abrirá páginas locales hasta que se decida la tabla «Protecciones que faltan» del README y llegue el repaso de SEGURIDAD-PORTES.

## Decisiones

| Qué | Cómo queda | Consecuencia |
|---|---|---|
| Píxeles de Skia | El nombre del formato dice el orden **en memoria**: `kBGRA_8888` son los bytes B, G, R, A, como en Intel. `SkColor` sigue siendo el número `0xAARRGGBB`; los de 16 bits y F16, nativos | Lo que comparte memoria con otro (IOSurface, PNG, canvas) no cambia. El G5 tiene que dar la vuelta a los bytes para pintar: medirlo |
| Tubería de Skia | Con un bucle que llama a las etapas (`JUMPER_LOOP_STAGES`), sin `musttail` | Más lenta que en Intel, una llamada más por etapa |
| `skcms` | Un píxel por vuelta | Sin AltiVec |
| IOSurface | No existe en 10.5. `leopard/iosurface.c` da la misma API con memoria compartida de Mach | Cuesta un `vm_map` cada vez que llega una a otro proceso |
| Dibujo | Por software (`--disable-gpu`). ANGLE se compila solo con el traductor de shaders, sin OpenGL | No hay WebGL. ANGLE con OpenGL 2.0 queda para después |
| Crashpad | Fuera: `crashpad_leopard.cc`, vacío | No hay informes de fallos. Su proceso auxiliar usa `EVFILT_MACHPORT`, que 10.5 rechaza |
| FFmpeg, libaom, libvpx y dav1d | C genérico en big-endian, sin AltiVec | El vídeo irá lento. AltiVec es la mejora evidente |
| Vídeo y sonido del sistema | 10.5 no tiene VideoToolbox, AVFoundation, CoreMedia ni los decodificadores nuevos de AudioToolbox | Sin cámara, sin vídeo por hardware y sin USAC ni AC-3 |
| Bluetooth, llaves de acceso con Touch ID o iCloud, teclas de medios, detección de caras y códigos, posición por wifi y captura de pantalla | Fuera: todos usan marcos posteriores a 10.5 | La web recibe «no disponible», como en un equipo que no lo tiene |
| WebUSB, WebHID y Web Serial | Fuera: 10.5 no da un identificador a cada aparato (`IORegistryEntryGetRegistryEntryID`, 10.6). La función de la capa falla siempre | No ven ningún aparato. Por lo mismo no se cuenta con las llaves de seguridad USB |
| Aviso de falta de memoria | 10.5 no lo da. El nivel se queda siempre en «normal» | FlyWeb no suelta memoria cuando al Mac le falta. Medirlo en el G5 antes de publicar |
| Memoria de cada proceso | Se da la residente (`TASK_BASIC_INFO`), que cuenta también la compartida | Sale algo mayor que la real |
| Configuración de DNS | 10.5 no da `dns_configuration_copy` ni su aviso de cambios. Al arrancar salen dos líneas: «DNS config watch failed to start» y «Failed to read DnsConfig» | Se usa la resolución de nombres del sistema. El DNS seguro (DoH) está por mirar antes de abrir webs de fuera |
| AppKit | `NS_BUILD_32_LIKE_64`, y los nombres de 10.12 en `leopard/appkit.h` y `appkit.m` | Abajo |
| Zona protegida | 10.5 solo da `sandbox_init`, con otro lenguaje de perfiles. Lo que falta está en `leopard/zona.c` y **falla siempre** | Un proceso hijo no arranca con la zona puesta. Las páginas locales van con `--no-sandbox`. **Escribir los perfiles para 10.5 es obligatorio antes de abrir webs de fuera** |

## La capa de Cocoa

`appkit.h` entra en todo lo que es Objective-C. `appkit.o` solo se enlaza si el programa lleva AppKit o Cocoa.

- **10.5 no da** fases de la rueda, aspecto oscuro ni pantallas Retina. La capa contesta «no hay».
- **Portapapeles:** en 10.5 hay un solo elemento. `NSPasteboardItem` es nuestro y convierte ficheros y direcciones a los tipos viejos.
- **Arrastrar:** `beginDraggingSessionWithItems:` va sobre `dragImage:at:…`, que no vuelve hasta que se suelta. Empieza en la siguiente vuelta del bucle.
- **Vigilantes de eventos:** se intercepta `-[NSApplication sendEvent:]`.
- **Menús:** `popUpMenuPositioningItem:` va sobre `NSPopUpButtonCell` o `popUpContextMenu:`. El tamaño de un menú es aproximado.
- **Abrir y guardar:** el panel de 10.5 quiere la carpeta y el nombre al abrirse; la capa los guarda hasta entonces.
- **Ventanas tapadas:** 10.5 no avisa. Solo se da por oculta la que está en el Dock; las tapadas siguen dibujando y gastan procesador.
- **Objetos asociados** (`objc_setAssociatedObject`) son de 10.6. Los nuestros interceptan `-[NSObject dealloc]` desde el primer uso.
- **Contraseñas:** Chromium evita que un método de entrada enseñe lo que se teclea devolviendo `nil` en `inputContext`. En 10.5 ese método no está documentado: **comprobar en el G5 que AppKit lo llama**.
- **Fuera:** barra táctil, compartir, sustituciones automáticas de texto, restaurar ventanas al arrancar y `GameController`. Los mandos siguen por HID, sin vibración.
- **Sin hacer:** pantalla completa (`toggleFullScreen:` no hace nada) y VoiceOver. Chromium da la página a VoiceOver con los métodos de 10.10, que 10.5 no llama; faltaría un puente.
- **Sin dar la vuelta a los bytes:** `ImageData` con números de 16 o 32 bits (`CanvasFloatingPoint`, experimental), WebGL, WebGPU, WebNN y WebXR. Ninguno está encendido en el G5; quien los encienda tiene que mirarlo.
- **OpenGL:** `OpenGL/gl.h` da solo los tipos, porque choca con las cabeceras de GLES. Quien llame al del sistema define `FLYWEB_OPENGL_DEL_SISTEMA`.

## Lo que habría fallado sin avisar

Código que leía números tal cual de memoria. Todo esto compila, pero **hay que probarlo en el G5**:

| Dónde | Qué pasaba | Prueba |
|---|---|---|
| **Safe Browsing**, `v4_rice.cc` | La lista de webs peligrosas se descomprimía mal: **no habría protegido** | `flyweb_safe_browsing_unittests` (nuestro: `components_unittests` no se puede generar aquí) |
| `.pak`, `data_pack.cc` | Índices al revés | `ui_base_unittests` |
| Skia | Colores cambiados | Las de Skia y una imagen conocida |
| `media`: MP4, WebP, WAV, FFmpeg | Tamaños y muestras al revés | `media_unittests` |
| Blink: WebGL, `serialized_script_value` y decodificadores | Los *typed arrays* van en little-endian en el G5 | Las de Blink |
| **Mojo en JavaScript**, páginas internas | Los booleanos que van como campos de un bit salían cambiados de sitio: en C++ de PowerPC el primero ocupa el bit alto. Las listas de booleanos no cambian | Paso `mojo` de `pruebas-shell/`: pasa en el G5 |
| **Audio web y matrices de Blink** | Blink trata la memoria de los `Float32Array` y `Float64Array` como números del procesador: tonos falsos y `NaN`. Ahora pasa por `typed_array_byte_order.h` | `extensa.html`: pasa en el G5 |
| IOSurface entre procesos | Es nuestro | Paso `iosurface`: 2.037 de 2.037 en el G5 |

`hyphenator_aosp.cc` no entra en la compilación de Mac. 10.5 tampoco parte palabras: `hyphens: auto` no hace nada.

## Pruebas de unidades

Objetivos: `flyweb_safe_browsing_unittests`, `ui_base_unittests`, `gfx_unittests`, `skia_unittests`, `media_unittests`, `blink_platform_unittests` y `blink_common_unittests`. Se empaquetan con `lote.sh`.
El código de la 116 no trae los ficheros de prueba de `media` ni de `web_tests`; `DATOS=` los toma de otro Chromium (aquí, de la 156), y alguna diferencia puede venir de ahí.

| Programa | En el G5 | Detalle |
|---|---|---|
| `flyweb_safe_browsing_unittests` | **185 de 185** (`g5b5-22`) | En `g5b5-6b`, 15 no llegaron a probar nada: el programa, que es nuestro, no arrancaba Mojo |
| `ui_base_unittests` | **869 de 869** (`g5b5-22`) | En `g5b5-6b`, 8 fallaban, 4 caían y 19 no corrieron por esas caídas |
| `gfx_unittests` | 5267 de 5295 (`g5b5-22`) | 28 fallan, 19 de ellas por letras que 10.5 no trae. Ninguna cae |
| `skia_unittests` | 55 de 56 (`g5b5-22`) | Falla `NSImageRepToSkBitmap`: 10.5 no deja dibujar en una imagen creada desde otra. Deducido |
| `blink_common_unittests` | 2236 de 2277 (`g5b5-22`) | 41 fallan: `PageState`, `Identifiable*` y `ClientHints*`, explicadas abajo |
| `blink_platform_unittests` | 6806 de 6851 (`g5b5-23`, igual que en el 22) | 43 fallan, 2 caen: `HarfBuzzShaperTest.EmojiPercentage` e `HyphenationTest.NonLetters`. Con FreeType pasan cuatro de letras matemáticas que en `g5b5-17` fallaban o caían. Las que no corrieron por una caída se repiten aparte |
| `media_unittests` | 6509 de 6554 (`g5b5-22`) | 45 fallan |

**`g5b5-22-completo` (`out/G5d`, 2-1-2027) es la compilación completa, desde cero, con la cadena corregida: 21.927 de 22.087 bien.** Comparado prueba a prueba, no empeora ninguna frente a los lotes 17, 18 y 20 (`herramientas/compara-lotes.py <nuevo.tgz> <referencia.tgz>...`).
La `libarc.a` corregida está en el marco y en los siete programas (`herramientas/arc-nueva.py`).
`content_shell` de la misma salida (`g5b5-22-shell`): básica 21 de 21, extensa 42 de 42, letras 17 de 17, sin caídas.

`g5b5-17-completo` pasa los siete programas enteros con `--enable-features=FlyWebSoftwareVp9Av1`: 21.921 de 22.087 bien. `g5b5-18-vp9` repite solo las 181 pruebas de VP9 y VPx, con el arreglo de abajo: pasan 177, dos más que en el 17, y no empeora ninguna. El 22 lo confirma con `media` entera.

`g5b5-20` repite `blink_platform`, `gfx` y `skia` con las letras web por FreeType: frente al 17, cuatro más bien y ninguna peor.

Si un programa se cae, conviene `OPCIONES=--test-launcher-batch-limit=1`: cada prueba en su proceso, para que una caída no se lleve a las demás.

**Lo que falló en `ui_base`:**

| Prueba | Causa | ¿Afecta a FlyWeb? | Arreglo |
|---|---|---|---|
| `OSExchangeDataTest` (2) y `ClipboardMacTest.PDFImage`, se caen | 10.5 pide declarar el tipo antes de escribir en el portapapeles, y Chromium no lo hace. La pila cae en `-[NSPasteboard setData:forType:]` | **Sí: al arrastrar texto** | `appkit.m` lo declara |
| `ClipboardMacTest.ReadImage*` (4) | `writeObjects:` de la capa rechazaba las imágenes | **Sí: «Copiar imagen» no copiaba nada** | `NSImage` da su TIFF, en `appkit.m` |
| `InteractionSequenceSubsequenceTest.FirstSucceedsSecondFails/kAll`, se cae | `unique_ptr`, abajo | Solo en los avisos que enseñan la interfaz | Antes, en `interaction_sequence.cc`; ahora, el orden de `unique_ptr` de la cadena (comprobado sin el rodeo en `g5b5-22`: 869 de 869) |
| `BubbleCloserTest` (3) | La ventana sigue en el *autorelease pool* al acabar la prueba. Pasa en el lote 9 | No, que se sepa | En la prueba |
| `AnimationTest.PlayLinearAnimation` | La prueba leía los píxeles como números del procesador | No | En la prueba |

**Fallos del navegador que sacó el `g5b5-6b`.** Los tres primeros y los perfiles de color, **confirmados en el G5**; los otros dos, por sus pruebas en los lotes 10 y 13:

| Qué pasaba en FlyWeb | Causa | Arreglo |
|---|---|---|
| Un emoji, un ideograma o ciertos símbolos tiraban la página | La tabla de propiedades de los caracteres se genera en el Intel y sale en su orden de bytes; ICU la rechaza y queda un puntero nulo | El generador la da la vuelta para `ppc` (`character_property_data_generator.cc`) |
| Sin sonido: el programa se cerraba al abrir la salida | 10.5 no da la distribución de canales y Chromium reservaba memoria con un tamaño sin inicializar | Se usan los canales del formato (`audio_manager_mac.cc`) |
| Rellenar un rectángulo con un color opaco, sustituyendo lo que hay, lo dejaba transparente | Skia guarda el píxel en 64 bits y leía la otra mitad | `SkRasterPipelineBlitter.cpp` |
| Los perfiles de color de imágenes y pantallas se rechazaban | `skcms` invertía siempre los bytes | `skcms.cc` |
| Los WAV sonaban a ruido al leerlos con `WavAudioHandler` | Muestras de Intel leídas tal cual | `wav_audio_handler.cc` |
| Color dominante de un icono equivocado | `color_analysis.cc` da por hecho Intel | `color_analysis.cc` |

`g5b5-11-shell` (`content_shell`): `extensa` **42 de 42**, con los emojis, el chino y los rellenos opacos confirmados en el G5. `basica`, 20 de 21: **un WebP con calidad 1 volvía con otro color** (200,100,50 pasaba a 197,91,39). Skia escribía el tipo de curva del perfil ICC como 32 bits en vez de 16, y en el G5 quedaba en 0. Lo tapaba el fallo de lectura de `skcms`. Arreglado en `SkICC.cpp` y confirmado en `g5b5-14-shell`: `basica` **21 de 21** y `extensa` **42 de 42**.

`g5b5-10-repetir` repite las 537 pruebas que fallaron, cayeron o quedaron arrastradas: **352 pasan, 180 fallan y 5 caen**. Las caídas bajan de 103 a 5, y las de sonido desaparecen. Sacó dos fallos más de Skia, los dos por leer un píxel dentro de un número más ancho o con los bytes en otro orden:

| Qué pasaba | Dónde |
|---|---|
| Borrar una imagen con un color liso la dejaba transparente | `SkPixmap::erase` |
| Los trozos de un solo píxel de una imagen de nueve partes salían con otro color (visto al leer el código, sin prueba) | `SkBaseDevice::drawImageLattice` |

`g5b5-13-color` confirma el primero. Y dejó otros dos, arreglados y confirmados en `g5b5-15-icc`:

| Qué pasaba | Dónde |
|---|---|
| Un perfil ICC con la curva en tabla daba colores absurdos | `eval_curve` de `skcms.cc` invertía siempre los bytes |
| AppKit leía al revés los colores de las imágenes que le pasamos (parece que 10.5 no mira el orden de bytes al leer un color) | `skia_utils_mac.mm` se las da en R, G, B, A |

**Vídeo VP9, confirmado en `g5b5-18-vp9`.** `HD_VP9_WebM` (1280×720) y `bear-vp9-i422.webm` daban `PIPELINE_ERROR_DECODE`. Cuando un bloque se sale de la imagen, libvpx pone a cero los contextos de fuera desplazando un entero de varios bytes. En *big-endian* borraba los de dentro: `vp9_detokenize.c`. En el lote 6b `HD_VP9_WebM` pasaba sin descodificar el vídeo, porque VP9 estaba oculto.

**Lo que no es del navegador:**

- **Faltaban datos en el lote.** `lote.sh` quitaba toda ruta con `/testing/` y se llevó `third_party/blink/renderer/platform/testing/data`. De ahí salen casi todos los fallos de imágenes, letras y recursos de Blink. Arreglado.
- **VP9 y AV1** los oculta FlyWeb a propósito (`brave/chromium_src/media/base/supported_types.cc`). Esas pruebas se pasan con `--enable-features=FlyWebSoftwareVp9Av1`.
- **Datos de otra versión:** los de `media` son de Chromium 156 (`H264ParserTest`, 2733 frente a 2734 ms).
- **Pruebas que dan por hecho Intel:** `PageStateSerializationTest` y los resúmenes de `Identifiable*`. Las de píxeles están corregidas.
- **De FlyWeb o Brave, igual que en Intel:** `ClientHints*`. `CullRectTest` y `ParseHTTPRefresh` fallan porque la prueba espera apagadas dos opciones de Blink que están encendidas. Deducido del código.
- **De 10.5:** letras de respaldo (`GetFallbackFont`), nombres de meses, grosores de letra y guiones.
- **Sin arreglar:** codificar AV1 (`Av1*`), solo con esa opción encendida, y las pruebas de vídeo con GL, que piden IOSurface.

Fuera de la compilación en PowerPC, cada una con su `sources -=`: las de VideoToolbox, CoreVideo y AudioToolbox, y las de menús (piden 10.6 a 10.12); `cdm_paths` (no hay CDM para PowerPC); y seis de Blink que no compilan con este
árbol: letras (`font_test`, `shape_result_bloberizer_test`), medidas (`length_test`), WebGL (dos) y `bridge_ice_controller_test`. **Lo que prueban esas no está comprobado.**

### `blink_unittests` y `content_unittests` (`g5b5-24`, 2-1-2027)

34.106 pruebas en 1 h 56 min, por trozos y con cada fallo repetido a solas. Referencia: los mismos programas compilados para Intel **con las mismas fuentes y los mismos parches** (Mac Pro 7,1, macOS 15).

| Programa | Bien | Fallan | Caen |
|---|---|---|---|
| `blink_unittests` | 24.958 de 25.361 | 326 | 77 |
| `content_unittests` | 8.694 de 8.745 | 33 | 18 |

Con los arreglos de abajo, probados después en `g5b5-25` y `g5b5-26` solo con las pruebas afectadas (en `g5b5-26`, 96 de 96), quedan 444: 401 de `blink_unittests` y 43 de `content_unittests`.
En Intel, con las mismas fuentes ya corregidas, pasan las 283 afectadas de `blink_unittests` y 193 de 195 de `content_unittests` (faltan las dos del teclado, abajo). **Las dos baterías enteras no se han repetido con ellos.**

**En la pasada entera fallan 454: 255 también en Intel y 199 solo en el G5.** De los 255, 254 se paran en el mismo sitio en los dos equipos (la caída que en Intel es la señal 11 en 10.5 es la 10). La otra es `SandboxMacTest.ClipboardAccess`.
No se han investigado uno a uno: no son del porte.

| Solo en el G5 | Cuántos | Qué es |
|---|---|---|
| Medidas de texto | 132 | FreeType da a Ahem de 10 px un avance de 9,9999847 (655359/65536), y las pruebas comparan con 10 exactos. Algunas se van un píxel. Afecta a cualquier letra web; no se ve |
| Bytes escritos para Intel en la prueba | 25 | `V8ScriptValueSerializer*`, `AudioData*`, `NavigationEntryScreenshotCache`, `HashCollision`. **Consecuencia, deducida de las pruebas:** los números con decimales guardados en IndexedDB por una FlyWeb de Intel no se leen bien en el G5 si se copia el perfil |
| 10.5 | 27 | `Sandbox*` (sin *sandbox*: README, «Protecciones que faltan»), captura de cámara sin AVFoundation y de pantalla, clonado de ficheros (HFS+ no clona; se copia), giro del lápiz y presión en los eventos simulados, `WebDragDestTest.Data` (la prueba pone la dirección como texto y 10.5 la guarda de otra forma; arrastrar un enlace desde otro programa **no está probado a mano**) |
| 32 bits | 2 | `SparseVectorTest.MemoryUsage`; `ImageBitmapTest` pide 1 GB de una vez y no comprueba que se lo den |
| A propósito | 2 | `GpuDataManager*` espera SwiftShader, que va apagado: **si falla la GPU no hay WebGL por software** |
| La prueba da por hecho un orden o un procesador | 2 | `FrameTreeTest.ObserverWalksTreeAfterCrash` recorre una tabla de dispersión; `GetCpuArchitecture` espera Intel o ARM |
| **Fallos de verdad, arreglados** | 9 | Abajo |

**Lo que estaba mal y nadie avisaba:**

| Qué pasaba | Dónde |
|---|---|
| El texto no latino de DevTools salía con los bytes cambiados, en los mensajes y en el estado de la sesión | `Values_cpp.template` (aquí y en V8), `v8_inspector_string.cc`, `inspector_session_state.cc`, `crdtp/chromium/protocol_traits.cc` |
| `font-variant-numeric` y `font-variant-east-asian` se comparaban mal: los campos de bits no caían donde los lee la comparación | `font_variant_numeric.h`, `font_variant_east_asian.h` |
| La descripción de los aparatos HID se leía con los bits al revés. Una llave de seguridad no se reconocía como tal | `hid_report_descriptor_item.{h,cc}` |
| La lista de letras del sistema cerraba el proceso: pedía un método de 10.6 | `font_list_mac.mm` |
| Una tecla con modificadores y sin texto cerraba el proceso | `native_web_keyboard_event_mac.mm` |

`V8ValueConverterImplTest.NegativeZero` caía en los dos equipos por un cambio nuestro en la prueba; también está corregida.
`ControlSequence` y `DomKeyCtrlAlt` fallan en los dos equipos porque esperan el teclado de EE. UU.

**Los ficheros de prueba.** Los de `content` son de la 116 (`datos-content.sh`); los de `web_tests`, de la 156. No se ha encontrado ningún fallo que venga solo de esa diferencia, pero las caídas comunes de DOM en sombra y del lienzo no se han mirado a fondo.

**Mojo en JavaScript e IOSurface entre procesos**, los dos que faltaban de «Lo que habría fallado sin avisar»:
- IOSurface entre dos procesos: 2.037 comprobaciones de 2.037 (`leopard/prueba-iosurface.c`, paso `iosurface`).
- Mojo: una página pasa booleanos a C++ (17 combinaciones) y los recibe, con los enlaces nuevos y los de antes (`pruebas-shell/mojo.py`, paso `mojo`). Números de 16 a 64 bits y con decimales, byte a byte, en `mojo-bytes.js`.

**Repetir la referencia de Intel:** sus datos tienen que llevar `vk_swiftshader_icd.json`, que `runtime_deps` no da. Sin él, `content_unittests` no arranca y da todas por saltadas.

## Trampas ya evitadas

- **`~unique_ptr` no hace lo mismo en las dos bibliotecas de C++.** libc++ (Intel) pone el puntero a cero y después borra el objeto; libstdc++ (la nuestra) lo borra primero. Si el objeto, al destruirse, vuelve a
  mirar a quien lo guarda, en Intel ve un cero y aquí ve un objeto a medio destruir: **puede borrarlo dos veces**. Visto en `interaction_sequence.cc`.
  Desde el 1-1-2027, las cabeceras de la cadena siguen el orden de libc++ en `unique_ptr`, `list` y `function`, y el rodeo de ese fichero ya no está.

- **`v4_rice.cc` no compilaba y nadie lo había visto:** `content_shell` no lleva Safe Browsing. Que `content_shell` enlace no dice nada de lo que solo usa FlyWeb.

- **Un cambio a mano en un fichero de `aplicar.py` se quedaba fuera de los parches.** `saca` ahora lo rehace y compara. Cazó uno: Crashpad en `content/shell/BUILD.gn`.
- **`-rpath @executable_path/`:** el envoltorio tomaba todo lo que empieza por `@` como fichero de argumentos.
- **Comprobar sin compilar:** con `-fsyntax-only` hay que dejar también `-c`, o `redirect_cc` no pone los cambios de Brave.
- **Los colores de AppKit se leen con `getComponents:`.** En 10.5, `redComponent` y `getRed:…` lanzan una excepción si el espacio de color no es RGB calibrado o de dispositivo. Tiró el primer arranque en el G5.
- **`CHECK()` acaba en `SIGTRAP` en PowerPC.** El volcado de pila de Chromium no lo recogía; ahora sí, con el desplazamiento dentro de cada biblioteca.
- **Orden de bytes fijado a mano en la compilación.** `crc32c`, `snappy`, `flac` y `libsrtp` dependen de una definición (`BYTE_ORDER_BIG_ENDIAN`, `WORDS_BIGENDIAN`…) que Chromium fija para Intel o no pone. Compilan sin avisar. Con `crc32c` mal, LevelDB daba por dañado lo que acababa de escribir, y fallaba IndexedDB. `libwebp`, `farmhash` y `simdutf` lo detectan solas.
- **Una clase de Cocoa no puede esconder variables si tiene hijas en otro fichero.** En el Objective-C de 32 bits la hija lleva fijo el sitio de las suyas, y escribe encima. Pasaba en nueve clases, entre ellas la vista
  de la página: fallos en sitios sin relación. Las madres las declaran ahora en la cabecera. `lote.sh` no empaqueta si `cadena/arc/revisa-clases.py` encuentra alguna, y el paso `clases` lo mira en el G5 con las clases del sistema.
  **Repetirlo con las de Brave en el bloque 6.** Dos más solo se ven en el G5: `NSThemeFrame` y `NSNextStepFrame`, que Chromium declara sin su tamaño. Llevan relleno.
- **Los números complejos iban en registros distintos.** Nuestro clang los pasaba en los de coma flotante; el sistema y libgcc, en los enteros, y `std::abs` de un complejo daba siempre lo mismo. Corregido en el clang de la cadena el
  1-1-2027, y `leopard/complejos.c`, que lo tapaba, ya no está: **con el clang nuevo, ese fichero daría resultados malos.** El marco pide ahora `cabs` y las demás al sistema, y es lo correcto.
- **Las letras web van por FreeType, nunca por ATS.** Todo lo que le llega a Skia en memoria pasa por `SkTypeface_Mac::MakeFromStream`, que en Leopard llama a FreeType: cubre las páginas y las imágenes de Skia que
  llegan de otro proceso. Si FreeType rechaza una letra, se usa la de respaldo. Antes iban por ATS, el código de letras de 10.5, sin parches desde 2011. OTS pasa antes, pero no mira `GPOS`, `GSUB`, `sbix` y otras tablas.
  - Van sin ajuste a la rejilla y, si el sistema no suaviza por subpíxeles, en grises y sin corrección de gamma (`SkFontHost_FreeType.cpp`). Sin eso salían con bordes de color, finas en negro y gruesas en blanco.
  - Una letra de FreeType no tiene `CTFont`. Para buscar la de respaldo, `font_cache_mac.mm` le da a AppKit la del sistema.
  - **PDF:** pdfium daba a CoreGraphics, sin OTS, las letras de dentro del documento, por dos caminos (`fx_apple_impl.cpp` y `cpdf_type1font.cpp`). `CQuartz2D::CreateFont` ya no las crea y dibuja su FreeType. **Solo está compilado: probarlo en el bloque 6.**
  - ATS queda solo para dos letras fijas que Skia lleva dentro (`SkCTFont.cpp`).
  - **Memoria (`g5b5-20`, `letras-suelta.html`): las letras se sueltan al cerrar la página.** Con 240 letras distintas el proceso ocupa lo mismo que con 120 (127 MB residentes, unos 44 más que sin letras), y al renovar la caché de Skia, 120 acaban
    como 1 (114 y 115 MB).
- **Las tablas de una letra del sistema se copian una sola vez, no una por tamaño** (`harfbuzz_face.cc`, `harfbuzz_font_cache.h`). Blink guarda un `hb_face_t` por `SkTypeface`, y en Mac hay un `SkTypeface` por tamaño: cada uno copiaba las tablas enteras,
  unos 250 KB en Helvetica. En 10.5 la `CGFont` es la misma para todos los tamaños (medido con seis letras y 500 tamaños), así que ahora comparten el `hb_face_t`, que se suelta con el último. Las letras web no cambian: van por FreeType y ya lo compartían.

  | Tamaños de Helvetica en una página | Antes (`g5b5-22`) | Ahora (`g5b5-23`) |
  |---|---|---|
  | 1.000 | 336 MB | 103 MB |
  | 2.000 | 588 MB | 114 MB |
  | 4.500 | 1.204 MB | 141 MB |

  Es la memoria residente del proceso de la página; sin letras ocupa 82. Las dos páginas de letras salen iguales, píxel a píxel.
  **Sin saber:** quién mantiene vivas en Blink más de 900 letras a la vez. Siguen ahí, pero ya cuestan unos 11 KB por tamaño.
  Cinco medidas por caso: tras renovar la caché de Skia, 120 letras web ocupan unos 4 MB más que una, igual antes y después de este cambio.
- **`CTFontCopyLocalizedName` no toca el idioma si la letra no tiene nombre** (letras web). Skia leía un puntero sin iniciar.
- **FlyWeb esconde VP9 y AV1 a las webs en todos los Mac** (`FlyWebSoftwareVp9Av1`, apagada). No es un fallo del porte; la prueba los enciende.
- **Un método que 10.5 no tiene solo da un aviso al compilar**, y falla al ejecutarse. Se buscaron con `-Wobjc-method-access` en los 311 ficheros de Cocoa de `content_shell`: había 42. Hay que repetirlo
  con los de Brave en el bloque 6.
- **Los nombres de comportamiento de ventana posteriores a 10.5 valen cero** en la capa: así ni se le pasan a AppKit ni se dan por puestos.
- **Cada biblioteca necesita su lista en `herramientas/exporta/`.** Hechas las de ANGLE y el marco de `content_shell`.

## Por comprobar en el bloque 6, con FlyWeb entera

`content_shell` no puede probar esto:
- **Un PDF con letras dentro, y otro con letras Type 1.** pdfium las dibuja ahora con su FreeType, sin pasar por CoreGraphics: que se vean bien, que los acentos salgan (`SetExtGID` cambia el número de cada letra) y que no se caiga.
- **Un PDF con una letra dañada:** tiene que salir la de respaldo, sin caída.
- **Imprimir una página con letras web:** ahí CoreGraphics lee el PDF que hace Skia.
- **`revisa-clases.py` y la copia única de ARC**, con las clases de Brave.
- **Que FlyWeb no lleve `std::filesystem` ni `std::chrono::tzdb`.** Son los nueve objetos de `libstdc++` que aún vienen de la cadena de antes; G5-CADENA los pondrá al día en el próximo cambio. `out/G5d` no los lleva.
