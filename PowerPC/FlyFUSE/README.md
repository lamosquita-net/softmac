# FlyFUSE-ppc

Hasta la 0.6 se llamaba FlyFUSE. La 0.7 es la misma con otro nombre, para distinguirla de la
[FlyFUSE de los Mac Intel y Apple](../../FlyFUSE/). Por dentro, la carpeta `/Library/Application Support/FlyFUSE`, los
identificadores `net.softmac.flyfuse` y el formato «NTFS (FlyFUSE)» de la Utilidad de Discos no cambian: así se conservan
los ajustes. En este documento, «FlyFUSE» es siempre esta.

Nuestro FUSE para **Mac OS X 10.5 Leopard en PowerPC** (G4 y G5). Permite montar en el Finder sistemas
de archivos hechos en espacio de usuario: exFAT, NTFS y, solo para leer, ext2, ext3 y ext4, incluidos, y FlyShare
(SMB 2/3), aparte. Todo en un único paquete con un instalador sencillo.

Es una utilidad propia, aparte de FlyWeb.

## De dónde sale

FlyFUSE parte de **MacFUSE 2.0.3**, la última versión de MacFUSE para Leopard en PowerPC, publicada por
Google en diciembre de 2008 con licencia BSD. El código está en `fuente/`, sacado de
los repositorios de OSXFUSE, que conservan toda su historia:

| Carpeta | Repositorio | Commit | Qué es |
|---|---|---|---|
| `fuente/kext` | osxfuse/kext | `70e15cb8a2` (19-12-2008, «bugfix release 2.0.3/2») | extensión del núcleo, `load_fusefs`, `mount_fusefs` |
| `fuente/libfuse` | osxfuse/fuse | `7526d9a` (libfuse 2.7.3 con el parche Mac de MacFUSE) | biblioteca `libfuse.2.dylib` |

El código original y nuestros cambios van en commits aparte, para que se vea siempre qué hemos tocado.

Cambios hechos hasta ahora sobre la base:

- **Nombre e identificador propios**: la extensión del núcleo y el paquete `fusefs.fs` se identifican
  como `net.softmac.flyfuse` (antes `com.google.filesystems.fusefs`) y los textos que ve el usuario dicen
  FlyFUSE. Los avisos de libfuse usan `net.softmac.flyfuse.libfuse.*`.

- **exFAT**: `fuente/exfat` es **fuse-exfat 1.4.0** (relan/exfat, licencia GPL 2 o posterior), sacado del
  tarball oficial `fuse-exfat-1.4.0.tar.gz` (sha256 `a1cfedc55e0e7a12c184605aa0f0bf44b24a3fb272449b20b2c8bbe6edb3001e`).
  Cambios en `fuse/main.c`: pasar `local`, `volname` y `volicon` a MacFUSE, y no pedir la opción `big_writes`, que la libfuse de MacFUSE 2.0.3 no
  conoce. En `libexfat`, los nombres con tilde, y desde la 0.3 la velocidad y los discos quitados de golpe (más abajo).
  `exfat/config.h` sustituye al que genera `configure`.

- **NTFS**: `fuente/ntfs-3g` es **ntfs-3g 2026.12.17** (tuxera/ntfs-3g, licencia GPL 2 o posterior; libntfs-3g,
  LGPL 2 o posterior), sacado del archivo de GitHub de la etiqueta `2026.12.17` (sha256
  `ef5265214fb71bcd3afebc03f6b2da613431d15c6500c3135a2dcf45591e026a`). Cambios, solo para Mac: cargar
  el módulo de libfuse que pone el icono (`volicon`) y, desde la 0.3, la velocidad y los discos quitados de golpe. La
  lista completa está en `LICENCIAS.txt`.
  - En un commit aparte van los ficheros que genera `autoreconf`, como `configure` y `Makefile.in`. El
    autoconf 2.61 de Leopard es demasiado viejo para generarlos, así que se hacen una vez en un Mac actual.
  - `ntfs/pkg-config` es un sustituto mínimo, porque Leopard no trae pkg-config. Solo responde por nuestra
    libfuse, y así ntfs-3g se compila con la API de FUSE 2.6.

- **ext2, ext3 y ext4**: `fuente/e2fsprogs` tiene, sin cambios, la parte necesaria de **e2fsprogs 1.47.4** (libext2fs y
  libe2p, LGPL 2; el repaso del diario, GPL 2 o posterior; libet, MIT), sacada del tarball oficial `e2fsprogs-1.47.4.tar.gz` (sha256
  `da274408bebbfd13a5a2fc3cfc66e3ffff17c48534673aa67f88d49b99123b96`). `ext4/generado` son los ficheros que crean su
  `configure` y su `make`, hechos una vez en un G5. El programa que monta (`ext4/ext4-fuse.c`) es nuestro.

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

