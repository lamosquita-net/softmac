#!/bin/bash
# ¿Lleva algo que un G4 no sepa ejecutar? Busca instrucciones de 64 bits, del 970 y raíces cuadradas (el G4 no las tiene).
# Uso: mira-g4.sh programa-o-biblioteca... Solo lee; no sustituye a probarlo en un G4. Se prueba con g4/compilar.sh.
# GCC guarda las tablas de saltos dentro de __text, y otool lee como fctid o fcfid sus distancias negativas (fffffe5c). En las
# instrucciones de verdad de ese grupo el campo A (bits 11 a 15) es siempre 0; en esas distancias, no. Por ahí se separan.
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; T=$G5/cadena/bin/powerpc-apple-darwin9; mal=0
NO='ldu?x?|lwau?x?|ldarx|stdu?x?|stdcx\.|rld[a-z]*|sld|srd|sradi?|extsw|cntlzd|mulh?d[ou]*|mulhdu|divdu?o?|td|tdi|fctidz?|fcfid|fsqrts?|fr[iz][nmpz]|dcbzl|mtmsrd|slb[a-z]+|popcnt[a-z]+|fcpsgn|lfiwax|vs?x[a-z]+dp|lxv[a-z0-9]+'
CONA0='fctidz?|fcfid|fsqrt|fri[nmpz]'
sospechosas() { # sección, dirección e instrucción de cada una; la primera línea, cuántas instrucciones hay
  "$T-otool" -tV "$1" | LC_ALL=C awk -F'\t' -v no="^($NO)\\.?$" '/^\(__TEXT/ {s++} $1 ~ /^[0-9a-f]+$/ {n++; if ($2 ~ no) print s, $1, $2} END {print "total", n+0}'
}
palabras() { # sección, dirección y palabra de las direcciones que llegan por la entrada
  LC_ALL=C awk 'NR == FNR {q[$1 " " $2] = 1; next} /^\(__TEXT/ {s++; next}
    $1 ~ /^[0-9a-f]+$/ && length($1) == 8 {b = substr($1, 1, 7); d = index("0123456789abcdef", substr($1, 8)) - 1
      for (i = 2; i <= NF; i++) {o = d + (i - 2) * 4; a = b substr("0123456789abcdef", o + 1, 1); if (o < 16 && (s " " a) in q) print s, a, $i}}' - <("$T-otool" -t "$1")
}
for f; do
  l=$(sospechosas "$f"); n=$(awk '$1 == "total" {print $2}' <<< "$l"); l=$(grep -v '^total' <<< "$l")
  p=; grep -qE " ($CONA0)\.?$" <<< "$l" && p=$(palabras "$f" <<< "$l")
  # Se descarta solo si se ha visto la palabra y su campo A no es 0; ante la duda, cuenta.
  IFS='|' read -r r t < <({ echo "$p"; echo =; echo "$l"; } | LC_ALL=C awk -v a0="^($CONA0)\\.?$" '$1 == "=" {ya = 1; next} NF < 3 {next} !ya {w[$1 " " $2] = $3; next}
    {x = w[$1 " " $2]; if ($3 ~ a0 && x ~ /^f[c-f]/ && x !~ /^f[c-f][02468ace]0/) t++; else v[$3]++} END {for (i in v) r = r " " v[i] " " i; print r "|" t+0}')
  d=; [ "${t:-0}" -gt 0 ] && d="; $t datos de tablas de saltos, no cuentan"
  if [ "${n:-0}" -lt 10 ]; then echo "SIN CÓDIGO $(basename "$f")"; mal=1; elif [ -n "$r" ]; then echo "NO G4  $(basename "$f") ($n instrucciones$d): $r"; mal=1; else echo "BIEN   $(basename "$f") ($n instrucciones$d)"; fi
done; exit $mal
