# FlyFUSE para Mac

Lee y **escribe** discos de Windows (**NTFS**) y de Linux (**ext2, ext3 y ext4**) desde el Finder, y los formatea, verifica y repara desde
la Utilidad de Discos. Sin macFUSE y sin extensiones del núcleo.

**[Descargar FlyFUSE 1.0](https://github.com/lamosquita-net/softmac/releases/tag/flyfusemac-1.0)** · macOS 10.14 (Mojave) o posterior · firmado y notarizado por Apple

> Ten siempre copia de lo que haya en tus discos, y expúlsalos antes de quitarlos.

## Qué se ha probado

| Sistema | Procesador | Cómo está |
|---|---|---|
| macOS 10.14 Mojave | Intel | Probado con USB en NTFS y ext4 |
| macOS 15 Sequoia | Intel | NTFS, probado con USB. ext, con imágenes de disco |
| macOS 12 Monterey | Sin anotar | Probado: instalación desde cero y uso |
| 10.15, 11, 13, 14 y 26 | Intel | Debería funcionar. **Sin probar** |
| Cualquiera | Apple (M1 y posteriores) | Compilado. Debería funcionar. **Sin probar** |

La 1.0 también se ha instalado sobre la 0.4.12 en Sequoia. Funciona en Macs que además tienen Paragon instalado; deja activado solo un programa para cada formato.

**También sin probar:** la versión final de ext con los módulos de macOS 15.4 o posterior, el desinstalador completo, el aviso del instalador si hay un disco abierto y el uso con dos cuentas reales (solo simulado).

Si algo falla, cuéntalo en [Issues](https://github.com/lamosquita-net/softmac/issues).

## Instalar

1. Expulsa los discos que tengas abiertos con una versión anterior y cierra la Utilidad de Discos.
2. Abre `FlyFUSE-1.0.pkg` y elige los formatos.
3. Actívalos en Preferencias (o Ajustes) del Sistema → FlyFUSE. Al instalar quedan desactivados.
4. Opcional, en macOS 15.4 o posterior: activa «FlyFUSE NTFS» y «FlyFUSE ext» en Ajustes del Sistema → General → Ítems de inicio y
   extensiones → Extensiones del sistema de archivos. Va por usuario; sin activarlos, los discos también se abren y se escriben.
5. Conecta el disco.

Los ajustes y los discos abiertos valen para todos los usuarios del Mac: lo que conecta uno lo pueden leer, cambiar y borrar los demás.

Si los formatos no salen en la Utilidad de Discos, reinicia. Si usas otro programa para el mismo formato, como los de Paragon, deja activado solo uno.

**Desinstalar:** expulsa los discos, ejecuta esto y reinicia. Lo lleva todo a la Papelera.

    sudo sh /Library/PreferencePanes/FlyFUSE.prefPane/Contents/Resources/desinstalar.sh

## Cómo funciona

- **macOS 15.4 o posterior:** módulos **FSKit**, la vía de Apple para esto. Si no están activados, usa la siguiente.
- **Sistemas anteriores:** un servidor NFS que solo escucha dentro del propio Mac. Exige una clave al azar, distinta en
  cada montaje, que no se da por el puerto: otro usuario del Mac no puede entrar por ahí (`pruebas/ajeno.py`).
- En los dos casos, el mismo motor: ntfs-3g para NTFS y uno propio para ext2/3/4.

En NTFS los cambios de la estructura del disco pasan por un diario propio. ext3 y ext4 usan el suyo; ext2 no tiene, y se repara con
`e2fsck`. Si el disco se quita de golpe, se repara al volver a conectarlo; lo que se estaba copiando se puede perder. En NTFS se ha
probado quitando un USB de verdad; en ext, simulando el corte con imágenes. Si Windows lo dejó hibernado o sin cerrar, se abre solo para leer.

No abre discos cifrados con BitLocker ni LUKS.

[`docs/ESTUDIO.md`](docs/ESTUDIO.md) es el estudio inicial, de antes de la 1.0.

## Compilar

Hace falta Xcode con el SDK de macOS 15.4 o posterior, y la carpeta `PowerPC/FlyFUSE/fuente/ntfs-3g` de este repositorio.

    prototipo/compilar.sh                                    # ntfs-3g, motores y módulos. Todo queda en build/
    prototipo/compilar-e2fs.sh e2fsprogs-1.47.4.tar.gz       # mke2fs y e2fsck, con nuestro arreglo; el .tar.gz, de kernel.org
    prototipo/fskit/hacer-app.sh 1.0 build/1.0               # FlyFUSE.app con los dos módulos, sin firmar
    prototipo/sistema/hacer-paquete.sh 1.0                   # el instalador, sin firmar y sin la app

Para incluir la app hay que firmarla con un perfil de Apple para FSKit: `fskit/firmar-app.sh` y `FLYFUSE_APP=… hacer-paquete.sh`.

| Carpeta de `prototipo/` | Qué es |
|---|---|
| `nucleo` | Los motores NTFS y ext2/3/4, con una interfaz común |
| `fskit` | Los módulos FSKit y su aplicación |
| `nfs`, `comun` | El servidor local y el acceso al disco |
| `sistema`, `panel`, `recursos` | Paquetes de formato, instalador y panel de ajustes |
| `ntfs-3g-arreglos`, `e2fs-arreglos` | Nuestros cambios en ntfs-3g y e2fsprogs |
| `pruebas` | Pruebas y medidas. Usan imágenes de disco, no discos de verdad |

[`PowerPC/FlyFUSE`](../PowerPC/FlyFUSE/) es la versión para Leopard, con sus propias descargas (`FlyFUSE-ppc`).

## Licencia

**GPL 2 o posterior** ([`LICENSE`](LICENSE)). Usa [ntfs-3g](https://github.com/tuxera/ntfs-3g), de Tuxera y otros autores, y
[e2fsprogs 1.47.4](https://e2fsprogs.sourceforge.net), de Theodore Ts'o y otros, con los cambios de las carpetas de arreglos.
El cálculo de nombres de ext4 viene de FreeBSD y lwext4 (BSD). Todos los avisos están en [`LICENCIA.txt`](prototipo/recursos/LICENCIA.txt), que va en el instalador.
Paragon, macFUSE, Windows y NTFS son marcas de sus dueños; FlyFUSE no tiene relación con ellos.
