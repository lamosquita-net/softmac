#!/bin/sh
# FlyFUSE: desinstalar. Mueve lo instalado a la Papelera de quien desinstala, en una carpeta con la fecha.
# No borra nada. Con «restaurar», devuelve a su sitio lo que la instalación había apartado (p. ej. MacFUSE).
# Los avisos van por stderr: es lo que AppleScript enseña en la ventana de error.
# Uso (como root): desinstalar.sh <carpeta de la Papelera> <usuario> [restaurar]
PAPELERA="$1"; U="$2"; R="$3"
S="/Library/Application Support/FlyFUSE"
case "$U" in ''|*[!A-Za-z0-9._-]*) echo "usuario no válido" >&2; exit 1;; esac
[ -d "$PAPELERA" ] || { echo "no encuentro la Papelera" >&2; exit 1; }
[ -f "$S/instalado.txt" ] || { echo "FlyFUSE no está instalado" >&2; exit 1; }
if mount | grep -q '(fusefs'; then echo "Antes expulsa los discos montados con FlyFUSE." >&2; exit 1; fi
kextunload -b net.softmac.flyfuse 2>/dev/null
D="$PAPELERA/FlyFUSE desinstalado $(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$D" || exit 1
while read -r r; do
    case "$r" in /*) ;; *) continue;; esac
    if [ -e "$r" ] || [ -L "$r" ]; then mkdir -p "$D$(dirname "$r")" && mv "$r" "$D$r"; fi
done < "$S/instalado.txt"
# Lo apartado al instalar: la vez más antigua es lo que había antes de FlyFUSE
if [ "$R" = restaurar ] && [ -d "$S/apartado" ]; then
    A="$S/apartado/$(ls "$S/apartado" | head -1)"
    while read -r r; do
        case "$r" in /*) ;; *) continue;; esac
        if { [ -e "$A$r" ] || [ -L "$A$r" ]; } && [ ! -e "$r" ]; then mkdir -p "$(dirname "$r")" && mv "$A$r" "$r"; fi
    done < "$S/instalado.txt"
fi
mv "$S" "$D/FlyFUSE (Application Support)"
for r in /Library/Receipts/Instalar\ FlyFUSE*.pkg; do [ -e "$r" ] && mv "$r" "$D/"; done
pkgutil --forget net.softmac.flyfuse.pkg >/dev/null 2>&1
chown -R "$U" "$D"
exit 0
