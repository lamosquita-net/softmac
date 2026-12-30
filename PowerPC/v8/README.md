# V8 13.6 para el Power Mac G5 (bloque 2 de FlyWeb para el G5, primera parte)

Compila en la MacPro7,1 el `d8` de V8 13.6.233.17 para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits), con los parches públicos de
[`powerpc-ports`](https://github.com/macos-powerpc/powerpc-ports) sin tocar, y lo prueba en el G5. Usa la cadena de [`../cadena/`](../cadena/).
Aquí solo hay guiones, cabeceras y parches propios, y resultados: ni binarios, ni SDK, ni fuentes ajenas.

**Estado (30-12-2026).** `d8` funciona en el G5 (970MP, Leopard 10.5.9) **con el JIT**: TurboFan compila y optimiza funciones de verdad.

La V8 pública tal cual ya arranca y pasa la prueba de humo del port (112 de 112 con JIT y sin optimizar; 93 de 93 con `--jitless`, sin WebAssembly).
Tiene un fallo que cambia el resultado de programas corrientes; lo arregla nuestro único parche (ver «Lo nuestro»).

## Pruebas en el G5

| Batería | V8 pública | Con nuestro parche |
|---|---|---|
| `mjsunit` (7.287) | 6.921 bien, 8 fallan como V8 espera | **6.939 bien**, 8 como V8 espera, 340 no. Ninguna rota por el parche |
| WebAssembly oficial (345) | 257 bien, 17 fallan como V8 espera, 71 no | No repetida |

Las 18 recuperadas son 8 del parche y 10 del corredor, que al principio no pasaba la zona horaria ni el idioma que piden las pruebas.
**No he visto ningún fallo en el que TurboFan calcule mal JavaScript.** No se ha pasado test262, ni una prueba larga de memoria.

| Causa de los 340 de `mjsunit` | N.º | ¿Importa para el navegador? |
|---|---|---|
| Piden opciones que esta compilación no tiene (Maglev, `verify-heap`, `debug-code`, Liftoff…) | 190 | No |
| SIMD de WebAssembly | 77 | Las webs que lo exigen no van |
| Typed arrays en big-endian: asm.js, y memoria compartida entre JavaScript y WebAssembly | 32 | **Sí, mucho.** Es lo siguiente |
| Atómicos de WebAssembly de 64 bits, sin hacer | 9 | **Sí:** cierran el proceso |
| Atómicos de WebAssembly de 8 y 16 bits: usan `lbarx`/`lharx`, de POWER7 | 6 | **Sí:** cierran el proceso |
| JSPI (cambio de pila), sin portar a 32 bits | 5 | Poco, pero cierra el proceso |
| Apagar los números desnormales | 4 | No |
| `stringref`, sin hacer en big-endian en la propia V8 | 3 | No; es experimental |
| La prueba exige Liftoff | 3 | No |
| Límite de memoria o de espacio para código en 32 bits | 2 | Solo con módulos enormes |
| Tiempo: `code-space-overflow` pasa en 140 s; `atomics-stress` no acaba en 900 s | 2 | Sin aclarar `atomics-stress` |
| Un NaN señalizador que no se silencia | 1 | No |
| Sueltas sin importancia: cambio de Node, inestable en V8, resumen de módulo, la que se cae a propósito | 4 | No |
| **Sin explicar:** `wasm-to-js-tierup` | 1 | Parece solo de velocidad; sin comprobar |
| `--prof` tira `d8` al arrancar, con cualquier programa | 1 | No; es el perfilador |

De las 71 de WebAssembly oficial, 65 son de SIMD, 3 del mismo NaN (V8 ya se las salta en `ppc64`), 2 un cambio de Node y 1 el espacio para código.
Listas completas y mensajes: [`resultados/con-parche/`](resultados/con-parche/) y [`resultados/publica/`](resultados/publica/). Reparte las causas `pruebas/causas.py`,
unas por el mensaje y otras por el nombre de la prueba, después de leerla.

## Rapidez en el G5

Tiempos en ms, menos es mejor. Mediana de tres pasadas: con JIT, la V8 con el parche; lo demás, la pública (`--jitless`, una pasada). Programa: [`pruebas/medir.js`](pruebas/medir.js).

| Prueba | Con JIT | Sin optimizar (`--no-opt`) | `--jitless` | Aurora | PowerFox |
|---|---|---|---|---|---|
| Enteros, 50 M de vueltas | 307 (a veces 2.650, ver abajo) | 9930 | 9925 | 1503 | 7894 |
| Coma flotante, 20 M | 129 | 3363 | 3276 | 127 | 1820 |
| `fib(30)` | 74 | 648 | 642 | 86 | 68 |
| Objetos y texto | 221 | 424 | 435 | 362 | 462 |
| WebAssembly, 20 M | 49 | 50 | no hay | 318 | — |

**Salvedad:** lo nuestro es `d8` suelto; las cifras de Aurora y PowerFox salieron del navegador entero. Sirven para el orden de magnitud, no para
decir quién gana por poco.

**El mismo bucle puede ir 9 veces más lento.** «Enteros» tarda a veces 2.650 ms: 5 de 50 pasadas con el G5 libre y 15 de 20 con el equipo cargado.
No es ruido. Si al compilar V8 ya ha visto un número que no cabe en 31 bits, hace la cuenta en coma flotante, y en este port pasar de `double` a
entero y al revés es caro. Con [`pruebas/conversion.js`](pruebas/conversion.js) sale siempre (2.650 contra 295 ms):

| Operación | Coste añadido por vuelta |
|---|---|
| `double` a entero, si cabe en 32 bits | 7 ns |
| `double` a entero, si no cabe | 30 ns (llama a una rutina aparte) |
| Entero a `double` (con una multiplicación incluida) | 16 ns |

El bucle lento gasta 53 ns por vuelta. Dos idas a `double` y una vuelta a entero suman entre 39 y 62, así que las conversiones bastan para
explicarlo; es una deducción, no he mirado el código generado. En esa prueba V8 descarta además el código una vez («not a Smi»), y no sé si
dentro de la llamada medida: una parte del tiempo podría ser de intérprete. `--no-concurrent-osr` evita la versión lenta en este bucle porque
compila antes de ver números grandes, pero no abarata las conversiones.

El port usa a propósito lo que tienen el G3 y el G4. El 970 tiene `fctidz` y `fcfid`, que evitarían la rutina y parte del rodeo: es la mejora de
velocidad que yo probaría primero, y tendría que ir detrás de un interruptor. No está hecha ni medida.

Con [`pruebas/motor-extra.js`](pruebas/motor-extra.js) el JIT gana en seis de siete: criba, matrices, ordenar, clases y `Map`, expresiones regulares y
texto, y `BigInt`. **En JSON pierde:** unos 235 ms con JIT y 197 sin optimizar. No sé por qué.

No hay compilador intermedio: el código que se ejecuta pocas veces va al ritmo del intérprete, que es el de `--no-opt`. En webs con mucho código
eso pesará más que en estas pruebas.

## Qué se compila

| Pieza | Origen | Licencia |
|---|---|---|
| V8 13.6.233.17 | `deps/v8` de Node 24.22.3 (sha256 en `guiones/preparar.sh`) | BSD de 3 cláusulas |
| 61 parches y el andamiaje CMake (0000) | `powerpc-ports`, `ff1d2c3b`, `lang/v8-13.6`. Se bajan; no se copian aquí | Los del port |
| ICU 78 | `deps/icu-small` de Node, con los datos pasados a big-endian | Unicode |
| simdutf y highway | Los que trae V8 | MIT / Apache 2.0 |
| Pruebas `mjsunit` | Etiqueta oficial 13.6.233.17 de `v8/v8` | BSD de 3 cláusulas |
| Pruebas oficiales de WebAssembly | Almacén de V8, por la suma que fija la propia etiqueta | W3C / Apache 2.0 |

Los 62 ficheros del port entran sin desplazamientos ni rechazos. Todo compila con GCC 15.3; clang no ha hecho falta. Quedan fuera por diseño del port
Liftoff, Maglev, Sparkplug y el SIMD de WebAssembly.

## Cómo se repite

Con la cadena montada, `G5V8` en una carpeta vacía y `$G5V8/guiones` como enlace a esta carpeta `guiones`:

1. `preparar.sh`: baja lo que falta, comprueba sumas, desempaqueta y aplica los parches.
2. `icu.sh`: ICU para ppc.
3. `gemelos.sh`: los tres generadores que no dependen de la máquina, compilados para la 7,1. Su salida es idéntica byte a byte a la de los de ppc ejecutados en el G5.
4. `v8.sh d8`: se para una vez, en `mksnapshot`, que tiene que ejecutarse en el G5. `correr-ppc.py` deja el lote preparado en `lotes/`.
5. `empaquetar.sh loteN lotes/mksnapshot-…`, `bash todo.sh` en el G5, `recoger.sh loteN` y otra vez `v8.sh d8`.

Unos 17 minutos en total, con `-j 24` y prioridad baja. **Repetido desde una carpeta vacía, el `d8` sale idéntico byte a byte**; esa vez se
aprovecharon las salidas que `torque` y `mksnapshot` ya habían dado en el G5. `PROPIOS=no preparar.sh` deja la V8 pública sin nuestro parche.

Para las pruebas: `d8-falso` se pone en el sitio de `d8`, con `v8_build_config.json` al lado, y `tools/run-tests.py --outdir` de V8 corre en la 7,1. `d8-falso` apunta en
`$FALSO_LOG` cada orden que recibe, `lista-pruebas.py` las junta y `correr-lista.py` las ejecuta en el G5 con Python 2.5. Las suites oficiales de
WebAssembly se bajan de `storage.googleapis.com/v8-wasm-spec-tests/` con el nombre que da cada `tests.tar.gz.sha1` y se abren en su carpeta.

## Lo nuestro

- `guiones/compat/`: lo que falta en **10.5** (`clock_gettime`, `posix_memalign`, `arc4random_buf`) y los retoques de `<math.h>` y `<cstdlib>`. ICU
  compila sin el `math.h`; con V8 no se ha probado a quitarlo.
- `parches/darwin-ppc32-0001-opciones-bool-de-4-bytes.patch`: lo de **Darwin en PowerPC de 32 bits**. Ahí `bool` ocupa 4 bytes y el código
  generado lee solo el primero, así que toda opción de V8 que consulta parece apagada. Efecto visible: `Array.from.call(MiClase, …)` y
  `Array.of` no llaman a `MiClase`. El parche 0037 del port arregla lo mismo en otras dos variables. Convendría mandárselo a su autor.
  Repasados los demás `bool` de C++ que lee el código generado: no queda ninguno más.
- `-fno-strict-aliasing` en `guiones/g5-gcc.cmake`: V8 lee el mismo dato con tipos distintos y necesita esta opción. Chromium y Node la ponen; el
  CMake del port, no. Sin ella GCC puede romper `String::SlowAsIntegerIndex`, que convierte texto en índice: `"4294967294"` salía 4. Se vio en el
  `d8` de comprobación (`i in a` daba `false` desde 2^31); el normal acertaba porque GCC expandía ahí la función. Conviene avisar al autor del port.
- `parches/comprobacion-0001-verificadores-en-cmake.patch`: opción `V8_COMPROBACION`, apagada, que compila V8 con todas sus comprobaciones internas.
- `pruebas/pruebas-32bits-ppc.patch`: lo de **32 bits**. Dice al corredor de V8 que `ppc` es de 32 bits, para que salte las pruebas que piden más de 2 GB.
- No se usa ninguna instrucción específica del 970.
- El clon de los gemelos pierde un `static_assert` sobre el tamaño del puntero, que no se cumple en una máquina de 64 bits.

## Siguiente

Estudio en papel, sin nada hecho: [`docs/estudio-little-endian-y-13.1.md`](docs/estudio-little-endian-y-13.1.md) (typed arrays en little-endian y paso a
nuestra V8 13.1). No se empieza hasta que lo revisen COORDINACIÓN y ARQUITECTURA.
