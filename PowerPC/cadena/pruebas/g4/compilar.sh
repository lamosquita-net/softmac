#!/bin/bash
# Prueba de mira-g4.sh: una tabla de saltos sola tiene que dar BIEN; con instrucciones de verdad al lado, NO G4 y solo esas 4.
# Uso: compilar.sh [carpeta de trabajo]
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; T=$G5/cadena/bin/powerpc-apple-darwin9
O=${1:-$G5/obra/pruebas/g4}; mkdir -p "$O"; mal=0
grep -v '^;' "$P/tabla.s" > "$O/tabla.s"; cat "$O/tabla.s" "$P/verdad.s" > "$O/verdad.s"
for c in tabla verdad; do "$T-as" -arch ppc -force_cpusubtype_ALL "$O/$c.s" -o "$O/$c.o" || mal=1; done
"$T-ar" rc "$O/libdos.a" "$O/tabla.o" "$O/verdad.o"
mira() { local s; s=$("$P/../mira-g4.sh" "$O/$1"); echo "$s"; [[ $s == $2* && $s == *"4 datos"* ]] || { echo "FALLO: se esperaba «$2» y 4 datos"; mal=1; }; }
mira tabla.o BIEN
mira verdad.o 'NO G4'
v=$("$P/../mira-g4.sh" "$O/verdad.o"); for i in '1 fcfid' '1 fctid' '1 fctidz' '1 fsqrt'; do grep -qE " $i( |$)" <<< "$v" || { echo "FALLO: no ve $i"; mal=1; }; done
s=$("$P/../mira-g4.sh" "$O/libdos.a"); echo "$s"; [[ $s == 'NO G4'*'8 datos'* && $s == *' 1 fcfid'* ]] || { echo "FALLO: biblioteca"; mal=1; }
[ $mal = 0 ] && echo "mira-g4: BIEN" || echo "mira-g4: FALLO"; exit $mal
