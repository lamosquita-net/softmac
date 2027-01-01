#!/bin/bash
# Prueba de la cadena definitiva: lo compila todo en la 7,1 y deja en $1 la carpeta para el G5, con sus sumas. En el G5: bash todo.sh
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva} JOBS=${JOBS:-8}; X=$G5/obra/arc-casos; mal=0; mkdir -p "$S/lote"
paso() { echo "=== $1"; shift; "$@" || { echo "=== FALLA"; mal=1; }; }
paso 'bool' "$P/bool/compilar.sh" "$S/lote/bool"
paso 'arc' "$P/arc/compila.sh" "$X"; mkdir -p "$S/lote/arc"; cp "$X"/lote/* "$S/lote/arc/"
paso 'cadena' "$P/compilar.sh" "$S/lote/base"
paso 'r1' "$P/../../rust/pruebas/r1/compilar.sh" "$S/lote/r1"
paso 'mira-g4' "$P/g4/compilar.sh"
paso 'G4' "$P/mira-g4.sh" "$S"/lote/bool/bool-* "$S"/lote/arc/{arc,oculta,hilos}-* "$S"/lote/base/{1,3}-* "$S"/lote/base/2-*/Contents/MacOS/2-cocoa "$S"/lote/r1/r1-* "$G5"/cadena/powerpc-apple-darwin9/lib/lib{stdc++,supc++,atomic}.a "$G5"/cadena/lib/gcc/powerpc-apple-darwin9/*/libgcc{,_eh}.a "$G5"/cadena/flyweb/libarc.a
cat > "$S/lote/todo.sh" <<'L'
#!/bin/bash
# G5-CADENA, cadena definitiva. Solo ejecuta los programas de esta carpeta y escribe en ella. base/2-cocoa enseña una ventana 4 s.
# Esperado: dos cierres a propósito (arc/pisa-revisado y r1 «panico»), que dejan informe en CrashReporter.
cd "$(dirname "$0")"; V=vuelta; mkdir -p $V; Q=${1:-60}
corre() { local n=$1; shift; echo "== $n"; "$@" > "$V/$n.txt" 2>&1; echo "salida=$?" | tee -a "$V/$n.txt"; grep -E 'RESULTADO|FALLO|MAL|revisa-clases|la madre lee|^dato' "$V/$n.txt"; }
{ date; sw_vers; uname -a
  md5 -r */* 2>/dev/null | grep -v "$V/" > $V/md5-g5.txt
  for p in gcc clang; do corre bool-$p bool/bool-$p; done
  for o in O0 O2; do for p in arc oculta; do corre $p-$o env FLYWEB_REVISA_CLASES=1 arc/$p-$o; done; done
  corre carrera arc/carrera; corre hilos-O0 arc/hilos-O0 $Q; corre hilos-O2 arc/hilos-O2 $((Q*3))
  corre pisa-sin-revisar arc/pisa-sin-revisar; corre pisa-revisado arc/pisa-revisado
  # Cómo hace Leopard el release: solo se lee.
  otool -tV /System/Library/Frameworks/Foundation.framework/Foundation -p '-[NSObject release]' 2>/dev/null | head -40 > $V/release.txt
  otool -tV /System/Library/Frameworks/CoreFoundation.framework/CoreFoundation -p _CFRelease 2>/dev/null | head -260 > $V/cfrelease.txt
  echo "== base"; bash base/lote.sh; cp base/salida-lote.txt $V/base.txt
  echo "== r1"; bash r1/lote.sh 100 | grep -vE '^thread|^note'; cp r1/salida-lote.txt $V/r1.txt
  echo "quejas de malloc en todo: $(cat $V/*.txt r1/*.err | grep -c 'malloc: \*\*\*')"; date; } 2>&1 | tee $V/resumen.txt
L
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; mal=1; fi
(cd "$S" && COPYFILE_DISABLE=1 tar czf lote.tgz lote && md5 -r lote.tgz | tee lote.md5; (cd lote && find . -type f ! -name md5.txt -exec md5 -r {} + > ../ficheros.md5)); du -sh "$S"/lote*
[ $mal = 0 ] && echo "LOTE BIEN" || echo "LOTE CON FALLOS"; exit $mal
