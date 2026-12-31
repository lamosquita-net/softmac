#!/bin/bash
# Construye las dos pruebas de la capa: leopard/prueba y prueba-cxx. Uso: pruebas.sh <src>/out/<nombre>, con base_unittests ya compilado.
set -eu
A=$(cd "$(dirname "$0")" && pwd); H=$A/../herramientas; cd "$1"
"$H/clang" -c -O2 -Wno-deprecated-declarations "$A/prueba.c" -o leopard/prueba.o
"$H/clang" leopard/prueba.o leopard/libleopard.a -framework CoreFoundation -framework Security -o leopard/prueba
"$H/clang++" -c -O2 -std=c++20 -I../.. -I../../third_party/abseil-cpp "$A/prueba-cxx.cc" -o leopard/prueba-cxx.o
"$H/clang++" leopard/prueba-cxx.o $(tr ' ' '\n' < base_unittests.enlace | grep -E '^obj/third_party/abseil-cpp/.*\.(o|a)$' | sort -u) \
  Libraries/libtest_trace_processor.dylib -framework AppKit -framework CoreFoundation -o prueba-cxx
