#!/bin/bash
# Herramientas que pide Chromium 116.0.5845.188 (DEPS y tools/clang/scripts/update.py), de una en una.
# Uso: bajar-herramientas.sh <carpeta>. Las que llevan sha1 en el árbol se comprueban; de todas se anota la sha256.
set -eu
cd "$1"
S=https://commondatastorage.googleapis.com
C=https://chrome-infra-packages.appspot.com/dl
b() { [ -s "$1" ] || { curl -fsSL -o "$1.parte" "$2" && mv "$1.parte" "$1"; }; }
b gn.zip "$C/gn/gn/mac-amd64/+/git_revision:4bd1a77e67958fb7f6739bd4542641646f264e5d"
b esbuild.zip "$C/infra/3pp/tools/esbuild/mac-amd64/+/version:2@0.14.13.chromium.2"
b node.tar.gz "$S/chromium-nodejs/16.13.0/16dfd094763b71988933a31735f9dea966f9abd6"
b node_modules.tar.gz "$S/chromium-nodejs/937cea04689b7b8dcf3cb9adbb12c79d1d6c38bb"
V=llvmorg-17-init-12166-g7586aeab-3
b clang.tar.xz "$S/chromium-browser-clang/Mac/clang-$V.tar.xz"
b llvmobjdump.tar.xz "$S/chromium-browser-clang/Mac/llvmobjdump-$V.tar.xz"
echo "16dfd094763b71988933a31735f9dea966f9abd6  node.tar.gz
937cea04689b7b8dcf3cb9adbb12c79d1d6c38bb  node_modules.tar.gz" | shasum -c -
shasum -a 256 *.zip *.gz *.xz | tee SHA256.txt
ls -l
