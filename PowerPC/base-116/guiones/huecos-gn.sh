#!/bin/bash
# gn lee BUILD.gn enteros de brave-core aunque content_shell no use sus objetivos (cartera, bloqueador en Rust…).
# Para no bajar esos terceros, pone un BUILD.gn con grupos vacíos en cada carpeta que falte. Si content_shell usara uno
# de verdad, fallaría al compilar por falta de cabeceras. Lista en registros/huecos-gn.txt. Uso: huecos-gn.sh <base> <out>
set -u
B=$1; O=$2; S=$B/${ARBOL:-arbol}/src; L=$B/registros/huecos-gn.txt; G=$B/registros/gn.log; cd "$S"; touch "$L"
grupo() { grep -q "group(\"$2\")" "$1" 2>/dev/null || { printf '# G5-BASE: hueco\ngroup("%s") {\n}\n' "$2" >> "$1"; echo "$1 :$2" | tee -a "$L"; }; }
for i in $(seq 1 60); do
  "$S/buildtools/mac/gn" gen "out/$O" --root-target=//content/shell:content_shell > "$G" 2>&1 && { tail -2 "$G"; exit 0; }
  F=$(sed -n 's/.*Unable to load "\(.*BUILD.gn\)".*/\1/p' "$G" | head -1)
  if [ -n "$F" ]; then
    T=$(sed -n '/^ERROR/,/\^/{s/^.*"\(\/\/[^"]*\)".*/\1/p;}' "$G" | tail -1)
    case "$F" in "$S"/brave/*) ;; *) head -30 "$G"; exit 1 ;; esac
    N=${T##*:}; [ "$N" = "$T" ] && N=$(basename "$T")
    mkdir -p "$(dirname "$F")"; grupo "$F" "$N"
  elif grep -q "Unresolved dependencies" "$G"; then
    n=0
    while read -r T; do D=${T%%:*}; F=$S/${D#//}/BUILD.gn
      grep -q "G5-BASE: hueco" "$F" 2>/dev/null && { grupo "$F" "$(echo "${T##*:}" | sed 's/(.*//')"; n=1; }
    done < <(sed -n 's/^ *needs \(\/\/[^ ]*\).*/\1/p' "$G" | sort -u)
    [ $n = 1 ] || { head -40 "$G"; exit 1; }
  else head -30 "$G"; exit 1; fi
done
