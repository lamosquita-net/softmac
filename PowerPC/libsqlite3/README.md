# libsqlite3 con ppc64 para Sorbet Leopard

**Problema.** La `/usr/lib/libsqlite3.0.dylib` de Sorbet Leopard (SQLite 3.7.12, de 2022) trae solo la parte de 32 bits
(`ppc7400`). CFNetwork la necesita y Cocoa carga CFNetwork, así que **ningún programa de 64 bits con Cocoa arranca**
(ver `../docs/entorno.md` §4).

**Arreglo.** Se compila la parte `ppc64` con el mismo SQLite 3.7.12 y las mismas opciones que la de Sorbet
(`PRAGMA compile_options`: FTS3 con paréntesis, R*Tree, `LOCKING_STYLE=1`, `THREADSAFE=2`, `TEMP_STORE=1`, sin
extensiones cargables), el mismo nombre de instalación y las mismas versiones (compatibilidad 10.0.0, actual 10.7.0).
Después se une con `lipo` a la parte `ppc7400` **original, que queda idéntica byte a byte**: los programas de 32 bits
no notan nada.

- La de Sorbet es la variante 3.7.12 de Apple (`2012-04-03 … 86b8481b`); la parte nueva es la 3.7.12 final de
  sqlite.org (`2012-05-14 … 8654aa95`). El formato de las bases es el mismo.
- Exporta todos los símbolos de SQLite que piden los programas de 64 bits del sistema (CFNetwork, CoreData,
  LaunchServices, Security, CalendarStore, SyncServices, Subversion, Apache…).

## Descargar ya compilada
[Release `libsqlite3-ppc64-3.7.12`](https://github.com/lamosquita-net/softmac/releases/tag/libsqlite3-ppc64-3.7.12): `libsqlite3-ppc64-3.7.12.tar.gz`, con solo la parte ppc64
(`libsqlite3-ppc64.dylib`, sha256 `ef6e1807a4224ad1f8ba88c82c6ef96e9db195fc25d6607fe50a5058ce1a07f9`) y `unir.sh`, que la une con `lipo` a la biblioteca de
cada uno sin sudo y deja el resultado en `resultado/`. No se redistribuye el binario de Sorbet. Después se instala como
abajo, con `resultado/libsqlite3.0.dylib` en lugar de `build/libsqlite3.0.dylib`.

## Compilar (en el G5, sin sudo)
1. Bajar `sqlite-autoconf-3071200.tar.gz` de sqlite.org (sha256
   `ca1735d13975be84cba87ea1b62ae0ab01fdc01ef21d7547982a2b118c9fc649`) en un Mac actual y pasarlo al G5.
2. `./compilar.sh <carpeta descomprimida>` → `build/libsqlite3.0.dylib`, con la prueba de FTS3 y R*Tree en 64 y 32 bits.

## Instalar (con sudo; guardando la original)
```
sudo mkdir -p /Users/Shared/Cuarentena-sqlite && sudo cp -p /usr/lib/libsqlite3.0.dylib /Users/Shared/Cuarentena-sqlite/
sudo cp build/libsqlite3.0.dylib /usr/lib/libsqlite3.0.dylib.nueva && sudo chown root:wheel /usr/lib/libsqlite3.0.dylib.nueva && sudo chmod 755 /usr/lib/libsqlite3.0.dylib.nueva
sudo mv /usr/lib/libsqlite3.0.dylib.nueva /usr/lib/libsqlite3.0.dylib && sudo update_dyld_shared_cache
```
y reiniciar. `update_dyld_shared_cache` escribe muchas líneas «can't put … in shared cache»: **son normales**. Son las
mismas (110) que ya tenía la caché de 32 bits de Sorbet; esas bibliotecas se cargan desde su fichero, como siempre.

Volver atrás: `sudo cp -p /Users/Shared/Cuarentena-sqlite/libsqlite3.0.dylib /usr/lib/ && sudo update_dyld_shared_cache`.

## Probado
PowerMac11,2 con Sorbet Leopard 10.5.9 (16-12-2026): SQLite en 64 y 32 bits, Cocoa en 64 bits
(«AppKit 949.5, 64 bits, ventana visible») y en 32 bits, y reinicio sin problemas.
