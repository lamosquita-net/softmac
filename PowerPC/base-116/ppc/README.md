# FlyWeb 1.15.2 para PowerPC: base, Mojo, red y `content_shell` (bloques 3 a 5)

**`base_unittests`, `mojo_unittests`, `net_unittests` y las dos pruebas de BoringSSL compilan y enlazan para PowerPC de 32 bits y Leopard (31-12-2026).** Que enlacen no dice que
funcionen: lo que ha pasado en el G5 está en «Resultados en el G5». `content_shell` (bloque 5) **abre páginas locales en el G5 desde el 1-1-2027**, sin red, sin aceleración y sin zona
protegida: «`content_shell` en el G5», abajo, y [PANTALLA.md](PANTALLA.md).

## Qué hay

| Fichero | Para qué |
|---|---|
| `aplicar.py <src>` | Cambia los ficheros de compilación y cabeceras del árbol, y `icu_util.cc`. Se puede repetir |
| [`rust/`](rust/README.md) | Rust dentro de GN, el bloqueador y lo que queda apagado por ahora |
| `parches/` y `parches.py` | Los cambios de código, un parche por tema. `parches.py pon <src>` los aplica; `saca <original> <src>` los rehace desde un árbol cambiado y comprueba que coinciden. Da error si hay un fichero cambiado, nuevo o borrado que no esté en ningún parche ni en `aplicar.py`. El original es el árbol con la unión de la 136 y sin los cambios de PowerPC (`arbol136`) |
| `leopard/` | Lo que a Leopard le falta: cabeceras, `libleopard.a` y sus dos pruebas (`pruebas.sh`). Al cambiar la capa, `reenlaza.sh`: ninja no se entera |
| `args.gn` y `gn.sh <src> <out>` | Construyen la capa de Leopard y preparan la carpeta de salida |
| `compilar.sh <src> <out> <registro> <objetivos>` | Compila con `nice 19` y `-j 24`. No arranca si hay otra compilación o menos de 300 GiB libres; para si baja de ahí o si la salida pasa de 40 GB |
| `lote.sh` y `net-fecha.sh` | Empaqueta una prueba con sus datos y un `todo.sh` para el G5; `net-fecha.sh` prepara la de red para correr con otra fecha. La parte en trozos: si se corta, sigue por el que falte |
| `herramientas/` | Lo que GN ve como `clang`, `strip`, `otool`…: V8 y los enlaces van a GCC; el resto, a `ppc-clang` |
| `comprobar-intel.sh` | Genera Intel con y sin estos cambios y compara |

El árbol es el de [`../README.md`](../README.md) con `v8/` y `third_party/abseil-cpp/` cambiados por los que saca [`../../v8/union-116/montar.sh`](../../v8/union-116/).
Las huellas de la unión coinciden con las de su README. La cadena es solo `temp/g5-cadena-definitiva`.

Orden: montar el árbol, `aplicar.py`, `parches.py pon`, `rust/pon.sh`, `gn.sh`, `compilar.sh`.

## La capa de Leopard

Chromium 116 pide macOS 10.13. Lo que se puede imitar está en `leopard/`; lo que no, va en los parches con `#if defined(FLYWEB_LEOPARD)`, que solo define el envoltorio.
Los de orden de bytes dependen del orden del procesador, y unos pocos de `base/` no llevan condición: ver «Intel con los parches».

- **Avisos del núcleo:** `kevent64`, `dispatch` y los puertos se montan sobre `kqueue` y `mach_msg`. **Leopard 10.5.8 declara `EVFILT_MACHPORT`, pero contesta siempre ENOTSUP** (medido
  por codeG5). Los puertos se esperan con `mach_msg` sobre un conjunto (`puertos.c`); si hay también descriptores o relojes, un hilo despierta a `kevent` por un tubo.
  Eso cuesta dos cambios de hilo cuando el bucle de mensajes duerme: medirlo en el bloque 5. Antes de cerrar un `kqueue` hay que llamar a `flyweb_kevent64_forget`.
  **Probado en el G5** (`g5b3e-1`, 31-12-2026): los once bloques de `prueba`, 41 pasadas de 41, con 15.000 avisos cada una y ninguno perdido.
- **Para saber si un puerto tiene un mensaje no vale `mps_msgcount`:** sube un instante antes de que se pueda sacar. Falló 2 de 26 veces en la 7,1. Se prueba a leer sin sitio.
- **Security:** certificados, llaveros y firmas (RSA, RSA-PSS y ECDSA) con la API de 10.5 y CSSM (`seguridad.c`).
- **Fechas:** `time_t` es de 32 bits. `base/time/time64_leopard.h` cuenta con 64 para que las fechas de después de 2038 funcionen. Comparado con el sistema en la 7,1: 78.390 fechas, 0 distintas.
- **Descriptores entre procesos (`fileport`, `fileport.c`):** Mojo manda ficheros abiertos dentro de mensajes de Mach, y eso es de 10.6. Aquí un hilo del proceso que envía
  guarda el descriptor y lo entrega por un socket Unix cuando se lo piden. **Diferencia: si quien envía termina antes de que se lo pidan, el descriptor se pierde.** Probado
  en la 7,1 (Intel, con los comprobadores de memoria y de hilos), dentro de un proceso y entre padre e hijo. **En el G5 falló la primera vez** (31-12-2026): la prueba cambiaba
  el puerto de arranque y `confstr`, en 10.5, lo necesita para dar la carpeta temporal. Corregida la prueba; después
  falló su recuento de puertos, también de la prueba. `prueba` va ahora en siete bloques independientes. En `base`, `mojo`, `net`, `ipc`, `content`, Crashpad y
  `brave` nadie cambia ese puerto.
