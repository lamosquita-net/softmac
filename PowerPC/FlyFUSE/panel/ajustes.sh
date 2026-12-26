#!/bin/bash -p
# FlyFUSE.prefPane: cambia un ajuste en ajustes.txt, como administrador.   ajustes.sh exfat|ntfs|ext4 escritura|cargar si|no
# -p: lo lanza AuthorizationExecuteWithPrivileges, que solo da el usuario efectivo. El fichero nuevo ya nace de root.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
A="/Library/Application Support/FlyFUSE/ajustes.txt"
case "$1" in exfat|ntfs|ext4) ;; *) exit 64;; esac
case "$2" in escritura|cargar) ;; *) exit 64;; esac
case "$3" in si|no) ;; *) exit 64;; esac
umask 022
T="$A.nuevo"
{ grep -viE "^$1 $2 (si|no)$" "$A"; echo "$1 $2 $3"; } > "$T" && mv -f "$T" "$A"
