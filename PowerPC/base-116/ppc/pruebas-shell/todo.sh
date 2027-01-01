#!/bin/bash
# content_shell en el G5: abre una página local y recoge consola, foto de su ventana y fallos. No usa la red, no borra nada y no para nada ajeno.
# Uso: bash todo.sh [paso...]   Pasos: vacia basica unproceso sinjit
cd "$(dirname "$0")" || exit 1
R=$PWD; A=$R/salida; X="$R/Content Shell.app/Contents/MacOS/Content Shell"; mkdir -p "$A"; ulimit -c 0
di() { echo "$*" | tee -a "$A/resumen.txt"; }
# Solo los procesos que cuelgan de esta carpeta: se buscan por su ruta completa.
mios() { ps -axww -o pid=,command= | grep -F "$R/Content Shell.app/" | grep -v grep | awk '{print $1}'; }
trap 'kill $(mios) 2>/dev/null; exit 130' INT TERM HUP
sw_vers > "$A/equipo.txt"; sysctl -n hw.model hw.ncpu hw.memsize >> "$A/equipo.txt"; df -k "$R" >> "$A/equipo.txt"
abre() { # abre <nombre> <segundos> <url> [opciones]
  local n=$1 s=$2 u=$3 p e i; shift 3
  [ -z "$(mios)" ] || { di "== $n: ya hay un content_shell de este lote en marcha"; return 1; }
  touch "$A/$n.marca"; mkdir -p "$A/perfil-$n"; di "== $n: $(date)"
  "$X" --no-sandbox --disable-gpu --use-mock-keychain --data-path="$A/perfil-$n" --user-data-dir="$A/perfil-$n" --enable-logging=stderr \
    --host-resolver-rules="MAP * ~NOTFOUND" --disable-background-networking --content-shell-host-window-size=900x700 "$@" "$u" > "$A/$n.txt" 2>&1 & p=$!
  for ((i = 0; i < s; i++)); do
    kill -0 $p 2>/dev/null || break
    grep -q 'FIN [0-9]* mal' "$A/$n.txt" && { sleep 3; break; }
    sleep 1
  done
  ps -axww -o pid,ppid,%cpu,rss,vsz,time,command | grep -F "$R/Content Shell.app/" | grep -v grep | cut -c1-400 > "$A/$n.procesos"
  if kill -0 $p 2>/dev/null; then
    ./foto $p "$A/$n" > "$A/$n.foto" 2>&1
    grep -q 'FIN [0-9]* mal' "$A/$n.txt" || for e in $(mios); do /usr/bin/sample $e 3 -file "$A/$n-muestra-$e.txt" > /dev/null 2>&1; done
    di "   vivo a los $i s; $(grep -c . "$A/$n.procesos") procesos"
    kill $p; for ((e = 0; e < 15; e++)); do [ -z "$(mios)" ] && break; sleep 1; done
    [ -z "$(mios)" ] || { di "   no se cierra en 15 s: kill -9"; kill -9 $(mios); }
    wait $p; di "   estado al cerrar: $?"
  else
    wait $p; di "   se cerró solo a los $i s, estado $?"; kill $(mios) 2>/dev/null
  fi
  sleep 4; mkdir -p "$A/fallos-$n"
  find ~/Library/Logs/CrashReporter -name 'Content Shell*' -newer "$A/$n.marca" -exec cp {} "$A/fallos-$n/" \; 2>/dev/null
  grep -hE 'FATAL|Received signal|uncaught exception|dyld:|terminating' "$A/$n.txt" | cut -c1-300 | sort -u | head -8 | tee -a "$A/resumen.txt"
  di "   $(grep -ho 'FIN [0-9]* mal' "$A/$n.txt" | head -1); MAL: $(grep -c 'MAL ' "$A/$n.txt"); informes de fallo: $(ls "$A/fallos-$n" | wc -l)"
  tar czf "$R/resultados.tgz" -C "$R" salida
}
for q in ${*:-vacia basica}; do case $q in
  vacia) abre vacia 40 about:blank ;;
  basica) abre basica 300 "file://$R/basica.html" ;;
  unproceso) abre unproceso 300 "file://$R/basica.html" --single-process ;;
  sinjit) abre sinjit 300 "file://$R/basica.html" --js-flags=--jitless ;;
esac; done
# Si la normal no llega al final, las dos variantes dicen de qué lado está el fallo.
if [ $# = 0 ] && ! grep -q 'FIN 0 mal' "$A/basica.txt"; then
  abre unproceso 300 "file://$R/basica.html" --single-process
  abre sinjit 300 "file://$R/basica.html" --js-flags=--jitless
fi
di "terminado: $(date)"; tar czf "$R/resultados.tgz" -C "$R" salida