- **Se queda sin función, porque 10.5 no la tiene:** aviso de calor, perfilador por muestreo, guardas de descriptores UDP y exclusión de copias de seguridad por atributo.

## Resultados en el G5

| Prueba | Pasa | Falla | Sin ejecutar |
|---|---|---|---|
| Capa de Leopard (`prueba`) | 11 bloques de 11, 41 pasadas | 0 | |
| C++ junto al del sistema (`prueba-cxx`) | Sí (`g5b3f-1`) | 0 | |
| BoringSSL `ssl` (`g5b3h-2`) | 339 de 339 | 0 | |
| BoringSSL `crypto` (`g5b3h-2`) | 1.316 de 1.316 | 0. En la primera vuelta, 4, abajo | 36 solo de Intel |
| `base_unittests` (`g5b3k-3`, cuarta vuelta) | El resto | 5, asumidos, y ninguna caída. En la primera, 62 y 75 | 0 |
| `mojo_unittests` (`g5b3k-4`, tercera vuelta) | 1.321 de 1.321 | 0. En la primera, 135 caídas | 0 |
| `net_unittests` (`g5b3k-5`, `g5b3l-11` y `g5b3l-12`) | El resto de 26.523 | 273, todos con causa: 227 salen igual en Intel, 45 son del G5 y 1 pide `vpython3`. Abajo | 0 |

**Los cuatro fallos de `crypto`:**

- `CBSTest.ASN1Int64`: **real.** `CBS_get_asn1_int64` leía los enteros al revés, y `CBB_add_asn1_int64` escribía mal los negativos (esto no llegó a verse en la prueba).
  Fuera de BoringSSL, en red solo lo usa la firma ciega de QUIC, y con un número positivo, que no pasaba por ahí.
- `SipHash.Basic` y `SipHash.Vectors`: la función está bien. La prueba copiaba la clave a dos números con `memcpy`. Corregida la prueba.
- `CompilerTest.IntegerRepresentation`: exige little-endian. En big-endian comprueba ahora el orden contrario.

Después se repasó por texto el resto de `crypto` y `ssl` (`memcpy`, punteros convertidos y uniones): no apareció ninguno más.

**Primera vuelta de `base_unittests`.** La segunda confirma los arreglos de esta tabla, salvo donde se dice.

| Fallo | Causa | Arreglo |
|---|---|---|
| Unas 50 caídas de `PartitionAlloc` | En big-endian el final de la lista de libres se guarda como `~0`, y el código solo reconocía 0 | `partition_freelist_entry.h` acepta los dos |
| 17 caídas en hilos de tipo UI (`Timer`, `WaitableEventWatcher`, `MemoryPressureListener`) | Application Enhancer (APE), instalado en ese G5, se mete en los programas con ventanas y pisa `cr2` sin guardarlo. Al volver, un `if` nuestro sale torcido (codeG5, con gdb) | Compilar sin usar `cr2`–`cr4`: en GCC, el envoltorio; en clang, pedido a G5-CADENA |
| `MachPortRendezvousServer`, `FieldTrialList` | 10.5 solo deja recoger los nombres de arranque que declaró `launchd` | `servers/bootstrap.h` registra los demás; vale también para Mojo y Crashpad |
| `ThreadTest.StartWithOptions_StackSize` | Sin un *pool*, Foundation escribe un aviso por objeto y desborda la pila mínima | *Pool* al preparar el hilo |
| `Pickle`, `TraceEventArgument`, `TraceArguments` | Un `bool` escrito como entero, o un puntero escrito como número de 64 bits, se leía por el extremo equivocado | `pickle.cc`, `trace_arguments.h` |
| `Base64`, `Base64Url` | La tabla de big-endian existía, pero nadie la elegía. En la segunda vuelta seguía mal: en big-endian los tres bytes buenos de la palabra son el 1, el 2 y el 3 | `modp_b64_data.h` y `modp_b64.cc`. Pasa |
| `SysStrings`, `RTLTest`: **todo el texto entre Chromium y Cocoa** | Pedía UTF-16 y UTF-32 en little-endian | `sys_string_conversions_mac.mm` |
| `ValuesUtil.UnguessableToken` | Escribía el orden del procesador | `values_util.cc` |
| `LogOnShutdown*`, `Logging`: VLOG siempre encendido | Nuestro `os/log.h` metía `syslog.h`, cuyo `LOG_INFO` vale 6 y no 0 | `os/log.h` ya no lo incluye |
| `StackTrace` | En PowerPC la dirección de vuelta está en el marco de quien llama | `stack_trace.cc` |
| `CallWithEHFrame` | Las excepciones de Objective-C de 32 bits no usan marcos | Se recogen y se termina, como en Intel |
| `EnterpriseUtilMac` | 10.5 no tiene perfiles de gestión | Responde que no hay |
| `ScopedSendingEvent`, `IsOSEllipsis`, `SharedMemoryMapping`, `DoubleToString`, `BucketRanges` | La prueba suponía otra versión del sistema o little-endian | Corregida la prueba |
| `BackupUtil` | En 10.5, `CSBackupSetItemExcluded` da -54 a un usuario normal, en cualquier carpeta | `backup_util.mm` escribe el atributo, que `CSBackupIsItemExcluded` sí reconoce. Pasa |
| `SetProcessBackgrounded` | Los lotes corren con `nice`, y el núcleo no cambia el papel de un proceso rebajado. Sin `nice` pasa | No es un fallo |

**Mojo.** Un PowerPC de 32 bits no tiene atómicos de 64, y el cerrojo que los imita no vale entre dos procesos. Solo dos datos de ipcz en memoria compartida los usaban
(los generadores de identificadores y el nombre del nodo): ahora van con atómicos de 32 bits, que también valen en un G4. Pasa en el G5. **En los bloques 4 y 5 hay que buscar
otros en la memoria que comparte la GPU.**

