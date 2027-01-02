# Rust dentro de GN

**El bloqueador de la 1.15.2, hecho con las reglas del navegador, funciona en el G5 (2-1-2027):** las 343.039 respuestas salen iguales que en Intel, también a
través de la clase que usa el navegador ([resultado](resultado-g5.txt)). Son 76 cajas de Rust, las versiones de brave-core, con nuestro Rust 1.100.1. R2 lo
compilaba aparte, con `cargo`.

GN de Chromium 116 espera el Rust de 2023. Se cambian cinco cosas, con `aplicar.py` y `args.gn`:

| Qué pasaba | Arreglo |
|---|---|
| **Todos los guiones de las cajas creían compilar para Intel.** `run_build_script.py` ponía en `TARGET` la máquina que compila. `serde` pedía atómicos de 64 bits, que el G5 no tiene; otra caja podría fallar callada | `TARGET`, el de verdad, y además el orden de los bytes y los 32 bits |
| La descripción de la biblioteca estándar va ahora en ficheros `.rmeta` aparte | Se copian con los `.rlib` |
| Rust solo crea `__rust_alloc` y compañía cuando enlaza él, y ahora cifra sus nombres: `remap_alloc.cc` ya no vale | `flyweb_alloc.rs`, la idea de las Chromium nuevas. Usa `malloc`, como el resto |
| Las opciones `-Z` no se admiten en un Rust publicado | `RUSTC_BOOTSTRAP=1`, solo al llamar a `rustc`; los guiones de las cajas no lo ven |
| La biblioteca estándar tiene otras piezas | `args.gn`: `adler2` y `rustc_literal_escaper` por `adler` y `unicode_width` |

Además, `panic=abort` en lo del G5, como en Chromium; `libgcc` delante de Rust al enlazar (lo pone `herramientas/clang`), y `dirfd` en la capa de Leopard.

**Las demás cajas del navegador (paso c):** de las 205, 201 compilan. `time` 0.3.20 no lo hacía con ningún Rust de 1.80 en adelante: le faltaba decir un tipo
(`parches/rust-cajas.patch`). Las otras 4 no tienen su código en la 7,1: `challenge_bypass_ristretto`, `futures_retry`, `kuchiki` y `star_constellation`.
Que compilen no dice que funcionen con los bytes al revés: se verá con las pruebas de `brave-core`.

## Cómo se hace

`aplicar.py`, `rust/pon.sh <src> <adblock-0.7.9.crate>`, `gn.sh <src> <out> //flyweb_g5/bloqueador` y `compilar.sh … bloqueador`. Salen dos programas:

- **`r2_gn`**: el mismo de [R2](../../../rust/pruebas/r2/README.md), sin cambiar.
- **`motor_gn`**: las 343.039 peticiones a través de `brave_shields::AdBlockEngine`, la clase que usa el navegador. Con `limpia`, además, suelta pronto las
  expresiones sin usar.

`motor_gn` da las respuestas de R2, una a una, con y sin `limpia`, en Intel y en el G5. Memoria en el G5:

| | Sin soltar nada | Con `limpia` |
|---|---|---|
| Expresiones en memoria al acabar | 3.898 | 59 |
| `malloc` al acabar | 537 MB | 162 MB |
| Residente al acabar | 547 MB | 404 MB |
| Tiempo total | 79 s | 82 s |

- **Los 667 MB de R2 eran el peor caso:** el banco pasa en poco más de un minuto, y el navegador suelta lo que lleva 3 minutos sin usarse.
- **Cargar las listas deja 324 MB residentes con 72 en uso, y eso no baja.** Queda por mirar dentro del navegador.
- Los tres errores de Rust a propósito paran el proceso (salida 134). Esta vez no dejaron informe en CrashReporter; no sé por qué.

`bloqueador/orden.sh` es el lote del G5.

## Apagado por ahora

Solo para el laboratorio, en la primera vuelta del bloque 6. Qué vuelve se decide con Titín al final (paso h).

| Qué | Por qué |
|---|---|
| Leo, VPN, Gemini | Tampoco van en la 1.15.2 publicada |
| Sparkle | El marco que trae Brave es solo para Intel |
| Crashpad | Pide partes del sistema que 10.5 no tiene |
| Tor, IPFS, WebTorrent | Programas y servicios aparte; no hacen falta para arrancar |

## Las páginas propias de Brave

Los ajustes, la pestaña nueva, el panel del bloqueador y el guion que oculta anuncios se generan con 2.409 paquetes de npm que el árbol no tiene.
**Para el laboratorio se sacan ya hechas de la FlyWeb 1.15.2 de Intel**, que es la misma base (116.1.57.64). No dependen del procesador.

Mirado el 2-1-2027, sin montarlo todavía: están todas las que pide el árbol menos el panel de la VPN, que va apagado. `brave_resources.pak` solo guarda
números; la ruta de cada uno está en las tablas del programa. Los guiones que C++ pide por su número (`cosmetic_filters`, los de la cartera, `commands`) y las
páginas de Rewards van sin ruta, y se reconocen por el orden de `resource_ids.spec` y por su contenido.

**Antes de publicar hay que generarlas desde sus fuentes**, con el `package-lock.json` de Brave y sin ejecutar los guiones de instalación de los paquetes.
