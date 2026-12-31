# FlyWeb 1.15.2 para PowerPC: árbol y `gn gen` (bloque 3)

**`gn gen` termina para PowerPC de 32 bits y Leopard. No hay nada compilado todavía (31-12-2026).** Que GN acabe no dice que el código compile.

## Qué hay

| Fichero | Para qué |
|---|---|
| `aplicar.py <src>` | Cambia 17 ficheros del árbol (16 de compilación y cabeceras, y `icu_util.cc`) y añade `v8/tools/run_ppc.py`. Se puede repetir |
| `args.gn` y `gn.sh <src> <out>` | Preparan la carpeta de salida. Solo `gn gen` |
| `herramientas/` | Lo que GN ve como `clang`, `strip`, `otool`…: V8 y los enlaces van a GCC; el resto, a `ppc-clang` |
| `comprobar-intel.sh` | Genera Intel con y sin estos cambios y compara |

El árbol es el de [`../README.md`](../README.md) con `v8/` y `third_party/abseil-cpp/` cambiados por los que saca [`../../v8/union-116/montar.sh`](../../v8/union-116/).
Las huellas de la unión coinciden con las de su README. La cadena es solo `temp/g5-cadena-definitiva`.

Los cambios van en un guion y no en parches por temas (§6.7 del plan) porque aún se moverán al compilar. Se separan cuando enlace `base_unittests`.

## Comprobado

- **Intel no cambia:** los 7.656 ficheros `.ninja` salen iguales con y sin `aplicar.py`. No cubre los cambios de V8 de la unión, solo los de aquí.
- **`ninja -n`** (no ejecuta nada) resuelve `content_shell`, con 44.304 pasos, `base_unittests` (4.157), `boringssl_crypto_tests` (3.724), `boringssl_ssl_tests` (3.658),
  `net_unittests` (7.607) y `mojo_unittests` (19.415).
- **Con las órdenes reales y un fichero de juguete:** `base` y V8 dan `ppc_7400`; los generadores, `x86_64`. Un programa con un objeto de clang y otro de GCC enlaza y solo
  depende de `libSystem`. No se ha ejecutado.
- **`v8.h` y `cppgc/member.h`** se compilan con GCC y con clang.
- **`icudtb.dat`** es `icudtl.dat` convertido con `icupkg`, byte a byte.
- **V8 frente al `d8` que corrió en el G5:** las mismas fuentes, salvo `d8` y los generadores. `mksnapshot` recibe los mismos argumentos, más algunos que son el valor de serie.
  Las diferencias que quedan son las de Chromium: ICU en fichero y sin los ganchos de promesas de Node.

**Un solo programa de PowerPC se ejecuta a mitad de la compilación: `mksnapshot`.** Va por `run_ppc.py`, que llama al programa de `CORRER_PPC` (`PowerPC/v8/guiones/correr-ppc.py`).
La primera pasada de `content_shell` se parará ahí hasta que codeG5 lo ejecute. `base_unittests` no lo necesita.

## Dos trampas ya evitadas

- **`torque` corre en la 7,1 en 64 bits.** Sin `-m32` escribe la disposición de memoria de una V8 de 64 bits, sin avisar. GN solo lo ponía para la prueba propia de V8.
- **`/usr/bin/python3` mete el SDK de Xcode en el entorno**, y GCC lo usa. El envoltorio limpia esas variables.

## Ganchos de Brave y arreglos por procesador

- **`brave/chromium_src/v8`** (`builtins*`, `compiler.cc`, `isolate`, `api.cc`): leídos; nada propio de un procesador. Sin compilar para PowerPC.
- **Parches de FlyWeb en V8 solo para un procesador:** los de arm64 (ensamblador y `ZeroExtendsWord32ToWord64`) y el de x64 (`VisitInt32Sub`) no tienen equivalente en 32 bits.
  `kCallingPCOffset` lo cubre `ppc-0001`.
- **Fuera de V8:** ningún parche de FlyWeb ni de Brave es solo para Intel o ARM. De los 145 ficheros con variantes por procesador, solo está parcheado
  `css_parser_fast_paths.cc`, en una función común a todos.
- **Pendiente de SEGURIDAD-PORTES:** el grupo «ARM/32-bit only» del FS.36. No bloquea compilar; sí abrir webs de fuera.

## Lo que va a parar al compilar

Paradas `#error` por procesador u orden de bytes, buscadas por texto. Algunas pueden quedar dentro de una condición que no se cumpla.

| Dónde | Bloque |
|---|---|
| `base/immediate_crash.h` y su copia en PartitionAlloc, `base/debug/debugger_posix.cc` (instrucción de parada) | 3 |
| `net/cert/crl_set.cc`, `boringssl/include/openssl/base.h`, `ui/base/resource/data_pack.cc`, `variations_murmur_hash.cc` | 3 |
| Perfetto: `field.cc`, `message.cc`, `proto_decoder.cc` | 3 |
| Crashpad: `simulate_crash_mac.cc` y las fotos de hilos y excepciones | 3 o quitarlo |
| Skia: `SkLoadUserConfig.h` | 4 |
| Blink: decodificadores de JPEG, WebP y AVIF | 5 |
| `media/`: `ffmpeg_common.cc`, `box_definitions.cc`, `webp_parser.cc`; WebRTC: `arch.h`, `wav_file.cc`, `wav_header.cc` | 5 |

**Lo peligroso es lo que no para:** código que lee números tal cual de memoria. Habrá que mirar Mojo e IPC, los `.pak`, la caché de red, IndexedDB, `serialized_script_value.cc`
y el C++ de Blink que lee *typed arrays* (WebGL, audio, canvas), que en el G5 van en little-endian.
