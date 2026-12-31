#!/bin/sh
# FlyFUSE-ppc: desinstalar. Mueve lo instalado a la Papelera de quien desinstala, en una carpeta con la fecha.
# No borra nada. Con «restaurar», devuelve a su sitio lo que la instalación había apartado (p. ej. MacFUSE).
# Los avisos van por stderr: es lo que AppleScript enseña en la ventana de error.
# Uso (como root): desinstalar.sh <carpeta de la Papelera> <usuario> [restaurar]
PAPELERA="$1"; U="$2"; R="$3"
RZ=""   # raíz del sistema; solo cambia en los ensayos sobre una copia
S="$RZ/Library/Application Support/FlyFUSE"
case "$U" in ''|*[!A-Za-z0-9._-]*) echo "usuario no válido" >&2; exit 1;; esac
[ -d "$PAPELERA" ] || { echo "no encuentro la Papelera" >&2; exit 1; }
[ -f "$S/instalado.txt" ] || { echo "FlyFUSE-ppc no está instalado" >&2; exit 1; }
if mount | grep -q '(fusefs'; then echo "Antes expulsa los discos montados con FlyFUSE-ppc." >&2; exit 1; fi
kextunload -b net.softmac.flyfuse 2>/dev/null
D="$PAPELERA/FlyFUSE desinstalado $(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$D" || { echo "no puedo crear la carpeta en la Papelera" >&2; exit 1; }

FALLOS=""
hay() { [ -e "$1" ] || [ -L "$1" ]; }
# mover <origen> <destino>: apunta en FALLOS lo que no haya salido de su sitio
mover() {
    mkdir -p "$(dirname "$2")" && mv "$1" "$2"
    if hay "$1" || ! hay "$2"; then FALLOS="$FALLOS
$1"; fi
}
# si ha fallado algo, lo dice y termina con error
comprobar() {
    [ -z "$FALLOS" ] && return
    chown -R "$U" "$D"
    echo "$1$FALLOS" >&2
    exit 1
}

while read -r r; do
    case "$r" in /*) ;; *) continue;; esac
    if hay "$RZ$r"; then mover "$RZ$r" "$D$r"; fi
done < "$S/instalado.txt"
# Con fallos se queda aquí: la lista y lo apartado siguen en su sitio y se puede repetir
comprobar "FlyFUSE-ppc no se ha desinstalado del todo. No se ha podido mover a la Papelera:"

# Lo apartado al instalar: la vez más antigua es lo que había antes de FlyFUSE-ppc
if [ "$R" = restaurar ] && [ -d "$S/apartado" ]; then
    A="$S/apartado/$(ls "$S/apartado" | head -1)"
    while read -r r; do
        case "$r" in /*) ;; *) continue;; esac
        if hay "$A$r" && ! hay "$RZ$r"; then mover "$A$r" "$RZ$r"; fi
    done < "$S/instalado.txt"
    comprobar "FlyFUSE-ppc está quitado, pero no se ha podido devolver a su sitio:"
fi
mover "$S" "$D/FlyFUSE-ppc (Application Support)"
for r in "$RZ"/Library/Receipts/Instalar\ FlyFUSE*.pkg; do
    if hay "$r"; then mover "$r" "$D/$(basename "$r")"; fi
done
[ -z "$RZ" ] && pkgutil --forget net.softmac.flyfuse.pkg >/dev/null 2>&1
comprobar "FlyFUSE-ppc está quitado, pero ha quedado sin mover:"
chown -R "$U" "$D"
exit 0
