#!/bin/sh
# Dump tape layout of the LTFS filedebug backend. Usage: dump.sh <devname dir>
D=$(ls -d $1/*/ 2>/dev/null | head -1); [ -n "$D" ] || D=$1
for p in 0 1; do
  echo "== partition $p =="
  ls $D | grep "^${p}_" | sort -t_ -k2,2n | while read f; do
    blk=$(echo $f | cut -d_ -f2); t=$(echo $f | cut -d_ -f3)
    case $t in
      F) echo "  blk $blk  FM";;
      E) echo "  blk $blk  EOD";;
      R)
        if grep -q "<ltfsindex" $D/$f; then
          flat=$(tr -d '\n\t ' < $D/$f)
          g=$(echo "$flat" | grep -o '<generationnumber>[0-9]*' | cut -d'>' -f2)
          sp=$(echo "$flat" | grep -o '<location><partition>[a-z]</partition><startblock>[0-9]*' | head -1 | sed 's/<[a-z]*>/ /g;s/<\/[a-z]*>//g' | awk '{print $1"/"$2}')
          bp=$(echo "$flat" | grep -o '<previousgenerationlocation><partition>[a-z]</partition><startblock>[0-9]*' | sed 's/<[a-z]*>/ /g;s/<\/[a-z]*>//g' | awk '{print $1"/"$2}')
          echo "  blk $blk  INDEX gen=$g selfptr=[$sp] backptr=[${bp:-none}]"
        elif grep -q "<ltfslabel" $D/$f; then
          echo "  blk $blk  LTFS label XML ($(tr -d '\n\t ' < $D/$f | grep -o '<partition>[a-z]</partition>' | head -1))"
        elif head -c4 $D/$f | grep -q VOL1; then
          echo "  blk $blk  VOL1"
        else
          echo "  blk $blk  DATA ($(stat -c%s $D/$f) bytes)"
        fi;;
    esac
  done
done
