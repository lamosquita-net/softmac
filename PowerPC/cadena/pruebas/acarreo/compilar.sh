#!/bin/bash
# Acarreo de 64 bits entre bloques: deja en $1 el lote del G5 con las mismas 600 funciones compiladas por clang -O2 con el arreglo
# (arreglado), con la pasada quitada (rodeo) y sin optimizar (O0). Los tres tienen que dar lo que da Intel. En el G5: bash todo.sh
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
T=$G5/cadena/bin/powerpc-apple-darwin9; O=$G5/obra/pruebas/acarreo; mkdir -p "$S/lote" "$O"; mal=0
"$P/mira-llc.sh" "$G5/cadena/llvm/bin/llc" || exit 1
python3 -I "$P/genera.py" 600 > "$O/funciones.ll" || exit 1
/usr/bin/clang -w -O1 -DREFERENCIA "$P/programa.c" "$O/funciones.ll" -o "$O/intel" && "$O/intel" > "$O/referencia.h" || exit 1
/usr/bin/clang -w -O0 -I"$O" "$P/programa.c" "$O/funciones.ll" -o "$O/intel-O0" && "$O/intel-O0" || exit 1   # Intel consigo mismo
"$T-gcc" -mmacosx-version-min=10.5 -O2 -I"$O" -c "$P/programa.c" -o "$O/programa.o" || exit 1
for v in arreglado rodeo O0; do
  case $v in arreglado) op=(-O2);; rodeo) op=(-O2 -mllvm -ppc-reduce-cr-logicals=false);; O0) op=(-O0);; esac
  "$P/../../ppc-clang" -w "${op[@]}" -c "$O/funciones.ll" -o "$O/$v.o" &&
    "$T-gcc" -mmacosx-version-min=10.5 -nodefaultrpaths -static-libgcc -o "$S/lote/$v" "$O/programa.o" "$O/$v.o" && "$T-strip" -S "$S/lote/$v" || { echo "FALLO al compilar $v"; mal=1; }
done
cmp -s "$O/arreglado.o" "$O/rodeo.o" && { echo "FALLO: arreglado y rodeo son iguales, la prueba no dice nada"; mal=1; }
"$P/../mira-g4.sh" "$S"/lote/{arreglado,rodeo,O0} || mal=1
cat > "$S/lote/todo.sh" <<'L'
#!/bin/bash
# G5-CADENA, acarreo de clang. Sin ventanas; solo ejecuta los tres programas de esta carpeta y escribe salida.txt en ella.
cd "$(dirname "$0")"; { date; uname -a; md5 -r arreglado rodeo O0; for p in arreglado rodeo O0; do echo "== $p"; "./$p"; echo "salida=$?"; done; date; } 2>&1 | tee salida.txt
L
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; mal=1; fi
(cd "$S" && COPYFILE_DISABLE=1 tar czf acarreo.tgz lote && md5 -r acarreo.tgz lote/*)
[ $mal = 0 ] && echo "LOTE BIEN" || echo "LOTE CON FALLOS"; exit $mal
