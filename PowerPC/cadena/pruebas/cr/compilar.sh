#!/bin/bash
# cr2, cr3 y cr4: deja en $1 el lote del G5. En el G5: bash todo.sh
# Programas: cr-gcc y cr-clang (las bibliotecas de la cadena y nada nuestro en esos registros; tienen que dar BIEN) y usa-gcc y usa-clang (lo
# mismo dejando a los compiladores usarlos; tienen que FALLAR en los casos A, o la prueba no dice nada).
# Si en la carpeta hay antes-* o fija-* (los mismos con otra cadena, puestos a mano), todo.sh los pasa también, para comparar.
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta del lote}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
C=$G5/cadena; T=$C/bin/powerpc-apple-darwin9; O=$G5/obra/pruebas/cr; mkdir -p "$S/lote" "$O"; mal=0
SIN=(-ffixed-cr2 -ffixed-cr3 -ffixed-cr4); OP=(-O2 -std=c++20)
# Regla B en el código que sale: un ensamblador que pisa cr2 se guarda y se devuelve, con los dos compiladores.
printf 'int g(int); int pisa(int a) { __asm__ volatile("crclr 8" ::: "cr2"); return g(a) + 1; }\n' > "$O/asm.c"
"$T-gcc" -mmacosx-version-min=10.5 -O2 "${SIN[@]}" -S "$O/asm.c" -o "$O/asm-gcc.s" && "$P/../../ppc-clang" -w -O2 -S "$O/asm.c" -o "$O/asm-clang.s" || mal=1
for k in gcc clang; do grep -q 'mfcr' "$O/asm-$k.s" && grep -qE 'mtcrf 32' "$O/asm-$k.s" && echo "BIEN  $k guarda cr2 si un ensamblador lo pisa" || { echo "FALLO $k no guarda cr2 si un ensamblador lo pisa"; mal=1; }; done
"$T-as" -arch ppc "$P/vigila.s" -o "$O/vigila.o" || exit 1
printf '_main\n' > "$O/exporta.txt"
g() { "$T-g++" -mmacosx-version-min=10.5 -fobjc-exceptions "${OP[@]}" "$@"; }; k() { "$P/../../ppc-clang++" -w -fblocks -isystem "$C/flyweb" -fobjc-exceptions "${OP[@]}" "$@"; }
g "${SIN[@]}" -c "$P/cr.mm" -o "$O/cr-gcc.o" && g -c "$P/cr.mm" -o "$O/usa-gcc.o" && k -c "$P/cr.mm" -o "$O/cr-clang.o" &&
  k -mllvm -ppc-darwin-reserve-nonvolatile-cr=false -c "$P/cr.mm" -o "$O/usa-clang.o" || exit 1
for p in cr-gcc cr-clang usa-gcc usa-clang; do
  g -o "$S/lote/$p" "$O/$p.o" "$O/vigila.o" "$C/flyweb/libarc.a" -nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt" -framework Cocoa -lobjc && "$T-strip" -S "$S/lote/$p" || mal=1
done
"$P/../mira-cr.sh" "$O"/cr-{gcc,clang}.o || mal=1
"$P/../mira-cr.sh" "$O"/usa-{gcc,clang}.o && { echo "FALLO: los de control tampoco los usan"; mal=1; }
"$P/../mira-cr.sh" "$C"/powerpc-apple-darwin9/lib/lib{stdc++,supc++,atomic}.a "$C/flyweb/libarc.a" || mal=1
cat > "$S/lote/todo.sh" <<'L'
#!/bin/bash
# G5-CADENA, cr2-cr4. Necesita la sesión gráfica: abre una ventana fuera de la pantalla, sin ponerse delante. Escribe salida.txt aquí.
# Esperado: cr-* BIEN; usa-* MAL en casos A (o un cierre: son los de control); «cruza» puede fallar o cerrarse, y se compara entre ellos.
cd "$(dirname "$0")"; export NSQuitAlwaysKeepsWindows=NO
{ date; uname -a; md5 -r cr-* usa-* antes-* fija-* 2>/dev/null
  for p in cr-* usa-* antes-* fija-*; do [ -x "$p" ] || continue; echo "== $p"; "./$p"; echo "salida=$?"; done
  for p in cr-* antes-*; do [ -x "$p" ] || continue; echo "== $p cruza"; "./$p" cruza; echo "salida=$?"; done; date; } 2>&1 | tee salida.txt
L
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: rutas de esta máquina"; mal=1; fi
(cd "$S" && COPYFILE_DISABLE=1 tar czf cr.tgz lote && md5 -r cr.tgz lote/*)
[ $mal = 0 ] && echo "LOTE BIEN" || echo "LOTE CON FALLOS"; exit $mal
