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

- **exFAT**: `fuente/exfat` es **fuse-exfat 1.4.0** (relan/exfat, licencia GPL 2 o posterior), sacado del
  tarball oficial `fuse-exfat-1.4.0.tar.gz` (sha256 `a1cfedc55e0e7a12c184605aa0f0bf44b24a3fb272449b20b2c8bbe6edb3001e`).
  Único cambio, en su propio commit: no pedir la opción `big_writes`, que la libfuse de MacFUSE 2.0.3 no
  conoce. `exfat/config.h` sustituye al que genera `configure`.

- **NTFS**: `fuente/ntfs-3g` es **ntfs-3g 2026.12.17** (tuxera/ntfs-3g, licencia GPL 2 o posterior; libntfs-3g,
  LGPL 2 o posterior), sacado del archivo de GitHub de la etiqueta `2026.12.17` (sha256
  `ef5265214fb71bcd3afebc03f6b2da613431d15c6500c3135a2dcf45591e026a`), sin tocar.
  - En un commit aparte van los ficheros que genera `autoreconf`, como `configure` y `Makefile.in`. El
    autoconf 2.61 de Leopard es demasiado viejo para generarlos, así que se hacen una vez en un Mac actual.
  - `ntfs/pkg-config` es un sustituto mínimo, porque Leopard no trae pkg-config. Solo responde por nuestra
    libfuse, y así ntfs-3g se compila con la API de FUSE 2.6.

Se conservan, para que funcionen los programas hechos para MacFUSE 2: el tipo de sistema de archivos
`fusefs`, los dispositivos `/dev/fuse*`, los ajustes del núcleo `macfuse.*` y las rutas
(`/Library/Filesystems/fusefs.fs`, `/usr/local/lib/libfuse.2.dylib`). Por eso FlyFUSE **sustituye** a
MacFUSE: no pueden estar cargados los dos a la vez.

## Compilar

En el propio Mac, con Xcode 3.1.x y el SDK de 10.5:

    ./compilar.sh

No instala ni borra nada: deja en `build/` el paquete `fusefs.fs` (extensión del núcleo y herramientas)
y `libfuse.2.dylib`. Si ya había un `build/`, lo aparta a `antiguo/`.

## exFAT

`compilar.sh` deja `build/exfat/mount_exfat`, que lee **y escribe** en discos exFAT:

    mount_exfat /dev/disk2s1 /punto/de/montaje        (lectura y escritura)
    mount_exfat -o ro /dev/disk2s1 /punto/de/montaje  (solo lectura)

Para desmontar, `umount /punto/de/montaje` o expulsar en el Finder.

Estado: **probado en el G5 con imágenes de disco**, nunca todavía con un disco de verdad. Sobre una imagen
exFAT de 128 MB hecha en un Mac actual pasa 18 de 18 pruebas:
- escribir 20 MB y releerlos con la misma suma, y comprobar que el espacio libre baja;
- carpetas con eñe, 300 ficheros en una carpeta y borrar 150 de ellos;
- nombres de 200 letras;
- renombrar y mover;
- sobrescribir, añadir y guardar como lo hacen los programas;
- truncar, ampliar con hueco y cambiar fechas;
- borrar ficheros y carpetas llenas.

Después, en el Mac actual, `fsck_exfat` da la imagen por correcta y los 154 ficheros se leen con la misma
suma que en el G5.

Pendiente: montar solo al insertar el disco y meterlo en el instalador de FlyFUSE.

## NTFS

`compilar.sh` deja en `build/ntfs/` estos programas:

- `ntfs-3g`, que lee y escribe en discos NTFS;
- `ntfs-3g.probe`;
- las herramientas `mkntfs`, `ntfsfix`, `ntfslabel`, `ntfsinfo`, `ntfsls` y `ntfscat`.

Para montar:

    ntfs-3g -o ro /dev/disk2s1 /punto/de/montaje   (solo lectura)
    ntfs-3g /dev/disk2s1 /punto/de/montaje         (lectura y escritura)

ntfs-3g solo monta dispositivos de disco como root. Instalado, lo hará el sistema; para probar sin root se
le puede dar un fichero de imagen en lugar del dispositivo.

Estado: **probado en el G5 con imágenes de disco**, nunca todavía con un disco de verdad. Se ha probado con
dos clases de imagen de 128 MB:
- formateadas en el propio G5, que es big-endian;
- formateadas en un Mac actual, que es little-endian.

Con las dos, montar de solo lectura rechaza escribir, y la batería de pruebas de exFAT da 18 de 18. Después,
en el Mac actual, `ntfsfix -n` da cada imagen por correcta y `ntfscat` lee los 154 ficheros con la misma
suma que en el G5.

Pendiente: montar solo al insertar el disco y meterlo en el instalador de FlyFUSE. Antes de usar la
escritura con discos de verdad, la probará Titín con un disco de pruebas.

## Licencias

Ver `LICENCIAS.txt`. En resumen: el código de Google y el derivado de fuse4bsd tienen licencia BSD;
`load_fusefs.c` incluye partes de Apple bajo la Apple Public Source License 2.0; libfuse tiene licencia
LGPL 2.1. MacFUSE es una marca de Google: por eso nuestro paquete se llama FlyFUSE y no usa su nombre
para promocionarse.
