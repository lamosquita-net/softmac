# Cadena cruzada 7,1 → Power Mac G5 (bloque 1 de FlyWeb para el G5)

Compila **y enlaza** en la MacPro7,1 (macOS 15, x86_64) para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits). No instala nada en
el sistema. El plan está en [`FlyWeb/docs/g5-plan.md`](../../FlyWeb/docs/g5-plan.md).

**Estado (31-12-2026): cadena definitiva**, con `bool` de 1 byte y ARC. `montar.sh` la ha hecho dos veces, la segunda desde una carpeta vacía con las
descargas y el SDK puestos: los programas de prueba salen iguales salvo los 16 bytes del identificador (UUID) que pone el enlazador.
En el G5 (Leopard 10.5.9), con los programas de la primera ([`definitiva-g5.txt`](resultados/definitiva-g5.txt)), sin ninguna queja de `malloc`:

| Prueba | GCC 15 | clang 23 |
|---|---|---|
| 1. C++20: excepciones, hilos, variables por hilo, atómicos de 64 bits | Bien | Bien |
| 2. Ventana Cocoa con el entorno Objective-C antiguo, mezclada con C++20 | Bien | Bien |
| 3. 117 MB con saltos y excepciones de punta a punta | Bien | Bien |
| 4. Direcciones con `-mcpu=970` | Bien | — |
| `bool` de 1 byte: estructuras, punteros, métodos virtuales, `iostream`, CoreGraphics y dyld, entre los dos compiladores | Bien | Bien |
| ARC: 25 casos, variables ocultas, bloques, `__weak` con muchos hilos ([detalle](pruebas/arc/README.md)) | — | Bien |
| R1: Rust unido a C++, con el `cxx` sin parche ([detalle](../rust/README.md)) | 100 de 100 | 100 de 100 |

La ventana la comprueba el propio programa (visible y con sus colores en su sitio); no hay captura. Las pruebas de la cadena anterior siguen en
`resultados/`: [`lote1`](resultados/lote1-g5.txt) (C y Objective-C), [`lote6`](resultados/lote6-g5.txt), [`lote8`](resultados/lote8-g5.txt) y
[`control`](resultados/control-g5.txt) (la prueba 1 con la biblioteca sin arreglar, que falla).

| Pieza | Origen y versión | Licencia | Estado en la 7,1 |
|---|---|---|---|
| Enlazador, ensamblador, `ar`, `lipo`, `otool` | `iains/darwin-xtools` 0.7.0r1 (`7e5dec82`): ld64-236.3 y cctools-855 | APSL 2.0 y otras; solo herramienta | Compila; ppc y ppc64 |
| clang | LLVM 23.1.8 + 32 parches de `cmstuberg/llvm-darwin-ppc` (`a3eee2cc`) + 8 nuestros (`parches/`) | Apache 2.0 con excepción | Compila, 12 min; solo ppc |
| GCC 15.3 y libstdc++ | `iains/gcc-15-branch` (`1cd019ef`) | GPL 3, biblioteca con excepción | Compila, con ocho retoques (`parches/gcc-retoques.py`); ppc y ppc64 (ppc64 sin probar en el G5) |
| SDK 10.5 | Xcode 3.1.4 del G5, lo copia codeG5. **Nunca al repositorio** | Apple | Copiado, 11.976 entradas; se apartan sus dos enlaces absolutos y se retocan 12 cabeceras (abajo) |
| GMP 6.2.1, MPFR 4.1.0, MPC 1.2.1 | gcc.gnu.org, con el sha512 de `contrib/prerequisites.sha512` | LGPL 3 (GMP también GPL 2); solo para compilar GCC | Compiladas dentro de GCC |

La rama que GitHub muestra por defecto en darwin-xtools (2.2.4) no es la buena: la 0.7.0r1, de julio de 2026, es la que cubre 10.5–10.8.

## Uso
- `./montar.sh` lo hace todo en `$G5` (por defecto `~/proyectos/softmac/temp/g5-cadena-definitiva`); `./montar.sh xtools llvm` repite pasos sueltos.
  Las descargas van con versión y suma fijas. El SDK hay que dejarlo antes en `$G5/sdk/MacOSX10.5.sdk`.
