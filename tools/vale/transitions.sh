#!/bin/bash
# Every passage from one state into another, in five processes: tools/vale/transitions.sh <godot> <out.txt> [every]
# Ends with the pairs that jump, the worst first. What a jump is: game/tests/transition_audit.gd. About six minutes with every=14.
godot=$1; out=$2; every=${3:-14}
cd "$(dirname "$0")/../../game" || exit 1
tmp=$(mktemp -d)
i=0
while read -r who from; do
	i=$((i + 1))
	timeout -s KILL 1200 "$godot" --headless --path . res://tests/transition_audit.tscn -- --who="$who" --from="$from" --every="$every" > "$tmp/$i.txt" 2>&1 &
done <<'LIST'
man idle,walk,run,stop,turn,light,light2
man light3,heavy,third,art1,art2
man art3,dash,jump,guard,parry,riposte,shove,reel,hurt,change
wolf idle,walk,run,stop,turn,light,light2,light3,heavy
wolf third,art1,art2,art3,dash,jump,hurt,change
LIST
wait
grep -h "worst" "$tmp"/*.txt | sed -E 's/.*worst ([0-9.]+) times.*/\1 &/' | sort -rn | cut -d' ' -f2- > "$out"
grep -hE "passages|ERROR" "$tmp"/*.txt | tee -a "$out"
[ "$(grep -c passages "$out")" = 5 ] || { echo "a process did not finish"; exit 1; }
rm -r "$tmp"
