#!/bin/bash
# ¿Qué funciones usan cr2, cr3 o cr4? En Leopard, lo nuestro no debe (ver «Application Enhancer» en el README). Guardarlos y devolverlos
# (mfcr y mtcrf) no cuenta. Uso: mira-cr.sh [-v] programa-o-biblioteca...   -v las enseña todas. Sale 1 si hay alguna.
G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; T=$G5/cadena/bin/powerpc-apple-darwin9; v=; [ "${1:-}" = -v ] && { v=1; shift; }; mal=0
for f; do
  "$T-otool" -tV "$f" | LC_ALL=C awk -F'\t' -v ver="$v" -v n="$(basename "$f")" '
    $1 !~ /^[0-9a-f]+$/ {if ($0 ~ /^[^ ].*:$/) fun = $0; next}
    {i++} $2 !~ /^(mfcr|mtcrf|mcrxr|mfocrf|mtocrf)$/ && $3 ~ /(^|[^a-z0-9])cr[234]([^0-9]|$)/ {u++; if (!(fun in c)) k++; c[fun]++}
    END {if (i < 1) {print "SIN CÓDIGO " n; exit 1}; print (u ? "USA CR2-4 " : "BIEN      ") n " (" i " instrucciones, " u+0 " usos en " k+0 " funciones)"; if (ver) for (x in c) print "    " c[x] " " x; exit u > 0}' || mal=1
done; exit $mal
