#!/bin/bash
# Prepara out/<nombre> para PowerPC. No compila: solo gn gen. Uso: gn.sh <src> <out> [objetivo raíz de GN]
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd); S=$(cd "$1" && pwd); O=$2; R=${3:-//content/shell:content_shell}
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}
REDIRIGE=${REDIRIGE:-$S/out/redirect_cc/redirect_cc}; SDK_MAC=${SDK_MAC:-$HOME/proyectos/sdk/MacOSX13.3.sdk}
[ -x "$REDIRIGE" ] || { echo "falta redirect_cc: $REDIRIGE"; exit 1; }
[ -d "$G5/sdk/MacOSX10.5.sdk" ] || { echo "falta la cadena: $G5"; exit 1; }
G5RUST=${G5RUST:-$HOME/proyectos/softmac/temp/g5-rust-sin-cr2}/obra/rust/x86_64-apple-darwin/stage1
[ -x "$G5RUST/bin/rustc" ] || { echo "falta el Rust de PowerPC/rust: $G5RUST"; exit 1; }
export PATH="$S/buildtools/mac:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" PYTHONDONTWRITEBYTECODE=1
BC=$S/brave; export PYTHONPATH="$BC/chromium_src/python_modules:$BC/script:$S/tools/grit/grit/extern:$BC/vendor/requests:$S/build:$S/third_party/depot_tools"
cd "$S"; mkdir -p "out/$O"
{ cat "$AQUI/args.gn"; echo "mac_sdk_path = \"$G5/sdk/MacOSX10.5.sdk\""; echo "flyweb_host_sdk_path = \"$SDK_MAC\""
  echo "compute_build_timestamp = \"$AQUI/herramientas/fecha.py\""; echo "flyweb_ppc_tools = \"$AQUI/herramientas/\""; echo "cc_wrapper = \"$REDIRIGE\""; echo "rust_sysroot_absolute = \"$G5RUST\""; } > "out/$O/args.gn"
bash "$AQUI/leopard/construye.sh" "out/$O/leopard"
gn gen "out/$O" --root-target="$R"
