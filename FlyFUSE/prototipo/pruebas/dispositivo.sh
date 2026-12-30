#!/bin/bash
echo "Guion cerrado: crea y borra imágenes de varios GB. Usar fskit/velocidad01.sh."; exit 2
# Compara la vía con búfer (/dev/diskN) y la directa (/dev/rdiskN) sobre un disco VIRTUAL hecho de una imagen propia.
cd "$(dirname "$0")/../../build"; N=ntfs-x86_64/ntfsprogs; MB=${1:-128}
for via in disk rdisk; do rm -f dev.img; mkfile -n 3g dev.img; $N/mkntfs -F -Q dev.img >/dev/null 2>&1
  D=$(hdiutil attach -nomount -noverify -imagekey diskimage-class=CRawDiskImage dev.img | awk 'NR==1{print $1}'); case $D in /dev/disk[0-9]*) ;; *) exit 1;; esac
  echo "== vía /dev/$via"; perl -e 'alarm 50; exec @ARGV' ./medir ${D/disk/$via} $MB; perl -e 'alarm 25; exec @ARGV' ./medir ${D/disk/$via} $MB leer | tail -n +2
  hdiutil detach -quiet $D; $N/ntfsfix -n dev.img | tail -1; done