Estado: probado en un G5 con imágenes, memorias USB y un disco interno. Sobre una imagen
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

Estado: probado en un G5 con imágenes, memorias USB y un disco interno. Se ha probado con
dos clases de imagen de 128 MB:
- formateadas en el propio G5, que es big-endian;
- formateadas en un Mac actual, que es little-endian.

Con las dos, montar de solo lectura rechaza escribir, y la batería de pruebas de exFAT da 18 de 18. Después,
en el Mac actual, `ntfsfix -n` da cada imagen por correcta y `ntfscat` lee los 154 ficheros con la misma
suma que en el G5.

## ext2, ext3 y ext4

Los discos de Linux se montan **solo para leer**. `compilar.sh` deja `build/ext4/ext4-fuse`:

    ext4-fuse /dev/disk2s1 /punto/de/montaje volname=Nombre

- **No se escribe nada en el disco.** `ext4/disco.c` lo abre solo para leer. Si se quitó de un Linux sin expulsar, lo
  último está en su diario: se repasa en memoria, con el código de e2fsprogs, y se ve lo mismo que vería Linux después de
  recuperarlo. Caben 128 MB de cambios. Si no se puede repasar (diario dañado, demasiado grande o en otro disco), se
  monta sin él y `aviso` lo cuenta.
- Los usuarios de ese Linux no son los de este Mac: todo se puede leer, como en exFAT y NTFS. No se enseñan los atributos
  extendidos.
- Las carpetas y los ficheros cifrados (fscrypt) dan «permiso denegado». Los volúmenes LVM, LUKS y RAID no se abren.
- Los nombres se enseñan con las tildes como las quiere el Finder. Los que no son UTF-8, con `%XX`.
- Leopard cuenta el tiempo hasta 2038: las fechas posteriores se enseñan como la última posible.

Probado en un G5 con imágenes hechas en un Mac actual: ext2, ext3, ext4 (bloques de 1 y de 4 KB), `inline_data`,
`bigalloc` y ext4 sin `extents`. En todas, los 3008 ficheros tienen la misma suma que los originales. Con un diario a
medias, se ven los mismos ficheros que tras recuperar la imagen con `e2fsck`, y la imagen no cambia. Las 228 imágenes
dañadas de las pruebas de e2fsprogs se montan o se rechazan sin cerrarse.

## Velocidad (`comun/flyio.c`)

Leopard lee y escribe `/dev/diskN` en trozos de 4 KB. Los dos motores usan `/dev/rdiskN` con una caché propia de
16 MB, un hilo que escribe en orden de disco y otro que lee por adelantado. En un disco SATA de 500 GB, en un G5:

| | 0.2 | 0.3 |
|---|---|---|
| NTFS, escribir / leer | 20 / 27 MB/s | 66 / 68 MB/s |
| exFAT, escribir / leer | 23-27 / 26 MB/s | 71 / 75 MB/s |

Con la 0.3 instalada, copiando 1000 MB desde otro disco y contando la expulsión, salen unos 55 MB/s en los dos formatos.
Los datos se comparan después uno a uno.

- **Cada transferencia se limita a lo que admite el controlador** (`DKIOCGETMAXSEGMENTCOUNT...`, 4 KB por segmento). Si
  se le da más, el 10.5 no da error y escribe datos equivocados: pasa por USB con más de 128 KB.
- **Los metadatos van antes que los datos y todos juntos**, como mucho 2 segundos después de cambiar.
- **Los cambios sueltos de un mismo bloque se escriben de una vez**, con lo que hay entre ellos. Una memoria USB vieja
  tarda medio segundo en cada escritura, por pequeña que sea.
- **NTFS pone los ficheros nuevos seguidos** (`lcnalloc.c`). ntfs-3g busca para cada uno el hueco más grande de la zona, y
  en un disco con el espacio troceado los separa 16 MB. En una memoria USB 2.0, crear 200 ficheros pequeños y expulsarla
  ha pasado de 44 a unos 3 segundos. Antes la expulsión pasaba de 30 segundos, que es lo que espera el Mac, y daba error.
- Un error al escribir no se olvida: las escrituras siguientes y el cierre también fallan.

## Discos que se quitan sin expulsar

- `comun/diario.c` apunta en el disco del Mac, en `/Library/Application Support/FlyFUSE/diario`, los ficheros que se
  están escribiendo en cada volumen. Los tacha cuando se han cerrado **y** sus datos han llegado al disco. Al expulsar
  bien, queda vacío. No se apuntan los ficheros que empiezan por punto.
- Si al montar queda algo apuntado, `sistema/cortados.c` marca en rojo esos ficheros y enseña una ventana con sus
  nombres. No borra ni repara nada. Si un fichero se ha escrito después en otro ordenador, no lo cuenta.