Fallos que se quedan, por no tener 10.5 el dato o ser de la compilación: `UnixDomainSocket.RecvPid*` (no da el proceso del otro extremo),
`GetSystemMemoryInfo` (no cuenta la memoria respaldada por fichero), `StackContainer.CustomAllocator` (libstdc++ sin excepciones no encoge vectores),
`MacTerminateOnHeapCorruption` (Chromium no la admite en 32 bits; ver «Protecciones que faltan»).
`ImmediateCrash.ExpectedOpcodeSequence` fallaba porque el compilador fundía las paradas en una, y el informe de un fallo señalaba otra línea: ahora `immediate_crash.h` usa `trap` en
ensamblador. Pasa en el G5. Para `shrink_to_fit` se ha pedido el arreglo a la cadena.

**Tercera vuelta (cadena sin `cr2`–`cr4`): pasan las 17 de hilos UI**, y también Base64, `ImmediateCrash`, `StackContainer` y `BackupUtil`. Cinco fallos son los que se quedan. Nuevos:
- `BuildTime.DateLooksValid`: pide las 5:00 UTC y la fecha nueva ponía las 0:00. Corregido en `fecha.py`, y pasa.
- `All/MessagePumpTest.TimerSlackWithLongDelays/1`: se quedó parada 180 s. Suelta pasa 20 de 20, y las tres juntas 5 de 5. En la pasada iba con `nice 19` y detrás de otras pruebas. **Era el reloj**, abajo.
- `TaskEnvironmentTest.AdvanceClockSchedulesRipeDelayedTasks`: carrera de la propia prueba, que mira el resultado mientras otro hilo ya puede haberlo cambiado. Suelta pasa 20 de 20.

Las 8 que no corrieron pasan sueltas. Las dos de ventanas (`g5b3j-6`) pasan: el evento vacío tras `stopModalWithCode:` funciona.

**Mojo, segunda vuelta** (en la tercera, `g5b3k-4`, pasa entero):
- **`SendWithMultiplePipes`, fallo real:** una invitación numera sus canales con 64 bits y Mojo leía los 4 primeros bytes, que en big-endian son siempre 0. Todos los canales acababan en el
  mismo, y `content` usa tres por cada proceso hijo: sin esto, el navegador no arranca. Corregido en `ipcz_driver/invitation.cc`.
- `OptionsValidationTest.InvalidDeath`: la prueba escribe por un puntero mal alineado y clang 23 deduce de ahí que está bien alineado, así que quita la comprobación. Es de la prueba, no del código.
- `ValidationTest.InputParser`: la prueba exigía little-endian sin necesitarlo.

**El reloj (lo encontró codeG5).** `base::TimeTicks` retrocedía 553 s una vez cada 1.000 s de equipo encendido, y un temporizador puesto justo antes podía esperar hasta 447 s.
El reloj de Mach del G5 se convierte con 1.000.000.000 / 33.330.748, y `MachTimeToMicroseconds` multiplicaba el resto antes de dividir: pasa de 64 bits. Explica la parada de
`TimerSlackWithLongDelays` y cuatro de los cinco plazos agotados de red. La fórmula nueva divide antes; con 300.000 valores al azar por cada base (G5, M1 e Intel) da el resultado exacto.
Lleva prueba (`TimeMacTest.MachTimeToMicrosecondsG5Timebase`). El mismo cálculo estaba en PartitionAlloc, WebRTC, Crashpad y `power_metrics`, y Perfetto redondeaba 30,0024 a 30: corregidos.
**Probado en el G5 (`g5b3k-3`): pasa la prueba nueva y pasan las tres de `TimerSlackWithLongDelays`.**

**Red.** En la primera vuelta hubo 382 fallos, 40 caídas y 5 plazos agotados. Estos eran errores del código en big-endian:

| Fallo | Causa | Arreglo | En el G5 |
|---|---|---|---|
| Nombres de servidor con `%XX` | El carácter se escribía en el byte alto de un entero, y el nombre se daba por malo. **Afectaba a cualquier dirección así** | `url_canon_host.cc` | Pasa |
| Caché de disco (`Failing CreateMapBlock`) | El mapa de bloques se marca por palabras de 32 bits y se borraba por bytes | `block_files.cc` | Pasa |
| Nombres de fichero de la caché simple | La clave salía con los bytes al revés. Funcionaba, pero con otros nombres | `simple_util.cc` | Pasa |
| QUIC: etiquetas de cuatro letras, también en los parámetros de la versión 1 | Se escribían y leían al revés | `quiche_data_writer.cc`, `quiche_data_reader.cc`, `quic_tag.cc` | Pasa |
| QUIC Q046 y Q050: acuses con huecos | Se escribía el primer byte de un `size_t`, que aquí es 0 | `quic_framer.cc` | Pasa |
| QUIC: saludo recibido fuera de su canal (8 pruebas; lo encontró codeG5) | Al arreglar las etiquetas quedó atrás una comparación. Solo cambiaba el código de error al cerrar | `quic_connection.cc` | Pasa |

`URLConversionTest` fallaba por el enlazador de la cadena, que fundía las cadenas `@"…"` no ASCII de un mismo fichero. Lo arregló G5-CADENA (PR 1457), y pasa.

**Cómo se separa lo del G5 de lo demás.** Las mismas pruebas, con los mismos parches, se pasaron en Intel una a una. Después se repitieron en los dos equipos con la fecha del 20-9-2023
(`herramientas/fecha-falsa.c` y `net-fecha.sh`) y sin la partición de red de Brave. No queda ningún fallo del G5 que no esté en una de estas dos tablas.

