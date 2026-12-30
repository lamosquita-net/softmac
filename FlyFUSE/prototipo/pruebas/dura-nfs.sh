#!/bin/bash
# La batería de escribe.py por NFS, con remontaje y comprobación.  dura-nfs.sh ntfs|ext     Solo su imagen, build/cruz.img
. "$(dirname "$0")/montar.sh"; Q=$1; I=$B/cruz.img; E=$B/../prototipo/fskit/escribe.py; libre "$I"; export FV_RAPIDO=1 FV_IMAGEN=1 FLY=flynfs-ext
if [ $Q = ntfs ]; then export FLY=flynfs; "$B/ntfs-x86_64/ntfsprogs/mkntfs" -F -Q -L DURA "$I" >/dev/null 2>&1; else $B/e2fs/mke2fs -q -F -t ext4 -L DURA "$I"; fi
trap 'mount | grep -q " $MP " && umount -f "$MP"; kill $SRV 2>/dev/null' EXIT
montar "$I" -w || exit 1; python3 -I "$E" hacer "$MP" "$B/dura.json" | grep -v '^BIEN [^0-9]'; desmontar 2>&1 | grep cierre; montar "$I" || exit 1; echo -n "remontado: "; python3 -I "$E" mirar "$MP" "$B/dura.json"; desmontar >/dev/null 2>&1
if [ $Q = ntfs ]; then "$B/ntfs-x86_64/ntfsprogs/ntfsresize" -i -f "$I" 2>&1 | grep -iE 'error|inconsist|corrupt|dirty|Space in use'; else $B/e2fs/e2fsck -fn "$I" >/dev/null 2>&1 && echo "BIEN e2fsck" || echo "MAL e2fsck"; fi