- NTFS: mientras está montado para escribir, el volumen lleva la marca «sucio». Se quita al expulsar si todo se ha
  guardado; si no, Windows ofrece revisarlo. Si el corte dejó distintas la tabla de ficheros y su copia, no se podría
  montar: `mount_ntfs-3g` lo repara con `ntfsfix`, pero solo si el diario dice que lo dejó así este Mac.
- exFAT: se revisa con `exfatfsck -n` al montarlo, como en la 0.2.

Probado con discos simulados, matando el proceso que sirve la imagen a mitad de copia, con la versión instalada: el disco
vuelve a montarse, los ficheros terminados están enteros y solo se señala el que se cortó. Repetido con la 0.3.2
sacando a mitad de una copia dos memorias USB de verdad, una NTFS de 16 GB y una exFAT de 64 GB, con el mismo resultado.

## Formatear y verificar

La Utilidad de Discos y `diskutil` ofrecen «exFAT» y «NTFS (FlyFUSE)» al borrar un volumen o hacer particiones, en
tablas MBR y GPT:

    diskutil eraseVolume exFAT Nombre disk2s1
    diskutil partitionDisk disk2 1 MBRFormat "NTFS (FlyFUSE)" Nombre 0B

- Lo declaran los `Info.plist` de cada `.fs`, con las claves `FSFormat…` que usan los de Apple. Llaman a
  `sistema/newfs_flyfuse`, que formatea con `mkexfatfs` (exfat-utils 1.4.0) o `mkntfs`. Se niega si el disco, o alguna
  de sus particiones, está montado. El nombre se corta a 11 letras en exFAT y a 32 en NTFS.
- `FSFormatInteractive` tiene que ser verdadero. Si es falso, la Utilidad de Discos esconde el formato y solo lo enseña en
  los discos que ya lo tienen; `diskutil` lo acepta igual. Le pasó a la 0.4.5.
- La herramienta de Apple es setuid: los guiones llevan `bash -p`. Sin eso, bash suelta el permiso de root, el formateo
  falla y la Utilidad de Discos se queda colgada.
- **Verificar y reparar** (`sistema/fsck_flyfuse`): en exFAT, con `exfatfsck`. Le hemos añadido que corrija el mapa de
  espacio cuando da por libre algo que está en uso, incluidos el propio mapa y la tabla de mayúsculas; si no, la copia
  siguiente lo pisaría. En NTFS, con `ntfsfix`: lo justo para montarlo; la revisión completa la hace Windows.
- DiskArbitration ejecuta `fsck_… -q` antes de cada montaje y, si no le gusta la respuesta, repara sin preguntar. Por
  eso `-q` contesta siempre que está bien: de mirar el disco y decidir si se puede escribir se encargan `mount_exfat` y
  `ntfs-3g`.

Probado en un G5: desde la Utilidad de Discos, en un disco interno; con `diskutil`, además, en imágenes. Un exFAT con el
mapa dañado a propósito quedó reparado, con sus ficheros iguales. Un Mac actual da por bueno un exFAT de 64 MB formateado
aquí y reconoce el NTFS.

En Windows (25-12-2026): las memorias usadas con FlyFUSE se leen bien. Una de 16 GB, quitada del G5 sin expulsar, la
ofreció reparar al conectarla, y sus ficheros estaban bien.

## La app (`app/`)

`/Applications/FlyFUSE-ppc.app` enseña los discos exFAT, NTFS y de Linux conectados y si se puede escribir en ellos, verifica
y repara los dos primeros con `diskutil`, y lista los ficheros que se quedaron a medio copiar. Esa lista la escribe `sistema/cortados.c` en
`/Library/Application Support/FlyFUSE/a-medias-<uid>.txt`, que solo puede leer ese usuario, y la app enseña los que siguen
en rojo. No formatea: abre la Utilidad de Discos.

También quita o devuelve la escritura en un solo disco. Crea o quita un fichero vacío con su formato y su número de serie en
`/Library/Application Support/FlyFUSE/solo-lectura/`, una carpeta de los administradores (por eso no pide contraseña), y
vuelve a montar el disco con `panel/aplicar.sh`. `mount_exfat` y `mount_ntfs-3g` solo miran si el fichero existe.

## El panel (`panel/`)

`FlyFUSE-ppc.prefPane`, en Preferencias del Sistema, tiene los ajustes de todo el Mac: si se monta cada formato y si se puede
escribir en él. Los guarda en `ajustes.txt` (`exfat cargar no`, `ntfs escritura si`…) con `ajustes.sh`, que pide la
contraseña de administrador una vez mientras el panel está abierto. Después ofrece volver a montar los discos conectados.

