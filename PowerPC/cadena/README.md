# Cadena cruzada 7,1 → Power Mac G5 (bloque 1 de FlyWeb para el G5)

Compila **y enlaza** en la MacPro7,1 (macOS 15, x86_64) para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits). No instala nada en
el sistema. El plan está en [`FlyWeb/docs/g5-plan.md`](../../FlyWeb/docs/g5-plan.md).

**Estado (30-12-2026).** La cadena está completa y `montar.sh` la rehace desde cero (comprobado en una
carpeta vacía, solo con las descargas y el SDK puestos). En el G5 (Leopard 10.5.9):

| Prueba | GCC 15 | clang 23 |
|---|---|---|
| 0. C, Objective-C y 117 MB con 900.000 llamadas ([`lote1-g5.txt`](resultados/lote1-g5.txt)) | — | Bien |
| 1. C++20: excepciones, hilos, variables por hilo, atómicos de 64 bits | Bien | Bien |
| 2. Ventana Cocoa con el entorno Objective-C antiguo, mezclada con C++20 | Bien | Bien |
| 3. 117 MB con saltos y excepciones de punta a punta | Bien | Bien |

Los programas ejecutados en el G5 son los que produce el guion definitivo.
Salida completa de las pruebas 1 a 3: [`lote6-g5.txt`](resultados/lote6-g5.txt), sin quejas de `malloc`. Como control, la prueba 1 con la
biblioteca sin arreglar falla ([`control-g5.txt`](resultados/control-g5.txt)). La ventana la comprueba el propio programa (visible y con sus
colores en su sitio); no hay captura.

| Pieza | Origen y versión | Licencia | Estado en la 7,1 |
|---|---|---|---|
| Enlazador, ensamblador, `ar`, `lipo`, `otool` | `iains/darwin-xtools` 0.7.0r1 (`7e5dec82`): ld64-236.3 y cctools-855 | APSL 2.0 y otras; solo herramienta | Compila; ppc y ppc64 |
| clang | LLVM 23.1.8 + 32 parches de `cmstuberg/llvm-darwin-ppc` (`a3eee2cc`) + 3 nuestros (`parches/`) | Apache 2.0 con excepción | Compila, 12 min; solo ppc |
| GCC 15.3 y libstdc++ | `iains/gcc-15-branch` (`1cd019ef`) | GPL 3, biblioteca con excepción | Compila, con tres retoques (`parches/gcc-retoques.py`); ppc y ppc64 (ppc64 sin probar en el G5) |
| SDK 10.5 | Xcode 3.1.4 del G5, lo copia codeG5. **Nunca al repositorio** | Apple | Copiado, 11.976 entradas; se apartan sus dos enlaces absolutos |
| GMP 6.2.1, MPFR 4.1.0, MPC 1.2.1 | gcc.gnu.org, con el sha512 de `contrib/prerequisites.sha512` | LGPL 3 (GMP también GPL 2); solo para compilar GCC | Compiladas dentro de GCC |

La rama que GitHub muestra por defecto en darwin-xtools (2.2.4) no es la buena: la 0.7.0r1, de julio de 2026, es la que cubre 10.5–10.8.

## Uso
- `./montar.sh` lo hace todo en `$G5` (por defecto `~/proyectos/softmac/temp/g5-cadena`); `./montar.sh xtools llvm` repite pasos sueltos.
  Las descargas van con versión y suma fijas. El SDK hay que dejarlo antes en `$G5/sdk/MacOSX10.5.sdk`.
- Desde cero, con 24 procesos y `nice 19`: 31 min (clang 12, GCC con sus bibliotecas 17). Descargas, 0,4 GB; todo, 9,7 GB; lo instalado, 0,7 GB.
- `ppc-clang` y `ppc-clang++` compilan (`-c`). Para enlazar, siempre el `g++` de la cadena, aunque el código sea de clang:

```
ppc-clang++ -std=c++20 -O2 -c a.cc -o a.o
powerpc-apple-darwin9-g++ -mmacosx-version-min=10.5 -o a a.o -nodefaultrpaths -static-libstdc++ -static-libgcc -Wl,-exported_symbols_list,exporta.txt
powerpc-apple-darwin9-strip -S a
```

- `pruebas/compilar.sh carpeta` deja las pruebas y el guion que las ejecuta en el G5.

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
- `<cmath>` de GCC 15 usa `__builtin_isnanf` y `__builtin_isnanl`, que clang no tiene; los define `ppc-clang++`.
- Las herramientas de PowerPC no pueden ir en el PATH sin prefijo: tapan `ar` y `ranlib` del Mac y rompen GCC.

## Objective-C con ARC
Compila y corre en el G5 con dos opciones y una biblioteca pequeña. Lo que clang no admite son las variables declaradas fuera de
`@interface`. Detalle y propuesta en [`pruebas/arc/`](pruebas/arc/README.md).

## G4, G5 y 64 bits
- GCC y clang marcan los binarios como `ppc7400`, así que en principio sirven en G4 y G5. No se ha probado en un G4.
- Atan el resultado al G5: `G5_CPU=ppc970` en los envoltorios, `-mcpu=970` y `-mcpu=G5` en GCC, y cualquier ensamblador con
  instrucciones del 970 o de 64 bits.
- ppc64: enlazador, ensamblador y GCC (multilib) lo admiten. El clang de cmstuberg lo rechaza a propósito y `dsymutil` no lo lee.

## Para el bloque 2 (V8)
- Descargados y comprobados, sin usar: `powerpc-ports` (`ff1d2c3b`) y Node 24.22.3.
- Un fichero que incluye toda la biblioteca estándar (`-std=c++20 -O2`): GCC 8,1 s y 467 MB; clang 7,5 s y 275 MB.
- Enlazar 245 MB (133 de código y 2,9 millones de puentes) lleva unos 15-23 s; con la separación de origen, 1,6 GB de memoria.
- Leído en el CMake de V8 13.6 de `powerpc-ports`, sin ejecutarlo: a mitad de la construcción corren **cuatro** programas que saldrían para
  ppc: `gen-regexp-special-case`, `bytecode_builtins_list_generator`, `torque` y, después, `mksnapshot`. Serían dos paradas por el G5 en
  una construcción limpia. `CMAKE_CROSSCOMPILING_EMULATOR` puede servir para preparar el lote y seguir con los resultados.
