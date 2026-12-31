# Rust para Leopard en PowerPC, hecho en la 7,1

Rust 1.100.1 con LLVM 22.1.8, que funciona en la MacPro7,1 y produce código para el G5. Es la prueba R1 de
[`g5-plan.md`](../../FlyWeb/docs/g5-plan.md) §6.6. El G5 no compila ni enlaza nada.

**Resultado (31-12-2026): R1 se da por buena.** En el G5, 100 pasadas de 100 iguales a Intel, byte a byte, con el C++ de GCC y con el de clang; ninguna
queja de `malloc`; el error de Rust a propósito cierra el proceso; los programas solo dependen de `libSystem` y no llevan rutas de la 7,1.
Salida en [`resultados/r1-g5.txt`](resultados/r1-g5.txt).

## Cómo se hace
Hace falta la cadena de [`PowerPC/cadena`](../cadena/README.md) (`G5`; si no se dice, `~/proyectos/softmac/temp/g5-cadena-desde-cero-3`).

```bash
./montar.sh
```
```bash
pruebas/r1/compilar.sh ~/proyectos/softmac/temp/g5-rust/lote
```

Con 24 hilos tarda unos 20 minutos: LLVM 9 y medio, Rust 8. Trabaja en `G5RUST` (`temp/g5-rust`), pide unos 14 GB y no instala nada en el sistema.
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
| `parches/cxx-0001-bool-de-4-bytes.patch` | El `bool` de C++ ocupa 4 bytes en este PowerPC y el de Rust, 1. Abajo |
| `capa/leopard.cc` | Las tres funciones que a Leopard le faltan en esta prueba: `dirfd`, `posix_memalign` y `pthread_setname_np`. Otra pieza puede pedir más: se ve al enlazar |

## El `bool`, importante para la 3.x
- **Por valor**, en un argumento o un resultado, viaja en un registro: funciona.
- **Dentro de una estructura compartida o de `Result<bool>`**, el parche usa en C++ `rust::bool_de_1_byte`, que se comporta como un `bool`.
- **`&mut bool`, `Vec<bool>`, `&[bool]`**: no compilan para el G5, a propósito. Hay que cambiar el puente.
- **Fuera de `cxx`** (`extern "C"` a mano, o cabeceras de `cbindgen` y `bindgen`) nadie avisa: hay que mirarlo.

En las carpetas revisadas de Chromium 156, 31 puentes usan `bool` y 12 lo llevan en memoria: 9 en estructuras, que el parche resuelve, y 3 con
`&mut bool`, que hay que cambiar. Uno de esos tres es de pruebas; los otros son `child_process_security_policy_impl.rs` y `xml_ffi.rs`.

La otra salida sería que todo FlyWeb usara `bool` de 1 byte. GCC tiene `-mone-byte-bool`; clang no, y habría que recompilar `libstdc++`.
Quitaría de raíz esta clase de fallos, también los del código generado de V8, pero cambia la forma de hablar con el sistema. **Lo decide ARQUITECTURA.**

## Otras cosas que conviene saber
- **Uniones con un solo decimal** (`union { double d; }`) por valor: GCC las pasa en registros enteros y clang en uno de decimales. **No coinciden
  entre ellos**, así que no deben cruzar entre ficheros de GCC y de clang. Rust sigue a GCC.
- `posix_memalign` llega a 4096 bytes de alineación; por encima dice que no hay memoria.
- Los parches de Rust son para 1.100.1. Para otra base hay que pasarlos a su revisión (R3 y R4).
- Con `panic = "abort"`, un error de Rust cierra el proceso (salida 134) y deja informe en CrashReporter. Sin probar: el Rust que desenrolla la
  pila, y las trazas con `RUST_BACKTRACE=1`, donde el autor avisa de caídas.

## La prueba R1
`pruebas/r1/`: una biblioteca en Rust y un programa en C++ que se llaman en los dos sentidos. Se compila tres veces: Intel, G5 con el C++ de GCC y
G5 con el de clang. La salida del G5 tiene que ser igual a la de Intel, byte a byte.

Cubre estructuras por valor, textos, listas y errores con `cxx`; `bool`; JSON, SHA-256 y enteros de 64 y 128 bits; ocho hilos que nacen y mueren con
variables propias en los dos idiomas; lo mismo con otro hilo usando AltiVec y llegando señales sin `SA_SIGINFO`; y un error de Rust a propósito.
