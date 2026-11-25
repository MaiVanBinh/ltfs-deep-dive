#!/bin/sh
# Restore pristine crash state and run ltfsck -f FIRST.
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs/tape; M=/mnt/ltfs; DUMP="sh $(dirname "$0")/dump.sh"
rm -rf /tmp/ltfs; cp -a /tmp/ltfs-crash-backup /tmp/ltfs
echo "##### restored crash state: DP tail"; $DUMP $T | tail -6
echo "##### ltfsck -f"
ltfsck -e file -f $T > /tmp/f2_ck.log 2>&1; echo "ltfsck rc=$?"
grep -vE "17227I|17228I|1602[3-9]I|16030I" /tmp/f2_ck.log | grep -v "^$"
echo "##### AFTER ltfsck -f"; $DUMP $T
echo "##### mount and inspect"
ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount $M > /tmp/f2_m.log 2>&1 || { tail /tmp/f2_m.log; exit 1; }
ls -lR $M
echo "--- md5"; md5sum /tmp/fileD.src; find $M/_ltfs_lostandfound -type f -exec md5sum {} \; 2>/dev/null
fusermount -u $M; sleep 2
