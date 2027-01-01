# V8 13.6 para el Power Mac G5 (bloque 2 de FlyWeb para el G5)

Compila en la MacPro7,1 el `d8` de V8 13.6.233.17 para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits), con los parches públicos de
[`powerpc-ports`](https://github.com/macos-powerpc/powerpc-ports) sin tocar, y lo prueba en el G5. Usa la cadena de [`../cadena/`](../cadena/).
Aquí solo hay guiones, cabeceras y parches propios, y resultados: ni binarios, ni SDK, ni fuentes ajenas.

**Estado (31-12-2026).** `d8` funciona en el G5 (970MP, Leopard 10.5.9) **con el JIT**: TurboFan compila y optimiza funciones de verdad.

La V8 pública tal cual ya arranca y pasa la prueba de humo del port (112 de 112). Le faltaban cuatro cosas, que ponemos nosotros (ver «Lo nuestro»):
un fallo con las opciones `bool`, una opción de compilación, los typed arrays en little-endian y los atómicos de WebAssembly de 8, 16 y 64 bits.

Pasadas también test262, una prueba larga de memoria y `mjsunit` entero con las comprobaciones internas de V8. **Toda diferencia con la V8 de Intel
tiene causa conocida**, en las tablas de abajo.

## Pruebas en el G5

| Batería | V8 pública | Con el parche de los `bool` | Con todo lo nuestro |
|---|---|---|---|
| `mjsunit` (7.287) | 6.921 bien | 6.939 bien | **6.987 bien**, 8 fallan como V8 espera, 292 no |
| WebAssembly oficial (345) | 257 bien | No repetida | 257 bien, 17 fallan como V8 espera, 71 no |

Del segundo al tercero, 49 pruebas pasan a ir bien y 1 deja de ir: `fast-api-sequences`, cuyo propio C++ lee la memoria de un typed array sin darle
la vuelta (ver «Lo que tiene que saber el navegador»). **No he visto ningún fallo en el que TurboFan calcule mal JavaScript.**

| Causa de los 292 de `mjsunit` | N.º | ¿Importa para el navegador? |
|---|---|---|
| Piden opciones que esta compilación no tiene (Maglev, `verify-heap`, `debug-code`, Liftoff…) | 190 | No. 88 de ellas se han pasado aparte, ver abajo |
| SIMD de WebAssembly | 77 | Las webs que lo exigen no van |
| JSPI (cambio de pila), sin portar a 32 bits | 5 | Poco, pero cierra el proceso: hay que dejarlo apagado |
| Apagar los números desnormales | 4 | No |
| `stringref`, sin hacer en big-endian en la propia V8 | 3 | No; es experimental |
| La prueba exige Liftoff. `serialization-with-compilation-hints` lo espera en un bucle sin fin | 3 | No |
| Límite de memoria o de espacio para código en 32 bits | 2 | Solo con módulos enormes |
| Lenta: `code-space-overflow` pasa en 140-170 s | 1 | No |
| Un NaN señalizador que no se silencia | 1 | No |
| `fast-api-sequences` | 1 | El fallo, no; lo que enseña, sí |
| Fallan igual en la V8 de Intel: `iterator-prototype` (cambio de Node) y `array-literal-feedback` (inestable según V8) | 2 | No |
| Sueltas sin importancia: resumen de módulo, la que se cae a propósito | 2 | No |
| `wasm-to-js-tierup`: cuenta los puentes genéricos de WebAssembly a JavaScript. V8 no los usa en `ppc` de 32 bits (`UseGenericWasmToJSWrapper`): compila siempre el bueno | 1 | No |

De las 71 de WebAssembly oficial, 65 son de SIMD, 3 del mismo NaN (V8 ya se las salta en `ppc64`), 2 un cambio de Node y 1 el espacio para código.
Listas y mensajes en [`resultados/`](resultados/). Reparte las causas `pruebas/causas.py`, unas por el mensaje y otras por el nombre de la prueba,
después de leerla.

**Pruebas propias** (sin optimizar, normal y TurboFan forzado; las que no usan WebAssembly, también sin JIT):

| Prueba | Resultado |
|---|---|
| `typed-arrays-le.js`: todos los tipos, `DataView`, `Atomics`, copias entre tipos | 22.203 de 22.223 |
| `atomicos-wasm.js`: atómicos de WebAssembly | 336.704 de 336.704 |
| `asmjs-memoria.js`: memoria compartida entre asm.js y JavaScript | 54.732 de 54.732 |
| `indices-altos.js`: índices desde 2^31 | 409 de 409 |

Los 20 que faltan son **un fallo de V8 en cualquier máquina**: `new Float16Array([1, -1]).includes(-1)` da `false` también en Intel, porque
`ToTypedSearchValue` comprueba el rango como si fuera un entero sin signo. No está corregido aquí.

**test262** (la batería oficial de JavaScript, 94.913 pruebas, 66 minutos con dos procesos): 92.221 bien, 2.389 fallan como V8 espera, 174 van bien sin
que V8 lo espere y 129 no van. **Prueba a prueba, el resultado es el mismo que el de esta V8 en Intel**, mensaje incluido. Repetida con la V8 definitiva
(con `V8_PPC_970`): las 94.913 dan lo mismo. Lista en [`resultados/test262/`](resultados/test262/).

**Memoria** ([`pruebas/memoria-larga.js`](pruebas/memoria-larga.js), 81 minutos): 153 millones de objetos, ninguno estropeado y sin crecer. El montón se
queda en 3,5-3,8 MB y el proceso en 127-130 MB; con recolecciones forzadas, en 25 MB. Hecha con la V8 anterior al parche de velocidad.

**V8 con sus comprobaciones internas** (`V8_COMPROBACION`, con `V8_PPC_970`): `mjsunit` entero salvo las que V8 excluye de una compilación así y
`serialization-with-compilation-hints`. **Solo salta una comprobación, en `verify-assert-false`, que la provoca a propósito.** Pasan las 88 pruebas que piden
`verify-heap`, `slow-asserts` o `debug-code`; de las otras 7.173 van bien 6.978 y 8 fallan como V8 espera. Las 187 restantes son esa y 186 que tampoco van
en la V8 normal. Listas en [`resultados/final/`](resultados/final/).

## Rapidez en el G5

Tiempos en ms, menos es mejor. Mediana de tres pasadas: con JIT, la V8 con el parche; lo demás, la pública (`--jitless`, una pasada). Programa: [`pruebas/medir.js`](pruebas/medir.js).

| Prueba | Con JIT | Sin optimizar (`--no-opt`) | `--jitless` | Aurora | PowerFox |
|---|---|---|---|---|---|
| Enteros, 50 M de vueltas | 307 (a veces 1.300, ver abajo) | 9930 | 9925 | 1503 | 7894 |
| Coma flotante, 20 M | 129 | 3363 | 3276 | 127 | 1820 |
| `fib(30)` | 74 | 648 | 642 | 86 | 68 |
| Objetos y texto | 221 | 424 | 435 | 362 | 462 |
| WebAssembly, 20 M | 49 | 50 | no hay | 318 | — |

**Salvedad:** lo nuestro es `d8` suelto; las cifras de Aurora y PowerFox salieron del navegador entero. Sirven para el orden de magnitud, no para
decir quién gana por poco.

**El mismo bucle puede ir 4 veces más lento.** «Enteros» tarda a veces 1.300 ms en vez de 307. No es ruido: si al compilar V8 ya ha visto un número
que no cabe en 31 bits, hace la cuenta en coma flotante, y pasar de `double` a entero y al revés cuesta. Antes de abaratarlo eran 2.650 ms.

### Conversiones y typed arrays más rápidos

`parches/z-velocidad-0001-conversiones.patch` hace dos cosas:

- **Siempre: separar bien un guardado y su lectura.** El 970 pierde unos 9 ns cuando lee lo que acaba de guardar en el mismo grupo de instrucciones. El
  port pone `ori r2,r2,0` para evitarlo, pero eso solo cierra grupo desde el POWER6. Ahora van tres `nop` ([`pruebas/grupo970.c`](pruebas/grupo970.c)).
- **Con `-DV8_PPC_970=ON`** (apagado de fábrica; un G3 o un G4 no arrancaría): `fctidz`, `fcfid` y guardados de 64 bits.

Mediana de tres pasadas con el G5 libre. Conversiones, ns añadidos por vuelta ([`pruebas/conversion.js`](pruebas/conversion.js), con `--no-use-osr`);
typed arrays, ns por elemento ([`pruebas/medir-typed-arrays.js`](pruebas/medir-typed-arrays.js)):

| Operación | Antes | Con el parche | Y `V8_PPC_970` |
|---|---|---|---|
| `double` a entero, si cabe en 32 bits | 7,5 | 3,2 | 5,0 |
| `double` a entero, si no cabe | 36 | 29 | **4,8** |
| Entero a `double` (con una multiplicación incluida) | 16 | 16 | **2,5** |
| Leer `Float32Array` (big-endian: 4,1) | 26 | 8,5 | **4,7** |
| Escribir `Float32Array` (27) | 30 | 28 | **9,9** |
| Leer `Float64Array` (4,1) | 17 | 13 | 13 |
| Escribir `Float64Array` (27) | 29 | 27 | **13** |
| Escribir un array normal de `double` (22) | 22 | 19 | **6,9** |
| `DataView.getFloat64`, little / big | 59 / 31 | 42 / 20 | **40 / 13** |

Los typed arrays de enteros no cambian y cuestan igual en big que en little-endian: el PowerPC lee y escribe del revés con una instrucción.
Ordenar 200.000 números baja de 501 a 441 ms con el 970, pero sube a 567 sin él; no sé por qué, y en una compilación anterior no pasaba. El resto de
pruebas generales queda igual. **Recomendación: encender `V8_PPC_970` en FlyWeb para el G5**,
cumpliendo la regla de `SA_SIGINFO` de más abajo. Todo en [`resultados/velocidad/`](resultados/velocidad/).

Calculan bien las dos: [`pruebas/conversiones-exactas.js`](pruebas/conversiones-exactas.js) da 394.584 de 394.584 en los tres modos con JIT y
228.072 de 228.072 sin él. `mjsunit` (7.285, sin dos muy lentas) y WebAssembly oficial (345) dan, prueba a prueba, lo mismo que la V8 anterior,
salvo la prueba del perfilador, que ahora va. Las cifras de typed arrays de la versión anterior de este documento eran peores en parte por la propia medida: V8
comparte entre funciones de igual texto lo que aprende de los tipos, y el acceso se medía mezclado.

Cada valor de 64 bits vive solo entre dos instrucciones seguidas, sin llamadas en medio. Aguanta las señales **siempre que no se usen manejadores
con `SA_SIGINFO`** (ver «Lo que tiene que saber el navegador»).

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

**Ni cr2, ni cr3, ni cr4.** Application Enhancer pisa cr2 en los programas con ventanas de Leopard ([`PowerPC/cadena`](../cadena/README.md)). `entorno.sh`
lleva las tres opciones `-ffixed-cr…` y `g5-gcc.cmake` no configura sin ellas. Al acabar, `icu.sh` y `v8.sh` miran todos los objetos con
`mira-cr-obra.sh` y **fallan si alguno los usa**.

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
- `parches/darwin-ppc32-0002-senales-sin-siginfo.patch`: el perfilador de V8 (`--prof`, `--log-all`) recibe sus señales sin `SA_SIGINFO`. Antes tiraba `d8`
  o le estropeaba los cálculos. Con el parche, 45 arranques de 45 bien, con más de 3 millones de señales. La pérdida de AltiVec la encontró y la
  reprodujo fuera de V8 codeG5 (`pruebas/senales-copia.c`); el resto está en `senales-opciones.c` y `senales-contexto.c`. Conviene avisar al autor del port.
- `parches/comprobacion-0001-verificadores-en-cmake.patch`: opción `V8_COMPROBACION`, apagada, que compila V8 con todas sus comprobaciones internas.
- `parches/typed-arrays-0001-little-endian.patch`: opción `V8_TYPED_ARRAYS_LITTLE_ENDIAN`, que `v8.sh` enciende. Los typed arrays, `Atomics` y asm.js
  guardan los datos en little-endian, como en Intel: intérprete, TurboFan y C++ de V8. Es lo que esperan las webs y la memoria de WebAssembly.
- `parches/wasm-atomicos-0001-8-16-64-bits.patch`: los atómicos de WebAssembly que faltaban. Pasan por una función de C++ con los `__atomic_…`
  del compilador, el mismo mecanismo que `Atomics` de JavaScript en este port. Los de 32 bits siguen en línea.
- `pruebas/pruebas-32bits-ppc.patch`: lo de **32 bits**. Dice al corredor de V8 que `ppc` es de 32 bits, para que salte las pruebas que piden más de 2 GB.
- `parches/z-velocidad-0001-conversiones.patch`: conversiones más rápidas (ver «Rapidez»). Las instrucciones del 970 van detrás de `V8_PPC_970`,
  apagada: se encienden con `V8_EXTRA=-DV8_PPC_970=ON v8.sh`.
- `parches/z-velocidad-0002-970-hueco-alineado.patch`: con `V8_PPC_970`, quita los 37-40 ns que costaba escribir un float en una de cada ocho posiciones de
  la pila ([`union-116/README.md`](union-116/README.md), «El hueco alineado»). Entra en la V8 de Node, pero solo se ha compilado y probado con la de FlyWeb.
- El clon de los gemelos pierde un `static_assert` sobre el tamaño del puntero, que no se cumple en una máquina de 64 bits.

## Lo que tiene que saber el navegador

- **Ningún manejador de señales que vuelva al programa puede usar `SA_SIGINFO` en el G5.** Leopard lo hace mal en procesos de 32 bits: si el hilo ha
  usado AltiVec alguna vez (basta un `memcpy` grande), al volver borra la mitad alta de los registros de 64 bits y deja en v0-v31 lo que haya puesto
  el manejador. Los usan el `memcpy` y el reloj del propio sistema, así que se estropea memoria al azar. Con `sa_handler` y sin esa opción se conserva
  todo, y el manejador recibe igualmente los tres argumentos; el contexto llega entonces en formato de 64 bits (`uc_mcsize` 600 o 1176).
  `SA_64REGSET` y `SA_ONSTACK` no cambian nada. Los manejadores que terminan el proceso no corren peligro.

| `senales-contexto.c`, vueltas con algún registro estropeado | Sin `SA_SIGINFO` | Con `SA_SIGINFO` |
|---|---|---|
| El hilo no ha usado AltiVec | 0 | 0 |
| Lo ha usado | 0 | casi una por señal |

- **El C++ que lea o escriba typed arrays directamente en memoria** (WebGL, audio, canvas…) se encontrará los datos en little-endian y tendrá que
  darles la vuelta.
- **Los atómicos de 64 bits usan un cerrojo** (`libatomic`): el G5 en 32 bits no tiene otra forma sin instrucciones del 970. Entre ellos son atómicos;
  mezclar a la vez accesos de 64 bits y de otro tamaño sobre los mismos datos **no lo es**: `atomics64-stress` falla la mitad de las veces.
  Sin mezclar tamaños no ha fallado ninguna ([prueba](union-116/README.md#el-hueco-alineado)).
- JSPI tiene que seguir apagado.

## Siguiente

**Hecho (pasos 1 y 3 del §6.8):** la serie entera sobre la V8 13.6.233.10 de FlyWeb, con la cadena definitiva y los arreglos de seguridad que afectan al
G5. El `d8` funciona, también la variante para G4 (sin probar en un G4). Todo en [`union-116/`](union-116/README.md).

Lo de este documento se midió con la V8 de Node y la cadena anterior.

FlyWeb con esta V8 (G5-BASE).

Estudio en papel: [`docs/estudio-little-endian-y-13.1.md`](docs/estudio-little-endian-y-13.1.md) (typed arrays en little-endian y paso a
nuestra V8 13.1). El little-endian ya está hecho; el paso a la 13.1, no.
