#!/bin/bash
# Falla si algún objeto nuestro usa cr2, cr3 o cr4. Uso: mira-cr-obra.sh carpeta-o-fichero...   Mira cada .o de las carpetas.
# No mira los programas enlazados: llevan libgcc y libgcc_eh, que sí los usan y son la única excepción.
set -e; . "$(dirname "$0")/entorno.sh"; M=$(cd "$(dirname "$0")" && pwd -P)/../../cadena/pruebas/mira-cr.sh; [ -x "$M" ]; [ $# -gt 0 ]
L=$(mktemp); trap '/bin/rm -f $L' EXIT
find "$@" -type f \( -name '*.o' -o -name libcompat105.a \) -print0 | xargs -0 -n 20 -P 12 "$M" > $L || true
t=$(grep -c . $L || true); b=$(grep -c '^BIEN' $L || true); u=$(grep -c '^USA' $L || true); n=$(grep -c '^SIN' $L || true)
echo "cr2-cr4 en $*: $t objetos, $b sin ellos, $n sin código, $u que los usan"
grep '^USA' $L || true
[ $b -gt 0 ] && [ $u -eq 0 ] && [ $((b + n)) -eq $t ]
