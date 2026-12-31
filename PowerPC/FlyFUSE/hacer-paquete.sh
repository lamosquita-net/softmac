#!/bin/bash
# FlyFUSE-ppc: monta el instalador (.pkg), el desinstalador y el DMG a partir de build/ (antes, ./compilar.sh).
# Se ejecuta en el Mac PowerPC, sin sudo. No instala nada. Resultado: build/FlyFUSE-ppc-<versión>.dmg.
#
# El paquete solo deja una copia en /Library/Application Support/FlyFUSE/instalar; postinstall la coloca
# pieza a pieza (lista en instalador/lista.txt) y aparta antes lo que hubiera en cada sitio.
set -e
cd "$(dirname "$0")"
V=$(cat version.txt)
B=build
[ -f $B/exfat/exfat.util ] && [ -f $B/ntfs/ntfs-3g ] && [ -f $B/ext4/ext4-fuse ] || { echo "Falta build/: ./compilar.sh"; exit 1; }
[ -e $B/paquete ] && { mkdir -p antiguo; mv $B/paquete "antiguo/paquete-$(date +%Y%m%d-%H%M%S)"; }
[ -e $B/dmg ] && { mkdir -p antiguo; mv $B/dmg "antiguo/dmg-$(date +%Y%m%d-%H%M%S)"; }
# hdiutil no sobrescribe un DMG que ya existe: el anterior también se aparta
[ -e "$B/FlyFUSE-ppc-$V.dmg" ] && { mkdir -p antiguo; mv "$B/FlyFUSE-ppc-$V.dmg" "antiguo/FlyFUSE-ppc-$V-$(date +%Y%m%d-%H%M%S).dmg"; }
I="$B/paquete/Library/Application Support/FlyFUSE/instalar"
mkdir -p "$I/Library/Filesystems" "$I/System/Library/Filesystems" "$I/sbin" "$I/usr/local/lib/pkgconfig" \
         "$I/usr/local/include/fuse" "$I/usr/local/sbin" "$I/Applications" "$I/Library/PreferencePanes" $B/dmg $B/obj
# FUSE: la extensión, libfuse y lo necesario para compilar con ella
ditto $B/fusefs.fs "$I/Library/Filesystems/fusefs.fs"
mkdir -p "$I/Library/Filesystems/fusefs.fs/Contents/Resources"
cp recursos/FlyFUSE-disco.icns "$I/Library/Filesystems/fusefs.fs/Contents/Resources/"
cp $B/aviso $B/cortados "$I/Library/Filesystems/fusefs.fs/Contents/Resources/"
cp $B/libfuse.2.dylib "$I/usr/local/lib/"
for l in libfuse.dylib libfuse.0.dylib libfuse.2.7.3.dylib; do ln -s libfuse.2.dylib "$I/usr/local/lib/$l"; done
for h in fuse.h fuse_common.h fuse_common_compat.h fuse_compat.h fuse_darwin.h fuse_lowlevel.h fuse_lowlevel_compat.h fuse_opt.h; do
    cp fuente/libfuse/include/$h "$I/usr/local/include/fuse/"
done
cp fuente/libfuse/include/old/fuse.h "$I/usr/local/include/fuse.h"
cp $B/libfuse-obj/fuse.pc "$I/usr/local/lib/pkgconfig/fuse.pc"
# exFAT, NTFS y ext4: un bundle por sistema de archivos, como los de Apple, para que el Finder los monte al insertarlos
for fs in exfat ntfs-3g ext4; do
    F="$I/System/Library/Filesystems/$fs.fs"
    mkdir -p "$F/Contents/Resources"
    sed "s/VERSION/$V/g" sistema/$fs-Info.plist > "$F/Contents/Info.plist"
    plutil -lint "$F/Contents/Info.plist"
    printf 'fs  ????' > "$F/Contents/PkgInfo"
    cp sistema/mount_$fs "$I/sbin/"
    [ $fs = ext4 ] && continue                                 # solo se lee: ni formatear ni reparar
    cp sistema/newfs_flyfuse "$F/newfs_$fs"                    # el formato, por el nombre con que se llama
    cp sistema/fsck_flyfuse "$F/fsck_$fs"
    chmod 755 "$F/newfs_$fs" "$F/fsck_$fs"
