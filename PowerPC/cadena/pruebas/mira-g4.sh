#!/bin/bash
# ¿Lleva algo que un G4 no sepa ejecutar? Busca instrucciones de 64 bits, del 970 y raíces cuadradas (el G4 no las tiene).
# Uso: mira-g4.sh programa-o-biblioteca... Solo lee; no sustituye a probarlo en un G4.
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; T=$G5/cadena/bin/powerpc-apple-darwin9; mal=0
NO='ldu?x?|lwau?x?|ldarx|stdu?x?|stdcx\.|rld[a-z]*|sld|srd|sradi?|extsw|cntlzd|mulh?d[ou]*|mulhdu|divdu?o?|td|tdi|fctidz?|fcfid|fsqrts?|fr[iz][nmpz]|dcbzl|mtmsrd|slb[a-z]+|popcnt[a-z]+|fcpsgn|lfiwax|vs?x[a-z]+dp|lxv[a-z0-9]+'
for f; do
  IFS='|' read -r n r < <("$T-otool" -tV "$f" | LC_ALL=C awk -F'\t' -v no="^($NO)\\.?$" '$1 ~ /^[0-9a-f]+$/ {n++; v[$2]++} END {for (i in v) if (i ~ no) r = r " " v[i] " " i; print n+0 "|" r}')
  if [ "${n:-0}" -lt 10 ]; then echo "SIN CÓDIGO $(basename "$f")"; mal=1; elif [ -n "$r" ]; then echo "NO G4  $(basename "$f") ($n instrucciones): $r"; mal=1; else echo "BIEN   $(basename "$f") ($n instrucciones)"; fi
done; exit $mal