- Desde cero, con 24 procesos y `nice 19`: de 27 a 32 min (clang 11-12, GCC con sus bibliotecas 14,5-17). Descargas, 0,4 GB; todo, 9,2 GB; lo instalado, 0,7 GB.
- `ppc-clang` y `ppc-clang++` compilan (`-c`). Para enlazar, siempre el `g++` de la cadena, aunque el código sea de clang:

```
ppc-clang++ -std=c++20 -O2 -c a.cc -o a.o
powerpc-apple-darwin9-g++ -mmacosx-version-min=10.5 -o a a.o -nodefaultrpaths -static-libstdc++ -static-libgcc -Wl,-exported_symbols_list,exporta.txt
powerpc-apple-darwin9-strip -S a
```

- `pruebas/lote-definitiva.sh carpeta` compila todas las pruebas (también las de ARC y Rust), las comprueba en la 7,1 y deja el lote del G5 con
  sus sumas. `pruebas/compilar.sh`, `pruebas/bool/compilar.sh` y `pruebas/arc/compila.sh` hacen cada parte.
- `ppc-clang` y nuestro GCC ya ponen lo del `bool`: **no hace falta ninguna opción**.

**Cómo enlazar C++.** CoreFoundation carga en 10.5 la `libstdc++` vieja de Apple, y dyld mezclaría sus símbolos con los de GCC 15. Por eso
los programas llevan `libstdc++` y `libgcc` dentro y solo exportan `main`. `libatomic` hay que darla por su ruta (`libatomic.a`): con
`-latomic` entra la dinámica, con una ruta de la 7,1 que en el G5 no existe.

## Saltos largos
Un salto de PowerPC alcanza ±32 MB. El enlazador inserta grupos de puentes. **Hallazgo:** tal como viene, los pone cada 30 MB y deja
solo 2 MB para ellos, y con un millón de funciones falla:

```
ld: bl PPC branch out of range (33968652 max is +/-32MB): from _f733 (0x00017194) to _f246337 (0x0207C3A4)
```

`montar.sh` baja la separación a 24 MB. Comprobado en la 7,1 leyendo el binario (`pruebas/verifica_saltos.cc` sigue cada salto y lo
contrasta con el `.s`):

| Ensayo | Código | Llamadas | Malas | Puentes por llamada | Enlazar |
|---|---|---|---|---|---|
| 96 funciones de 1 MB, ppc | 96 MB | 471 | 0 | hasta 4 | 1 s |
| 96 funciones de 1 MB, ppc64 | 96 MB | 471 | 0 | hasta 4 | 1 s |
| 1.000.000 de funciones, 4 llamadas al azar cada una, ppc | 133 MB | 4.000.000 | 0 | hasta 5 | 23 s, con la 7,1 cargada |

- `-static` no sirve: deriva a `ld_classic`, que no se compila en 64 bits. No nos hace falta.
- Si algún día no bastara: `-mlongcall` de GCC evita los puentes a cambio de código más grande.

## Fallos encontrados y arreglados
- **clang se cerraba con cualquier clase Objective-C que hereda variables** (`FieldOffset == CharUnits::Zero()`), o sea, casi todo
  Cocoa. `parches/llvm-23-objc-ivars-heredadas.patch`.
- **clang usa el entorno Objective-C moderno si no se le dice otra cosa**, y Leopard de 32 bits no lo tiene. Hace falta
  `-fobjc-runtime=macosx-fragile-10.5`; `ppc-clang` ya lo pone.
- **`dsymutil` no leía binarios `ppc7400` ni `ppc970`**, y GCC lo llama al configurar sus bibliotecas («C compiler cannot create
  executables»). `parches/llvm-23-macho-subtipos-ppc.patch`. En ppc64 no puede: `dsymutil-g5` avisa y sigue.
- **GCC se cerraba con cualquier `catch` de C++ en un `.mm`** (`objc_eh_runtime_type`) con el entorno antiguo. Lo corrige
  `parches/gcc-retoques.py`, que edita la copia descargada para no traer código GPL aquí.
- **Las variables `thread_local` con destructor corrompían memoria al morir cada hilo**, con los dos compiladores, porque la biblioteca
  es la misma. GCC guarda esas variables con una clave de hilo, y Leopard limpia las claves en orden: la memoria se liberaba antes de
  llamar a los destructores (`malloc: *** Non-aligned pointer being freed`). Ahora se libera dos vueltas después (`gcc-retoques.py`).
  El programa podía acabar «bien» y con la memoria dañada: en las salidas del G5 hay que buscar siempre `malloc: ***`.
