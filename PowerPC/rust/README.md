# Rust para Leopard en PowerPC, hecho en la 7,1

Rust 1.100.1 con LLVM 22.1.8, que funciona en la MacPro7,1 y produce código para el G5. Es la prueba R1 de
[`g5-plan.md`](../../FlyWeb/docs/g5-plan.md) §6.6. El G5 no compila ni enlaza nada.

**Resultado (31-12-2026): R1 se da por buena.** En el G5, 100 pasadas de 100 iguales a Intel, byte a byte, con el C++ de GCC y con el de clang; ninguna
queja de `malloc`; el error de Rust a propósito cierra el proceso; los programas solo dependen de `libSystem` y no llevan rutas de la 7,1.
Salida en [`resultados/r1-g5.txt`](resultados/r1-g5.txt).
Repetida el mismo día con la cadena definitiva, sin el parche de `cxx` y con los casos nuevos de `bool`: otra vez 100 de 100 con los dos compiladores
([`definitiva-g5.txt`](../cadena/resultados/definitiva-g5.txt)).

## Cómo se hace
Hace falta la cadena de [`PowerPC/cadena`](../cadena/README.md) (`G5`; si no se dice, `~/proyectos/softmac/temp/g5-cadena-definitiva`).

```bash
./montar.sh
```
```bash
pruebas/r1/compilar.sh ~/proyectos/softmac/temp/g5-rust-sin-cr2/lote
```

