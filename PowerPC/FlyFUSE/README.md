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
  Cambios, solo en `fuse/main.c`: pasar `local`, `volname` y `volicon` a MacFUSE, y no pedir la opción `big_writes`, que la libfuse de MacFUSE 2.0.3 no
  conoce. `exfat/config.h` sustituye al que genera `configure`.

- **NTFS**: `fuente/ntfs-3g` es **ntfs-3g 2026.12.17** (tuxera/ntfs-3g, licencia GPL 2 o posterior; libntfs-3g,
  LGPL 2 o posterior), sacado del archivo de GitHub de la etiqueta `2026.12.17` (sha256
  `ef5265214fb71bcd3afebc03f6b2da613431d15c6500c3135a2dcf45591e026a`). Único cambio, solo para Mac, en
  `src/ntfs-3g.c`: cargar el módulo de libfuse que pone el icono (`volicon`).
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

La escritura se probará con un disco de pruebas de verdad antes de darla por buena.

## Montaje automático e instalador

    ./hacer-paquete.sh

Se ejecuta después de `./compilar.sh`, sin sudo, y no instala nada: deja en `build/FlyFUSE-<versión>.dmg`
el instalador, el desinstalador, el Léeme y las licencias.

**Montaje al insertar el disco.** Leopard solo busca sistemas de archivos en `/System/Library/Filesystems`,
así que el paquete pone allí `exfat.fs` y `ntfs-3g.fs`, con la misma forma que los de Apple:

- `exfat.util` y `ntfs-3g.util` (en `sistema/`) son las sondas: DiskArbitration las llama con
  `-p disk2s1`, leen el sector de arranque y, si el disco es suyo, escriben su nombre y salen con
  `FSUR_RECOGNIZED`. Se prueban antes que el `ntfs.fs` de Apple (orden 500 frente a 1000), que solo lee
  NTFS; como exFAT y NTFS comparten el tipo de partición 7, cada sonda rechaza lo que no es suyo.
- DiskArbitration monta con `mount -t exfat` o `mount -t ntfs-3g`, que llaman a `/sbin/mount_exfat` y
  `/sbin/mount_ntfs-3g` (en `sistema/`). Montan a nombre de quien está delante, como disco local y con
  el nombre del volumen. Esperan a que el disco esté montado de verdad antes de volver: FUSE termina en
  segundo plano y, si vuelven antes, DiskArbitration crea su `.Trashes` en la carpeta vacía de `/Volumes`,
  que ya no se quita al expulsar (pasaba en la 0.1).
- Los discos salen en el Finder con el icono de `recursos/` (`hacer-icns.py`). Lo pone el módulo `volicon`
  de libfuse: no se escribe nada en el disco. FlyShare PPC usa el mismo icono en los discos que monta.
- **Para leer y escribir** desde la 0.2. Para montar un tipo de disco solo para leer, en
  `/Library/Application Support/FlyFUSE/ajustes.txt` se cambia `exfat escritura si` o
  `ntfs escritura si` por `no`. Hay dos casos en que se monta de solo lectura en cualquier caso:
  - un NTFS que ntfs-3g no deja escribir (Windows hibernado o mal apagado);
  - un exFAT que se quitó sin expulsar y en el que `exfatfsck -n` (de exfat-utils 1.4.0) encuentra errores,
    o que no se acaba de revisar en 20 segundos.

  `aviso` (`sistema/aviso.c`) enseña una ventana con el motivo.
- **Nombres con tilde en exFAT**: el Mac los da descompuestos (n + ~) y Windows los usa compuestos. Se guardan
  compuestos (`libexfat/macname.c`), así que en Windows se ven bien y no salen duplicados. Los que guardó la 0.1
  se siguen encontrando. ntfs-3g ya lo hacía.
- **Formato en la ventana Información**: el Finder lo busca por número en la tabla `FSPersonalities` de
  `fusefs.fs` (`Info.plist` y su `InfoPlist.strings`). Los montadores pasan `fssubtype=`: 100 exFAT, 101 NTFS y,
  desde FlyShare PPC, 110 a 115 según la versión de SMB.

**Instalador** (`instalador/`). Un paquete «de carpeta», como el de Sentinel, que solo deja una copia en
`/Library/Application Support/FlyFUSE/instalar`. Su `postinstall` coloca cada pieza de `lista.txt`
(FUSE, libfuse con sus cabeceras, los dos bundles, los guiones de montaje y las herramientas de ntfs-3g en
`/usr/local/sbin`) y, **antes, aparta lo que hubiera en ese sitio** (el MacFUSE de Google u otra FlyFUSE) a
`/Library/Application Support/FlyFUSE/apartado/<fecha>`. No borra nada. Si hay discos FUSE montados, no
instala. También aparta, a `restos-volumes/<fecha>`, las carpetas vacías que la 0.1 dejaba en `/Volumes`: solo las
que no tienen nada montado y no contienen más que una `.Trashes` vacía.

**Desinstalador**. «Desinstalar FlyFUSE» pide la contraseña de administrador y mueve todo lo instalado a la
Papelera, a una carpeta «FlyFUSE desinstalado». Si al instalar se apartó algo, ofrece devolverlo a su sitio.

Probado instalado en un Power Mac G5 con Leopard: al arrancar, el Finder monta solo una memoria USB exFAT, y
al abrir imágenes exFAT y NTFS las monta con fuse-exfat y con ntfs-3g (no con el `ntfs.fs` de Apple), de solo
lectura y con su nombre. Lo que había antes quedó apartado con sus enlaces.

## Licencias

Ver `LICENCIAS.txt`. En resumen: el código de Google y el derivado de fuse4bsd tienen licencia BSD;
`load_fusefs.c` incluye partes de Apple bajo la Apple Public Source License 2.0; libfuse tiene licencia
LGPL 2.1. MacFUSE es una marca de Google: por eso nuestro paquete se llama FlyFUSE y no usa su nombre
para promocionarse.
