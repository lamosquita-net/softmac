#!/bin/bash
# Prepara el lote de content_shell para el G5. Uso: lote.sh <src> <out> <carpeta de lotes> <nombre> [prueba de unidades...]   En el G5: bash todo.sh
set -eu
A=$(cd "$(dirname "$0")" && pwd); S=$(cd "$1" && pwd); O=$2; L=$3; N=$4; D=$L/$N; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
[ ! -e "$D" ] || { echo "ya existe $D"; exit 1; }
mkdir -p "$D"; cp -Rc "$S/out/$O/Content Shell.app" "$D/"; cp "$A"/{todo.sh,basica.html,extensa.html} "$D/"
[ -z "${DATOS:-}" ] || python3 "$A/letras.py" "$DATOS" "$D"   # DATOS=<src con third_party/test_fonts>: páginas del paso «letras»
python3 "$A/mojo.py" "$S" "$O" "$D"
node "$A/mojo-bytes.js" "$S/out/$O/gen/mojo/public/js/mojo_bindings_lite.js" | tail -1
M="$D/Content Shell.app/Contents/Frameworks/Content Shell Framework.framework/Versions/C"
python3 "$A/../../../cadena/arc/revisa-clases.py" "$M/Content Shell Framework"   # ninguna clase puede escribir encima de su madre
# Una sola copia de las clases de la capa y de las tablas de ARC por proceso: la del marco (README, «Una sola copia de ARC»).
# Los dos complementos de prueba de PPAPI llevan dentro «base», que usa ARC. Ninguna prueba los carga y FlyWeb no los lleva.
n=$(find "$D/Content Shell.app" -type f -perm +111 ! -name 'blink_*test_plugin' | while read -r x; do nm "$x" 2>/dev/null | grep -q 'objc_class_name_FlyWebBloque$' && echo "$x"; done || true)
[ "$n" = "$M/Content Shell Framework" ] || { echo "la capa de Objective-C no está una sola vez, en el marco:"; echo "$n"; exit 1; }
mkdir -p "$D/unidades/Libraries"; cp "$M/Libraries/"libtest_trace_processor.dylib "$D/unidades/Libraries/"; shift 4; for x; do cp "$S/out/$O/$x" "$D/unidades/"; done
"$G5/cadena/bin/powerpc-apple-darwin9-gcc" -std=gnu99 -O2 -isysroot "$G5/sdk/MacOSX10.5.sdk" -mmacosx-version-min=10.5 "$A/foto.c" -framework ApplicationServices -o "$D/foto"
(cd "$S/out/$O"; "$A/../herramientas/clang" -c -O2 -Wno-deprecated-declarations "$A/../leopard/prueba-iosurface.c" -o "$D/prueba-iosurface.o"
  "$A/../herramientas/clang" "$D/prueba-iosurface.o" leopard/libleopard.a -framework ApplicationServices -framework CoreFoundation -framework Security -o "$D/prueba-iosurface")
mv "$D"/prueba-iosurface.{o,enlace} "$S/out/$O/leopard/" 2>/dev/null || true
"$G5/cadena/bin/powerpc-apple-darwin9-gcc" -std=gnu99 -O2 -isysroot "$G5/sdk/MacOSX10.5.sdk" -mmacosx-version-min=10.5 "$A/clases.c" -lobjc -o "$D/Content Shell.app/Contents/MacOS/clases"
find "$D" -type f -perm +111 ! -name todo.sh | while read -r x; do
  "$A/../herramientas/strip" -S "$x"
  ! strings -a "$x" | grep -q "$HOME" || { echo "lleva una ruta de esta máquina: $x"; exit 1; }
done
tar czf "$D.tgz" -C "$L" "$N"; ls -la "$D.tgz"; shasum -a 256 "$D.tgz"; md5 -q "$D.tgz"
