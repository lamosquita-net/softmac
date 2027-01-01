#!/bin/bash
# Compila y ENLAZA en la 7,1 las pruebas de cierre del bloque 1, con GCC y con clang, y deja el lote para el G5 en $1.
# Los programas llevan libstdc++ y libgcc dentro y no exportan símbolos: así dyld no los mezcla con la libstdc++ de
# Apple que carga CoreFoundation.
set -euo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; C=$G5/cadena; T=powerpc-apple-darwin9; O=$G5/obra/pruebas; J=${JOBS:-8}
mkdir -p "$S" "$O/grande"; export PATH="$C/bin:$PATH" MACOSX_DEPLOYMENT_TARGET=10.5
printf '_main\n' > "$O/exporta.txt"
SOLO=(-nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$O/exporta.txt")
gcc_()  { "$T-g++" -mmacosx-version-min=10.5 -O2 -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 "$@"; }
clang_(){ "$P/../ppc-clang++" -O2 "$@"; }
[ -f "$O/grande/tablas.cc" ] || python3 -I "$P/gen_grande.py" "$O/grande" 600000 48 200
(cd "$O/grande" && ls g*.s | xargs -P "$J" -I{} sh -c "[ -f {}.o ] || nice -n 19 $T-as -arch ppc -o {}.o {}")
for k in gcc clang; do
  "${k}_" -std=c++20 -c "$P/1-cpp20.cc" -o "$O/1-$k.o"
  "${k}_" -std=c++20 -fobjc-exceptions -c "$P/2-cocoa.mm" -o "$O/2-$k.o"
  for f in 3-grande 3-lejos; do "${k}_" -std=c++20 -c "$P/$f.cc" -o "$O/$f-$k.o"; done
  "${k}_" -std=c++20 -fno-exceptions -c "$P/5-encoger.cc" -o "$O/5-$k.o"; gcc_ -o "$S/5-encoger-$k" "$O/5-$k.o" "${SOLO[@]}"
  "${k}_" -c "$O/grande/tablas.cc" -o "$O/tablas-$k.o"
  gcc_ -o "$S/1-cpp20-$k" "$O/1-$k.o" "${SOLO[@]}" "$C/$T/lib/libatomic.a"
  gcc_ -o "$S/2-cocoa-$k" "$O/2-$k.o" "${SOLO[@]}" -framework Cocoa -lobjc
  gcc_ -o "$S/3-grande-$k" "$O/3-grande-$k.o" "$O/tablas-$k.o" "$O"/grande/g*.o "$O/3-lejos-$k.o" "${SOLO[@]}"
  "$T-strip" -S "$S/1-cpp20-$k" "$S/2-cocoa-$k" "$S/3-grande-$k" "$S/5-encoger-$k"   # quita las rutas de esta máquina de los símbolos de depuración
  m=$S/2-cocoa-$k.app/Contents; mkdir -p "$m/MacOS"; mv "$S/2-cocoa-$k" "$m/MacOS/2-cocoa"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleExecutable</key><string>2-cocoa</string><key>CFBundleIdentifier</key><string>net.lamosquita.g5.prueba2</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><string>1</string></dict></plist>\n' > "$m/Info.plist"
done
# Prueba 4 (solo GCC): direcciones que perdían su parte alta con -mcpu=970. Se mira el ensamblador y además se ejecuta.
"$T-gcc" -mmacosx-version-min=10.5 -O2 -mcpu=970 -S "$P/4-direcciones.c" -o "$O/4.s"
awk '/^[^\t ]/{split("",c)} /lo16\(/{r=$0; sub(/.*\(/,"",r); sub(/\).*/,"",r); if(r in c){print "FALLO: dirección sin parte alta:" $0; m=1}}
  {split($2,a,","); delete c[a[1]]} $1=="li"&&a[2]=="0"{c[a[1]]=1} END{exit m}' "$O/4.s"
"$T-gcc" -mmacosx-version-min=10.5 -nodefaultrpaths -static-libgcc -o "$S/4-direcciones-gcc" "$O/4.s"; "$T-strip" -S "$S/4-direcciones-gcc"
cat > "$S/lote.sh" <<'L'
#!/bin/bash
# G5-CADENA. Solo ejecuta los programas de esta carpeta. La prueba 2 enseña una ventana 4 s: hace falta la sesión gráfica abierta.
cd "$(dirname "$0")"; { date; sw_vers; for p in 1-cpp20-* 2-cocoa-*.app/Contents/MacOS/2-cocoa 3-grande-* 4-* 5-*; do echo "== $p"; md5 -q "$p"; /usr/bin/time "./$p"; echo "salida=$?"; done; } > salida-lote.txt 2>&1; grep -E '^==|RESULTADO|FALLO|salida=|malloc: \*\*\*|terminated' salida-lote.txt; echo "quejas de malloc: $(grep -c 'malloc: \*\*\*' salida-lote.txt)"
L
chmod +x "$S/lote.sh"; ls -l "$S"
if LC_ALL=C grep -a -r -l "$HOME" "$S"; then echo "FALLO: esos ficheros llevan rutas de esta máquina"; exit 1; fi
