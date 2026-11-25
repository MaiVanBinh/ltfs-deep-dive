#!/bin/sh
set -e
rm -rf /root/ltfs-src
SRC=${1:-/mnt/d/gemiso/ltfs}
git -c core.autocrlf=false clone -q "$SRC" /root/ltfs-src
cd /root/ltfs-src
git submodule update --init -q
git log --oneline -1
./autogen.sh > /tmp/ag.log 2>&1 || { tail -20 /tmp/ag.log; exit 1; }
./configure --prefix=/opt/ltfs > /tmp/cf.log 2>&1 || { tail -20 /tmp/cf.log; exit 1; }
make -j8 > /tmp/mk.log 2>&1 || { grep -m5 -B2 -A5 'error' /tmp/mk.log; exit 1; }
make install > /tmp/in.log 2>&1 || { tail -20 /tmp/in.log; exit 1; }
ls /opt/ltfs/bin
