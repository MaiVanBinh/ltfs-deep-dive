#!/bin/sh
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs/tape; M=/mnt/ltfs; DUMP="sh $(dirname "$0")/dump.sh"
fusermount -u $M 2>/dev/null; rm -rf /tmp/ltfs; mkdir -p $T $M
echo "##### STEP 1: mkltfs"
mkltfs -e file -d $T -f > /tmp/mk1.log 2>&1 || { tail -15 /tmp/mk1.log; exit 1; }
$DUMP $T
echo "##### STEP 2: mount, write fileA, ltfs.sync"
ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount $M > /tmp/mnt.log 2>&1 || { tail -15 /tmp/mnt.log; exit 1; }
head -c 300000 /dev/urandom > $M/fileA
setfattr -n user.ltfs.sync -v 1 $M/ 2>&1
$DUMP $T
echo "##### STEP 3: write fileB, unmount"
head -c 200000 /dev/urandom > $M/fileB
fusermount -u $M; sleep 2
$DUMP $T
