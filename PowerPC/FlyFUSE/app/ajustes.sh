#!/bin/bash -p
# FlyFUSE.app: activa o quita la escritura en ajustes.txt, como administrador.   ajustes.sh exfat|ntfs si|no
# -p: lo lanza AuthorizationExecuteWithPrivileges, que solo da el usuario efectivo.
export PATH=/usr/bin:/bin
A="/Library/Application Support/FlyFUSE/ajustes.txt"
case "$1 $2" in "exfat si"|"exfat no"|"ntfs si"|"ntfs no") ;; *) exit 64;; esac
umask 022
T="$A.nuevo"
{ grep -viE "^$1 escritura (si|no)$" "$A"; echo "$1 escritura $2"; } > "$T" && chown root:wheel "$T" && mv -f "$T" "$A"
