#!/bin/sh
# Bai 02: tao bang gia co 1 thu muc + 2 file, roi in ra cac index XML tren bang.
# Chay: wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/dump02.sh
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs02/tape; M=/mnt/ltfs02; L=/tmp/dump02
fusermount -u $M 2>/dev/null; rm -rf /tmp/ltfs02 $L $M; mkdir -p $T $M $L
mkltfs -e file -d $T -f > $L/mkltfs.log 2>&1 || { tail -15 $L/mkltfs.log; exit 1; }
ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount -f $M > $L/mount.log 2>&1 &
sleep 3
mountpoint -q $M || { tail -15 $L/mount.log; exit 1; }
mkdir $M/docs
echo hello > $M/docs/a.txt
# 1.5 MB = 3 block 512 KB -> xem extent mo ta file lon the nao
head -c 1572864 /dev/urandom > $M/docs/b.bin
fusermount -u $M; wait
cp -r $T $L/tape
echo "== Cac file tren bang (partition_block_loai) =="
ls $T | sort -t_ -k1,1n -k2,2n | tr '\n' ' '; echo
for f in $(grep -l "<ltfsindex" $T/*_R | sort); do
  echo; echo "================ INDEX: $(basename $f) ================"
  cat $f; echo
done
echo; echo "== Ban sao de mo bang Windows: \\\\wsl\$\\Rhel9Test$L/tape =="