**1. Fallan igual en Intel: 227.** No son del PowerPC.

| Cuántos | Causa | Cómo se sabe |
|---|---|---|
| 87 | Certificados de prueba caducados el 2-10-2024 | Con la fecha de 2023 pasan |
| 41 | Brave trae activada la partición de red por sitio y conserva los espacios en las URL `data:` | Sin esas opciones pasan |
| 46 | **Claves fijadas y HSTS.** Brave cambia la lista de claves de Google por la suya, solo con sus dominios, y guarda HSTS por sitio. Las pruebas esperan lo de Chromium | Leído en `brave/chromium_src/net`. No es la antigüedad: fallan también con la fecha de 2023 |
| 24 | HTTP/2: FlyWeb no envía el ajuste 3 (`MAX_CONCURRENT_STREAMS`), como el Chrome que declara. En la salida faltan justo esos 6 bytes | Parche `net-http-http_network_session.cc` |
| 14 | Cookies: Brave las limita a 6 meses y no admite las particionadas | `brave/chromium_src/net/cookies` y `features.cc` |
| 12 | `WebSocketEndToEndTest`: no hay `vpython3` | Salida de la prueba |
| 2 | `ProxyServerTest`: cambio de Brave | Parche de `proxy_server` |
| 1 | `EnableKyber`: FlyWeb usa MLKEM, como Chrome 131 | `features.cc` |

**2. Propios del G5: 45.** Estos mismos pasan en Intel.

| Cuántos | Causa | Estado |
|---|---|---|
| 42 | `DiskCacheBackendTest`: abren una caché guardada en little-endian (`Invalid file magic`). FlyWeb crea las suyas | Se quedan. Una caché copiada de un Intel no se abre: se descarta |
| 3 | `SSLPlatformKeyMacTest` con ECDSA: la Security de 10.5 no importa esas claves (la de RSA pasa) | Se quedan. Un certificado de cliente con curva elíptica guardado en el llavero no servirá |

Otras 29 de QUIC ya pasan (`g5b3l-11`, 5.314 de 5.314): 8 por la comparación de la tabla de arriba y 21 porque la prueba (`CryptoServerTest` y `RoundTripUFloat16`) escribía números en el
orden de la máquina. Las 180 que no corrieron en `g5b3k-5`, por ir en el mismo proceso que otra que se cayó, están contadas aquí (`g5b3l-12`, cada una en su proceso).

Aparte, `PythonUtils.Python3RunTime` agota el plazo porque pide `vpython3`; en Intel no se ha contado.

## `content_shell` en el G5

Nueve lotes el 1-1-2027 (los de pruebas de unidades van aparte, en `PANTALLA.md`), pasados por codeG5 con `pruebas-shell/todo.sh`. Dos páginas locales: `basica.html` (21 comprobaciones) y `extensa.html` (40, y 42 desde el lote 11). Siempre con `--no-sandbox --disable-gpu`
y sin resolver nombres.

| Lote | `basica` | `extensa` | Qué falló | Causa | Arreglo | Cómo quedó |
|---|---|---|---|---|---|---|
| `g5b5-1` | No abre | Aún no existía | Se cierra al arrancar | En 10.5, `redComponent` lanza una excepción si el color no es RGB calibrado o de dispositivo | `getComponents:`, en `appkit.m` | Abre desde el lote 2 |
| `g5b5-2` | 20 de 21 | Aún no existía | IndexedDB | `crc32c` creía estar en little-endian y LevelDB daba por dañado lo que acababa de escribir | El orden de bytes, en la compilación; también en `snappy`, `flac` y `libsrtp` | Pasa desde el lote 3 |
| `g5b5-3` | 21 de 21 | Se cae; antes, 10 bien y 6 mal | La caída | Nueve clases de Cocoa escribían encima de las variables de su madre, y Skia leía un puntero sin iniciar al cargar una letra web | Las variables, en la cabecera; el puntero, iniciado | Sin caídas desde el lote 4 |
| | | | Cuatro de sonido: tonos falsos y `NaN` | Blink leía los `Float32Array` como números del procesador | `typed_array_byte_order.h` | Pasan desde el lote 4 |
| | | | Vídeo VP9 y AV1 | No es un fallo: FlyWeb los esconde a las webs | La prueba los enciende | Pasan desde el lote 4 |
| `g5b5-4` | 21 de 21 | 37 de 40 | El análisis de sonido | Nuestro clang pasa los números complejos en otros registros que el sistema | `leopard/complejos.c`; desde el 1-1-2027, corregido en clang | Pasa en el lote 5 |
| | | | La letra web | CoreText de 10.5 da rota una letra que solo está en memoria | Cargarla por ATS, en `coretext.c`. Desde el lote 20, por FreeType | Pasa en el lote 5 |
| | | | El paso `clases`: dos marcos de ventana | `NSThemeFrame` y `NSNextStepFrame` miden más de lo que declara Chromium | Relleno | 95 clases bien en el lote 5 |
| | | | «Página: tamaños, avisos y eventos» | La prueba miraba un elemento antes de ponerlo en la página | Corregida la prueba; en Chrome, 0 mal | Pasa en el lote 7 |
| `g5b5-5` | 21 de 21 | 39 de 40 | Solo la anterior: llevaba la prueba vieja | | | Pasa en el lote 7 |
| `g5b5-7` | **21 de 21** | **40 de 40** | Nada | | Una sola copia de ARC, abajo | Sin caídas ni avisos de clase repetida |
| `g5b5-11` | 20 de 21 | 42 de 42 | Un WebP con calidad 1 volvía con otro color | Skia escribía mal la curva del perfil ICC | `SkICC.cpp` | Pasa desde el lote 14 |
| `g5b5-14` | 21 de 21 | 42 de 42 | Nada | | | |
| `g5b5-16` | **21 de 21** | **42 de 42** | Nada | | Perfiles ICC con curva en tabla e imágenes para AppKit | Sin caídas |
| `g5b5-20` | **21 de 21** | **42 de 42** | Nada | | Letras web por FreeType y vídeo VP9. `letras.html`: 17 de 17 | Sin caídas |

