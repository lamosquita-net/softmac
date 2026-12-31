#!/bin/bash
# mke2fs y e2fsck universales, para formatear y reparar ext2/3/4.   compilar-e2fs.sh e2fsprogs-1.47.4.tar.gz   (de kernel.org). Deja build/e2fs/{mke2fs,e2fsck,NOTICE.txt}
set -eo pipefail; P=$(cd "$(dirname "$0")/.." && pwd); T=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); B=$P/build/e2fs-fuente; [ ! -e "$B" ] || { echo "ya existe $B"; exit 1; }
mkdir -p "$B" "$P/build/e2fs"; cd "$B"; tar xzf "$T"; (cd e2fsprogs-1.47.4; patch -p1 < "$P/prototipo/e2fs-arreglos/escribir-por-rdisk.patch")
uno(){ mkdir "$B/o-$1"; cd "$B/o-$1"; ../e2fsprogs-1.47.4/configure --host=$2 --build=x86_64-apple-darwin --disable-nls --disable-fuse2fs --disable-uuidd --disable-defrag --disable-debugfs --disable-imager --disable-resizer \
 --disable-tdb --disable-rpath --without-libarchive --without-pthread --sysconfdir=/Library/Filesystems/flyfuse_ext.fs/Contents/Resources CC="clang -arch $1 -mmacosx-version-min=10.14" CFLAGS="-O2" > conf.log 2>&1; make -j4 libs > make.log 2>&1; make -C misc mke2fs >> make.log 2>&1; make -C e2fsck e2fsck >> make.log 2>&1; }
uno x86_64 x86_64-apple-darwin & a=$!; uno arm64 aarch64-apple-darwin & b=$!; wait $a; wait $b
lipo -create "$B"/o-{x86_64,arm64}/misc/mke2fs -output "$P/build/e2fs/mke2fs"; lipo -create "$B"/o-{x86_64,arm64}/e2fsck/e2fsck -output "$P/build/e2fs/e2fsck"; strip -S "$P"/build/e2fs/{mke2fs,e2fsck}; codesign -s - -f "$P"/build/e2fs/{mke2fs,e2fsck}; cp "$B/e2fsprogs-1.47.4/NOTICE" "$P/build/e2fs/NOTICE.txt"
