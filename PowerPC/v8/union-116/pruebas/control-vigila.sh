#!/bin/bash
# Control de V8_PPC_VIGILA_CR: copia d8-vigila cambiando una instrucción del detector, para que en las comparaciones busque cr0-cr2 en vez de cr2-cr4.
# El JIT compara casi siempre en cr0, así que esa copia tiene que pararse nada más arrancar. Uso: control-vigila.sh d8-vigila d8-control   (antes de strip)
set -e; . "$(dirname "$0")/../../guiones/entorno.sh"
a=$("$G5/cadena/bin/powerpc-apple-darwin9-otool" -tV "$1" | awk '/^[^0-9a-f].*:$/{p=/L8UsaCr2a4Ej:/} p && /addi\tr9,r9,0xfffe/{print $1; exit}'); [ -n "$a" ]
/usr/local/bin/python3 -I - "$1" "$2" $a <<'P'
import struct, sys
b = bytearray(open(sys.argv[1], 'rb').read()); a = int(sys.argv[3], 16)
i = b.index(b'__text\0\0\0\0\0\0\0\0\0\0__TEXT\0'); base, _, off = struct.unpack('>3I', b[i+32:i+44]); p = a - base + off
assert b[p:p+4] == bytes.fromhex('3929fffe'); b[p:p+4] = bytes.fromhex('39290000'); open(sys.argv[2], 'wb').write(b)
P
chmod +x "$2"