**Lo que pasa en el lote 7:**
- `basica`: JavaScript, números, *typed arrays*, canvas, PNG, JPEG, GIF, BMP, SVG y WebP, texto, *workers*, WebAssembly, SHA-256, IndexedDB y animación (37,3 por segundo).
- `extensa`: guardar y volver a leer tras recargar; PNG de 16 bits, WebP y AVIF; vídeo VP8, VP9, AV1 y H.264 de 64×64; sonido WAV, FLAC, Opus y AAC; audio web; letra web; filtros y transformaciones de CSS;
  canvas en un *worker*; compresión, idiomas, criptografía, XML y XSLT.

**Lo que no dicen estas pruebas:** nada sobre webs de fuera, red, zona protegida ni aceleración. Tampoco sobre la velocidad con vídeo de tamaño normal: los de prueba son diminutos.

`crc32c_tests` pasa (16) y `leveldb_unittests` también (221 de 221). En el lote 7, `basica` pasa entera en un solo proceso (21 de 21) y, sin JIT, 20 de 21:
falla WebAssembly, que no existe en ese modo.

## Una sola copia de ARC por proceso

La capa (`leopard-objc.o` y `libarc.a`) se enlazaba en todas las imágenes, así que un mismo proceso llevaba varias copias de sus clases (`FlyWebBloque`, `FlyWebAvisado` y `NSUUID`) **y de las tablas de referencias débiles**.

- **Qué hace 10.5:** con dos clases del mismo nombre se queda con la última que carga (`really_connect_class`, en objc4-371), y lo avisa por consola. En los lotes 4 y 5 el aviso sale en todos los procesos: estaban en el marco
  y en `libtest_trace_processor.dylib`, y ganaba la del marco. Es la que toca, pero **solo por el orden de carga**.
- **No es inofensivo** (leído en el código, no visto fallar). `FlyWebBloque` compara con las tablas de su propia imagen: si gana la de otra, los bloques del marco no se sueltan nunca. Además, cada copia cambia
  `-[NSObject release]` por la suya: si una biblioteca se carga después, las débiles del marco pierden la protección entre hilos. Con aceleración pasaría, porque ANGLE se carga más tarde.
- **Cómo queda:** la llevan solo el marco y los programas de pruebas. El envoltorio (`herramientas/clang`) no la mete en el lanzador, los auxiliares ni las bibliotecas, y les quita `-ObjC`, que la traía igualmente.
  `lote.sh` no empaqueta si hay más de una, y `todo.sh` da por malo cualquier aviso de clase repetida. **Probado en el G5 (`g5b5-7`):** ningún aviso, en ninguna de las cuatro variantes.
- **Excepción:** los dos complementos de prueba de PPAPI, que llevan `base` dentro. Nadie los carga y FlyWeb no los lleva.
- **En el bloque 6**, mirar lo mismo en FlyWeb entera: cualquier biblioteca nueva que use ARC de verdad no puede traer su copia.

## Pruebas que se saltan a propósito

No cuentan como aprobadas ni como fallos. La lista es la de nuestros cambios; las que Chromium ya quita en procesadores que no conoce no están contadas.

| Prueba | Por qué |
|---|---|
| `mojo_unittests`: `pickle_unittest.cc` y `struct_traits_unittest.cc`, variante de Blink | Arrastran Skia, WebRTC y `media/`. Vuelven con el bloque 5 |
| `crypto`: las 36 de ensamblador de Intel (`ABI` en el nombre) | Comparadas por nombre con Intel; ese ensamblador no existe aquí |
| `base`: `ThermalStateObserverMac`, las 2 | Leopard no avisa del calor |
| `base`: `AllocatorInterceptionTest.ShimNewMallocZones` | Aquí no se interviene `malloc` |
| `base`: `FlatMap.IncompleteType` | El `vector` de libstdc++ pide ahí el tipo completo |
| `net`: `WebSocketEndToEndTest` (12) y `PythonUtils.Python3RunTime` | Piden `vpython3`, que no va al G5. Salen como fallos |
| `net`: 42 de `DiskCacheBackendTest` | Abren una caché guardada en little-endian. Salen como fallos |
| `base`: dos de `MessagePumpMacTest`, con ventana | No se saltan: van aparte, en el lote 6 |

## Intel con los parches

Compilado el 31-12-2026 en una salida aparte del árbol con los parches (`out/Intel`, 3.680 pasos, sin errores). El árbol de Intel no se ha tocado.

- **BoringSSL pasa entera en Intel:** 1.352 pruebas de `crypto` (y 4 que vienen desactivadas de origen) y todas las de `ssl`.
- **Orden de bytes, leído cambio por cambio:** en little-endian cada uno es lo mismo que había, un `memcpy` o una función que devuelve su argumento. En QUIC, `ByteSwap`
  da la vuelta siempre, pero sustituye a `HostToNet32`, que en Intel hace justo eso. Perfetto y QUIC están leídos, no probados con sus propias pruebas.
- **Sin condición, también llegan a Intel:** `expected.h` (comparaciones ambiguas), `id_map.h` y `quic_interval_deque.h` (nombres mal escritos en código que no se usaba),
  el contador de `trust_store_mac.cc` (ahora `std::atomic`), `task_power_info` puesto a cero, el valor `kPowerPC` y cabeceras que faltaban. Ninguno busca cambiar lo que hace.