- **Un programa de clang moría en el primer `@try`**: clang reservaba 18 enteros para `setjmp` y PowerPC de 32 bits necesita 192.
  `parches/llvm-23-objc-setjmp-ppc.patch`.
- Mezclar `@try` y `try` en una misma función ya compila con los dos, pero **no se ha ejecutado en el G5**: mejor en funciones aparte.
- **La ruta de esta máquina, con el nombre del usuario, quedaba dentro de cada programa.** La metía libstdc++; `montar.sh` la quita con
  `-ffile-prefix-map`. Quedan dos sitios más, que dependen de cómo se enlace: las rutas de búsqueda que añade GCC (`LC_RPATH`), que se
  evitan con `-nodefaultrpaths`, y los símbolos de depuración, que se quitan con `powerpc-apple-darwin9-strip -S`. **Todo lo que se
  publique necesita las dos cosas.** `pruebas/compilar.sh` las usa y falla si queda alguna ruta. Se busca con `grep -a`; `strings -a` no
  enseña todas.
- **`std::isnan`, `std::isinf`, `std::signbit` y compañía no compilaban con C++11 ni posteriores.** Lo encontró G5-V8. `dsymutil` se caía en
  una prueba de configure (recursión infinita del enlazador paralelo, el de serie en LLVM 23) y GCC lo tomaba por un «no». `dsymutil-g5`
  usa el clásico, y `montar.sh` para si alguna herramienta se cae al configurar GCC.