Con 24 hilos tarda unos 20 minutos: LLVM 9 y medio, Rust 8. Trabaja en `G5RUST` (`temp/g5-rust-sin-cr2`; el `temp/g5-rust` de antes usa cr2-cr4 y no vale), pide unos 14 GB y no instala nada en el sistema.
Baja solo fuentes con su suma: Rust de rust-lang.org, LLVM de su proyecto, los parches de
[`rust-darwin-ppc`](https://github.com/cmstuberg/rust-darwin-ppc) (los de LLVM ya vienen con la cadena) y las cajas de crates.io. Ningún binario
de terceros.

**De arranque vale solo el Rust oficial 1.99.0**, el que fija la 1.100.1. El de Chromium 156 es del 9-9-2026 y le falta `mem_conjure_zst`.
Además trae las fuentes del compilador, y `x.py` las enlaza encima de las nuestras.

## Lo que hemos cambiado
| Fichero | Para qué |
|---|---|
| `parches/rust-0001-sin-macports.patch` | El original enlaza con GCC y otras bibliotecas de MacPorts. Aquí el enlace lo hace siempre nuestro `g++`, con un único desenrollador, el de GCC, estático |
| `parches/rust-0002-un-solo-decimal-en-fpr.patch` | **Fallo del original.** `struct { double a; }` va en un registro de decimales; Rust lo buscaba en los enteros. Leía basura sin avisar |
| `parches/adblock-0001-mas-de-nueve-argumentos.patch` | Fallo de `adblock` 0.7.9, también en Intel. Está en el [README de R2](pruebas/r2/README.md) |
| `parches/cxx-0001-bool-de-4-bytes.patch` | **En desuso.** Era para el `bool` de C++ de 4 bytes. Abajo |
| `capa/leopard.cc` | Las tres funciones que a Leopard le faltan en esta prueba: `dirfd`, `posix_memalign` y `pthread_setname_np`. Otra pieza puede pedir más: se ve al enlazar |

## El `bool`
Con la [cadena definitiva](../cadena/README.md) el `bool` de C++ ocupa 1 byte, como el de Rust. R1 se compila con el `cxx` de crates.io, **sin tocar**, y cubre
además lo que antes era imposible: `&mut bool`, `Vec<bool>`, `&[bool]` y estructuras con `bool` en `extern "C"` a mano, por puntero y por valor.
Los puentes de Chromium no hay que cambiarlos.

`parches/cxx-0001-bool-de-4-bytes.patch` ya no se usa. Se queda hasta que `d8` pase con el `bool` de 1 byte (paso 3 del plan); después sobra.

## cr2, cr3 y cr4
Application Enhancer pisa cr2 en los programas con ventanas (está contado en el [README de la cadena](../cadena/README.md)), así que el código de Rust
tampoco los usa: ni el nuestro ni la biblioteca estándar. `montar.sh` pone en el LLVM 22 de Rust los dos parches que ya lleva clang, los mismos ficheros: el de
cr2-cr4 y el del acarreo, cuyo fallo también estaba en la versión 22. Al acabar mira todas las bibliotecas de Rust para el G5 con `mira-cr.sh`.

- `pruebas/cr/compilar.sh` hace el lote del G5: cambia cr2 por debajo, como APE, y mira que Rust devuelva intactos los tres. Con
  `ANTES=carpeta de un Rust sin los parches` añade el control, que tiene que fallar.
- En el G5 pasa, y el control se rompe ordenando una lista ([`cr-rust-g5.txt`](resultados/cr-rust-g5.txt)). R1 entera también pasa: 100 de 100 con GCC y con clang.
- Las 19 bibliotecas con código no los usan; antes, 13 sí. El código crece un 0,6 % (355.322 instrucciones → 357.488). En un programa quedan solo las cuatro
  funciones de `libgcc_eh`, que no usan cr2.
- Recompilar LLVM y Rust: 15 minutos con 24 hilos y unos 3,6 GB nuevos.
- Lo compilado con el Rust anterior hay que volver a compilarlo para enlazarlo en FlyWeb.
- **Al enlazar con C++, `libgcc` delante de las bibliotecas de Rust** (`"$(powerpc-apple-darwin9-gcc -print-libgcc-file-name)"`). Rust trae sus `__muldc3`, `__divdc3`, `__mulsc3`
  y `__divsc3`, que devuelven por memoria lo que GCC y clang esperan en r3-r6: llamadas desde C++ escriben en la dirección que haya en r3. Comprobado en el
  G5 con la prueba R2: sin `libgcc` delante, «Bus error» al dividir complejos. Hoy no afecta a nada: FlyWeb todavía no lleva Rust.
- **`clock_gettime` tiene que conocer el reloj 8** (`CLOCK_UPTIME_RAW`): lo pide `Instant::now`, y si la capa de 10.5 responde error, Rust se cierra. Lo pone
  `PowerPC/v8/guiones/compat/compat.c`.
- **Para la base 156 (R4): pasar Rust al LLVM 23 de clang**, y mantener uno solo. Rust 1.100.1 trae de origen el 23.1.5. Cambia todo el generador de código, así
  que hay que repetir R1.

## Otras cosas que conviene saber
- **Uniones con un solo decimal** (`union { double d; }`) por valor: GCC las pasa en registros enteros y clang en uno de decimales. **No coinciden
  entre ellos**, así que no deben cruzar entre ficheros de GCC y de clang. Rust sigue a GCC.
- `posix_memalign` llega a 4096 bytes de alineación; por encima dice que no hay memoria.
- Los parches de Rust son para 1.100.1. Para otra base hay que pasarlos a su revisión (R3 y R4).
- Con `panic = "abort"`, un error de Rust cierra el proceso (salida 134) y deja informe en CrashReporter. Sin probar: el Rust que desenrolla la
  pila, y las trazas con `RUST_BACKTRACE=1`, donde el autor avisa de caídas.

## La prueba R2
El bloqueador de la 1.15.2 unido a C++ como en FlyWeb. En el G5, igual que en Intel en 343.039 peticiones: [`pruebas/r2/`](pruebas/r2/README.md).

## La prueba R1
`pruebas/r1/`: una biblioteca en Rust y un programa en C++ que se llaman en los dos sentidos. Se compila tres veces: Intel, G5 con el C++ de GCC y
G5 con el de clang. La salida del G5 tiene que ser igual a la de Intel, byte a byte.

Cubre estructuras por valor, textos, listas y errores con `cxx`; `bool`; JSON, SHA-256 y enteros de 64 y 128 bits; ocho hilos que nacen y mueren con
variables propias en los dos idiomas; lo mismo con otro hilo usando AltiVec y llegando señales sin `SA_SIGINFO`; y un error de Rust a propósito.