- **Mojo, red, `url/`, QUIC, WebRTC, Crashpad, `power_metrics` y el reloj (1-1-2027, `out/IntelRed`, 20.697 pasos, sin errores).** Mojo pasa entero (1.342). De `base`, las 572 de tiempo, Pickle, Base64 y texto.
  De las 11.920 de QUIC, caché y nombres, solo fallan las de la tabla 1. De `chrome/` solo está sin compilar `version_ui.cc`.

## Orden de los bytes

- **BoringSSL** solo admite oficialmente little-endian. Doce ficheros de código y dos de pruebas cambiados: **`boringssl_crypto_tests` tiene que pasar entero en el G5 antes de abrir una página segura.**
- **Perfetto** trae una guarda contra big-endian que no salta: le faltan unos paréntesis y la condición sale siempre falsa. Compilaba en silencio y escribía mal los números.
- **QUIC** llama «orden del equipo» a little-endian. Ahora la conversión es explícita.
- **Lista de certificados revocados:** leía dos longitudes tal cual.

## Comprobado

- **Intel no cambia:** los 7.656 ficheros `.ninja` salen iguales con y sin `aplicar.py`. No cubre los cambios de V8 de la unión, solo los de aquí.
- **`ninja -n`** (no ejecuta nada) resuelve `content_shell`, con 44.304 pasos, `base_unittests` (4.157), `boringssl_crypto_tests` (3.724), `boringssl_ssl_tests` (3.658),
  `net_unittests` (7.607) y `mojo_unittests` (19.415, antes de quitar la variante de Blink).
- **Con las órdenes reales y un fichero de juguete:** `base` y V8 dan `ppc_7400`; los generadores, `x86_64`. Un programa con un objeto de clang y otro de GCC enlaza y solo
  depende de `libSystem`. No se ha ejecutado.
- **`v8.h` y `cppgc/member.h`** se compilan con GCC y con clang.
- **`icudtb.dat`** es `icudtl.dat` convertido con `icupkg`, byte a byte.
- **V8 frente al `d8` que corrió en el G5:** las mismas fuentes, salvo `d8` y los generadores. `mksnapshot` recibe los mismos argumentos, más algunos que son el valor de serie.
  Las diferencias que quedan son las de Chromium: ICU en fichero y sin los ganchos de promesas de Node.

**Un solo programa de PowerPC se ejecuta a mitad de la compilación: `mksnapshot`.** Va por `run_ppc.py`, que llama al programa de `CORRER_PPC` (`PowerPC/v8/guiones/correr-ppc.py`).
`content_shell` se para ahí hasta que codeG5 lo ejecute. Antes de compilar: `G5V8=<carpeta que contiene lotes/>`, `G5=<cadena>` y `CORRER_PPC=<ruta de correr-ppc.py>`. El lote queda en
`lotes/mksnapshot-…`, con `icudtb.dat`; con su `salida/` devuelta a esa carpeta, se repite la misma orden. `base_unittests` no lo necesita.

## Application Enhancer: FlyWeb tiene que aguantarlo

Application Enhancer (APE, de Unsanity) es una utilidad de Leopard que mete módulos en los programas con ventanas. Quien use Sorbet puede llevarla puesta, y el G5 de las pruebas lleva la 2.6.1.

- **Qué pasa:** cuando el programa se registra en el sistema de ventanas (`+[NSApplication sharedApplication]`), se ejecuta código inyectado que hace `cmpwi cr2,r12,0` sin guardar `cr`.
  Las funciones tienen que conservar `cr2`–`cr4`, y los compiladores guardan ahí condiciones mientras llaman a otras. Al volver, un `if` toma la rama equivocada, sin aviso y en cualquier sitio.
- **Cómo se vio** (codeG5, con gdb, en un PowerMac11,2 con 10.5 y Darwin 9.8.0; `base_unittests` de `g5b3g-3-base`, SHA-1 `efb0aee2df9246abc140228177f4e7799136a524`):
  - En `message_pump_mac::Create`, la llamada a `+[NSApplication sharedApplication]` (0x127c738) cambia `cr` de `0x24044224` a `0x24844224`: solo `cr2`, de 0 a 8. Igual en las tres pruebas.
  - Después, en 0x1472848, `TaskEnvironment` hace `blt- cr2`, salta y se deja fuera `SetDefaultTaskRunner` y `CompleteInitialization`. De ahí las 17 caídas de hilos UI.
  - Lo cambia un código sin símbolos, que corre dentro de `mach_msg` desde `_CGSCheckInApplication` y carga `ApplicationEnhancer.framework`.
- **Contraprueba:** devolviendo `cr2`–`cr4` a su valor tras esa llamada, pasan `TimerTestWithThreadType.OneShotTimers/2`, `WaitableEventWatcherTest.BasicCancel/2` y
  `MemoryPressureListenerTest.NotifyMemoryPressure`. Sin devolverlos caen las tres, en dos vueltas y con APE cargado en las seis ejecuciones.
- **Cerrado el 1-1-2027:** con la compilación que no usa `cr2`–`cr4` y APE cargado (visto con `DYLD_PRINT_LIBRARIES` en esas tres), pasan las 17 de hilos UI, sin gdb. No hay prueba sin APE, porque
  obligaba a tocar su configuración general: que el código inyectado sea suyo se deduce de que carga su framework.
