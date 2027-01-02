#!/bin/bash
# Pone en el árbol el motor del bloqueador (adblock 0.7.9, con nuestro parche) y su prueba. Uso: pon.sh <src> <adblock-0.7.9.crate>
# El .crate es el de crates.io: lo deja PowerPC/rust/pruebas/r2/compilar.sh. Es el commit que fija el DEPS de brave-core (ed216e5302bc).
set -euo pipefail
A=$(cd "$(dirname "$0")" && pwd); S=$(cd "$1" && pwd); C=$2; R=$A/../../../rust
D=$S/brave/third_party/rust/adblock/v0_7/crate; G=$S/flyweb_g5/bloqueador
echo "bdada5fda852952c89e064b4267c3c4816b957c5ae0e768f1cc7a27bb9be61e7  $C" | shasum -a 256 -c -
if [ -e "$D" ]; then echo "ya está: $D"; else
  mkdir -p "$D"; tar xzf "$C" --strip-components 1 -C "$D"; patch -s -p1 -d "$D" < "$R/parches/adblock-0001-mas-de-nueve-argumentos.patch"; fi
mkdir -p "$G"; cp "$A"/bloqueador/{BUILD.gn,motor.cc} "$R"/pruebas/r2/{r2.cc,src/lib.rs} "$G/"
