#!/bin/sh
# all.sh <game> <out prefix>: arms_compare in four parts at once; prints the lines in order.
d=$(cd "$(dirname "$0")" && pwd)
for who in man wolf; do for i in 0 1; do [ -n "$ONLY" ] && [ "$ONLY" != "$who" ] && continue; $d/run.sh "$1" arms_compare.gd --who=$who --part=$i/2 --json=$2_${who}_$i.json > $2_${who}_$i.txt 2>&1 & done; done; wait
cat $2_man_*.txt $2_wolf_*.txt | grep -E "^(man|wolf)|->|SCRIPT ERROR|Parse|at: .*movement_lab"