- **Qué se hace:** nada de lo compilado usa `cr2`, `cr3` ni `cr4`; así da igual cuándo los pise. En GCC, `-ffixed-cr2 -ffixed-cr3 -ffixed-cr4` en `herramientas/clang`; en clang, `libstdc++` y `libarc`,
  lo hace la cadena desde el 1-1-2027. En los binarios enlazados, las funciones de `base_unittests` que los escriben bajan de 2.603 a 3, todas de `libgcc_eh`, que los guarda.
  El código que genera V8 no los usa. Queda el de Rust, que trae su propio LLVM: no hace falta en el bloque 3, sí en la FlyWeb completa.
- **Lo que no se hace:** quitar, parar o configurar APE. El arreglo es de FlyWeb.

## Trampas ya evitadas

- **Ninguna imagen puede exportar C++.** Los marcos de 10.5 traen su propio `libstdc++`, y dyld une por nombre los símbolos débiles de todo el proceso: el viejo acabó usando el
  nuestro y todo se caía al arrancar (visto en el G5 por codeG5). El envoltorio enlaza con una lista de lo que se exporta (`herramientas/exporta/`): los ejecutables, seis símbolos;
  cada biblioteca, su API. Sin lista, una biblioteca no enlaza. **El marco de `content_shell` necesitará la suya.** `lote.sh` avisa si queda alguno, y `prueba-cxx` lo comprueba en el G5.
- **`build_config.h` tomaba el G5 por PowerPC de 64 bits**, porque su rama de ppc64 acepta también `__PPC__`. Habría compilado con tamaños equivocados. Ahora la de 32 va delante.
- **clang 23 se cae con `-O2`** en `str_format/float_conversion.cc` y `quic_framer.cc` («Invalid global physical register»). Es un fallo de la pasada
  `PPCReduceCRLogicals`, localizado por G5-CADENA y arreglado en su clang el 1-1-2027; ya no hay rodeo en el envoltorio. G5-CADENA no descarta
  que alguna vez dé código malo sin avisar: lo compilado antes no sirve para dar nada por bueno. Lo bueno es `out/G5d`, compilada entera el 2-1-2027 con la cadena corregida; `out/G5c` es la de antes.
- **`torque` corre en la 7,1 en 64 bits.** Sin `-m32` escribe la disposición de memoria de una V8 de 64 bits, sin avisar. GN solo lo ponía para la prueba propia de V8.
- **`/usr/bin/python3` mete el SDK de Xcode en el entorno**, y GCC lo usa. El envoltorio limpia esas variables.
- **Cambiar una cabecera de la capa no recompilaba nada.** Chromium pide las dependencias sin las de sistema (`-MMD`), y la capa entra como tal. El envoltorio lo cambia por `-MD`;
  lo compilado antes del 1-1-2027 sigue sin saberlo hasta la próxima compilación completa.
- **Una función de la capa que sustituye a otra de C va con macro, no sobrecargada:** si quien llama pasa un `char*`, C++ elige la original.
- **La fecha de compilación era de septiembre de 2023**, la del último commit de Chromium en el árbol. `net_unittests` no arranca con más de 70 días, y el navegador sería peor: pasado ese plazo
  deja de aplicar sin aviso las listas de HSTS y de claves fijadas que lleva dentro (`TransportSecurityState::IsBuildTimely`). `gn.sh` pone ahora la de hoy con `herramientas/fecha.py`.
  Como caduca a las diez semanas, hay que volver a pasar `gn.sh` antes de cada versión.
- **Un diálogo modal parado desde un temporizador o una tarea no se cerraba** hasta que llegaba otro evento (codeG5, con gdb en `ScopedPumpMessagesAttemptWithModalDialog`, también sin el efecto de APE).
  La capa manda un evento vacío después de `stopModalWithCode:`, para las pruebas y para FlyWeb. Pasa en el G5 (`g5b3j-6`).
- **Un arreglo puede quedarse fuera de los parches.** Pasó con `third_party/modp_b64` (Base64 en big-endian): estaba en el árbol compilado y probado, pero no en el repositorio. Lo vio
  COORDINACIÓN. Desde entonces `saca` recorre el árbol entero. Comprobado el 1-1-2027: `aplicar.py` y `pon` sobre ficheros limpios dejan los 150 iguales a los compilados.
- **`SecPolicyCreateSSL` con un nombre de servidor devuelve NULL.** Guardaba un puntero a un nombre de la pila, y no consta que 10.5 lo copie. Chromium llama siempre sin nombre.
- **`FILTRO` y `OPCIONES` de `lote.sh` van sin comillas dentro:** `todo.sh` las tomaría tal cual y no correría ninguna prueba.

## Ganchos de Brave y arreglos por procesador

- **`brave/chromium_src/v8`** (`builtins*`, `compiler.cc`, `isolate`, `api.cc`): leídos; nada propio de un procesador. Sin compilar para PowerPC.
- **Parches de FlyWeb en V8 solo para un procesador:** los de arm64 (ensamblador y `ZeroExtendsWord32ToWord64`) y el de x64 (`VisitInt32Sub`) no tienen equivalente en 32 bits.
  `kCallingPCOffset` lo cubre `ppc-0001`.
- **Fuera de V8:** ningún parche de FlyWeb ni de Brave es solo para Intel o ARM. De los 145 ficheros con variantes por procesador, solo está parcheado
  `css_parser_fast_paths.cc`, en una función común a todos.
- **Pendiente de SEGURIDAD-PORTES:** el grupo «ARM/32-bit only» del FS.36. No bloquea compilar; sí abrir webs de fuera.

## Protecciones que faltan frente a Intel

Valen para las pruebas del bloque 3. **Hay que decidirlas antes de abrir webs de fuera.**

