#!/bin/bash
# net_unittests «compilado» en otra fecha, para el lote con FECHA: sin esto no arranca, porque pide que entre las dos no haya 70 días.
# Solo dos ficheros miran la fecha de compilación. Los compila aparte y vuelve a enlazar; out/ no cambia.
# Uso: FECHA=segundos net-fecha.sh <src> <out> <carpeta de salida>      Después: EJECUTABLE=<carpeta>/net_unittests FECHA=… lote.sh …
set -eu
S=$(cd "$1" && pwd); O=$2; mkdir -p "$3"; D=$(cd "$3" && pwd); C=$((FECHA / 86400 * 86400 + 5 * 3600 - 86400))
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva} PATH="$S/buildtools/mac:$PATH"; cd "$S/out/$O"
R=obj/net/net_unittests/run_all_unittests.o; E=obj/net/http/transport_security_state_generated_files/transport_security_state.o
N=$(ninja -t deps | awk '/^obj/{o=$1} /generated_build_date/{print o}' | sed 's/:$//' | grep -v '^obj/base/base_unittests/' | sort)
[ "$N" = "$(printf '%s\n' "$R" "$E" | sort)" ] || { echo "otros ficheros miran la fecha:"; echo "$N"; exit 1; }
cp net_unittests.enlace "$D/enlace"
for o in $R $E; do
  n=$D/$(basename $o); orden=$(ninja -t commands -s $o | tail -1); [[ $orden == *" -o $o"* ]]
  orden=${orden//$o.d/$n.d}; eval "${orden/ -o $o/ -DBASE_GENERATED_BUILD_DATE_TIMESTAMP=$C -o $n}"
  sed -i '' "s|^$o\$|$n|" "$D/enlace"; grep -qx "$n" "$D/enlace"
done
sed -i '' "s|^\./net_unittests\$|$D/net_unittests|" "$D/enlace"
"$G5/cadena/bin/powerpc-apple-darwin9-g++" "@$D/enlace"; ls -la "$D/net_unittests"; echo "fecha de compilación: $(date -u -r $C)"
