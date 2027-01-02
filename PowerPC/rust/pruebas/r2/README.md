# R2: el bloqueador de la 1.15.2 en el G5

`adblock` 0.7.9 (el de brave-core 1.57.64, mismo commit que fija su DEPS), compilado con nuestro Rust y unido a C++ por `components/adblock_rust_ffi`,
como en FlyWeb. El G5 tiene que dar lo mismo que Intel con la misma entrada, petición a petición.

**Resultado (02-01-2027): R2 se da por buena.** En el G5, las 343.039 peticiones salen igual que en Intel, y también todo lo demás que se compara.
Ninguna queja de `malloc`. Salida en [`r2-g5.txt`](../../resultados/r2-g5.txt). Falta verlo dentro de FlyWeb.

## Cómo se hace
```bash
R2=carpeta pruebas/r2/compilar.sh carpeta/lote/r2
```
`entrada.py` prepara antes la entrada con las listas publicadas (release `shields`) y el banco de peticiones de adblock-rust. El programa sale en dos versiones:
`r2` (`panic=abort`) y `r2-desenrolla` (`panic=unwind`, lo que pone GN con un Rust ya hecho). `r2-sin-libgcc` es el control de C20.

## Qué se compara
- Peticiones con los dos motores (por defecto y adicional), la CSP, lo que se oculta e inyecta en 3.860 sitios y 29.522 nombres de clase.
- Los `.dat`, memoria, tiempos, errores de Rust a propósito y números complejos en C++.

## Los `.dat`
**Valen entre las dos máquinas**: los crudos del G5 y de Intel son iguales byte a byte, y cada una lee bien los de la otra, también los comprimidos. No hay que
generarlos en el G5. La 1.15.2 carga siempre las listas en texto, así que de momento no los usa. Los comprimidos cambian en cada pasada, también en Intel.
Un motor leído de un `.dat` da 93 respuestas distintas de 228.691 frente al cargado en texto, las mismas en las dos máquinas.

## Memoria y tiempo
| | G5 | Intel (7,1) |
|---|---|---|
| Cargar la lista por defecto | 3,2 s | 0,7 s |
| Cargar la adicional | 0,6 s | 0,15 s |
| Los dos motores con sus recursos, en `malloc` | 70 MB | sin medir |
| Residente después de cargar | 336 MB | 137 MB |
| Una petición (cuatro consultas) | 192 µs | 37 µs |

En el G5 el residente sube al cargar y no baja, aunque `malloc` solo tenga 84 MB en uso. Las expresiones que se compilan al navegar se quedan en memoria: con
todo el banco, el proceso llegó a 667 MB. En FlyWeb habrá que mirar las dos cosas.

En la salida, «motores soltados» y «todo» son el tiempo **desde el principio**, no el de ese paso. Soltar los dos motores lleva alrededor de un segundo.

## Los errores de Rust
Cierran el proceso (salida 134) en los tres casos probados, sin seguir con datos malos: en el hilo principal, en otro hilo y con C++ en medio. También con
`panic=unwind`, porque Rust no deja que el error cruce a C++. Para FlyWeb conviene `panic=abort`: hace lo mismo y ocupa un 6 % menos.

## El parche de `adblock`
`parches/adblock-0001-mas-de-nueve-argumentos.patch`: la 0.7.9 no tolera reglas de scriptlet con más argumentos que huecos tiene su plantilla. Se ignoran los que
sobran, igual que hace la 0.8.11. `SIN_PARCHE=1` compila sin él.

## Para FlyWeb
Todo esto ya está puesto en [GN](../../../base-116/ppc/rust/README.md).

- `dirfd` falta en Leopard: la prueba lo toma de `capa/leopard.cc`.
- El reloj 8 en `clock_gettime`, ya puesto en `PowerPC/v8/guiones/compat/compat.c`. Sin él, Rust se cierra al cargar las listas.
- `libgcc` va delante de la biblioteca de Rust (C20 de [`leopard-guia.md`](../../../docs/leopard-guia.md)).
