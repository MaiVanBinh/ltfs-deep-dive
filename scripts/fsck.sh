#!/bin/sh
# Recreate crash state (no remount), then run ltfsck full recovery and inspect.
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs/tape; M=/mnt/ltfs; DUMP="sh $(dirname "$0")/dump.sh"
MNT="ltfs -o tape_backend=file -o devname=$T -o sync_type=unmount $M"
fusermount -u $M 2>/dev/null; rm -rf /tmp/ltfs /tmp/ltfs-crash-backup; mkdir -p $T $M
mkltfs -e file -d $T -f > /tmp/f_mk.log 2>&1 || { tail /tmp/f_mk.log; exit 1; }
$MNT > /tmp/f_m1.log 2>&1 || { tail /tmp/f_m1.log; exit 1; }
head -c 300000 /dev/urandom > $M/fileA; setfattr -n user.ltfs.sync -v 1 $M/
head -c 200000 /dev/urandom > $M/fileB; fusermount -u $M; sleep 2
$MNT > /tmp/f_m2.log 2>&1 || { tail /tmp/f_m2.log; exit 1; }
head -c 100000 /dev/urandom > $M/fileC; setfattr -n user.ltfs.sync -v 1 $M/
head -c 50000 /dev/urandom > /tmp/fileD.src; cp /tmp/fileD.src $M/fileD_unsynced; sleep 1
pkill -9 -x ltfs; sleep 1; fusermount -uz $M 2>/dev/null
echo "##### CRASH STATE (before ltfsck)"; $DUMP $T
cp -a /tmp/ltfs /tmp/ltfs-crash-backup
echo "##### ltfsck -l (rollback points)"
ltfsck -e file -l $T 2>&1 | grep -vE "LTFS1(7|1)(0|1|2)[0-9]{2}I (Lo|Ch|Re)" | tail -15
echo "##### ltfsck -f (full recovery)"
ltfsck -e file -f $T > /tmp/f_ck.log 2>&1; echo "ltfsck rc=$?"
grep -vE "^$" /tmp/f_ck.log | tail -25
echo "##### AFTER ltfsck"; $DUMP $T
echo "##### mount and inspect"
$MNT > /tmp/f_m3.log 2>&1 || { tail /tmp/f_m3.log; exit 1; }
grep -E "LTFS110(05|22|26)|17236I|11031I" /tmp/f_m3.log
ls -lR $M
md5sum /tmp/fileD.src; find $M/_ltfs_lostandfound -type f -exec md5sum {} \; 2>/dev/null
fusermount -u $M; sleep 2