- **Con `-mcpu=970` (o `G5`) en 32 bits, GCC leía algunas constantes de una dirección equivocada**, sin avisar (`li r9,0` donde tocaba
  `addis r9,r31,ha16(…)`). Lo encontró G5-V8. Esa opción activa `-mpowerpc64`, y entonces una llamada estropea la mitad alta de r14-r31;
  el pase PRE lo contaba en una de sus dos cuentas y en la otra no. Es el [PR97497](https://gcc.gnu.org/PR97497) de GCC, corregido en su rama
  principal (`4a56ba8c8ec2`) y no en la 15.3. Ese arreglo no cubre las llamadas a funciones `const`; el nuestro (`gcc-retoques.py`), sí.
  En 3.000 programas al azar, con `-O2` y `-O3`: antes fallaban unos 90; ahora ninguno. Sin esa opción, y en 64 bits, el código que genera
  es idéntico al de antes. `pruebas/4-direcciones.c` lo vigila y `compilar.sh` falla si vuelve. En el G5 pasa, y hecho con el
  compilador anterior se cae con «Bus error» ([`lote8-g5.txt`](resultados/lote8-g5.txt)). Con una cadena sin este arreglo: `-fno-gcse`.
- **clang abortaba con `-O2` en código con selecciones de 64 bits** («Invalid global physical register»). Lo encontró G5-BASE en dos ficheros
  de Chromium. Al partir un bloque, la pasada `PPCReduceCRLogicals` no apuntaba que el acarreo seguía vivo.
  `parches/llvm-23-acarreo-al-partir-bloques.patch`. LLVM lo corrigió igual en su rama principal
  ([PR 236355](https://github.com/llvm/llvm-project/pull/236355)), pero no en la 23.1.8. No hemos visto código malo sin aborto, pero por la causa
  no se puede descartar. Con un clang sin el arreglo: `-mllvm -ppc-reduce-cr-logicals=false`. `montar.sh` lo comprueba al acabar clang
  (`pruebas/acarreo/mira-llc.sh`), y `pruebas/acarreo/compilar.sh` hace el lote que compara en el G5 las dos soluciones.
  En el G5, 600 funciones con el arreglo, con la opción y con `-O0`: las mismas cuentas que en Intel ([`acarreo-g5.txt`](resultados/acarreo-g5.txt)).
- **ld confundía las cadenas `@"…"` y `CFSTR` con acentos**: de cada fichero compilado con clang quedaba solo la primera, y el programa leía esa en
  lugar de las demás. Lo encontró G5-BASE. clang junta los textos UTF-16 de un fichero en un solo símbolo (`_MergedGlobals`), y ld comparaba el principio del
  símbolo sin sumar dónde empieza cada texto. `parches/ld64-retoques.py`. Basta con volver a enlazar; no cambia ninguna opción. Lo vigila
  `pruebas/acentos/compilar.sh`. En el G5 pasa, y con el ld de antes salen mal 14 de 19 ([`acentos-g5.txt`](resultados/acentos-g5.txt)).
  Con él pasa también en el G5 `URLConversionTest`, la prueba de Chromium donde se vio (lote `g5b3k-5-net` de G5-BASE).
- **GCC no sirve para `CFSTR` con acentos**: los guarda como si fueran ASCII y solo avisa («non-ASCII character in CFString literal»). Con clang.
- **clang pasaba los números complejos en otros registros que GCC y el sistema**: toda llamada entre los dos (`cabs`, `cexp`, `std::abs`, `__muldc3`…) leía
  basura sin avisar. Lo encontró G5-BASE. GCC los lleva en r3-r10, palabra a palabra como están en memoria, y lo que no cabe, en la pila; clang usaba
  f1-f4. `parches/llvm-23-zz-numeros-complejos.patch`. `pruebas/complejos/sitios.py` sigue cada byte en el ensamblador de los dos, en 896 funciones (siete
  tipos, sueltos y dentro de una estructura, con hasta 14 argumentos delante, paso por pila y argumentos variables): antes, 254 distintas; ahora, ninguna.
  `std::complex` por valor ya iba bien. `pruebas/complejos/compilar.sh` hace el lote del G5, que cruza los dos compiladores y llama al sistema.
- **`~unique_ptr`, `list::clear`, `~list` y `function = nullptr` destruían el objeto antes de quitarlo de quien lo guarda**; libc++, la única biblioteca con la
  que se prueba Chromium, lo hace al revés. Si el objeto, al destruirse, miraba allí, se veía a sí mismo a medio destruir o recorría nodos ya borrados. Lo encontró
  G5-BASE en `~unique_ptr`. `gcc-retoques.py`; lo vigila `pruebas/unique_ptr/compilar.sh`. Las demás diferencias, sin tocar, en
  [`pruebas/unique_ptr/`](pruebas/unique_ptr/README.md).
- **clang llamaba a la variante de 64 bits de las funciones con `long double`** (`std::log`, `std::pow`, `std::uniform_real_distribution`…) y salían números
  equivocados. Leopard tiene dos de cada una, y la de 128 lleva el sufijo `$LDBL128`. Las cabeceras lo ponen, pero no los `__builtin` de `<cmath>` ni las llamadas que
  añade el propio compilador. `parches/llvm-23-zz-sufijo-long-double.patch`. `pruebas/long_double/compilar.sh` saca del sistema la lista de las que tienen dos
  variantes, mira que clang no pida ninguna sin sufijo y deja el programa del G5, que compara con GCC bit a bit. Lo vio codeG5.
- **`libarc.a` podía destruir un objeto en uso.** Un hilo suelta la última referencia, otro lo recupera por una `__weak` y un tercero quita esa `__weak`, todo antes de que el
  primero cierre la tabla: ya no veía la débil y no volvía a mirar la cuenta. Muy raro: salió una vez en `hilos-O2`, que ya había pasado dos. Ahora la mira siempre.
  `pruebas/arc/carrera.mm` fuerza ese orden: en el G5, 20 de 20 bien, y con la de antes, 20 destruidos. Que fuera eso lo que cerró `hilos-O2` es lo más probable; no hay pila.
- `<cmath>` de GCC 15 usa `__builtin_isnanf` y `__builtin_isnanl`, que clang no tiene; los define `ppc-clang++`.
- **Sin excepciones, `shrink_to_fit()` de `vector`, `deque` y `string` no devolvía memoria** (`-fno-exceptions`, como Chromium). Lo encontró G5-BASE.
  `gcc-retoques.py`; lo vigila `pruebas/5-encoger.cc`.
- «inline assembly requires more registers than available» en clang: un `@try` en una función con muchas variables. Con el entorno Objective-C antiguo
  las pasa todas a un ensamblador. Se arregla sacando el `@try` a su propia función.
- Las herramientas de PowerPC no pueden ir en el PATH sin prefijo: tapan `ar` y `ranlib` del Mac y rompen GCC.

## El `bool` de 1 byte
En el PowerPC de 32 bits de Apple el `bool` de C++ ocupa 4 bytes; en las demás máquinas de Chromium y en Rust, 1. **Nuestros dos compiladores lo hacen
de 1 byte de fábrica**, y `libstdc++` va compilada así. `-mno-one-byte-bool` devuelve el de 4, en los dos.

- **No se pueden mezclar sin enterarse.** Un objeto con el `bool` de 4 pide un símbolo que nadie define, y el enlace falla con
  `___MEZCLA_bool_de_4_bytes_con_bool_de_1_byte`. Probado con piezas de GCC y de clang, sueltas, dentro de una biblioteca y juntadas con `ld -r`
  (para esto último se cambia nuestro enlazador). Los de 1 byte llevan la marca `l_flyweb_bool_1`, que se ve con `nm -a`.
- **Lo que la marca no ve:** objetos hechos con otra cadena (la nuestra anterior, por ejemplo) y ensamblador. Todo hay que compilarlo con esta.
- **El sistema sigue usando 4 bytes.** Por valor no importa, viaja en un registro. En memoria solo hay que tocar unas cabeceras, y lo hace
  `parches/sdk-bool.py` en nuestra copia del SDK: en 8 de ellas esos campos pasan a ser `int`. De las 8, FlyWeb 116 usa una, `mach-o/dyld_images.h`
  (Crashpad y las medidas de memoria). Fuera se quedan `curses.h`, `menu.h` y cuatro del núcleo; de estas, FlyWeb solo usa
  `IOEthernetController.h`, y solo por sus constantes.

## cr2, cr3 y cr4: Application Enhancer
Application Enhancer (APE, de Unsanity) mete código en los programas con ventanas de Leopard, y ese código cambia cr2 sin guardarlo. Lo encontraron
codeG5 y G5-BASE: un «if» con la condición guardada en cr2 salía torcido después de llamar al sistema. Por eso **lo nuestro no usa cr2, cr3 ni cr4**:

- **clang**: de fábrica (`parches/llvm-23-darwin-sin-cr2-cr4.patch`). Se quita con `-mllvm -ppc-darwin-reserve-nonvolatile-cr=false`.
- **GCC**: hay que decírselo **siempre**: `-ffixed-cr2 -ffixed-cr3 -ffixed-cr4`. Con ellas dejaba además de guardarlos cuando los pisa un ensamblador en
  línea, y eso se los rompía a quien llamaba; lo corrige `gcc-retoques.py`. No sirven con un GCC sin ese retoque.
- **`libstdc++`, `libatomic` y `libarc`** van hechas así. `libgcc` y `libgcc_eh`, no: son las que guardan y devuelven los registros de otros al
  saltar una excepción. Quedan con esos registros cuatro funciones de `libgcc_eh` y `__powitf2` de `libgcc`.
- **Rust**, igual: su LLVM lleva los mismos parches ([`PowerPC/rust`](../rust/README.md)).
- **Lo compilado con la cadena anterior sigue usándolos** (el `d8` de G5-V8, por ejemplo). En un programa sin ventanas no estorba, pero esos objetos no
  se pueden enlazar tal cual en FlyWeb: hay que volver a compilarlos.

`pruebas/mira-cr.sh programa` dice qué funciones los usan, y `montar.sh` lo pasa por las bibliotecas. `pruebas/cr/compilar.sh` hace el lote del G5: una
función imita a APE y otra, haciendo de sistema, mira que los tres registros vuelvan intactos, también con excepciones.

## Objective-C con ARC
Funciona con ficheros escritos como los de Chromium, con variables y propiedades fuera de `@interface`. Opciones, biblioteca y límites, en
[`pruebas/arc/`](pruebas/arc/README.md).

## G4, G5 y 64 bits
- **La cadena vale para los dos.** GCC y clang marcan los binarios como `ppc7400`, y `pruebas/mira-g4.sh` ha desensamblado las bibliotecas y todos
  los programas de prueba: ninguna instrucción de 64 bits, del 970 ni raíz cuadrada, que son las que un G4 no tiene. **No se ha ejecutado en un G4.**
- Para el G4 falta: probarlo en uno; compilar V8 sin `V8_PPC_970`; y no usar en FlyWeb ninguna opción de la línea siguiente.
- Atan el resultado al G5: `G5_CPU=ppc970` en los envoltorios, `-mcpu=970` y `-mcpu=G5` en GCC, y cualquier ensamblador con
  instrucciones del 970 o de 64 bits. `mira-g4.sh programa` lo dice. No cuenta las tablas de saltos que GCC
  deja dentro del código: `otool` lee algunas de sus distancias como `fctid` o `fcfid`. `pruebas/g4/compilar.sh` lo prueba con y sin instrucciones
  de verdad al lado.
- ppc64: enlazador, ensamblador y GCC (multilib) lo admiten. El clang de cmstuberg lo rechaza a propósito y `dsymutil` no lo lee.

## Huella de lo instalado en la 7,1
Desde el 01-01-2027: sin cr2-cr4, con el arreglo del acarreo, `shrink_to_fit`, los acentos en `ld`, los números complejos, `long double`, el orden de `unique_ptr`,
`list` y `function` y la carrera de las `__weak`. Pasó en el G5: `resultados/cr-g5.txt` y `resultados/segunda-tanda-g5.txt`. Los siete ficheros del último cambio, los
primeros de la tabla, están como eran antes en `apartados-antes-pr1469-20270101`, al lado de `cadena`; los más viejos, en `cadena/antes-cr2` y `cadena/*-antes-*`.
Con la cadena ya instalada se repitieron todas las pruebas de la 7,1: sus 35 programas son idénticos a los que pasaron en el G5, salvo el identificador de cada enlace.

| Fichero | SHA-256 del instalado | SHA-256 del anterior |
|---|---|---|
| `llvm/bin/clang-23` | `6779983991a63b9db6a81aaabe1da49fc06f53d84a18cbad0cb57ce78ea9adc9` | `f6826cf79dea8ab2a6bfe2d52e99b49ccca88066a02740e59fd5026ce025757d` |
| `llvm/bin/llc` | `01f6eac717e17879fd76106cda1b04bff9ed4b4c59995bede23647b4326cc379` | `93b91e5b16066c36285b9ad5bc5798e7c8599314ad0330b2296044ed02b58b14` |
| `flyweb/libarc.a` | `a3404114116ab0a98412b23afd36eca4c5d98467977c3edc56bde1c4d900a60d` | `7dfb1b38804bba6522b419f389cc99196d102ebb2d30b06b852aa0967809c194` |
| `bits/unique_ptr.h` | `e4f0bde94f0398528d4812d93c0fdf2975c9bb705e15242e858d21972c9e1c7e` | `6eeb6a748b2fcb5049f4a735b7a65feeee6940606dec60c37b5fea4e77fc9a86` |
| `bits/list.tcc` | `dba8b549cac2a5c25e66bc3f6a9e383f92d3b73f5c847075691ddb348e52db84` | `e817ffb62e374099b4bc5b8b96c07c3eb1b13857c825a82c4706c0192de0e9bd` |
| `bits/stl_list.h` | `15c9eaf833965bbf6007904563b94bc1d5e3f451f2a14357421dcacf99a630d2` | `411a1f943d9709d253d1478bf46998e008fcd31d2c22520c3036fc66214b66c6` |
| `bits/std_function.h` | `4d89ba800aa405ccfa23cebe9b28b26d46cd792a527c101fadc34bec1cc1bb04` | `fd80de316ac3193ffc06ecf1d20cbf2749fdd5e9cee2d3b760c08e726586b215` |
| `cc1plus` | `12914efa7f4f0c6302f00d67fc48bfc67c80eb02954d9e96d12702e7b56ecbd3` | `5a4fc889b0a110db7e71db6146d835855302a7b70bbe1d0fb7abecc7819c9d14` |
| `ld` | `75b921765e68a7c77484169175baa0bd446aada84487c930ac8271d04e57ad06` | `9a8e04b1cb612d2d7fb9117127a4056636e16be2e2159d8beae4e8ce648d1029` |
| `libstdc++.a` | `d730c7534f964df6d18b8f96aabe7704895943c167bd3c00799a0bc2866ba61d` | |
| `libatomic.a` | `7d4f914f9a1a4253cda17007a145aecb919769cd93a3a0e42b5c907d4776f9d2` | |

`bits` es `powerpc-apple-darwin9/include/c++/15.3.0/bits`. Los ficheros cambian de una construcción a otra (fechas y rutas). Para comparar bibliotecas, SHA-256 de
sus objetos, sacados con `ar x` y puestos en fila por orden de nombre (`cat $(ls | sort)`):

| Biblioteca | Instalada | Anterior |
|---|---|---|
| `libstdc++.a` (ppc) | `879296e4e5db01720b9557f924577b5caeffd57ee6253ceb73e61dba070f0545` | `b6770588d81657ffc5272286b9f5085b6a58da3328adb4de62d6ae208b1a7792` |
| `libarc.a` | `662b64827b49b524fa8fc7263a3a5db78cbd6029df4d65350ad5e98446956624` | `e1e72c101b03b5091abaa16c270f144560e6d048d5f22b75faabd0596aabd229` |

**`montar.sh` entero, desde cero (02-01-2027).** En una carpeta vacía, con las mismas descargas y un SDK sin retocar: 27 minutos y sin fallos (clang 11, GCC con sus
bibliotecas 14,5). Pasan todas las pruebas, y los 35 programas son idénticos a los de la instalada, los que pasaron en el G5, salvo el identificador. De los 1.945 ficheros
y enlaces, 1.845 son iguales byte a byte. Los otros 100, mirados uno a uno:

- **Solo cambia el código de `libstdc++`, y en 9 objetos**: `fs_dir`, `fs_ops`, `fs_path`, sus tres variantes `cow-` y `tzdb` (7 de los 191 de `libstdc++.a`), y `ops` y
  `cow-ops` de la biblioteca experimental de ficheros (`libstdc++fs.a` y `libstdc++exp.a`). La instalada se compiló antes de cambiar el orden de `unique_ptr`, `list` y
  `function`, y allí solo se cambiaron las cuatro cabeceras. Compilados con las de antes, los nueve salen idénticos a los instalados, en 32 y en 64 bits.
  Por eso **la instalada conserva el orden antiguo dentro de `std::filesystem` y de las zonas horarias de `std::chrono`**. Ninguna prueba nuestra pasa por ahí, y ni `d8` ni
  el Content Shell de FlyWeb (G5d, 02-01-2027) llevan ese código.
- **Las demás bibliotecas son iguales.** Sin la depuración, lo son el resto de `libstdc++` y todo `libsupc++`, `libatomic` y `libobjc-gnu`; `libgcc`, `libgcc_eh` y `libarc`
  solo cambian en las fechas. Las cuatro cabeceras de la tabla son idénticas.
- **Los compiladores y `ld` no salen nunca iguales byte a byte**, porque llevan dentro la ruta de la carpeta. Con las mismas fuentes y opciones, todos los objetos de clang
  (2.691) y de `xtools` (243) tienen las mismas instrucciones. GCC reparte además parte de su código entre diez ficheros según lo que ocupan, y la ruta cuenta:
  es el mismo código, repartido de otra manera.

Hay que repetirlo antes de publicar.

## Para el bloque 2 (V8)
- Esta cadena: `G5=~/proyectos/softmac/temp/g5-cadena-definitiva`. El `bool` ya es de 1 byte sin pedirlo. `V8_PPC_970`, solo para el G5.
- Descargados y comprobados, sin usar: `powerpc-ports` (`ff1d2c3b`) y Node 24.22.3.
- Un fichero que incluye toda la biblioteca estándar (`-std=c++20 -O2`): GCC 8,1 s y 467 MB; clang 7,5 s y 275 MB.
- Enlazar 245 MB (133 de código y 2,9 millones de puentes) lleva unos 15-23 s; con la separación de origen, 1,6 GB de memoria.
- Leído en el CMake de V8 13.6 de `powerpc-ports`, sin ejecutarlo: a mitad de la construcción corren **cuatro** programas que saldrían para
  ppc: `gen-regexp-special-case`, `bytecode_builtins_list_generator`, `torque` y, después, `mksnapshot`. Serían dos paradas por el G5 en
  una construcción limpia. `CMAKE_CROSSCOMPILING_EMULATOR` puede servir para preparar el lote y seguir con los resultados.
