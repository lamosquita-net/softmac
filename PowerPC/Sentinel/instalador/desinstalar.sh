#!/bin/sh
# Sentinel: desinstalar. Para el servicio, descarga la kext y mueve lo instalado a la Papelera de quien desinstala,
# en una carpeta con la fecha (con sus reglas y el registro). No borra nada.
# Uso (como root): desinstalar.sh <carpeta de la Papelera> <usuario>
PAPELERA="$1"; U="$2"
case "$U" in ''|*[!A-Za-z0-9._-]*) echo "usuario no válido"; exit 1;; esac
[ -d "$PAPELERA" ] || { echo "no encuentro la Papelera"; exit 1; }
D="$PAPELERA/Sentinel desinstalado $(date +%Y-%m-%d_%H%M%S)"
P=/Library/LaunchDaemons/net.softmac.sentinel.plist
[ -f "$P" ] && launchctl unload -w "$P" 2>/dev/null
killall sentineld 2>/dev/null
killall Sentinel 2>/dev/null
sleep 1
kextunload -b net.softmac.sentinel 2>/dev/null
mkdir -p "$D" || exit 1
for f in /Applications/Sentinel.app "/Library/Application Support/Sentinel" "$P" /Library/Logs/Sentinel; do
    [ -e "$f" ] && mv "$f" "$D/"
done
pkgutil --forget net.softmac.sentinel.pkg >/dev/null 2>&1
chown -R "$U" "$D"
exit 0
