#!/bin/bash
# Abre una página en content_shell sin robar el foco y saca su consola.
# Uso: probar.sh <base> <Content Shell.app> <página o URL> <registro> [segundos] [opciones…]
# Se abre una copia (clon) oculta y sin activar (open -g -j). No vale LSUIElement: content_shell se tomaría por un auxiliar.
set -u
B=$1 APP=$2 PAG=$3 REG=$4 SEG=${5:-60}; shift 5 2>/dev/null || shift $#
T=$(mktemp -d "$B/prueba.XXXXXX"); trap 'rm -rf "$T"' EXIT
cp -cR "$APP" "$T/CS.app"
# Por http local: con file:// no se dejan cargar módulos desde un blob:.
case $PAG in *:*) U=$PAG ;; *) PU=$((20000 + RANDOM % 20000))
  python3 -I -m http.server "$PU" --bind 127.0.0.1 --directory "$(dirname "$PAG")" >/dev/null 2>&1 & SV=$!
  trap 'kill $SV 2>/dev/null; rm -rf "$T"' EXIT; sleep 1; U=http://127.0.0.1:$PU/$(basename "$PAG") ;; esac
: > "$REG"
open -g -j -n "$T/CS.app" --stderr "$REG" --stdout "$REG" --args --user-data-dir="$T/perfil" --data-path="$T/perfil" --enable-logging=stderr --use-mock-keychain --disable-backgrounding-occluded-windows --disable-renderer-backgrounding --disable-background-timer-throttling --disable-features=DialMediaRouteProvider "$@" "$U"
for ((i=0; i<SEG; i++)); do grep -q '^FIN \|FIN [0-9]* mal' "$REG" && break; sleep 1; done
P=$(pgrep -f "$T/CS.app/Contents/MacOS" | tr '\n' ' '); echo "tras ${i}s; procesos propios vivos: $(echo $P | wc -w)"
pkill -f "$T/CS.app/"; sleep 1; pkill -9 -f "$T/CS.app/"
sed -n '/RESULTADO/,/FIN [0-9]* mal/p' "$REG"
grep -iE 'FATAL|Check failed|Received signal|crash|render.*gone' "$REG" | head -20
