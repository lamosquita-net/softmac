#!/bin/bash
# content_shell en el G5: abre una página local y recoge consola, foto de su ventana y fallos. No usa la red, no borra nada y no para nada ajeno.
# Uso: bash todo.sh [paso...]   Pasos: clases unidades vacia basica extensa unproceso sinjit letras reparto repite mojo iosurface
cd "$(dirname "$0")" || exit 1
# Por ssh, 10.5 no da la lista de ventanas y no saldrían las fotos: el guion se vuelve a lanzar desde la sesión gráfica, con «open».
if [ -z "$DENTRO" ]; then
  C=$PWD/Corre.app/Contents; mkdir -p "$C/MacOS" salida; : > salida/corre.txt
  echo '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>corre</string><key>CFBundleIdentifier</key><string>net.flyweb.prueba.corre</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><string>1</string></dict></plist>' > "$C/Info.plist"
  printf '#!/bin/bash\nDENTRO=1 exec bash "%s/todo.sh" %s > "%s/salida/corre.txt" 2>&1 < /dev/null\n' "$PWD" "$*" "$PWD" > "$C/MacOS/corre"; chmod +x "$C/MacOS/corre"
  open Corre.app || exit 1
  n=0; until grep -q '^terminado' salida/corre.txt || [ $n -ge 2400 ]; do sleep 2; n=$((n + 2)); done; cat salida/corre.txt; exit
fi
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
  ps -axww -o pid,ppid,%cpu,rss,vsz,time,command | grep -F "$R/Content Shell.app/" | grep -v grep | cut -c1-4000 > "$A/$n.procesos"
  [ -z "$REPARTO" ] || for e in $(awk '/type=renderer/ {print $1}' "$A/$n.procesos"); do for h in vmmap heap; do perl -e 'alarm 180; exec @ARGV' /usr/bin/$h $e > "$A/$n-$h-$e.txt" 2>&1; done; done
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
  grep -h 'is implemented in both' "$A/$n.txt" | awk '{print "   MAL clase repetida:", $3}' | sort | uniq -c | tee -a "$A/resumen.txt"
  di "   $(grep -ho 'FIN [0-9]* mal' "$A/$n.txt" | head -1); MAL: $(grep -c 'MAL ' "$A/$n.txt"); informes de fallo: $(ls "$A/fallos-$n" | wc -l)"
  tar czf "$R/resultados.tgz" -C "$R" salida
}
for q in ${*:-clases basica extensa unidades}; do case $q in
  unidades) for x in unidades/*; do [ -f "$x" ] || continue; n=$(basename "$x"); mkdir -p "$A/tmp"; di "== $n: $(date)"
    TMPDIR="$A/tmp" perl -e 'alarm 1500; exec @ARGV' "$x" --gtest_color=no > "$A/$n.txt" 2>&1; di "   estado $?; $(grep -E 'PASSED|FAILED TEST' "$A/$n.txt" | tr -d '\n')"; grep '^\[  FAILED' "$A/$n.txt" | sort -u | head -20 | tee -a "$A/resumen.txt"; done ;;
  vacia) abre vacia 40 about:blank ;;
  basica) abre basica 300 "file://$R/basica.html" ;;
  extensa) abre extensa 600 "file://$R/extensa.html" --enable-features=FlyWebSoftwareVp9Av1 ;;   # FlyWeb esconde VP9 y AV1 a las webs; aquí se prueban
  letras) abre letras 300 "file://$R/letras.html"; abre letras-foto 120 "file://$R/letras-foto.html"
    # La memoria del proceso de la página, en suelta-*.procesos: se compara con el control (c, sin letras) y con la caché de Skia ya renovada (1v y 120v deben dar lo mismo). 1hM: lo que cuesta cada tamaño de la letra del sistema.
    for n in 10 60 120 240 10c 120c 1v 120v 1h1000 1h2000 1h4500; do abre suelta-$n 400 "file://$R/letras-suelta.html#$n" --js-flags=--expose-gc; done ;;
  reparto) REPARTO=1; for n in 1d1000 1e1000 1e3000; do abre reparto-$n 400 "file://$R/letras-suelta.html#$n" --js-flags=--expose-gc; done; REPARTO= ;;   # en qué se va la memoria de la página
  repite) for i in 1 2 3 4 5; do for n in 1v 120v; do abre suelta-$n-$i 400 "file://$R/letras-suelta.html#$n" --js-flags=--expose-gc; done; done ;;   # una sola medida varía unos MB
  *.html) abre "$(basename "$q" .html)" 120 "file://$R/$q" ;;   # cualquier otra página de la carpeta
  mojo) for h in pan-tilt zoom none; do for n in mojo mojo-viejo; do abre $n-$h 200 "file://$R/$n.html#$h" --enable-blink-features=MojoJS --use-fake-ui-for-media-stream \
    --use-fake-device-for-media-stream=device-count=2,hardware-support=$h; done; done ;;   # JavaScript y C++ se pasan booleanos; cámaras y micrófonos falsos
  iosurface) ./prueba-iosurface > "$A/iosurface.txt" 2>&1; di "== iosurface: estado $?; $(tail -1 "$A/iosurface.txt")"; grep MAL "$A/iosurface.txt" | head -20 | tee -a "$A/resumen.txt" ;;
  unproceso) abre unproceso 300 "file://$R/basica.html" --single-process ;;
  sinjit) abre sinjit 300 "file://$R/basica.html" --js-flags=--jitless ;;
  clases) "$R/Content Shell.app/Contents/MacOS/clases" "$R/Content Shell.app/Contents/Frameworks/Content Shell Framework.framework/Content Shell Framework" > "$A/clases.txt" 2>&1; di "== clases: estado $?; $(grep revisa-clases "$A/clases.txt" | head -5)" ;;
esac; done
# Si la normal no llega al final, las dos variantes dicen de qué lado está el fallo.
if [ $# = 0 ] && ! grep -q 'FIN 0 mal' "$A/basica.txt" && ! grep -q 'FIN [0-9]* mal' "$A/extensa.txt"; then
  abre unproceso 300 "file://$R/basica.html" --single-process
  abre sinjit 300 "file://$R/basica.html" --js-flags=--jitless
fi
di "terminado: $(date)"; tar czf "$R/resultados.tgz" -C "$R" salida