| Falta en PowerPC | Qué hace en Intel | Qué se puede hacer |
|---|---|---|
| PartitionAlloc como `malloc` (`use_partition_alloc_as_malloc`, `use_allocator_shim`) | Separa la memoria y dificulta aprovechar un fallo | Sin estudiar para 32 bits y Leopard |
| BackupRefPtr (`enable_backup_ref_ptr_support`) | Protege los punteros `raw_ptr` a memoria ya liberada | Depende de lo anterior |
| Parar cuando `malloc` detecta el montón dañado | macOS termina el proceso solo si es de 64 bits | En 10.5 `malloc` avisa y sigue. Tiene la variable `MallocErrorAbort`; sin probar |
| **La zona protegida de los procesos hijos** (`sandbox`) | Un proceso comprometido no puede tocar ficheros ni abrir programas | Escribir los perfiles en el lenguaje de 10.5. Hoy falla cerrado: con ella puesta, el hijo no arranca |
| `_FORTIFY_SOURCE=2` | Comprueba tamaños en `memcpy`, `strcpy`… | GN la quita en `ppc`. Falta ver si las cabeceras de 10.5 la admiten |
| Arreglos de FreeType, OTS y HarfBuzz | Los lleva la versión que se publica | Aquí son de 2023: FreeType 2.13.1, OTS `46bea987` y HarfBuzz 7.3.0-419. **SEGURIDAD-PORTES tiene que repasar cuáles faltan**: leen las letras de cualquier web |
| Datos de la web en código de Apple | macOS se actualiza; 10.5 no recibe parches desde 2011 | Las letras ya no llegan (`PANTALLA.md`). Por repasar: el PDF al imprimir (`printing/pdf_metafile_cg_mac.cc`, con CGPDFDocument), las imágenes PNG que se dan a AppKit (`ui/gfx/image/image_mac.mm`) y el sonido por AudioToolbox (`gpu_mojo_media_client_mac.cc`, sin confirmar que se use) |

**Límites de `vector` comprobados: sí los lleva lo que compila clang**, con `-D_GLIBCXX_ASSERTIONS` (en Intel, `_LIBCPP_ENABLE_ASSERTIONS`). V8 va con GCC y no los lleva:
falta decidirlo y medir lo que cuesta. Esas comprobaciones guardan la ruta de las cabeceras: el envoltorio la recorta desde el 31-12-2026 por la noche. `out/G5c` y `out/G5d` ya no llevan ninguna; `out/G5b` es anterior y
lleva la ruta de la 7,1 dentro: **no publicar esos binarios**.

**`-ftrivial-auto-var-init` en V8 no es una diferencia:** `v8/gni/v8.gni` la quita en toda compilación que no sea de depuración, también en Intel. `base` sí la lleva en los dos.
El envoltorio ya no la descarta: si algún día llega, GCC 15.3 la admite.

**Prueba corta de V8 con la cadena corregida (`v8-cadena-nueva`, 2-1-2027): los mismos aciertos.** El `d8` de `out/G5d` enlaza desde GN sin que falte nada. Frente al `d8` suelto de `PowerPC/v8`, ninguna de las 15.876 pruebas cambia
(WebAssembly, `mjsunit`, muestra de test262 y las nuevas), las 30 líneas de las propias son iguales y quince minutos de memoria con recolección forzada dan 0 mal.
De velocidad, dos medidas salen más lentas. Se midió un tercer `d8`, el control: las mismas opciones de GN y la V8 de `out/G5c`, hecha con la cadena de antes (12 pasadas, mediana en ms):

| Medida | `d8` suelto | Control | Nuevo | De dónde viene |
|---|---|---|---|---|
| Ordenar 200.000 | 442 | 482 | 485 | De las opciones o la configuración de GN, no de la cadena |
| Objetos y texto | 262 | 279 | 297 | La mitad, de ahí; la otra mitad, **sin explicar**: aparece al cambiar la cadena, pero también cambia la colocación del código |
| Regexp y texto | 79 | 74 | 74 | Mejora, y tampoco es de la cadena |

Una diferencia conocida: GN compila V8 con `-fstack-protector` y `-fno-omit-frame-pointer`, y el `d8` suelto no. No está medido cuánto pesa cada una. «Enteros» salta a veces de 307 a unos 1.300 ms, con los tres.

## Bloques 4 y 5: dibujo, sonido y ventanas

En [PANTALLA.md](PANTALLA.md): qué se ha decidido, qué queda fuera y qué hay que probar.

**Pendiente, para decidir antes de la primera versión que se publique: Crashpad.** Va fuera de `content_shell` por ahora (COORDINACIÓN, 1-1-2027): es lo más corto y evita un proceso más. Sin él no hay
informes de fallos. Tal como está no puede arrancar su proceso auxiliar: `util/mach/child_port_handshake.cc` espera un puerto con `kevent` y `EVFILT_MACHPORT`, que 10.5 rechaza siempre, y su `PCHECK`
aborta el programa. La alternativa es pasarlo a `kevent64` y llamar a `flyweb_kevent64_forget` antes de cerrar.

**`fileport` con procesos hijos, antes de abrir webs de fuera:**

- Quien envía manda el descriptor al socket cuya ruta elige quien recibe. Un proceso hijo comprometido podría hacer que el navegador escribiera en otro socket Unix.
- El hijo tiene que poder crear sockets en la carpeta temporal con la zona protegida puesta.

**Lo peligroso es lo que no para:** código que lee números tal cual de memoria. Lo encontrado está en PANTALLA.md. IndexedDB y la caché de red hablan solo con el mismo equipo.

**Memoria que se pierde en los hilos:** Leopard no crea un `NSAutoreleasePool` en los hilos que no lo tienen; los sistemas modernos, sí. En el G5 se ve un aviso o dos por
proceso («just leaking»). En las pruebas da igual; en `content_shell` hay que mirar cuánto crece.
