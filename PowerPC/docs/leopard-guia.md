# Guía de problemas de Leopard en PowerPC

Lo que ha fallado al llevar programas a Mac OS X 10.5 en PowerPC, por qué, cómo se arregló y dónde está el arreglo. Sirve para las próximas versiones
de FlyWeb y para portar cualquier otro programa. Al día el **2-1-2027**. La propuesta de biblioteca, en [leopard-biblioteca.md](leopard-biblioteca.md).

**Si solo hay cinco minutos:** lee [«Antes de empezar un porte»](#antes-de-empezar-un-porte) y [«Qué costó más»](#qué-costó-más-en-cada-programa).

## Cómo se lee

| Columna | Valores |
|---|---|
| **Parte** | **Abierta**: Darwin, con código publicado por Apple (núcleo, `libSystem`, `libobjc`). **Cerrada**: marcos y programas de Apple sin código. **Nuestra**: compiladores, bibliotecas o código que traemos. **Tercero**: otro programa instalado |
| **Estado** | **G5**: el arreglo se ha ejecutado en el G5 y va. **Compilado**: compila, sin ejecutar allí. **Deducido**: se razona, sin una prueba que lo confirme. **Sin resolver** |
| **Alcance** | Dónde cabe esperar el problema, por su causa. **10.5**: cualquier Leopard. **32**: solo procesos de 32 bits. **BE**: cualquier PowerPC, por el orden de los bytes. **970**: solo el G5. **Sorbet**: solo esa versión |
| **†** | Problema de las ventanas de FlyWeb (PR [1464][1464]) **que sigue sin probar en el G5, todo o una parte**: la fila dice qué falta. En las demás, mira «Estado» |

**Lo que no se ha probado, para toda la guía:** todo lo del G5 es de **una sola máquina**, un PowerMac11,2 (970MP) con Sorbet Leopard 10.5.9 (Darwin 9.8.0). **Leopard 10.5.8 normal, el G4 y los
64 bits están sin probar** en todos los puntos, salvo donde se diga. La columna «Alcance» es una deducción a partir de la causa, no un resultado.

## Antes de empezar un porte

1. **Compila con toda la cadena de [`cadena/`](../cadena/README.md)**, sin mezclar objetos de otra. Con GCC, siempre `-ffixed-cr2 -ffixed-cr3 -ffixed-cr4` (punto R1).
2. **Busca los sitios que leen números tal cual de la memoria**: `memcpy` a un entero, uniones, punteros convertidos, y definiciones como `WORDS_BIGENDIAN` puestas a mano (B1 a B3). Mira también las tablas que se generan en el Intel (B10). Es lo que falla sin avisar.
3. **Mira qué pide y Leopard no tiene**: compila con `-Wobjc-method-access` (O4) y repasa los símbolos sin definir con `nm -u`.
4. **No exportes C++** desde ningún ejecutable ni biblioteca (C2).
5. **En las salidas del G5 busca siempre `malloc: ***`**, aunque el programa diga que ha acabado bien (H5).
6. **Ningún manejador de señales que vuelva puede usar `SA_SIGINFO`** (R2).
7. **Prueba con Application Enhancer puesto.** Hay usuarios que lo llevan.
8. **Pasa las mismas pruebas en Intel.** De los 273 fallos de red de FlyWeb, 227 salían igual allí.

## Los portes van con Aqua

**Los portes van con Aqua, no con X11** (decisión de Titín, 1-1-2027): el programa tiene que ser uno más del Mac, con sus menús, su teclado, sus letras y su copiar y pegar.

Qué vía nativa usar en 10.5:

- **Cocoa, por defecto.** Es la que usan nuestras utilidades y FlyWeb. En Sorbet, para 64 bits hace falta el arreglo del punto O7.
- **Carbon, solo cuando toque:** en programas antiguos que ya lo usan y en algunas funciones del sistema. Su límite: **la interfaz de ventanas no existe en 64 bits**; en el SDK 10.5, `CreateNewWindow` está excluida ahí.
  Nosotros solo usamos funciones sueltas, como `Gestalt`, y lo que pide la [capa de ventanas](../base-116/ppc/PANTALLA.md) de FlyWeb. **Una interfaz entera en Carbon no la hemos hecho.**
- **Java, dato histórico:** en aquellos años también se hacían programas de Mac con él. No lo hemos usado ni lo proponemos.

## Compilador y enlace

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| C1 | `bl PPC branch out of range`. Un salto alcanza ±32 MB y `ld` ponía los puentes cada 30 MB, sin dejarles sitio | Separación de 24 MB, en [`montar.sh`](../cadena/montar.sh) | 4 millones de llamadas en 133 MB, comprobadas en el binario; en el G5, un programa de 117 MB. Cadena | Nuestra | G5 | PowerPC; en 64 bits, comprobado el binario |
| C2 | Se cae al arrancar. Los marcos de 10.5 cargan su `libstdc++` vieja y `dyld` une por nombre los símbolos débiles: la vieja acaba usando la nuestra | `libstdc++` y `libgcc` estáticas y lista de lo que se exporta, en [`herramientas/clang`](../base-116/ppc/herramientas/clang) y `exporta/` | `prueba-cxx` (`g5b3f-1`). FlyWeb | Cerrada | G5 | 10.5 |
| C3 | El `bool` de C++ ocupa 4 bytes en PowerPC de 32 bits. En V8, toda opción que consulta el código generado parecía apagada, sin avisar | Nuestros compiladores lo hacen de 1 byte. Mezclar da error al enlazar. [`sdk-bool.py`](../cadena/parches/sdk-bool.py) retoca 8 cabeceras del SDK | [`definitiva-g5.txt`](../cadena/resultados/definitiva-g5.txt). V8, Rust, FlyWeb | Nuestra (norma de Apple) | G5 | 32 |
| C4 | GCC con `-mcpu=970` leía constantes de otra dirección, sin avisar ([PR97497](https://gcc.gnu.org/PR97497)) | [`gcc-retoques.py`](../cadena/parches/gcc-retoques.py). Con otra GCC, `-fno-gcse` | De 3.000 programas al azar fallaban unos 90; ahora ninguno. [`lote8-g5.txt`](../cadena/resultados/lote8-g5.txt). V8 | Nuestra | G5 | 970 y 32 |
| C5 | clang aborta con `-O2`: «Invalid global physical register». No apuntaba que el acarreo seguía vivo | [Parche](../cadena/parches/llvm-23-acarreo-al-partir-bloques.patch); LLVM lo corrigió igual en su rama principal | 600 funciones, [`acarreo-g5.txt`](../cadena/resultados/acarreo-g5.txt). FlyWeb; el fallo estaba también en el LLVM de Rust | Nuestra | G5. Que alguna vez diera código malo sin abortar no se descarta | PowerPC |
| C6 | clang se cierra con cualquier clase que hereda variables, y el primer `@try` mata el programa (reservaba 18 enteros para `setjmp`; hacen falta 192) | [Dos parches](../cadena/parches/) y `-fobjc-runtime=macosx-fragile-10.5` | [`lote6-g5.txt`](../cadena/resultados/lote6-g5.txt), `2-cocoa`. Cadena | Nuestra | G5 | 32 |
| C7 | GCC se cierra con un `catch` de C++ en un `.mm` | `gcc-retoques.py` | Cadena. Mezclar `@try` y `try` en una función compila, **sin ejecutar** | Nuestra | G5, salvo la mezcla | 32 |
| C8 | Las cadenas `@"…"` con acentos salen cambiadas: `ld` confundía unas con otras. GCC, además, las guarda como ASCII | [`ld64-retoques.py`](../cadena/parches/ld64-retoques.py). Esos ficheros, con clang | Antes, 14 de 19 mal; ahora, ninguna. [`acentos-g5.txt`](../cadena/resultados/acentos-g5.txt). FlyWeb | Nuestra | G5 | Quien use este `ld` |
| C9 | Una unión con un solo `double`, por valor, va en registros distintos en GCC y en clang | **Ninguna.** No pasarlas entre ficheros de uno y de otro. Rust sigue a GCC | [Rust](../rust/README.md) | Nuestra | Sin resolver | 32 |
| C10 | Lo mismo con los números complejos: `std::abs` daba siempre igual | clang corregido: [parche](../cadena/parches/llvm-23-zz-numeros-complejos.patch). **Si tapaste el fallo con funciones propias, quítalas a la vez:** con el clang nuevo fallan al revés | [`pruebas/complejos`](../cadena/pruebas/complejos/): 896 funciones comparadas byte a byte en la 7,1; antes, 254 distintas. En el G5, 784 llamadas cruzadas sin fallos; antes, 280 mal. [`complejos-unique-ptr-g5.txt`](../cadena/resultados/complejos-unique-ptr-g5.txt) | Nuestra | G5 | 32 |
| C11 | Rust leía basura en `struct { double a; }` por valor | [`rust-0002`](../rust/parches/rust-0002-un-solo-decimal-en-fpr.patch) | R1: 100 de 100 con GCC y con clang | Nuestra | G5 | 32 |
| C12 | Rust enlaza con bibliotecas de MacPorts | [`rust-0001`](../rust/parches/rust-0001-sin-macports.patch) y [`capa/leopard.cc`](../rust/capa/leopard.cc) | R1. Sin probar: desenrollar la pila y `RUST_BACKTRACE=1` | Nuestra | G5 | 10.5 |
| C13 | `"4294967294"` se convertía en 4: V8 lee un dato con dos tipos y GCC se fía | `-fno-strict-aliasing` | [`indices-altos.js`](../v8/pruebas/indices-altos.js). V8 | Nuestra | G5 | Cualquiera con GCC |
| C14 | `std::isnan` no compila: el `<math.h>` de 10.5 lo vuelve a definir como macro cada vez. Aparte, a `configure` se le caía una herramienta y daba un «no» falso | [`compat/math.h`](../v8/guiones/compat/math.h) y [`montar.sh`](../cadena/montar.sh), que para si una herramienta se cae | V8 | Abierta y nuestra | G5 | 10.5 |
| C15 | Una constante escrita para «PowerPC» tomaba el G5 por 64 bits; `torque`, sin `-m32`, escribía la memoria de una V8 de 64 | Comprobar siempre antes `__ppc64__` que `__PPC__`. [Parches de la base](../base-116/ppc/README.md) | FlyWeb, V8 | Nuestra | G5 | 32 |
| C16 | La ruta de quien compila, con su usuario, queda dentro del programa | `-ffile-prefix-map`, `-nodefaultrpaths` y `strip -S`; buscar con `grep -a` | [Cadena](../cadena/README.md), FlyFUSE | Nuestra | G5 | Cualquiera |
| C17 | El navegador deja de aplicar HSTS y claves fijadas 70 días después de su fecha de compilación, que era de 2023 | [`fecha.py`](../base-116/ppc/herramientas/fecha.py) pone la del día en cada versión | `BuildTime`. FlyWeb | Nuestra | G5 | Cualquiera |
| C18 | `gcc-4.2` y Xcode 3.1.4 se quedan cortos para código actual: autoconf 2.61 demasiado viejo y sin `pkg-config` | Generar `configure` en otro Mac y un [`pkg-config` mínimo](../FlyFUSE/ntfs/pkg-config) | [FlyFUSE](../FlyFUSE/README.md) | Abierta | G5 | 10.5 |
| C19 | Un objeto que, al destruirse, mira a quien lo guarda en un `unique_ptr`, una `list` o una `function` se encuentra a sí mismo: puede borrarse dos veces o recorrer nodos ya borrados. libstdc++ destruye y después lo quita; libc++, al revés | `~unique_ptr`, `list::clear`, `~list` y `function = nullptr`, como libc++: [`gcc-retoques.py`](../cadena/parches/gcc-retoques.py). Otras diferencias, sin tocar: [lista](../cadena/pruebas/unique_ptr/README.md) | [`pruebas/unique_ptr`](../cadena/pruebas/unique_ptr/). En el G5 pasa, y sin el cambio falla. FlyWeb: tiraba `InteractionSequenceSubsequenceTest`; con la cadena corregida y sin rodeo, `ui_base` pasa 869 de 869 (`g5b5-22`) | Nuestra | G5 | Código probado solo con libc++ |
| C20 | La biblioteca de Rust trae sus propias `__muldc3`, `__divdc3`, `__mulsc3` y `__divsc3`, que devuelven el resultado por memoria: llamadas desde C o C++ escriben donde apunte r3 | **Al enlazar Rust con C++, `libgcc` delante** de sus bibliotecas; así no entran | Leído en el binario en la 7,1: con Rust delante gana la suya; con `libgcc` delante, la buena. **En el G5 (02-01-2027): sin ella, «Bus error» al dividir complejos; con ella, igual que Intel** | Nuestra | Rodeo, usado en R2 | 32 |
| C21 | `std::log`, `std::pow`, `std::floor` y demás con `long double` dan números equivocados en clang. 10.5 tiene dos variantes de cada función, de 64 y de 128 bits (`$LDBL128`): las cabeceras piden la buena, pero clang, cuando usa las suyas (`__builtin_logl`, que es lo que hace `<cmath>`), pide la de 64. También toca a `std::uniform_real_distribution` y las demás que llaman a `logl` | clang y su generador, corregidos: [parche](../cadena/parches/llvm-23-zz-sufijo-long-double.patch). GCC ya iba bien. Nunca declarar esas funciones a mano, sin `<math.h>` ni `<complex.h>` | [`pruebas/long_double`](../cadena/pruebas/long_double/): en el G5, 147 de 148 casos iguales a GCC bit a bit; el otro, `std::arg`, llama a otra función del sistema y acierta como un `double`. Con el clang de antes, la prueba se cierra. [`segunda-tanda-g5.txt`](../cadena/resultados/segunda-tanda-g5.txt). FlyWeb: 5 objetos de 30.285 pedían la de 64, ninguno en lo esencial | Nuestra | G5 | 32, clang |

## Application Enhancer, registros y señales

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| R1 | Un `if` toma la rama equivocada, en sitios sin relación. **Application Enhancer** (APE, de Unsanity) mete código en los programas con ventanas, y ese código cambia el registro `cr2` sin guardarlo | Nada nuestro usa `cr2`, `cr3` ni `cr4`: clang y Rust, de fábrica; GCC, con tres opciones; V8, comprobado. Lo vigila [`mira-cr.sh`](../cadena/pruebas/mira-cr.sh). PR [1456][1456], [1458][1458] y [1461][1461] | 17 caídas de `base_unittests`; con APE cargado, ahora pasan. Visto con `gdb`. FlyWeb. **Deducido:** que el código sea de APE, porque carga su marco; no hay pasada sin APE | Tercero | G5. Rust se probó con una imitación de APE | Quien lleve APE. Visto con la 2.6.1 |
| R2 | Memoria estropeada al azar. Al volver de un manejador de señales con `SA_SIGINFO`, si el hilo ha usado AltiVec, 10.5 borra la mitad alta de los registros de 64 bits y v0-v31 | `sa_handler`, sin `SA_SIGINFO`: recibe los mismos argumentos. [Parche](../v8/parches/darwin-ppc32-0002-senales-sin-siginfo.patch) | [`senales-contexto.c`](../v8/pruebas/senales-contexto.c): con la opción, casi un fallo por señal; sin ella, 0. 45 arranques, 3 millones de señales. V8 | Abierta | G5 | 32. Lo de la mitad alta, 970. En un G4, sin probar |
| R3 | Al parar por `CHECK()` no sale la pila: en PowerPC es `SIGTRAP` | `stack_trace.cc`, en los [parches de la base](../base-116/ppc/README.md) | FlyWeb | Nuestra | G5 | PowerPC |
| R4 | La pila sale mal: la dirección de vuelta está en el marco de quien llama | `stack_trace.cc`, [parches de la base](../base-116/ppc/README.md) | `StackTrace`. FlyWeb | Nuestra | G5 | PowerPC |
| R5 | Escribir un `float` costaba tres veces más según dónde cayera la pila: el hueco cruzaba una frontera de 32 bytes | [Hueco alineado](../v8/union-116/README.md#el-hueco-alineado). PR [1463][1463] | De 37-40 ns a 13. V8 | Nuestra | G5 | 970 |
| R6 | Leer lo que se acaba de guardar cuesta 9 ns más, y `ori r2,r2,0` no lo evita en el 970 | Tres `nop`. [`grupo970.c`](../v8/pruebas/grupo970.c) | V8 | Nuestra | G5 | 970 |

## Hilos, avisos y reloj

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| H1 | El bucle de mensajes no se entera de nada. 10.5 declara `EVFILT_MACHPORT`, pero contesta siempre `ENOTSUP`, y `kevent64` y `dispatch` son de 10.6 | [`puertos.c`](../base-116/ppc/leopard/puertos.c), [`kevent64.c`](../base-116/ppc/leopard/kevent64.c) y [`dispatch.c`](../base-116/ppc/leopard/dispatch.c). Antes de cerrar un `kqueue`, `flyweb_kevent64_forget` | 11 bloques, 41 pasadas de 41, 15.000 avisos cada una (`g5b3e-1`). FlyWeb. Cuesta dos cambios de hilo; **sin medir** en el navegador | Abierta | G5 | 10.5 |
| H2 | `mps_msgcount` dice que hay mensaje antes de que se pueda sacar | Intentar leer sin sitio, en `puertos.c` | Falló 2 de 26 veces **en la 7,1**. FlyWeb | Abierta | G5 (el arreglo) | Cualquier macOS |
| H3 | No se encuentran los puertos por su nombre: 10.5 solo deja recoger los que declaró `launchd` | [`servers/bootstrap.h`](../base-116/ppc/leopard/include/servers/bootstrap.h) registra los demás | `MachPortRendezvousServer`. FlyWeb | Abierta | G5 | 10.5 |
| H4 | **El reloj retrocedía 553 s cada 1.000 s.** La base de tiempos del G5 es 1.000.000.000 / 33.330.748, y multiplicar antes de dividir pasa de 64 bits | Dividir antes. Estaba en cinco sitios de Chromium | `TimeMacTest.MachTimeToMicrosecondsG5Timebase` (`g5b3k-3`). FlyWeb | Nuestra | G5 | PowerPC con esa base. La de un G4, sin mirar |
| H5 | `malloc: *** Non-aligned pointer being freed` al morir un hilo: 10.5 limpia las claves en orden y libera antes de llamar a los destructores de `thread_local` | `gcc-retoques.py`: libera dos vueltas después | Con el fallo, [`control-g5.txt`](../cadena/resultados/control-g5.txt); arreglado, [`lote6-g5.txt`](../cadena/resultados/lote6-g5.txt). El programa podía acabar «bien». Cadena | Nuestra | G5 | 10.5 |
| H6 | No hay atómicos de 64 bits. El cerrojo que los imita no vale entre procesos ni frente a accesos de otro tamaño | En memoria compartida, atómicos de 32 bits (`ipcz`, [base](../base-116/ppc/README.md)) | Mojo pasa. En V8, `atomics64-stress` falla **solo si se mezclan tamaños** sobre la misma memoria: 23 de 40, y ninguna con un solo tamaño ([resultado](../v8/union-116/resultados/cierre-pruebas.txt)) | Nuestra | G5 para Mojo. V8 con tamaños mezclados, sin resolver | 32 |
| H7 | El G5 enseña las escrituras en otro orden, y `seq_cst` no basta | Una barrera `lwsync` detrás. [`seguridad-0002`](../v8/union-116/README.md#la-10-frente-a-la-17) | [`orden-debil.cc`](../v8/union-116/pruebas/orden-debil.cc): 2 de 204 millones con `seq_cst`, 0 con la barrera. El fallo completo **no se ha reproducido**. V8 | Nuestra | G5 para el orden; que eso cause el fallo, deducido | PowerPC con más de un procesador |
| H8 | Un hilo pierde memoria («just leaking») o desborda una pila pequeña: 10.5 no crea el *pool* de Objective-C por su cuenta | Crear uno al preparar el hilo | `StartWithOptions_StackSize`. FlyWeb. Cuánto crece en el navegador, **sin medir** | Cerrada | G5 | 10.5 |
| H9 | Un diálogo no se cierra hasta mover el ratón | Un evento vacío después de `stopModalWithCode:` | `g5b3j-6`. FlyWeb | Cerrada | G5 | 10.5 |

## Memoria

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| M1 | Unas 50 caídas de PartitionAlloc: en big-endian el final de la lista libre es `~0` y solo se reconocía 0 | `partition_freelist_entry.h`, [base](../base-116/ppc/README.md) | `base_unittests`. FlyWeb | Nuestra | G5 | BE |
| M2 | 10.5 no avisa de que falta memoria | **Ninguna.** El nivel se queda en «normal» | FlyWeb | Cerrada | Sin resolver; medirlo antes de publicar | 10.5 |
| M3 | Con el montón dañado, `malloc` avisa y sigue | **Ninguna.** `MallocErrorAbort`, sin probar | `MacTerminateOnHeapCorruption`. FlyWeb | Abierta | Sin resolver | 32 |
| M4 | `posix_memalign` no existe | [`compat.c`](../v8/guiones/compat/compat.c), hasta 4.096 bytes | V8, Rust | Abierta | G5 | 10.5 |

## Ficheros y procesos

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| F1 | No se pueden mandar ficheros abiertos en un mensaje de Mach: `fileport` es de 10.6 | [`fileport.c`](../base-116/ppc/leopard/fileport.c): un hilo y un socket Unix. **Si quien envía termina antes, se pierde.** El hijo elige la ruta del socket: por cerrar antes de abrir webs | `prueba` y Mojo. FlyWeb | Abierta | G5 | 10.5 |
| F2 | Las fechas de después de 2038 no caben: `time_t` es de 32 bits | `base/time/time64_leopard.h`. En FlyFUSE se enseña la última posible | 78.390 fechas comparadas en la 7,1. FlyWeb, FlyFUSE | Abierta | Compilado y probado en la 7,1 | 32 |
| F3 | Excluir de las copias da -54 | Escribir el atributo | `BackupUtil`. FlyWeb | Cerrada | G5 | 10.5 |
| F4† | **No hay zona protegida.** 10.5 solo da `sandbox_init`, con otro lenguaje | [`zona.c`][zona.c] falla siempre: con ella puesta, el hijo no arranca. Faltan los perfiles | FlyWeb, con `--no-sandbox` | Cerrada | **Sin resolver.** Obligatorio antes de abrir webs de fuera | 10.5 |
| F5 | Datos equivocados **sin error** al escribir en USB más de 128 KB de una vez | Limitar cada transferencia a lo que dice el controlador (`DKIOCGETMAXSEGMENTCOUNT…`), en [`flyio.c`](../FlyFUSE/comun/flyio.c) | 1.000 MB y 1.500 ficheros por formato, iguales. FlyFUSE | Abierta | G5 | 10.5; sin separar si es del sistema o de ese controlador |
| F6 | Disco lento: `/dev/diskN` va en trozos de 4 KB | `/dev/rdiskN` con caché propia, en `flyio.c` | De 20-27 a 66-75 MB/s. FlyFUSE | Abierta | G5 | 10.5 |
| F7 | Quedan carpetas en `/Volumes`: DiskArbitration crea su `.Trashes` antes de que FUSE acabe de montar | Esperar a que esté montado, en [`sistema/`](../FlyFUSE/sistema/) | FlyFUSE 0.1.1 | Cerrada | G5 | 10.5 |
| F8 | La expulsión da error: el Mac espera 30 s y la memoria USB tardaba más | Juntar escrituras y poner seguidos los ficheros | De 44 a unos 3 s. FlyFUSE | Cerrada | G5 | 10.5 |
| F9 | La Utilidad de Discos esconde el formato, o se queda colgada | `FSFormatInteractive` verdadero, y guiones con `bash -p`, porque la llama un programa setuid | [FlyFUSE](../FlyFUSE/README.md#formatear-y-verificar) 0.4.5 | Cerrada | G5 | 10.5 |
| F10 | El disco se repara solo en cada montaje | `fsck … -q` contesta siempre bien; decide el montador | FlyFUSE | Cerrada | G5 | 10.5 |
| F11 | Dónde van los *kext*: 10.5 no pide firma y no existe `/Library/Extensions` | El servicio carga el suyo; **si falla, deja pasar** | [Sentinel](../Sentinel/README.md) | Abierta | G5 | 10.5 |
| F12 | Los nombres con tilde salen duplicados o raros en Windows: el Mac los da descompuestos | Guardarlos compuestos, en `libexfat/macname.c` | FlyFUSE 0.2 | Abierta | G5 | Cualquier macOS |
| F13 | El disco no se monta solo: DiskArbitration solo mira en `/System/Library/Filesystems` | Instalar allí el `.fs`, con la forma de los de Apple | FlyFUSE | Cerrada | G5 | 10.5 |

Se quedan sin función, porque 10.5 no da el dato: aviso de calor, perfilador por muestreo, guardas de descriptores y saber qué proceso hay al otro lado de un socket Unix.

## Red y certificados

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| N1 | El sistema no habla con servidores actuales: su OpenSSL es la 0.9.7 y solo tiene SMB1 | Llevar la criptografía propia: BoringSSL, libsmb2 7.0.0 | BoringSSL: 1.316 y 339, todas. FlyShare con SMB 3.1.1. FlyWeb, [FlyShare](../SMB/README.md) | Abierta | G5. Falta un NAS de verdad con la 0.2 | 10.5 |
| N2 | La `Security` de 10.5 no tiene las funciones modernas | [`seguridad.c`](../base-116/ppc/leopard/seguridad.c), sobre llaveros y CSSM | Pruebas de red. FlyWeb | Cerrada en parte | G5 | 10.5 |
| N3 | No se importan claves ECDSA en el llavero | **Ninguna.** Un certificado de cliente así no servirá | 3 de `SSLPlatformKeyMacTest`. FlyWeb | Cerrada | Sin resolver | 10.5 |
| N4 | `SecPolicyCreateSSL` con nombre de servidor: no consta que 10.5 copie el nombre | Devuelve `NULL`; el nombre lo comprueba quien llama | FlyWeb | Cerrada | Deducido | 10.5 |
| N5 | No se puede leer la configuración de DNS | La del sistema. DNS seguro, por mirar | FlyWeb | Cerrada | Sin resolver | 10.5 |
| N6 | Direcciones con `%XX` rechazadas; QUIC escribía etiquetas y acuses al revés | Big-endian: `url_canon_host.cc`, `quic_framer.cc` y otros, en la [base](../base-116/ppc/README.md) | `g5b3l-11`: 5.314 de 5.314. FlyWeb | Nuestra | G5 | BE |

## Objective-C

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| O1 | **Fallos en sitios sin relación.** En el Objective-C de 32 bits cada clase lleva fijo el sitio de sus variables: si la madre esconde alguna, la hija escribe encima. Nueve clases de Chromium, entre ellas la vista de la página | Declararlas en la cabecera. [`revisa-clases.py`](../cadena/arc/revisa-clases.py) lo busca al enlazar y `revisa-clases.o`, al arrancar | `pisa-sin-revisar` lo reproduce. En el G5, 95 clases bien en el lote 5. FlyWeb. **Falta repetirlo con las clases de Brave** | Abierta | G5 | 32 |
| O2 | `NSThemeFrame` y `NSNextStepFrame` miden más de lo que declara Chromium | Relleno | Solo se ve en el G5: paso `clases`, bien desde el lote 5. FlyWeb | Cerrada | G5 | 10.5 y 32 |
| O3 | 10.5 no tiene ARC ni `__weak` | [`arc.m`](../cadena/arc/arc.m). Sin `__weak` para bloques ni `NSProxy`. Al soltar la última referencia, mirar la cuenta otra vez con la tabla cerrada **aunque ya no haya débiles**: otro hilo pudo cogerlo por una que ya no está | 25 casos; 33 millones de objetos entre hilos; `carrera` fuerza ese orden: 20 de 20, y con la biblioteca de antes, 20 destruidos. [ARC](../cadena/pruebas/arc/README.md) | Abierta | G5 | 32 |
| O4† | Un método que 10.5 no tiene solo da un aviso al compilar y falla al usarse | `-Wobjc-method-access` y escribir el método en [`appkit.m`][appkit.m] o [`leopard-objc.m`][leopard-objc.m] | 42 en 311 ficheros. FlyWeb. Falta con los de Brave | Cerrada | G5 lo que usan las páginas y las pruebas de `ui_base`; el resto, compilado | 10.5 |
| O5 | `@throw` no libera objetos ni llama a los destructores de C++ | Capturarlo en la frontera con Cocoa | [ARC](../cadena/pruebas/arc/README.md) | Abierta | G5 (la conducta); sin arreglo | 32 |
| O6† | No hay objetos asociados | `appkit.m` intercepta `-[NSObject dealloc]` | FlyWeb | Abierta | Compilado: sin prueba propia | 10.5 |
| O7 | Cocoa de 64 bits no arranca en Sorbet: a su `libsqlite3` le falta la parte ppc64 | [`libsqlite3/`](../libsqlite3/README.md) la añade | Cocoa en 64 bits arranca; reinicio limpio | Sorbet | G5, **64 bits probado** | Sorbet |
| O8 | «Class … is implemented in both»: dos clases con el mismo nombre en un proceso, por enlazar la misma biblioteca de Objective-C en el programa y en sus bibliotecas. 10.5 se queda con la última que carga, y cada copia de ARC lleva su propia tabla de `__weak`: leído en el código, podría perder memoria o la protección entre hilos | **Una sola copia por proceso**, y sin `-ObjC` en los demás. [`lote.sh`](../base-116/ppc/lote.sh) no empaqueta si hay dos | `g5b5-7`: ningún aviso. El daño **no se ha visto**. [Detalle](../base-116/ppc/README.md#una-sola-copia-de-arc-por-proceso). FlyWeb. Falta con FlyWeb entera | Nuestra y abierta | G5 | 10.5; lo de ARC, 32 |

## Ventanas, letras, sonido, vídeo y gráficos

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| V1 | El programa se cierra al leer un color: `redComponent` lanza una excepción si no es RGB calibrado o de dispositivo | Leer con `getComponents:`, en [`appkit.m`][appkit.m] | Lote 1 de `content_shell`. FlyWeb | Cerrada | G5 | 10.5 |
| V2† | 10.5 no tiene fases de la rueda, Retina, aspecto oscuro, varios elementos en el portapapeles, vigilantes de eventos ni el arrastre moderno | `appkit.m`. Lista y límites, en [PANTALLA.md][pantalla] | FlyWeb | Cerrada | G5: el portapapeles y los datos que se arrastran, con pruebas. Lo demás, compilado | 10.5 |
| V3† | Sin pantalla completa ni VoiceOver. Las ventanas tapadas siguen dibujando | **Ninguna** | FlyWeb | Cerrada | Sin resolver | 10.5 |
| V4† | Campo de contraseña: no consta que AppKit llame a `inputContext` | Comprobarlo en el G5 | FlyWeb | Cerrada | **Sin resolver** | 10.5 |
| V5 | Iconos en blanco: Leopard no entiende PNG dentro de un `.icns` | Solo los tipos clásicos: [`hacer-icns.py`](../SMB/recursos/hacer-icns.py) | Sentinel 0.4.1, FlyShare | Cerrada | G5 | 10.5 |
| V6† | Las letras de una web salen rotas o en Lucida Grande: CoreText de 10.5 no lee bien una letra que solo está en memoria. Por ATS salen, pero pasan por código de Apple sin parches desde 2011 | **FreeType, nunca ATS ni CoreText**: [parche de Skia](../base-116/ppc/parches/skia-leopard.patch). Sin ajuste a la rejilla y, sin subpíxeles, en grises; si no, salen con bordes de color | `letras.html`, 17 de 17 (`g5b5-20` y `22`). Las letras se sueltan al cerrar la página. **Sin probar:** las de dentro de un PDF e imprimir. FlyWeb | Cerrada | G5 las webs; los PDF, compilado | 10.5 |
| V7 | Se cae al dar nombre a una letra: `CTFontCopyLocalizedName` no toca el idioma | Iniciar el puntero | Lote 4. FlyWeb | Cerrada | G5 | 10.5 |
| V8 | Todo el texto entre Chromium y Cocoa salía cambiado: pedía UTF-16 en little-endian | `sys_string_conversions_mac.mm`, [base](../base-116/ppc/README.md) | `SysStrings`. FlyWeb | Nuestra | G5 | BE |
| V9 | Tonos falsos en la web: Blink lee los `Float32Array` como números del procesador, y en nuestra V8 van en little-endian | `typed_array_byte_order.h` | `extensa.html`, lote 4. FlyWeb | Nuestra | G5 | BE |
| V10 | Sin VideoToolbox, AVFoundation ni CoreMedia; decodificadores en C, sin AltiVec | C genérico | VP8, VP9, AV1, H.264, WAV, FLAC, Opus y AAC pasan en `extensa.html`; `media`, 6.509 de 6.554. Codificar AV1 falla. Velocidad con vídeo de tamaño normal, **sin medir**. FlyWeb | Cerrada y nuestra | G5 | 10.5 |
| V11† | `IOSurface` es de 10.6 | [`iosurface.c`][iosurface.c], con memoria de Mach | FlyWeb. Falta la prueba con dos procesos. Las de vídeo con GL, que la piden, fallan | Cerrada | Compilado. Que las páginas de prueba pasen por ella, sin confirmar | 10.5 |
| V12 | Colores cambiados o rellenos transparentes: Skia y `skcms` leían un píxel dentro de un número más ancho, o daban la vuelta a los perfiles de color siempre | El formato dice el orden en memoria. [Parche](../base-116/ppc/parches/skia-leopard.patch); casos, en [PANTALLA.md][pantalla] | `basica` 21 de 21 y `extensa` 42 de 42. `skia`, 55 de 56: la otra, `NSImageRepToSkBitmap`, se atribuye a 10.5. Los trozos de un píxel de `drawImageLattice`, corregidos **sin prueba**. FlyWeb | Nuestra | G5 | BE |
| V13† | Sin WebGL: las gráficas del G5 dan OpenGL 2.0 | Dibujar por software | FlyWeb | Cerrada | Sin resolver | La gráfica de cada Mac |
| V14 | Se cae al arrastrar texto, en `-[NSPasteboard setData:forType:]`: 10.5 exige declarar antes el tipo | `declareTypes:owner:` o `addTypes:owner:` antes de escribir; lo hace [`appkit.m`][appkit.m] | `OSExchangeDataTest` y `ClipboardMacTest`; `ui_base`, 869 de 869 (`g5b5-22`). FlyWeb | Cerrada | G5 | 10.5 |
| V15 | El programa se cierra al abrir la salida de sonido: 10.5 no da la distribución de canales y el tamaño quedaba sin iniciar | Mirar si la llamada falla y usar los canales del formato: `audio_manager_mac.cc`, [parche](../base-116/ppc/parches/media-leopard.patch) | Caía en `g5b5-6b`; en los lotes siguientes, ya no. FlyWeb | Cerrada | G5 | 10.5 |
| V16 | AppKit lee al revés los colores de una imagen que se le da en B, G, R, A. Parece que 10.5 no mira el orden de bytes declarado | Darle los píxeles en R, G, B, A: `skia_utils_mac.mm` | `g5b5-15-icc`. La causa es deducida. FlyWeb | Cerrada | G5 | 10.5 y BE |

## USB y ratón

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| U1 | No hay identificador por aparato (`IORegistryEntryGetRegistryEntryID`, 10.6) | La función de la capa falla siempre: sin WebUSB, WebHID ni Serial | FlyWeb | Abierta | Sin resolver | 10.5 |
| U2 | `CGEventCreateScrollWheelEvent` no está en Tiger | Enlace débil y otro camino | [RatonG5](../RatonG5/README.md) | Cerrada | Compilado: Tiger y G4, sin probar | 10.4 |

Los fallos de discos USB están en «Ficheros y procesos» (F5, F6 y F8).

## Base de datos

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| D1 | IndexedDB daba por dañado lo que acababa de escribir: `crc32c` llevaba el orden de bytes fijado a mano para Intel | Corregir la definición; también en `snappy`, `flac` y `libsrtp` | `leveldb_unittests`, 221 de 221 (lote 4). FlyWeb | Nuestra | G5 | BE |
| D2 | La caché de disco no se abría: un mapa se marcaba por palabras y se borraba por bytes | `block_files.cc`, [base](../base-116/ppc/README.md) | Red. FlyWeb. Una caché copiada de un Intel no se abre (42 pruebas): se descarta | Nuestra | G5 | BE |

La `libsqlite3` de Sorbet es el punto O7.

## Orden de los bytes (big-endian)

Lo peligroso es lo que **compila y no avisa**.

| N.º | Síntoma y causa | Solución | Prueba y dónde se vio | Parte | Estado | Alcance |
|---|---|---|---|---|---|---|
| B1 | Un número escrito con un tamaño y leído con otro: `Pickle`, trazas, Base64, enteros de BoringSSL | Leer con el tamaño justo; parches por tema en la [base](../base-116/ppc/README.md) | `base_unittests`, `crypto`. FlyWeb | Nuestra | G5 | BE |
| B2 | El navegador no arranca: Mojo leía 4 bytes de un número de 8 y todos los canales acababan en el mismo | `ipcz_driver/invitation.cc` | Mojo, 1.321 de 1.321. FlyWeb | Nuestra | G5 | BE |
| B3 | El orden fijado en la compilación (`WORDS_BIGENDIAN`…) está puesto para Intel o no está | Buscarlo en cada biblioteca (D1) | FlyWeb | Nuestra | G5 | BE |
| B4 | **Safe Browsing no habría protegido:** la lista de webs peligrosas se descomprimía mal | `v4_rice.cc` | 185 de 185 (`g5b5-22`). Con la lista de verdad, sin probar. FlyWeb | Nuestra | G5 | BE |
| B5† | Índices de los `.pak`, medidas de MP4, WebP y WAV, y booleanos de Mojo en JavaScript | [PANTALLA.md][pantalla] | `ui_base`, 869 de 869, y `media`, 6.509 de 6.554. **Mojo en JavaScript, sin probar.** FlyWeb | Nuestra | G5, salvo Mojo en JavaScript | BE |
| B6 | La guarda de Perfetto contra big-endian no salta: faltan unos paréntesis | Corregida | Leído, sin sus pruebas. FlyWeb | Nuestra | Compilado | BE |
| B7 | Las webs esperan los *typed arrays* en little-endian | Opción de V8, [`typed-arrays-0001`](../v8/README.md#lo-nuestro). Quien los lea en C++ tiene que darles la vuelta | [`typed-arrays-le.js`](../v8/pruebas/typed-arrays-le.js): todas. V8 | Nuestra | G5 | BE |
| B8 | NTFS y exFAT, en los dos sentidos | Ya lo hacían bien los originales | Imágenes hechas en el G5 y en un Mac actual, 18 de 18. FlyFUSE | Nuestra | G5 | BE |
| B9 | El vídeo VP9 cuyo tamaño no es múltiplo del bloque da error al descodificar: libvpx borra los bytes de fuera de la imagen desplazando un entero, y en big-endian borra los de dentro | `vp9_detokenize.c`, [parche](../base-116/ppc/parches/codecs-big-endian.patch) | `HD_VP9_WebM` y `bear-vp9-i422`: fallaban y pasan (`g5b5-18-vp9`). FlyWeb | Nuestra | G5 | BE |
| B10 | **Un dato generado en el Intel al compilar** sale en su orden de bytes. ICU rechazaba la tabla de caracteres y un emoji o un ideograma tiraba la página | Que el generador le dé la vuelta: [parche](../base-116/ppc/parches/blink-big-endian.patch). Buscar todo programa que corre en la compilación y escribe binario | `extensa.html`, con emojis y chino (`g5b5-11`). FlyWeb | Nuestra | G5 | BE, si se compila en otro procesador |

## Qué costó más en cada programa

«Costó» se mide con lo que consta: pasadas en el G5, PR y cambios. **Las horas de trabajo no están apuntadas**, así que no se dan.

| Programa | Lo que más costó | Datos que constan |
|---|---|---|
| **FlyWeb**, base y red | Primero, los fallos de big-endian que no avisan. Después, los avisos del núcleo (H1) y separar lo propio de lo que también falla en Intel | `base`: cuatro vueltas, de 62 fallos y 75 caídas a 5 asumidos. Mojo: tres, de 135 caídas a ninguna. Red: de 382 fallos, 40 caídas y 5 plazos a 273, todos con causa. [PR 1453][1453], 25 commits |
| **FlyWeb**, ventanas y dibujo | Variables de Cocoa pisadas (O1), lo que AppKit no tiene y los fallos de bytes en color, letras y vídeo | Abre una página local desde el segundo lote. Compilación completa del 2-1-2027: `basica` 21 de 21, `extensa` 42 de 42 y 21.927 de 22.087 pruebas de unidades. PR [1464][1464], [1468][1468], [1471][1471] y [1472][1472]. **Ninguna web de fuera todavía** |
| **V8** | El 970 y los 32 bits: `bool` (C3), `SA_SIGINFO` (R2), orden de las escrituras (H7), hueco de la pila (R5) | De 6.921 a 6.989 pruebas de `mjsunit`. test262, igual que Intel prueba a prueba. El hueco de la pila necesitó cuatro lotes, del 73 al 76 |
| **Rust** | El paso por registros de un solo `double` (C11) y quitar MacPorts | R1, 100 de 100 con los dos compiladores. Tres PR: [1442][1442], [1461][1461] y 1462. Intentos previos: no constan |
| **Cadena** | Fallos de los propios compiladores: quince corregidos: tres en GCC y tres en sus bibliotecas, seis en clang y sus herramientas, dos en `ld` y uno en nuestra ARC | Trece PR en tres días |
| **FlyFUSE** | La conducta no escrita de Leopard con los discos: F5, F7, F8, F9 y F10 | 16 PR, del 18 al 31-12-2026, de la 0.1 a la 0.7 |
| **Sentinel** | El *kext* y el aviso, sin dejar el Mac sin red. En las PR, lo que se repitió fue reinstalar y desinstalar | Ocho PR, de la 0.1 a la 0.4.1. Las pasadas fallidas no constan |
| **FlyShare** | Montar en el Finder servidores que no dan el espacio libre | Cinco PR, de la 0.1 a la 0.2.2. Falta la prueba con un NAS de verdad |
| **RatonG5** | No consta. El README insiste en no dejar al usuario sin ratón: vuelta atrás sola a los 15 s | Versión 0.4. Sin datos de pasadas |
| **libsqlite3** | Encontrar la causa: Cocoa de 64 bits moría por una biblioteca que no parece suya | Una PR, la 1349; las demás solo la publican |

**Los cuatro problemas que más se repiten entre programas:** el orden de los bytes, cómo se pasan los datos entre compiladores (`bool`, `double`, complejos, variables de clases), los avisos del núcleo que 10.5 no tiene, y Application Enhancer.

## Dudas abiertas

- De las 22.087 pruebas de unidades de FlyWeb (dibujo, sonido y ventanas), 160 no pasan. Las causas conocidas están en [PANTALLA.md][pantalla]; algunas son deducidas.
- «Objetos y texto» es un 15 % más lento en la V8 nueva, y JSON va peor con JIT que sin optimizar. Sin explicar.

[1442]: https://github.com/lamosquita-net/softmac/pull/1442
[1453]: https://github.com/lamosquita-net/softmac/pull/1453
[1456]: https://github.com/lamosquita-net/softmac/pull/1456
[1458]: https://github.com/lamosquita-net/softmac/pull/1458
[1461]: https://github.com/lamosquita-net/softmac/pull/1461
[1463]: https://github.com/lamosquita-net/softmac/pull/1463
[1464]: https://github.com/lamosquita-net/softmac/pull/1464
[1468]: https://github.com/lamosquita-net/softmac/pull/1468
[1471]: https://github.com/lamosquita-net/softmac/pull/1471
[1472]: https://github.com/lamosquita-net/softmac/pull/1472
[pantalla]: ../base-116/ppc/PANTALLA.md
[appkit.m]: ../base-116/ppc/leopard/appkit.m
[leopard-objc.m]: ../base-116/ppc/leopard/leopard-objc.m
[iosurface.c]: ../base-116/ppc/leopard/iosurface.c
[zona.c]: ../base-116/ppc/leopard/zona.c
