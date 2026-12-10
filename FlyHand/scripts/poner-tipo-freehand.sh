#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# FlyHand: give FreeHand documents that lost their resource fork (copied through the network,
# Google Drive, e-mail...) back their Mac file type and an extension, so that FreeHand opens
# them again. The version is read from the file itself.
#
#   poner-tipo-freehand.sh CARPETA
#
# Never touches the originals: copies them into "CARPETA (con tipo)" next to it. Files that are
# not FreeHand documents are listed and left out. An existing destination is never overwritten.
set -u

src=${1:?uso: poner-tipo-freehand.sh CARPETA}
src=${src%/}
[ -d "$src" ] || { echo "no es una carpeta: $src" >&2; exit 2; }
dst="$src (con tipo)"
[ -e "$dst" ] && { echo "ya existe, no la toco: $dst" >&2; exit 2; }
mkdir "$dst" || exit 1

# FreeHand version from the header: "FH3" at the start, or "AGD" followed by a digit.
version() {
  perl -e '
    open my $f, "<:raw", $ARGV[0] or exit 1; read $f, my $b, 262144;
    if (substr($b, 0, 3) eq "FH3") { print "3\n"; exit }
    if ($b =~ /AGD([1-6])/) { print { 1=>5, 2=>7, 3=>8, 4=>9, 5=>10, 6=>11 }->{$1}, "\n" }
  ' "$1"
}

ok=0; skipped=0
while IFS= read -r -d '' f; do
  rel=${f#"$src"/}
  v=$(version "$f")
  if [ -z "$v" ]; then echo "no es FreeHand: $rel"; skipped=$((skipped + 1)); continue; fi
  case $v in
    3) type=FHD3 ;; 5) type=AGD1 ;; 7) type=AGD2 ;; 8) type=AGD3 ;; 9) type=AGD4 ;; 10) type=AGD5 ;; 11) type=AGD6 ;;
  esac
  name=$(basename "$rel")
  base=${name%.*}; [ "$base" = "$name" ] || case ${name##*.} in [Ff][Hh]*) name=$base ;; esac
  out="$dst/$(dirname "$rel")/$name.fh$v"
  mkdir -p "$(dirname "$out")"
  if [ -e "$out" ]; then echo "repetido, no lo piso: $rel"; skipped=$((skipped + 1)); continue; fi
  cp -p "$f" "$out" || continue
  # Finder info: type (4 bytes) and creator (4 bytes, left empty), then 24 zero bytes.
  hex=$(printf '%s' "$type" | xxd -p)
  xattr -wx com.apple.FinderInfo "${hex}00000000000000000000000000000000000000000000000000000000" "$out"
  echo "FreeHand $v ($type): $rel"
  ok=$((ok + 1))
done < <(find "$src" -type f ! -name '.*' -print0)

echo "copiados con tipo: $ok; dejados fuera: $skipped; en: $dst"