done
cp $B/exfat/exfat.util "$I/System/Library/Filesystems/exfat.fs/"
cp $B/exfat/mount_exfat "$I/System/Library/Filesystems/exfat.fs/Contents/Resources/exfat-fuse"
cp $B/exfat/exfatfsck $B/exfat/mkexfatfs "$I/System/Library/Filesystems/exfat.fs/Contents/Resources/"
cp $B/ext4/ext4.util "$I/System/Library/Filesystems/ext4.fs/"
cp $B/ext4/ext4-fuse "$I/System/Library/Filesystems/ext4.fs/Contents/Resources/"
cp sistema/ntfs-3g.util "$I/System/Library/Filesystems/ntfs-3g.fs/"
cp $B/ntfs/ntfs-3g $B/ntfs/ntfslabel $B/ntfs/mkntfs $B/ntfs/ntfsfix "$I/System/Library/Filesystems/ntfs-3g.fs/Contents/Resources/"
for p in mkntfs ntfsfix ntfslabel ntfsinfo ntfsls ntfscat; do cp $B/ntfs/$p "$I/usr/local/sbin/"; done
ditto $B/FlyFUSE-ppc.app "$I/Applications/FlyFUSE-ppc.app"
ditto $B/FlyFUSE-ppc.prefPane "$I/Library/PreferencePanes/FlyFUSE-ppc.prefPane"
# El número lo pone compilar.sh: si solo se empaqueta, podría ser el de la versión anterior (le pasó a la 0.4.5)
for f in Applications/FlyFUSE-ppc.app Library/PreferencePanes/FlyFUSE-ppc.prefPane; do
    [ "$(defaults read "$PWD/$I/$f/Contents/Info" CFBundleShortVersionString)" = "$V" ] ||
        { echo "$f no es de la versión $V: ejecuta antes ./compilar.sh"; exit 1; }
done
cp instalador/lista.txt instalador/ajustes.txt "$I/"
# Cada ruta de la lista tiene que estar en el paquete, y nada fuera de ella
while read -r r; do [ -e "$I$r" ] || [ -L "$I$r" ] || { echo "Falta en el paquete: $r"; exit 1; }; done < instalador/lista.txt
(cd "$I" && find . \( -type f -o -type l \)) | sed 's/^\.//' | while read -r f; do
    case "$f" in /lista.txt|/ajustes.txt) continue;; esac
    d=$f
    while [ "$d" != / ] && ! grep -qxF "$d" instalador/lista.txt; do d=$(dirname "$d"); done
    [ "$d" != / ] || { echo "Está en el paquete, pero no en lista.txt (no se instalaría): $f"; exit 1; }
done
chmod -R go-w "$B/paquete"
# Paquete «de carpeta», como el de Sentinel; los mismos guiones al instalar y al actualizar
K="$B/dmg/Instalar FlyFUSE-ppc $V.pkg"
mkdir -p $B/obj/guiones
cp -p instalador/guiones/preinstall instalador/guiones/postinstall $B/obj/guiones/
cp -p instalador/guiones/preinstall $B/obj/guiones/preupgrade
cp -p instalador/guiones/postinstall $B/obj/guiones/postupgrade
/Developer/usr/bin/packagemaker --root $B/paquete --id net.softmac.flyfuse.pkg --version "$V" --title "FlyFUSE-ppc $V" \
    --scripts $B/obj/guiones --target 10.4 --domain system --root-volume-only --discard-forks --out "$K"
# Lo que el Instalador enseña antes de instalar
cp instalador/Antes.html "$K/Contents/Resources/ReadMe.html"
P="$K/Contents/Info.plist"
defaults write "$PWD/${P%.plist}" IFPkgFlagRelocatable -bool NO
defaults write "$PWD/${P%.plist}" IFPkgFlagFollowLinks -bool YES
defaults write "$PWD/${P%.plist}" IFPkgFlagRestartAction -string RequiredRestart
defaults delete "$PWD/${P%.plist}" IFPkgPathMappings 2>/dev/null || true
plutil -convert xml1 "$P"
plutil -lint "$P"
[ -f "$K/Contents/Resources/TokenDefinitions.plist" ] && mv "$K/Contents/Resources/TokenDefinitions.plist" $B/obj/
grep -q IFPkgPathMappings "$P" && { echo "Info.plist: siguen las reubicaciones"; exit 1; }
osacompile -o "$B/dmg/Desinstalar FlyFUSE-ppc.app" instalador/Desinstalar.applescript
cp instalador/desinstalar.sh "$B/dmg/Desinstalar FlyFUSE-ppc.app/Contents/Resources/"
cp instalador/Leeme.txt LICENCIAS.txt $B/dmg/
# Los programas guardan la ruta donde se compilan (__FILE__): que no salga el nombre de nadie. Se compila, p. ej., en /private/tmp
U=$(basename "$HOME")
if grep -rlF "/$U/" $B/paquete $B/dmg; then echo "Llevan dentro tu carpeta personal: compila fuera de ella, p. ej. en /private/tmp"; exit 1; fi
hdiutil create -quiet -srcfolder $B/dmg -volname "FlyFUSE-ppc $V" -format UDZO -imagekey zlib-level=9 -o "$B/FlyFUSE-ppc-$V.dmg"
echo "$B/FlyFUSE-ppc-$V.dmg  $(wc -c < "$B/FlyFUSE-ppc-$V.dmg" | tr -d ' ') bytes"
echo "sha1: $(openssl sha1 < "$B/FlyFUSE-ppc-$V.dmg")  (el sha256 se calcula fuera: Leopard no lo trae)"
