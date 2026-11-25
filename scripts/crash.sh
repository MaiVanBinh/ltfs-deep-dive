#!/bin/sh
# Continue from exp.sh state: simulate power loss after a DP-only sync, then remount.
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs/tape; M=/mnt/ltfs; DUMP="sh $(dirname "$0")/dump.sh"
echo "##### STEP 4: mount, write fileC, ltfs.sync, then kill -9 (power loss)"
ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount $M > /tmp/mnt2.log 2>&1 || { tail -15 /tmp/mnt2.log; exit 1; }
head -c 100000 /dev/urandom > $M/fileC
setfattr -n user.ltfs.sync -v 1 $M/
head -c 50000 /dev/urandom > $M/fileD_unsynced
sleep 1
pkill -9 -x ltfs; sleep 1; fusermount -uz $M 2>/dev/null
$DUMP $T
echo "##### STEP 5: remount after crash"
ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount $M > /tmp/mnt3.log 2>&1 || { tail -25 /tmp/mnt3.log; exit 1; }
grep -E "1700|1711|1712|1714|1720|11[0-9]{3}|Index|index|generation|Recover|recover" /tmp/mnt3.log | head -25
echo "--- files visible:"; ls -l $M
fusermount -u $M; sleep 2
$DUMP $T
