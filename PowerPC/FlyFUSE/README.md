# FlyFUSE

Nuestro FUSE para **Mac OS X 10.5 Leopard en PowerPC** (G4 y G5). Permite montar en el Finder sistemas
de archivos hechos en espacio de usuario: FlyShare (SMB 2/3) y, poco a poco, exFAT, NTFS y ext4, todo en
un único paquete con un instalador sencillo.

Es una utilidad propia, aparte de FlyWeb.

## De dónde sale

FlyFUSE parte de **MacFUSE 2.0.3**, la última versión de MacFUSE para Leopard en PowerPC, publicada por
Google en diciembre de 2008 con licencia BSD. El código está en `fuente/`, **sin modificar**, sacado de
los repositorios de OSXFUSE, que conservan toda su historia:

| Carpeta | Repositorio | Commit | Qué es |
|---|---|---|---|
| `fuente/kext` | osxfuse/kext | `70e15cb8a2` (19-12-2008, «bugfix release 2.0.3/2») | extensión del núcleo, `load_fusefs`, `mount_fusefs` |
| `fuente/libfuse` | osxfuse/fuse | `7526d9a` (libfuse 2.7.3 con el parche Mac de MacFUSE) | biblioteca `libfuse.2.dylib` |

Los cambios nuestros irán en commits aparte, sobre esta base, para que se vea siempre qué hemos tocado:
primero las correcciones de OSXFUSE 2.x que sirvan en Leopard PowerPC, después el cambio de nombre
interno y el instalador.

Cambios hechos hasta ahora sobre la base:

- **Nombre e identificador propios**: la extensión del núcleo y el paquete `fusefs.fs` se identifican
  como `net.softmac.flyfuse` (antes `com.google.filesystems.fusefs`) y los textos que ve el usuario dicen
  FlyFUSE. Los avisos de libfuse usan `net.softmac.flyfuse.libfuse.*`.

Se conservan, para que funcionen los programas hechos para MacFUSE 2: el tipo de sistema de archivos
`fusefs`, los dispositivos `/dev/fuse*`, los ajustes del núcleo `macfuse.*` y las rutas
(`/Library/Filesystems/fusefs.fs`, `/usr/local/lib/libfuse.2.dylib`). Por eso FlyFUSE **sustituye** a
MacFUSE: no pueden estar cargados los dos a la vez.

## Compilar

En el propio Mac, con Xcode 3.1.x y el SDK de 10.5:

    ./compilar.sh

No instala ni borra nada: deja en `build/` el paquete `fusefs.fs` (extensión del núcleo y herramientas)
y `libfuse.2.dylib`. Si ya había un `build/`, lo aparta a `antiguo/`.

## Licencias

Ver `LICENCIAS.txt`. En resumen: el código de Google y el derivado de fuse4bsd tienen licencia BSD;
`load_fusefs.c` incluye partes de Apple bajo la Apple Public Source License 2.0; libfuse tiene licencia
LGPL 2.1. MacFUSE es una marca de Google: por eso nuestro paquete se llama FlyFUSE y no usa su nombre
para promocionarse.