- Con exFAT o ext4 desactivados, el disco se reconoce, pero `mount_exfat` o `mount_ext4` no lo montan.
- Con NTFS desactivado, la sonda dice que no lo conoce y lo monta el `ntfs.fs` de Apple, solo para leer.

## Montaje automático e instalador

    ./hacer-paquete.sh

Se ejecuta después de `./compilar.sh`, sin sudo, y no instala nada: deja en `build/FlyFUSE-ppc-<versión>.dmg`
el instalador, el desinstalador, el Léeme y las licencias.

Para publicar, copia antes la carpeta fuera de la tuya (por ejemplo, a `/private/tmp`) y compila allí: los programas llevan
dentro la ruta donde se compilaron, y `hacer-paquete.sh` se niega si aparece tu carpeta personal.

**Montaje al insertar el disco.** Leopard solo busca sistemas de archivos en `/System/Library/Filesystems`,
así que el paquete pone allí `exfat.fs`, `ntfs-3g.fs` y `ext4.fs`, con la misma forma que los de Apple:

- `exfat.util` y `ntfs-3g.util` (en `sistema/`) son las sondas: DiskArbitration las llama con
  `-p disk2s1`, leen el sector de arranque y, si el disco es suyo, escriben su nombre y salen con
  `FSUR_RECOGNIZED`. Se prueban antes que el `ntfs.fs` de Apple (orden 500 frente a 1000), que solo lee
  NTFS; como exFAT y NTFS comparten el tipo de partición 7, cada sonda rechaza lo que no es suyo.
- `ext4.util` (`ext4/ext4.util.c`) va primero en las particiones de Linux y la última en las de Windows, porque un disco
  se puede formatear en ext4 sin cambiar el tipo de su partición.
- DiskArbitration monta con `mount -t exfat` o `mount -t ntfs-3g`, que llaman a `/sbin/mount_exfat` y
  `/sbin/mount_ntfs-3g` (en `sistema/`). Montan a nombre de quien está delante, como disco local y con
  el nombre del volumen. En los discos internos, que se montan al arrancar sin nadie delante, pueden escribir todos. Esperan a que el disco esté montado de verdad antes de volver: FUSE termina en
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
- **Etiquetas de color en NTFS**: desde la 0.3 se guardan en un fichero `._nombre`, como en exFAT.
- **Formato en la ventana Información**: el Finder lo busca por número en la tabla `FSPersonalities` de
  `fusefs.fs` (`Info.plist` y su `InfoPlist.strings`). Los montadores pasan `fssubtype=`: 100 exFAT, 101 NTFS, 102 Linux y,
  desde FlyShare PPC, 110 a 115 según la versión de SMB.

**Instalador** (`instalador/`). Un paquete «de carpeta», como el de Sentinel, que solo deja una copia en
`/Library/Application Support/FlyFUSE/instalar`. Su `postinstall` coloca cada pieza de `lista.txt`
(FUSE, libfuse con sus cabeceras, los tres bundles, los guiones de montaje y las herramientas de ntfs-3g en
`/usr/local/sbin`) y, **antes, aparta lo que hubiera en ese sitio** (el MacFUSE de Google u otra FlyFUSE) a
`/Library/Application Support/FlyFUSE/apartado/<fecha>`. También
aparta lo que puso una versión anterior y la nueva ya no lleva (la app y el panel, que hasta la 0.6 se llamaban
`FlyFUSE.app` y `FlyFUSE.prefPane`). No borra nada. Si hay discos FUSE montados, no
instala. También aparta, a `restos-volumes/<fecha>`, las carpetas vacías que la 0.1 dejaba en `/Volumes`: solo las
que no tienen nada montado y no contienen más que una `.Trashes` vacía.

**Desinstalador**. «Desinstalar FlyFUSE-ppc» pide la contraseña de administrador y mueve todo lo instalado a la
Papelera, a una carpeta «FlyFUSE-ppc desinstalado». Si al instalar se apartó algo, ofrece devolverlo a su sitio.

Probado instalado en un Power Mac G5 con Leopard: al arrancar, el Finder monta solo una memoria USB exFAT, y
al abrir imágenes exFAT y NTFS las monta con fuse-exfat y con ntfs-3g (no con el `ntfs.fs` de Apple), de solo
lectura y con su nombre. Lo que había antes quedó apartado con sus enlaces.

## Licencias

Ver `LICENCIAS.txt`. En resumen: el código de Google y el derivado de fuse4bsd tienen licencia BSD;
`load_fusefs.c` incluye partes de Apple bajo la Apple Public Source License 2.0; libfuse tiene licencia
LGPL 2.1. MacFUSE es una marca de Google: por eso nuestro paquete se llama FlyFUSE y no usa su nombre
para promocionarse.
