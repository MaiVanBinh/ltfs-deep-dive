#!/bin/sh
# Bai 01: xem LTFS ra lenh gi cho bang (locate/space/read/write/attr) qua log debug cua backend file.
# Chay: wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/trace01.sh
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
T=/tmp/ltfs/tape; M=/mnt/ltfs01; L=/tmp/trace01
fusermount -u $M 2>/dev/null; rm -rf /tmp/ltfs $L $M; mkdir -p $T $M $L
mkltfs -e file -d $T -f > $L/mkltfs.log 2>&1 || { tail -15 $L/mkltfs.log; exit 1; }
# -o trace = log muc debug; -f = chay foreground de log khong bi mat khi ltfs tach thanh daemon
ltfs -o tape_backend=file -o devname=$T -o trace -o sync_type=unmount -f $M > $L/mount.log 2>&1 &
sleep 3
mountpoint -q $M || { tail -15 $L/mount.log; exit 1; }
echo hello > $M/hello.txt
fusermount -u $M; wait
# Loc cac dong log cua backend file (ma 300xx) roi bo phan tien to
grep -E "LTFS30(005|016|028|044|195|196|197|198)D" $L/mount.log | sed -E 's/.*LTFS(30[0-9]+D) /\1 /' > $L/ops.txt
echo "== Thu tu lenh LTFS gui xuong bang (mount -> ghi hello.txt -> unmount) =="
cat -n $L/ops.txt
echo "== Dem theo loai =="
sed -E 's/^30[0-9]+D +Backend +//; s/ *[(:0-9].*//' $L/ops.txt | sort | uniq -c | sort -rn
echo "Log day du: $L/mount.log"
