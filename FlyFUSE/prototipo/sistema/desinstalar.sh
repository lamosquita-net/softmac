#!/bin/sh
# Quita FlyFUSE: lo pasa todo a una carpeta de la Papelera de quien lo pide; no borra nada. Uso: sudo sh desinstalar.sh
[ "$(id -u)" = 0 ] || { echo "Hay que ejecutarlo con sudo"; exit 1; }
if mount | grep -qE '^(/dev/)?disk[0-9s]+(@FlyFUSE:|/).* \(nfs|\(fly(ntfs|ext)[,)]' || pgrep -qf '/Library/Filesystems/flyfuse_'; then echo "Expulsa antes los discos abiertos con FlyFUSE"; exit 1; fi
U=${SUDO_USER:-root}; H=$(eval echo "~$U"); D="$H/.Trash/FlyFUSE $(date '+%Y-%m-%d %H.%M.%S')"; mkdir -p "$D" || exit 1
for f in /Library/Filesystems/flyfuse_ntfs.fs /Library/Filesystems/flyfuse_ext.fs "/Library/Application Support/FlyFUSE" /Library/PreferencePanes/FlyFUSE.prefPane /Applications/FlyFUSE.app; do [ -e "$f" ] && mv "$f" "$D/" && echo "A la Papelera: $f"; done
chown -R "$U" "$D"; for x in panel ntfs ext app; do pkgutil --forget net.lamosquita.flyfuse.pkg.$x >/dev/null 2>&1; done; echo "Hecho. Reinicia para que macOS deje de ver los formatos."
